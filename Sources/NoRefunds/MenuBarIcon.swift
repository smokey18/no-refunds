import AppKit

extension NSImage {
    static let tiredReceipt: NSImage = {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { _ in
            let shape = NSBezierPath()
            shape.windingRule = .evenOdd
            shape.move(to: NSPoint(x: 2.5, y: 1))
            shape.line(to: NSPoint(x: 15.5, y: 1))
            shape.line(to: NSPoint(x: 15.5, y: 15))
            for tooth in (0..<4).reversed() {
                shape.line(to: NSPoint(x: 2.5 + (Double(tooth) + 0.5) * 3.25, y: 17.2))
                shape.line(to: NSPoint(x: 2.5 + Double(tooth) * 3.25, y: 15))
            }
            shape.close()
            for x in [6.3, 11.7] {
                shape.move(to: NSPoint(x: x + 1.7, y: 5))
                shape.appendArc(withCenter: NSPoint(x: x, y: 5), radius: 1.7, startAngle: 0, endAngle: 180)
                shape.close()
            }
            shape.appendRoundedRect(NSRect(x: 7, y: 10, width: 4, height: 1.4), xRadius: 0.7, yRadius: 0.7)
            NSColor.black.setFill()
            shape.fill()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = appName
        return image
    }()
}
