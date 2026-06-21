import AppKit

// Generates a 1024×1024 App Store icon (no alpha): a colorful fortune wheel with a pointer.
let px = 1024
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "/tmp/AppIcon-1024.png"
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
  bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
  colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext
let S = CGFloat(px)

// Background gradient (deep violet) — fully opaque, no alpha in final.
let bg = NSGradient(starting: NSColor(srgbRed: 0.16, green: 0.11, blue: 0.34, alpha: 1),
                    ending: NSColor(srgbRed: 0.33, green: 0.16, blue: 0.52, alpha: 1))!
bg.draw(in: NSRect(x: 0, y: 0, width: S, height: S), angle: -90)

let center = CGPoint(x: S/2, y: S/2)
let radius = S * 0.36
let colors: [NSColor] = [
  NSColor(srgbRed: 0.96, green: 0.26, blue: 0.41, alpha: 1),
  NSColor(srgbRed: 1.00, green: 0.58, blue: 0.20, alpha: 1),
  NSColor(srgbRed: 1.00, green: 0.81, blue: 0.25, alpha: 1),
  NSColor(srgbRed: 0.36, green: 0.80, blue: 0.50, alpha: 1),
  NSColor(srgbRed: 0.25, green: 0.72, blue: 0.85, alpha: 1),
  NSColor(srgbRed: 0.40, green: 0.45, blue: 0.95, alpha: 1),
  NSColor(srgbRed: 0.69, green: 0.40, blue: 0.93, alpha: 1),
  NSColor(srgbRed: 1.00, green: 0.45, blue: 0.72, alpha: 1),
]

// Soft shadow under the wheel.
ctx.setShadow(offset: CGSize(width: 0, height: -22), blur: 50, color: NSColor(white: 0, alpha: 0.35).cgColor)
NSColor.white.setFill()
NSBezierPath(ovalIn: NSRect(x: center.x - radius - 18, y: center.y - radius - 18,
                            width: (radius + 18) * 2, height: (radius + 18) * 2)).fill()
ctx.setShadow(offset: .zero, blur: 0, color: nil)

// Segments.
let n = 8
let seg = 360.0 / Double(n)
for i in 0..<n {
  let path = NSBezierPath()
  path.move(to: center)
  path.appendArc(withCenter: center, radius: radius,
                 startAngle: CGFloat(Double(i) * seg + 90),
                 endAngle: CGFloat(Double(i + 1) * seg + 90))
  path.close()
  colors[i % colors.count].setFill()
  path.fill()
}

// White rim.
let rim = NSBezierPath(ovalIn: NSRect(x: center.x - radius, y: center.y - radius,
                                      width: radius * 2, height: radius * 2))
rim.lineWidth = S * 0.018
NSColor.white.setStroke()
rim.stroke()

// Center hub.
NSColor.white.setFill()
NSBezierPath(ovalIn: NSRect(x: center.x - S*0.05, y: center.y - S*0.05, width: S*0.10, height: S*0.10)).fill()
NSColor(srgbRed: 0.45, green: 0.30, blue: 0.95, alpha: 1).setFill()
NSBezierPath(ovalIn: NSRect(x: center.x - S*0.028, y: center.y - S*0.028, width: S*0.056, height: S*0.056)).fill()

// Pointer at top (gold), pointing down into the wheel.
let gold = NSColor(srgbRed: 1.00, green: 0.78, blue: 0.20, alpha: 1)
let topY = center.y + radius + S*0.045
let pointer = NSBezierPath()
pointer.move(to: CGPoint(x: center.x, y: center.y + radius - S*0.01))   // tip down
pointer.line(to: CGPoint(x: center.x - S*0.05, y: topY))
pointer.line(to: CGPoint(x: center.x + S*0.05, y: topY))
pointer.close()
ctx.setShadow(offset: CGSize(width: 0, height: -6), blur: 12, color: NSColor(white: 0, alpha: 0.4).cgColor)
gold.setFill(); pointer.fill()
NSColor.white.setStroke(); pointer.lineWidth = S*0.006; pointer.stroke()
ctx.setShadow(offset: .zero, blur: 0, color: nil)

NSGraphicsContext.restoreGraphicsState()

// Strip the alpha channel (App Store icons must have none) via a noneSkipLast CG context.
let cg = rep.cgImage!
let cs = CGColorSpaceCreateDeviceRGB()
let bm = CGContext(data: nil, width: px, height: px, bitsPerComponent: 8, bytesPerRow: 0,
                   space: cs, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
bm.draw(cg, in: CGRect(x: 0, y: 0, width: S, height: S))
let outImg = bm.makeImage()!
let outRep = NSBitmapImageRep(cgImage: outImg)
guard let data = outRep.representation(using: .png, properties: [:]) else { exit(1) }
try! data.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
