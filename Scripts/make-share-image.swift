// Draws the wide image shown when the website's link is shared (LinkedIn,
// Slack, messages) and writes docs/share.png at 1200 x 630.
// Run from the repo root:  swift Scripts/make-share-image.swift

import AppKit

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255,
            blue: CGFloat(hex & 0xff) / 255, alpha: alpha)
}

func circle(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat) -> NSBezierPath {
    NSBezierPath(ovalIn: NSRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
}

/// The system's rounded typeface, as used on the website.
func rounded(_ size: CGFloat, _ weight: NSFont.Weight) -> NSFont {
    let base = NSFont.systemFont(ofSize: size, weight: weight)
    guard let descriptor = base.fontDescriptor.withDesign(.rounded) else { return base }
    return NSFont(descriptor: descriptor, size: size) ?? base
}

let width = 1200, height = 630
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                           bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

let navy = rgb(0x18203a), paper = rgb(0xf3f5fa)

// Background.
navy.setFill()
NSRect(x: 0, y: 0, width: width, height: height).fill()

// The woofer from the website's hero, running off the right edge.
let cx: CGFloat = 960, cy: CGFloat = 330
let rings: [(CGFloat, UInt32)] = [
    (400, 0x26315a), (388, 0x1b2340), (290, 0x34416f), (276, 0x131a31), (246, 0x2d3a66), (228, 0x222c50),
    (150, 0x1a2242), (52, 0x2a3660), (44, 0x0d1326),
]
for (radius, colour) in rings {
    rgb(colour).setFill()
    circle(cx, cy, radius).fill()
}

// A few of the site's floating dots.
rgb(0x34c759).setFill(); circle(92, 548, 13).fill()
rgb(0xff4f8b).setFill(); circle(618, 468, 24).fill()
rgb(0xffc53d).setFill(); circle(486, 566, 9).fill()

// Title and tagline.
let title = NSAttributedString(string: "Low Note", attributes: [
    .font: rounded(168, .black), .foregroundColor: paper, .kern: -7,
])
title.draw(at: NSPoint(x: 66, y: 250))

let tagline = NSAttributedString(string: "Your JBL speaker's battery\nin the Mac menu bar.", attributes: [
    .font: rounded(46, .semibold), .foregroundColor: paper,
])
tagline.draw(at: NSPoint(x: 76, y: 118))

let footnote = NSAttributedString(string: "Free and open source for macOS", attributes: [
    .font: NSFont.systemFont(ofSize: 26, weight: .medium), .foregroundColor: rgb(0xb9c2dc),
])
footnote.draw(at: NSPoint(x: 78, y: 58))

try FileManager.default.createDirectory(atPath: "docs", withIntermediateDirectories: true)
try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "docs/share.png"))
print("Wrote docs/share.png")
