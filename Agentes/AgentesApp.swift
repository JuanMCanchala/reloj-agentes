import SwiftUI

@main
struct AgentesApp: App {
    @State private var torre = Torre()
    /// `-detalle <id>` al lanzar abre directo ese detalle (para las capturas del simulador).
    @State private var ruta: [String] = {
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-detalle"), i + 1 < args.count { return [args[i + 1]] }
        return []
    }()
    @Environment(\.scenePhase) private var fase

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $ruta) {
                Cuadricula()
                    .navigationDestination(for: String.self) { Detalle(id: $0) }
            }
            .environment(torre)
            .preferredColorScheme(.dark)
            // Mientras la app está a la vista, lee la Torre cada 4 s.
            .task(id: fase) {
                guard fase == .active else { return }
                while !Task.isCancelled {
                    await torre.leer()
                    try? await Task.sleep(for: .seconds(4))
                }
            }
        }
    }
}
