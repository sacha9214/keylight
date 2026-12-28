// Dessine l'icône : swift icon.swift <dossier.iconset>
import AppKit

let folder = CommandLine.arguments[1]
for (points, scale) in [16, 32, 128, 256, 512].flatMap({ p in [(p, 1), (p, 2)] }) {
    let pixels = points * scale
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let side = CGFloat(pixels)
    let plate = NSRect(x: side * 0.1, y: side * 0.1, width: side * 0.8, height: side * 0.8)
    let shape = NSBezierPath(roundedRect: plate, xRadius: side * 0.18, yRadius: side * 0.18)
    NSGradient(starting: NSColor(white: 0.24, alpha: 1), ending: NSColor(white: 0.08, alpha: 1))!.draw(in: shape, angle: -90)
    // Une touche éclairée : une barre et cinq rayons.
    NSColor(red: 1, green: 0.84, blue: 0.35, alpha: 1).setStroke()
    let glyph = NSBezierPath()
    glyph.lineWidth = side * 0.05
    glyph.lineCapStyle = .round
    let center = NSPoint(x: side * 0.5, y: side * 0.38)
    glyph.move(to: NSPoint(x: center.x - side * 0.1, y: center.y))
    glyph.line(to: NSPoint(x: center.x + side * 0.1, y: center.y))
    for degrees in stride(from: 0.0, through: 180, by: 45) {
        let angle = degrees * .pi / 180
        for (index, radius) in [0.2, 0.28].enumerated() {
            let point = NSPoint(x: center.x + side * radius * cos(angle), y: center.y + side * radius * sin(angle))
            index == 0 ? glyph.move(to: point) : glyph.line(to: point)
        }
    }
    glyph.stroke()
    let name = "icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"
    try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: folder + "/" + name))
}
