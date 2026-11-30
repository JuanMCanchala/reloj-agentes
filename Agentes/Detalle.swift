import SwiftUI

/// Detalle de una sesión: qué hace, contexto, tokens, costo, turnos, último pedido y los dos botones.
struct Detalle: View {
    let id: String
    @Environment(Torre.self) private var torre
    @State private var confirmarParar = false

    var body: some View {
        Group {
            if let a = torre.agente(id) {
                contenido(a)
            } else {
                Text("session gone").font(Tema.mono(11)).foregroundStyle(Tema.gris)
            }
        }
        .background(Color.black)
    }

    private func contenido(_ a: Agente) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 5) {
                cabecera(a)
                haciendoAhora(a)
                contexto(a)
                cifras(a)
                ultimoPrompt(a)
                botones(a)
            }
            .padding(.horizontal, 4)
        }
        .confirmationDialog("stop this turn?", isPresented: $confirmarParar, titleVisibility: .visible) {
            Button("stop", role: .destructive) { Task { await torre.ordenar(.parar, a) } }
            Button("cancel", role: .cancel) {}
        }
    }

    private func cabecera(_ a: Agente) -> some View {
        HStack(spacing: 6) {
            Mascota(color: a.estado.colorMascota, ancho: 24)
            Text(a.nombre)
                .font(Tema.mono(14, .bold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 2)
            Text(a.estado.etiqueta)
                .font(Tema.mono(9))
                .foregroundStyle(Color(white: 0.85))
                .padding(.horizontal, 5)
                .padding(.vertical, 1)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Tema.gris.opacity(0.7), lineWidth: 1))
        }
    }

    private func haciendoAhora(_ a: Agente) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Etiqueta("doing now")
            Group {
                if a.estado == .running, let h = a.haciendo {
                    let herr = (h.herramienta ?? "").lowercased()
                    let texto = h.texto ?? ""
                    if herr.isEmpty {
                        Text(texto)
                    } else {
                        Text(herr).bold() + Text(texto.isEmpty ? "" : " · \(texto)")
                    }
                } else {
                    Text(a.estado == .paused ? "paused" : "—").foregroundStyle(Tema.gris)
                }
            }
            .font(Tema.mono(11))
            .foregroundStyle(.white)
            .lineLimit(1)
        }
    }

    @ViewBuilder
    private func contexto(_ a: Agente) -> some View {
        if let c = a.contexto {
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text("context").font(Tema.mono(11, .bold)).foregroundStyle(Tema.naranja)
                    Text("\(Formato.cantidad(c.usados)) / \(Formato.cantidad(c.ventana))")
                        .font(Tema.mono(10))
                        .foregroundStyle(Tema.gris)
                    Spacer(minLength: 2)
                    Text("\(c.porcentaje)%").font(Tema.mono(10, .bold)).foregroundStyle(.white)
                }
                BarraSegmentos(fraccion: c.fraccion)
            }
        }
    }

    private func cifras(_ a: Agente) -> some View {
        HStack(alignment: .top, spacing: 4) {
            Cifra(etiqueta: "tokens", valor: Formato.cantidad(a.tokens))
            Cifra(etiqueta: "cost", valor: Formato.costo(a.costo))
            Cifra(etiqueta: "turns", valor: "\(a.turnos)")
        }
    }

    private func ultimoPrompt(_ a: Agente) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Etiqueta("last prompt")
            Text(a.ultimoPrompt ?? "—")
                .font(Tema.mono(11))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
    }

    private func botones(_ a: Agente) -> some View {
        let ocupado = torre.enviando.contains(a.id)
        let pausado = a.estado == .paused
        return HStack(spacing: 18) {
            BotonRedondo(deshabilitado: ocupado || a.estado != .running) {
                confirmarParar = true
            } icono: {
                IconoParar()
            }
            BotonRedondo(deshabilitado: ocupado || !(a.estado == .running || pausado)) {
                Task { await torre.ordenar(pausado ? .reanudar : .pausar, a) }
            } icono: {
                Image(systemName: pausado ? "play.fill" : "pause.fill")
                    .font(.system(size: 13, weight: .bold))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 2)
    }
}

struct Cifra: View {
    let etiqueta: String
    let valor: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Etiqueta(etiqueta)
            Text(valor)
                .font(Tema.mono(16, .bold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// La barra de contexto: bloques blancos hasta el porcentaje usado.
struct BarraSegmentos: View {
    let fraccion: Double
    var segmentos = 24

    var body: some View {
        GeometryReader { geo in
            let hueco: CGFloat = 1.5
            let ancho = (geo.size.width - hueco * CGFloat(segmentos - 1)) / CGFloat(segmentos)
            let llenos = Int((fraccion * Double(segmentos)).rounded(.up))
            HStack(spacing: hueco) {
                ForEach(0..<segmentos, id: \.self) { i in
                    Rectangle()
                        .fill(i < llenos ? Color.white : Tema.grisOscuro)
                        .frame(width: max(1, ancho))
                }
            }
        }
        .frame(height: 5)
    }
}

struct BotonRedondo<Icono: View>: View {
    var deshabilitado: Bool
    let accion: () -> Void
    @ViewBuilder let icono: () -> Icono

    var body: some View {
        Button(action: accion) {
            icono()
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .overlay(Circle().stroke(Tema.gris, lineWidth: 1.5))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(deshabilitado)
        .opacity(deshabilitado ? 0.35 : 1)
    }
}

/// Cuadro con una raya: cortar el turno.
struct IconoParar: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 2).stroke(.white, lineWidth: 1.5)
                .frame(width: 13, height: 13)
            Path { p in
                p.move(to: CGPoint(x: 1, y: 1))
                p.addLine(to: CGPoint(x: 15, y: 15))
            }
            .stroke(.white, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            .frame(width: 16, height: 16)
        }
    }
}
