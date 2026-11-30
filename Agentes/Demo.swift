import Foundation

/// Los cuatro agentes de las fotos de referencia, para el simulador y el modo sin Torre.
enum Demo {
    static func agentes() -> [Agente] {
        let ahora = Date()
        return [
            Agente(
                id: "demo-cmm-server", nombre: "CMM server", maquina: "hermes", estado: .running,
                haciendo: Haciendo(herramienta: "bash", texto: "null; do sleep 15"),
                contexto: Contexto(usados: 179_000, ventana: 1_000_000),
                tokens: 6_200_000, costo: 1085.42, turnos: 1267,
                ultimoPrompt: "make subagents do something with the queue",
                actualizado: ahora.addingTimeInterval(-5)),
            Agente(
                id: "demo-agents-deck-2", nombre: "Agents Deck 2", maquina: "hermes", estado: .running,
                haciendo: Haciendo(herramienta: "edit", texto: "src/deck/grid.tsx"),
                contexto: Contexto(usados: 88_000, ventana: 200_000),
                tokens: 2_400_000, costo: 312.08, turnos: 431,
                ultimoPrompt: "add the second deck",
                actualizado: ahora.addingTimeInterval(-12)),
            Agente(
                id: "demo-cmm-105", nombre: "CMM 105", maquina: "vps2", estado: .waiting,
                haciendo: nil,
                contexto: Contexto(usados: 41_000, ventana: 200_000),
                tokens: 905_000, costo: 74.9, turnos: 105,
                ultimoPrompt: "review PR 105",
                actualizado: ahora.addingTimeInterval(-120)),
            Agente(
                id: "demo-agents-deck", nombre: "Agents Deck", maquina: "vps3", estado: .done,
                haciendo: nil,
                contexto: Contexto(usados: 152_000, ventana: 200_000),
                tokens: 3_100_000, costo: 401.33, turnos: 612,
                ultimoPrompt: "ship the deck",
                actualizado: ahora.addingTimeInterval(-240)),
        ]
    }
}
