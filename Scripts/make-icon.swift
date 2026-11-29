// Draws the app icon and writes Assets/AppIcon.icns and Assets/icon.png.
// Run from the repo root:  swift Scripts/make-icon.swift
//
// The design is a generic two-driver speaker with a battery badge. It is drawn
// in code so it can be tweaked and regenerated without a design tool.

import AppKit

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255,
            blue: CGFloat(hex & 0xff) / 255, alpha: alpha)
}

func circle(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat) -> NSBezierPath {
    NSBezierPath(ovalIn: NSRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
}

func rounded(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> NSBezierPath {
    NSBezierPath(roundedRect: NSRect(x: x, y: y, width: w, height: h), xRadius: r, yRadius: r)
}

// All coordinates are on a 1024 x 1024 canvas, origin at the bottom left.
func drawIcon() {
    let bgTop = rgb(0x3D4F7C), bgBottom = rgb(0x18203A)
    let ink = rgb(0x18203A)          // dark parts of the speaker
    let body = rgb(0xF3F5FA)         // speaker cabinet
    let green = rgb(0x34C759)        // battery charge

    // Background: the standard macOS rounded square.
    let bg = rounded(100, 100, 824, 824, 185)
    NSGradient(starting: bgTop, ending: bgBottom)!.draw(in: bg, angle: -90)

    // Speaker cabinet, with a soft shadow.
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.35)
    shadow.shadowBlurRadius = 36
    shadow.shadowOffset = NSSize(width: 0, height: -14)
    shadow.set()
    body.setFill()
    rounded(250, 238, 372, 548, 70).fill()
    NSGraphicsContext.restoreGraphicsState()

    // Tweeter (small driver, top).
    ink.setFill()
    circle(436, 668, 56).fill()
    rgb(0x55668F).setFill()
    circle(436, 668, 22).fill()

    // Woofer (large driver, bottom).
    ink.setFill()
    circle(436, 436, 136).fill()
    rgb(0x55668F).setStroke()
    let ring = circle(436, 436, 92)
    ring.lineWidth = 16
    ring.stroke()
    rgb(0x55668F).setFill()
    circle(436, 436, 36).fill()

    // Battery badge, bottom right, overlapping the speaker.
    // A background-coloured halo separates it from the cabinet.
    let bx: CGFloat = 462, by: CGFloat = 182, bw: CGFloat = 316, bh: CGFloat = 172
    NSGraphicsContext.saveGraphicsState()
    rounded(bx - 28, by - 28, bw + 56 + 34, bh + 56, 72).addClip()
    NSGradient(starting: bgTop, ending: bgBottom)!.draw(in: NSRect(x: 100, y: 100, width: 824, height: 824), angle: -90)
    NSGraphicsContext.restoreGraphicsState()

    // Terminal nub.
    body.setFill()
    rounded(bx + bw + 6, by + bh / 2 - 34, 30, 68, 13).fill()

    // Battery outline.
    rgb(0x101729).setFill()
    let shell = rounded(bx, by, bw, bh, 48)
    shell.fill()
    body.setStroke()
    let outline = rounded(bx + 12, by + 12, bw - 24, bh - 24, 38)
    outline.lineWidth = 24
    outline.stroke()

    // Charge level (about 70%).
    green.setFill()
    let innerW = bw - 96
    rounded(bx + 48, by + 48, innerW * 0.7, bh - 96, 16).fill()
}

func render(_ pixels: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: pixels, height: pixels)
    NSGraphicsContext.saveGraphicsState()
    let context = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = context
    context.cgContext.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)
    drawIcon()
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let fm = FileManager.default
let iconset = "build/AppIcon.iconset"
try? fm.removeItem(atPath: iconset)
try fm.createDirectory(atPath: iconset, withIntermediateDirectories: true)
try fm.createDirectory(atPath: "Assets", withIntermediateDirectories: true)

// The sizes macOS expects in an .icns file.
let sizes: [(name: String, pixels: Int)] = [
    ("icon_16x16", 16), ("icon_16x16@2x", 32), ("icon_32x32", 32), ("icon_32x32@2x", 64),
    ("icon_128x128", 128), ("icon_128x128@2x", 256), ("icon_256x256", 256), ("icon_256x256@2x", 512),
    ("icon_512x512", 512), ("icon_512x512@2x", 1024),
]
for s in sizes {
    try render(s.pixels).write(to: URL(fileURLWithPath: "\(iconset)/\(s.name).png"))
}
try render(512).write(to: URL(fileURLWithPath: "Assets/icon.png"))

let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset, "-o", "Assets/AppIcon.icns"]
try iconutil.run()
iconutil.waitUntilExit()
print(iconutil.terminationStatus == 0 ? "Wrote Assets/AppIcon.icns and Assets/icon.png" : "iconutil failed")
exit(iconutil.terminationStatus)
