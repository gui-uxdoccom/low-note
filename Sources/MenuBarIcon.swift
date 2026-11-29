// The menu bar icon: a small speaker with a level meter beside it.
// The meter fills from the bottom as the battery level rises, so the level
// can be read at a glance without relying on colour.

import AppKit

enum MenuBarIcon {
    /// Size of the icon in points. The menu bar is 22-24 points tall.
    static let size = NSSize(width: 17, height: 18)

    /// Draws the icon for a battery level of 0-100, or with an empty meter
    /// when the level is unknown (nil). The result is a template image, so
    /// macOS tints it for light and dark menu bars.
    static func image(level: Int?) -> NSImage {
        let image = NSImage(size: size, flipped: false) { _ in
            draw(level: level)
            return true
        }
        image.isTemplate = true
        return image
    }

    private static func draw(level: Int?) {
        NSColor.black.set()

        // Speaker: a solid cabinet with the two drivers cut out of it.
        NSBezierPath(roundedRect: NSRect(x: 0.5, y: 1, width: 9.5, height: 16), xRadius: 2.3, yRadius: 2.3).fill()
        NSGraphicsContext.current?.compositingOperation = .destinationOut
        circle(x: 5.25, y: 6.4, radius: 2.9).fill()    // woofer
        circle(x: 5.25, y: 12.9, radius: 1.35).fill()  // tweeter
        NSGraphicsContext.current?.compositingOperation = .sourceOver
        circle(x: 5.25, y: 6.4, radius: 1.25).fill()   // woofer's centre cap

        // Level meter: an outlined capsule, filled from the bottom.
        let meter = NSRect(x: 12, y: 1, width: 4.5, height: 16)
        let outline = NSBezierPath(roundedRect: meter.insetBy(dx: 0.5, dy: 0.5), xRadius: 1.75, yRadius: 1.75)
        outline.lineWidth = 1
        outline.stroke()

        if let fraction = gaugeFraction(forLevel: level), fraction > 0 {
            let inner = meter.insetBy(dx: 1, dy: 1)
            // Never thinner than a sliver, so a nearly empty battery still shows.
            let height = max(1.5, inner.height * CGFloat(fraction))
            NSGraphicsContext.saveGraphicsState()
            NSBezierPath(roundedRect: inner, xRadius: 1.25, yRadius: 1.25).addClip()
            NSRect(x: inner.minX, y: inner.minY, width: inner.width, height: height).fill()
            NSGraphicsContext.restoreGraphicsState()
        }
    }

    private static func circle(x: CGFloat, y: CGFloat, radius: CGFloat) -> NSBezierPath {
        NSBezierPath(ovalIn: NSRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
    }
}
