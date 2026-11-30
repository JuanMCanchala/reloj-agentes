import SwiftUI

enum Tema {
    static let naranja = Color(red: 0.91, green: 0.46, blue: 0.30)
    static let rojo = Color(red: 1.00, green: 0.32, blue: 0.27)
    static let verde = Color(red: 0.45, green: 0.82, blue: 0.42)
    static let amarillo = Color(red: 0.98, green: 0.78, blue: 0.30)
    static let gris = Color(white: 0.56)
    static let grisOscuro = Color(white: 0.26)
    static let tarjeta = Color(white: 0.10)

    static func mono(_ tamano: CGFloat, _ peso: Font.Weight = .regular) -> Font {
        .system(size: tamano, weight: peso, design: .monospaced)
    }
}

extension EstadoAgente {
    /// Color del bichito.
    var colorMascota: Color {
        switch self {
        case .running: Tema.naranja
        case .waiting: Tema.amarillo
        case .paused: Tema.gris
        case .done: Tema.verde
        case .desconocido: Tema.grisOscuro
        }
    }

    /// Color del estado escrito en la tarjeta.
    var colorTexto: Color {
        switch self {
        case .running: Tema.rojo
        case .waiting: Tema.amarillo
        case .paused: Tema.gris
        case .done: Tema.verde
        case .desconocido: Tema.gris
        }
    }

    var fondoTarjeta: Color {
        switch self {
        case .running: Tema.rojo.opacity(0.16)
        case .waiting: Tema.amarillo.opacity(0.10)
        default: Tema.tarjeta
        }
    }

    var bordeTarjeta: Color {
        switch self {
        case .running: Tema.rojo.opacity(0.75)
        case .waiting: Tema.amarillo.opacity(0.45)
        default: Color(white: 0.20)
        }
    }
}

/// Etiqueta gris chica: «doing now», «tokens», «last prompt»…
struct Etiqueta: View {
    let texto: String
    init(_ texto: String) { self.texto = texto }
    var body: some View {
        Text(texto).font(Tema.mono(10)).foregroundStyle(Tema.gris)
    }
}
