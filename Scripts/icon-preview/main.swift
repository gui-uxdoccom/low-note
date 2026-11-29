// Renders the menu bar icon at several battery levels into one enlarged image,
// on light and dark backgrounds, so the design can be checked by eye.
// Run from the repo root:
//   swiftc Sources/BatteryProtocol.swift Sources/MenuBarIcon.swift Scripts/icon-preview/main.swift -o build/icon-preview && ./build/icon-preview

import AppKit

let levels: [Int?] = [nil, 0, 10, 25, 45, 70, 100]
let scale: CGFloat = 8
let cell = NSSize(width: (MenuBarIcon.size.width + 10) * scale, height: (MenuBarIcon.size.height + 8) * scale)
let width = Int(cell.width) * levels.count, height = Int(cell.height) * 2

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                           bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

for (row, dark) in [false, true].enumerated() {
    (dark ? NSColor(white: 0.13, alpha: 1) : NSColor(white: 0.93, alpha: 1)).setFill()
    NSRect(x: 0, y: CGFloat(row) * cell.height, width: CGFloat(width), height: cell.height).fill()
    for (i, level) in levels.enumerated() {
        let icon = MenuBarIcon.image(level: level)
        let target = NSRect(x: CGFloat(i) * cell.width + 5 * scale, y: CGFloat(row) * cell.height + 4 * scale,
                            width: MenuBarIcon.size.width * scale, height: MenuBarIcon.size.height * scale)
        // Tint the template image the way the menu bar would.
        let tinted = NSImage(size: icon.size, flipped: false) { rect in
            icon.draw(in: rect)
            (dark ? NSColor.white : NSColor.black).set()
            rect.fill(using: .sourceIn)
            return true
        }
        tinted.draw(in: target)
    }
}
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "build/icon-preview.png"))
print("Wrote build/icon-preview.png (levels: unknown, 0, 10, 25, 45, 70, 100)")
