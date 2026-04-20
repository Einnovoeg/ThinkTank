#!/usr/bin/swift

import AppKit
import Foundation

struct IconGenerator {
    let size: CGFloat

    func render() -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size))
        image.lockFocus()

        let canvas = NSRect(x: 0, y: 0, width: size, height: size)
        drawBackground(in: canvas)
        drawInnerPanel(in: canvas)
        drawConnections(in: canvas)
        drawInputNodes(in: canvas)
        drawOutputCard(in: canvas)
        drawHighlights(in: canvas)

        image.unlockFocus()
        return image
    }

    private func drawBackground(in rect: NSRect) {
        let basePath = NSBezierPath(roundedRect: rect, xRadius: size * 0.23, yRadius: size * 0.23)
        let baseGradient = NSGradient(colors: [
            NSColor(calibratedRed: 0.06, green: 0.11, blue: 0.24, alpha: 1.0),
            NSColor(calibratedRed: 0.07, green: 0.32, blue: 0.54, alpha: 1.0),
            NSColor(calibratedRed: 0.06, green: 0.66, blue: 0.68, alpha: 1.0),
        ])!
        baseGradient.draw(in: basePath, angle: -45)

        let borderPath = NSBezierPath(roundedRect: rect.insetBy(dx: size * 0.008, dy: size * 0.008), xRadius: size * 0.22, yRadius: size * 0.22)
        NSColor.white.withAlphaComponent(0.10).setStroke()
        borderPath.lineWidth = size * 0.016
        borderPath.stroke()
    }

    private func drawInnerPanel(in rect: NSRect) {
        let panelRect = rect.insetBy(dx: size * 0.12, dy: size * 0.12)
        let panelPath = NSBezierPath(roundedRect: panelRect, xRadius: size * 0.16, yRadius: size * 0.16)
        NSColor.white.withAlphaComponent(0.12).setFill()
        panelPath.fill()

        NSColor.white.withAlphaComponent(0.08).setStroke()
        panelPath.lineWidth = size * 0.01
        panelPath.stroke()
    }

    private func drawConnections(in rect: NSRect) {
        let junction = CGPoint(x: rect.minX + size * 0.50, y: rect.minY + size * 0.50)
        let outputAnchor = CGPoint(x: rect.minX + size * 0.62, y: rect.minY + size * 0.50)
        let inputs = [
            CGPoint(x: rect.minX + size * 0.30, y: rect.minY + size * 0.70),
            CGPoint(x: rect.minX + size * 0.74, y: rect.minY + size * 0.70),
            CGPoint(x: rect.minX + size * 0.34, y: rect.minY + size * 0.34),
        ]

        NSColor.white.withAlphaComponent(0.55).setStroke()
        for input in inputs {
            let path = NSBezierPath()
            path.move(to: input)
            path.curve(
                to: junction,
                controlPoint1: CGPoint(x: input.x + (junction.x - input.x) * 0.35, y: input.y),
                controlPoint2: CGPoint(x: junction.x, y: input.y + (junction.y - input.y) * 0.65)
            )
            path.lineWidth = size * 0.032
            path.lineCapStyle = .round
            path.stroke()
        }

        let outputPath = NSBezierPath()
        outputPath.move(to: junction)
        outputPath.line(to: outputAnchor)
        outputPath.lineWidth = size * 0.04
        outputPath.lineCapStyle = .round
        outputPath.stroke()

        let junctionRect = NSRect(x: junction.x - size * 0.048, y: junction.y - size * 0.048, width: size * 0.096, height: size * 0.096)
        let junctionPath = NSBezierPath(ovalIn: junctionRect)
        let junctionGradient = NSGradient(colors: [
            NSColor(calibratedRed: 0.92, green: 0.98, blue: 1.0, alpha: 1.0),
            NSColor(calibratedRed: 0.68, green: 0.94, blue: 0.98, alpha: 1.0),
        ])!
        junctionGradient.draw(in: junctionPath, angle: -90)

        NSColor(calibratedRed: 0.03, green: 0.29, blue: 0.36, alpha: 0.24).setStroke()
        junctionPath.lineWidth = size * 0.012
        junctionPath.stroke()
    }

    private func drawInputNodes(in rect: NSRect) {
        // The three colored input chips represent separate AI providers feeding a single
        // synthesis hub, which matches the core behavior of the application.
        let nodes: [(NSRect, NSColor)] = [
            (NSRect(x: size * 0.16, y: size * 0.63, width: size * 0.27, height: size * 0.14),
             NSColor(calibratedRed: 0.30, green: 0.86, blue: 0.63, alpha: 1.0)),
            (NSRect(x: size * 0.58, y: size * 0.63, width: size * 0.27, height: size * 0.14),
             NSColor(calibratedRed: 0.99, green: 0.70, blue: 0.24, alpha: 1.0)),
            (NSRect(x: size * 0.20, y: size * 0.27, width: size * 0.29, height: size * 0.14),
             NSColor(calibratedRed: 0.58, green: 0.46, blue: 0.96, alpha: 1.0)),
        ]

        for (frame, fill) in nodes {
            let path = NSBezierPath(roundedRect: frame, xRadius: size * 0.05, yRadius: size * 0.05)
            fill.setFill()
            path.fill()

            NSColor.white.withAlphaComponent(0.18).setStroke()
            path.lineWidth = size * 0.008
            path.stroke()

            drawEllipsis(in: frame)
        }
    }

    private func drawEllipsis(in frame: NSRect) {
        let dotSize = size * 0.022
        let spacing = size * 0.030
        let startX = frame.midX - spacing
        let y = frame.midY - dotSize / 2

        for index in 0..<3 {
            let dotRect = NSRect(x: startX + CGFloat(index) * spacing, y: y, width: dotSize, height: dotSize)
            let dotPath = NSBezierPath(ovalIn: dotRect)
            NSColor.white.withAlphaComponent(0.94).setFill()
            dotPath.fill()
        }
    }

    private func drawOutputCard(in rect: NSRect) {
        // The output card represents the unified synopsis/result generated after the
        // provider fan-out round completes.
        let cardRect = NSRect(x: size * 0.60, y: size * 0.31, width: size * 0.22, height: size * 0.30)
        let cardPath = NSBezierPath(roundedRect: cardRect, xRadius: size * 0.06, yRadius: size * 0.06)

        let shadow = NSShadow()
        shadow.shadowBlurRadius = size * 0.04
        shadow.shadowOffset = NSSize(width: 0, height: -size * 0.02)
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.12)
        shadow.set()

        NSColor(calibratedRed: 0.98, green: 0.99, blue: 1.0, alpha: 1.0).setFill()
        cardPath.fill()

        NSColor(calibratedRed: 0.74, green: 0.84, blue: 0.94, alpha: 1.0).setStroke()
        cardPath.lineWidth = size * 0.01
        cardPath.stroke()

        NSGraphicsContext.current?.saveGraphicsState()
        let lineColor = NSColor(calibratedRed: 0.16, green: 0.24, blue: 0.34, alpha: 0.84)
        let textLineWidth = cardRect.width * 0.58
        let leftX = cardRect.minX + cardRect.width * 0.16
        for (index, widthFactor) in [1.0, 0.84, 0.66].enumerated() {
            let y = cardRect.maxY - cardRect.height * (0.30 + CGFloat(index) * 0.19)
            let linePath = NSBezierPath()
            linePath.move(to: CGPoint(x: leftX, y: y))
            linePath.line(to: CGPoint(x: leftX + textLineWidth * widthFactor, y: y))
            linePath.lineWidth = size * 0.022
            linePath.lineCapStyle = .round
            lineColor.setStroke()
            linePath.stroke()
        }
        NSGraphicsContext.current?.restoreGraphicsState()

        drawSparkle(center: CGPoint(x: cardRect.maxX - cardRect.width * 0.18, y: cardRect.maxY - cardRect.height * 0.18), radius: size * 0.045)
    }

    private func drawSparkle(center: CGPoint, radius: CGFloat) {
        let sparkle = NSBezierPath()
        sparkle.move(to: CGPoint(x: center.x, y: center.y + radius))
        sparkle.line(to: CGPoint(x: center.x, y: center.y - radius))
        sparkle.move(to: CGPoint(x: center.x - radius, y: center.y))
        sparkle.line(to: CGPoint(x: center.x + radius, y: center.y))
        sparkle.move(to: CGPoint(x: center.x - radius * 0.65, y: center.y - radius * 0.65))
        sparkle.line(to: CGPoint(x: center.x + radius * 0.65, y: center.y + radius * 0.65))
        sparkle.move(to: CGPoint(x: center.x - radius * 0.65, y: center.y + radius * 0.65))
        sparkle.line(to: CGPoint(x: center.x + radius * 0.65, y: center.y - radius * 0.65))
        sparkle.lineCapStyle = .round
        sparkle.lineWidth = radius * 0.30
        NSColor(calibratedRed: 0.13, green: 0.67, blue: 0.84, alpha: 1.0).setStroke()
        sparkle.stroke()
    }

    private func drawHighlights(in rect: NSRect) {
        let highlightRect = NSRect(x: size * 0.10, y: size * 0.56, width: size * 0.52, height: size * 0.32)
        let highlightPath = NSBezierPath(roundedRect: highlightRect, xRadius: size * 0.18, yRadius: size * 0.18)
        NSColor.white.withAlphaComponent(0.08).setFill()
        highlightPath.fill()
    }
}

