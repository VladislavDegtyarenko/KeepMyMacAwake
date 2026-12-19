import AppKit

enum MenuGhost {
    /** Use transparent facial features so macOS can tint the silhouette. */
    static func image(for status: SleepStatus) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            let body = NSBezierPath()
            body.appendArc(withCenter: NSPoint(x: 9, y: 10), radius: 8, startAngle: 0, endAngle: 180)
            body.line(to: NSPoint(x: 1, y: 2))
            body.curve(to: NSPoint(x: 9, y: 2), controlPoint1: NSPoint(x: 3, y: -3), controlPoint2: NSPoint(x: 5, y: 6))
            body.curve(to: NSPoint(x: 17, y: 2), controlPoint1: NSPoint(x: 13, y: -2), controlPoint2: NSPoint(x: 15, y: 5))
            body.close()
            body.windingRule = .evenOdd
            switch status {
            case .active:
                for x in [5, 10] {
                    body.appendOval(in: NSRect(x: x, y: 8, width: 3, height: 4))
                }
            case .paused:
                for x in [5, 10] {
                    body.appendRect(NSRect(x: x, y: 6, width: 3, height: 8))
                }
            case .off, .lowBattery:
                for x in [4, 10] {
                    body.appendRect(NSRect(x: x, y: 8, width: 4, height: 2))
                }
            case .unknown:
                body.appendRect(NSRect(x: 8, y: 8, width: 2, height: 6))
                body.appendRect(NSRect(x: 8, y: 5, width: 2, height: 2))
            }

            NSColor.black.setFill()
            body.fill()
            return true
        }
        image.isTemplate = true
        return image
    }
}
