import SwiftUI

/// Pantalla «agents»: una tarjeta por sesión, de a dos por fila.
struct Cuadricula: View {
    @Environment(Torre.self) private var torre

    private let columnas = [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                encabezado
                if torre.agentes.isEmpty {
                    Text(torre.error ?? "no agents")
                        .font(Tema.mono(11))
                        .foregroundStyle(Tema.gris)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)
                } else {
                    LazyVGrid(columns: columnas, spacing: 6) {
                        ForEach(torre.ordenados) { a in
                            NavigationLink(value: a.id) { Tarjeta(agente: a) }
                                .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 2)
        }
        .toolbar(.hidden, for: .navigationBar)
        .background(Color.black)
    }

    private var encabezado: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text("agents")
                .font(Tema.mono(15, .bold))
                .foregroundStyle(Tema.naranja)
                .underline(color: Tema.naranja)
            Spacer(minLength: 2)
            if let error = torre.error {
                Text(error).font(Tema.mono(9, .bold)).foregroundStyle(Tema.rojo)
            } else if torre.demo {
                Text("demo").font(Tema.mono(9)).foregroundStyle(Tema.gris)
            }
            Text("● \(torre.corriendo) run")
                .font(Tema.mono(10, .bold))
                .foregroundStyle(torre.corriendo > 0 ? Tema.rojo : Tema.gris)
        }
        .padding(.leading, 4)
        .padding(.top, 2)
    }
}

struct Tarjeta: View {
    let agente: Agente

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Mascota(color: agente.estado.colorMascota, ancho: 36)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 3)
            Text(agente.nombre)
                .font(Tema.mono(10, .bold))
                .foregroundStyle(.white)
                .lineLimit(1)
            Text(agente.estado.etiqueta)
                .font(Tema.mono(9, .bold))
                .foregroundStyle(agente.estado.colorTexto)
            Text(agente.lineaCorta)
                .font(Tema.mono(8))
                .foregroundStyle(Tema.gris)
                .lineLimit(1)
        }
        .padding(6)
        .frame(maxWidth: .infinity, minHeight: 84, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 10).fill(agente.estado.fondoTarjeta))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(agente.estado.bordeTarjeta, lineWidth: 1))
        .contentShape(RoundedRectangle(cornerRadius: 10))
    }
}
