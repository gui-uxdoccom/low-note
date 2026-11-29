// The menu bar icon: a small speaker that fills up like a battery.
// Empty, it is an outlined speaker. As the level rises, the solid version of
// the same speaker rises from the bottom, so the level can be read at a
// glance without relying on colour.

import AppKit

enum MenuBarIcon {
    /// Size of the icon in points. The menu bar is 22-24 points tall.
    static let size = NSSize(width: 12, height: 18)

    private static let cabinet = NSRect(x: 0.5, y: 1, width: 11, height: 16)
    private static let woofer = (center: NSPoint(x: 6, y: 6.5), radius: CGFloat(3.1))
    private static let tweeter = (center: NSPoint(x: 6, y: 13.1), radius: CGFloat(1.5))

    /// Draws the icon for a battery level of 0-100, or as an empty outline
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

        // Where the charge reaches, measured up the full height of the cabinet.
        var fillTop = cabinet.minY
        if let fraction = gaugeFraction(forLevel: level), fraction > 0 {
            // Never thinner than a sliver, so a nearly empty battery still shows.
            fillTop = cabinet.minY + max(1.8, cabinet.height * CGFloat(fraction))
        }
        let below = NSRect(x: 0, y: 0, width: size.width, height: fillTop)
        let above = NSRect(x: 0, y: fillTop, width: size.width, height: size.height - fillTop)

        // Above the charge line: the outlined speaker.
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(rect: above).addClip()
        drawOutlined()
        NSGraphicsContext.restoreGraphicsState()

        // Below it: the solid speaker.
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(rect: below).addClip()
        drawSolid()
        NSGraphicsContext.restoreGraphicsState()
    }

    /// The empty look: cabinet and drivers as thin outlines.
    private static func drawOutlined() {
        let outline = NSBezierPath(roundedRect: cabinet.insetBy(dx: 0.6, dy: 0.6), xRadius: 2.2, yRadius: 2.2)
        outline.lineWidth = 1.2
        outline.stroke()

        let ring = circle(woofer.center, woofer.radius - 0.5)
        ring.lineWidth = 1
        ring.stroke()
        circle(tweeter.center, tweeter.radius - 0.35).fill()
    }

    /// The charged look: a solid cabinet with the drivers cut out of it.
    private static func drawSolid() {
        // One path with the even-odd rule: the circles become holes.
        let solid = NSBezierPath(roundedRect: cabinet, xRadius: 2.6, yRadius: 2.6)
        solid.append(circle(woofer.center, woofer.radius))
        solid.append(circle(tweeter.center, tweeter.radius))
        solid.windingRule = .evenOdd
        solid.fill()
        circle(woofer.center, 1.3).fill()   // the woofer's centre cap
    }

    private static func circle(_ center: NSPoint, _ radius: CGFloat) -> NSBezierPath {
        NSBezierPath(ovalIn: NSRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }
}
