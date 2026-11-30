import SwiftUI

/// El bichito pixelado. «X» es cuerpo, «o» es ojo, «.» es vacío.
struct Mascota: View {
    var color: Color
    var ancho: CGFloat = 24

    static let dibujo = [
        "X..........X",
        "XX..XXXX..XX",
        ".XXXXXXXXXX.",
        "..XoXXXXoX..",
        "..XXXXXXXX..",
        ".XXXXXXXXXX.",
        ".X.X....X.X.",
    ]

    private static let columnas = dibujo[0].count
    private static let filas = dibujo.count

    var body: some View {
        Canvas { ctx, tam in
            let px = (min(tam.width / CGFloat(Self.columnas), tam.height / CGFloat(Self.filas))).rounded(.down)
            let ox = ((tam.width - px * CGFloat(Self.columnas)) / 2).rounded()
            let oy = ((tam.height - px * CGFloat(Self.filas)) / 2).rounded()
            for (f, fila) in Self.dibujo.enumerated() {
                for (c, ch) in fila.enumerated() where ch != "." {
                    let r = CGRect(x: ox + CGFloat(c) * px, y: oy + CGFloat(f) * px, width: px, height: px)
                    ctx.fill(Path(r), with: .color(ch == "o" ? .black : color))
                }
            }
        }
        .frame(width: ancho, height: ancho * CGFloat(Self.filas) / CGFloat(Self.columnas))
        .accessibilityHidden(true)
    }
}