func pngData(for image: NSImage, size: Int) -> Data? {
    guard let tiff = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiff) else {
        return nil
    }

    bitmap.size = NSSize(width: size, height: size)
    return bitmap.representation(using: .png, properties: [:])
}

func writePNG(size: Int, to url: URL) throws {
    let icon = IconGenerator(size: CGFloat(size)).render()
    guard let data = pngData(for: icon, size: size) else {
        throw NSError(domain: "IconGenerator", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode PNG data"])
    }
    try data.write(to: url)
}

let arguments = CommandLine.arguments
guard arguments.count >= 3 else {
    fputs("Usage: generate_app_icon.swift <output-icns> <preview-png>\n", stderr)
    exit(1)
}

let outputICNS = URL(fileURLWithPath: arguments[1])
let previewPNG = URL(fileURLWithPath: arguments[2])
let fileManager = FileManager.default

let iconsetURL = outputICNS.deletingPathExtension().appendingPathExtension("iconset")
try? fileManager.removeItem(at: iconsetURL)
try? fileManager.removeItem(at: outputICNS)
try? fileManager.removeItem(at: previewPNG)
try fileManager.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

let sizes: [(Int, String)] = [
    (16, "icon_16x16.png"),
    (32, "icon_16x16@2x.png"),
    (32, "icon_32x32.png"),
    (64, "icon_32x32@2x.png"),
    (128, "icon_128x128.png"),
    (256, "icon_128x128@2x.png"),
    (256, "icon_256x256.png"),
    (512, "icon_256x256@2x.png"),
    (512, "icon_512x512.png"),
    (1024, "icon_512x512@2x.png"),
]

for (size, fileName) in sizes {
    try writePNG(size: size, to: iconsetURL.appendingPathComponent(fileName))
}

try writePNG(size: 1024, to: previewPNG)

let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconsetURL.path, "-o", outputICNS.path]
try iconutil.run()
iconutil.waitUntilExit()

guard iconutil.terminationStatus == 0 else {
    fputs("iconutil failed with status \(iconutil.terminationStatus)\n", stderr)
    exit(iconutil.terminationStatus)
}

try? fileManager.removeItem(at: iconsetURL)
