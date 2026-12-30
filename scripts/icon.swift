// Draws assets/Bloodcode.iconset: the wordmark's pixel "b" on a dark tile, its counter filled red.
// swift scripts/icon.swift && iconutil -c icns assets/Bloodcode.iconset -o assets/Bloodcode.icns
import Cocoa
let rows = ["X   ", "X   ", "XXXX", "X  X", "X..X", "X..X", "XXXX"]
func c(_ v: Int) -> CGColor { CGColor(srgbRed: Double(v >> 16) / 255, green: Double(v >> 8 & 255) / 255, blue: Double(v & 255) / 255, alpha: 1) }
let out = "assets/Bloodcode.iconset"
try! FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
for (pt, scale) in [(16, 1), (16, 2), (32, 1), (32, 2), (128, 1), (128, 2), (256, 1), (256, 2), (512, 1), (512, 2)] {
    let px = pt * scale, k = Double(px) / 1024
    let g = CGContext(data: nil, width: px, height: px, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    g.scaleBy(x: k, y: k)
    let tile = CGPath(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824), cornerWidth: 185, cornerHeight: 185, transform: nil)
    g.saveGState(); g.addPath(tile); g.clip()
    let fade = CGGradient(colorsSpace: nil, colors: [c(0x2a2a2a), c(0x0e0e0e)] as CFArray, locations: [0, 1])!
    g.drawLinearGradient(fade, start: CGPoint(x: 0, y: 924), end: CGPoint(x: 0, y: 100), options: [])
    g.restoreGState()
    g.addPath(tile); g.setStrokeColor(c(0x454545)); g.setLineWidth(4); g.strokePath()
    let u = 72.0, x0 = 512 - 2 * u, y0 = 512 + 3.5 * u
    for (y, row) in rows.enumerated() { for (x, ch) in row.enumerated() where ch != " " {
        g.setFillColor(ch == "X" ? c(0xfafafa) : c(0xe5484d))
        g.fill(CGRect(x: x0 + Double(x) * u, y: y0 - Double(y + 1) * u, width: u + 0.5, height: u + 0.5))
    } }
    let rep = NSBitmapImageRep(cgImage: g.makeImage()!)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(out)/icon_\(pt)x\(pt)\(scale == 2 ? "@2x" : "").png"))
}
