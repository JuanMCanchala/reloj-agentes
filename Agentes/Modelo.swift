import Foundation

/// Lo que entrega `GET /api/v1/reloj` de la Torre. Mismos nombres que el JSON.
struct RespuestaReloj: Decodable {
    let generado: Date?
    let agentes: [Agente]
}

enum EstadoAgente: String, Decodable {
    case running, waiting, paused, done, desconocido

    init(from decoder: Decoder) throws {
        let v = try decoder.singleValueContainer().decode(String.self)
        self = EstadoAgente(rawValue: v) ?? .desconocido
    }

    var etiqueta: String { self == .desconocido ? "unknown" : rawValue }

    /// Orden en la cuadrícula: lo que corre primero.
    var peso: Int {
        switch self {
        case .running: 0
        case .waiting: 1
        case .paused: 2
        case .done: 3
        case .desconocido: 4
        }
    }
}

struct Haciendo: Decodable, Hashable {
    let herramienta: String?
    let texto: String?
}

struct Contexto: Decodable, Hashable {
    let usados: Int
    let ventana: Int

    var fraccion: Double { ventana > 0 ? min(1, max(0, Double(usados) / Double(ventana))) : 0 }
    var porcentaje: Int { Int((fraccion * 100).rounded()) }
}

struct Agente: Decodable, Identifiable, Hashable {
    let id: String
    var nombre: String
    var maquina: String?
    var estado: EstadoAgente
    var haciendo: Haciendo?
    var contexto: Contexto?
    var tokens: Int
    var costo: Double
    var turnos: Int
    var ultimoPrompt: String?
    var actualizado: Date?

    enum CodingKeys: String, CodingKey {
        case id, nombre, maquina, estado, haciendo, contexto, tokens, costo, turnos, actualizado
        case ultimoPrompt = "ultimo_prompt"
    }

    /// La línea chica de la tarjeta: qué hace, o hace cuánto terminó.
    var lineaCorta: String {
        switch estado {
        case .running:
            return Formato.haciendo(haciendo) ?? "working"
        case .waiting:
            return "idle · \(Formato.hace(actualizado))"
        case .paused:
            return "paused · \(Formato.hace(actualizado))"
        case .done, .desconocido:
            return "done · \(Formato.hace(actualizado))"
        }
    }
}

enum Accion: String {
    case parar, pausar, reanudar
}

enum Formato {
    /// 6_200_000 → «6.2m», 179_000 → «179k», 1_000_000 → «1m», 950 → «950».
    static func cantidad(_ n: Int) -> String {
        func corto(_ v: Double, _ sufijo: String) -> String {
            if v >= 100 || v == v.rounded() { return "\(Int(v.rounded()))\(sufijo)" }
            return String(format: "%.1f", v).replacingOccurrences(of: ".0", with: "") + sufijo
        }
        let v = Double(n)
        if n >= 1_000_000_000 { return corto(v / 1e9, "b") }
        if n >= 1_000_000 { return corto(v / 1e6, "m") }
        if n >= 1_000 { return corto(v / 1e3, "k") }
        return "\(n)"
    }

    static func costo(_ c: Double) -> String {
        String(format: "$%.2f", c)
    }

    static func hace(_ d: Date?) -> String {
        guard let d else { return "—" }
        let s = max(0, Int(Date().timeIntervalSince(d)))
        if s < 60 { return "now" }
        if s < 3600 { return "\(s / 60)m ago" }
        if s < 86_400 { return "\(s / 3600)h ago" }
        return "\(s / 86_400)d ago"
    }

    static func haciendo(_ h: Haciendo?) -> String? {
        guard let h else { return nil }
        let herr = (h.herramienta ?? "").lowercased()
        let texto = h.texto ?? ""
        if herr.isEmpty { return texto.isEmpty ? nil : texto }
        return texto.isEmpty ? herr : "\(herr) · \(texto)"
    }

    static let decodificador: JSONDecoder = {
        let d = JSONDecoder()
        let conFraccion = ISO8601DateFormatter()
        conFraccion.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let sinFraccion = ISO8601DateFormatter()
        d.dateDecodingStrategy = .custom { dec in
            let s = try dec.singleValueContainer().decode(String.self)
            if let f = conFraccion.date(from: s) ?? sinFraccion.date(from: s) { return f }
            throw DecodingError.dataCorrupted(.init(codingPath: dec.codingPath, debugDescription: "fecha \(s)"))
        }
        return d
    }()
}
