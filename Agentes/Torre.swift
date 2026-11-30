import Foundation
import Observation
import WatchKit

/// Habla con la Torre: lee el estado de los agentes y manda las órdenes de los botones.
/// Sin TORRE_HOST o RELOJ_TOKEN en el Info.plist trabaja con datos de demo.
@MainActor
@Observable
final class Torre {
    private(set) var agentes: [Agente] = []
    private(set) var error: String?
    private(set) var ultimaLectura: Date?
    private(set) var enviando: Set<String> = []

    @ObservationIgnored private let base: URL?
    @ObservationIgnored private let token: String?
    /// Lo que se espera ver tras pausar o reanudar, hasta que el puente lo confirme (sube cada 30 s).
    @ObservationIgnored private var esperado: [String: (estado: EstadoAgente, hasta: Date)] = [:]

    var demo: Bool { base == nil }

    init() {
        let info = Bundle.main.infoDictionary ?? [:]
        let host = (info["TORRE_HOST"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let tok = (info["RELOJ_TOKEN"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !host.isEmpty, !tok.isEmpty, let url = URL(string: "https://\(host)") {
            base = url
            token = tok
        } else {
            base = nil
            token = nil
            agentes = Demo.agentes()
            ultimaLectura = .now
        }
    }

    /// Agentes en el orden de la cuadrícula: los que corren primero, después los más recientes.
    var ordenados: [Agente] {
        agentes.sorted {
            if $0.estado.peso != $1.estado.peso { return $0.estado.peso < $1.estado.peso }
            return ($0.actualizado ?? .distantPast) > ($1.actualizado ?? .distantPast)
        }
    }

    var corriendo: Int { agentes.filter { $0.estado == .running }.count }

    func agente(_ id: String) -> Agente? { agentes.first { $0.id == id } }

    func leer() async {
        guard let base, let token else { return }
        var req = URLRequest(url: base.appending(path: "api/v1/reloj"))
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 10
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let codigo = (resp as? HTTPURLResponse)?.statusCode ?? 0
            guard codigo == 200 else {
                error = codigo == 401 || codigo == 403 ? "bad token" : "http \(codigo)"
                return
            }
            agentes = aplicarEsperado(try Formato.decodificador.decode(RespuestaReloj.self, from: data).agentes)
            error = nil
            ultimaLectura = .now
        } catch is DecodingError {
            error = "bad data"
        } catch {
            self.error = "offline"
        }
    }

    /// Manda una orden; devuelve si la Torre la aceptó. El puente la ejecuta en el servidor.
    @discardableResult
    func ordenar(_ accion: Accion, _ agente: Agente) async -> Bool {
        enviando.insert(agente.id)
        defer { enviando.remove(agente.id) }
        guard let base, let token else {
            aplicarDemo(accion, agente.id)
            WKInterfaceDevice.current().play(.click)
            return true
        }
        var req = URLRequest(url: base.appending(path: "api/v1/reloj/orden"))
        req.httpMethod = "POST"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.timeoutInterval = 10
        req.httpBody = try? JSONSerialization.data(withJSONObject: ["sesion": agente.id, "accion": accion.rawValue])
        do {
            let (_, resp) = try await URLSession.shared.data(for: req)
            let ok = ((resp as? HTTPURLResponse)?.statusCode ?? 0) / 100 == 2
            WKInterfaceDevice.current().play(ok ? .success : .failure)
            if ok {
                switch accion {
                case .pausar: esperado[agente.id] = (.paused, Date().addingTimeInterval(45))
                case .reanudar: esperado[agente.id] = (.running, Date().addingTimeInterval(45))
                case .parar: break
                }
                agentes = aplicarEsperado(agentes)
            }
            return ok
        } catch {
            WKInterfaceDevice.current().play(.failure)
            return false
        }
    }

    private func aplicarEsperado(_ lista: [Agente]) -> [Agente] {
        let ahora = Date()
        esperado = esperado.filter { $0.value.hasta > ahora }
        return lista.map { a in
            guard let e = esperado[a.id] else { return a }
            if a.estado == e.estado || a.estado == .done {
                esperado[a.id] = nil   // el puente ya lo confirmó (o la sesión terminó)
                return a
            }
            var b = a
            b.estado = e.estado
            return b
        }
    }

    private func aplicarDemo(_ accion: Accion, _ id: String) {
        guard let i = agentes.firstIndex(where: { $0.id == id }) else { return }
        switch accion {
        case .pausar: agentes[i].estado = .paused
        case .reanudar: agentes[i].estado = .running
        case .parar:
            agentes[i].estado = .waiting
            agentes[i].haciendo = nil
        }
        agentes[i].actualizado = .now
    }
}
