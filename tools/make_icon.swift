import AppKit
import ImageIO
import UniformTypeIdentifiers

// Renders the LahLah Spin icon in the LahLah family style (the same paper, white disc and ember
// ring as LahLah Weather, Card, PDF and Voice), with an ink and ember prize wheel in the centre.
//
// Usage (from the repo root): swift tools/make_icon.swift [android repo]
// Writes the iPhone/iPad icon, then the Android launcher icons, the Play Store icon and the
// Play feature graphic when the Android repo exists.

let space = CGColorSpace(name: CGColorSpace.sRGB)!
func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: space, components: [r, g, b, a])!
}
let ink = color(0.11, 0.106, 0.098)
let ember = color(0.91, 0.455, 0.231)
let white = color(1, 1, 1)

enum Style {
    case square      // opaque, full bleed: App Store, Play Store, old Android launchers
    case round       // the square cut to a circle, for old round Android launchers
    case layer       // no paper, inside Android's adaptive-icon safe area
    case monochrome  // the layer as one colour, for Android's themed icons
}

func makeContext(_ width: Int, _ height: Int, opaque: Bool) -> CGContext {
    let alpha: CGImageAlphaInfo = opaque ? .noneSkipLast : .premultipliedLast
    return CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                     space: space, bitmapInfo: alpha.rawValue)!
}

func drawPaper(_ context: CGContext, width: CGFloat, height: CGFloat) {
    let paper = CGGradient(colorsSpace: space,
                           colors: [color(0.985, 0.978, 0.958), color(0.925, 0.912, 0.878)] as CFArray,
                           locations: [0, 1])!
    context.drawLinearGradient(paper, start: CGPoint(x: 0, y: height), end: CGPoint(x: width, y: 0), options: [])
}

/// The ring and the wheel glyph on a 1024 grid, origin at the bottom left.
/// `pixels` is the size one 1024 grid is drawn at (shadows ignore the context's scale).
func drawBadge(_ context: CGContext, pixels: CGFloat, mono: Bool) {
    let accent = mono ? ink : ember
    let centre = CGPoint(x: 512, y: 512)
    let radius: CGFloat = 390

    // The white disc with a soft shadow, then the ember ring.
    if !mono {
        context.saveGState()
        context.setShadow(offset: CGSize(width: 0, height: -14 * pixels / 1024),
                          blur: 40 * pixels / 1024, color: color(0, 0, 0, 0.2))
        context.setFillColor(white)
        context.addArc(center: centre, radius: radius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        context.fillPath()
        context.restoreGState()
    }
    context.setStrokeColor(accent)
    context.setLineWidth(52)
    context.addArc(center: centre, radius: radius - 26, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    context.strokePath()

    // The wheel sits a little low, to leave room for the pointer above it.
    let hub = CGPoint(x: 512, y: 482)
    let wheel: CGFloat = 232
    let slices = 8
    let step = CGFloat.pi * 2 / CGFloat(slices)

    // A transparency layer lets the gaps between the slices be cut out, so the disc (or the
    // wallpaper, on the monochrome icon) shows through them.
    context.beginTransparencyLayer(auxiliaryInfo: nil)
    for slice in 0..<slices {
        let start = CGFloat.pi / 2 + CGFloat(slice) * step
        let isAccent = slice % 2 == 1
        context.setFillColor(isAccent ? accent : ink)
        context.setAlpha(mono && isAccent ? 0.55 : 1)
        context.move(to: hub)
        context.addArc(center: hub, radius: wheel, startAngle: start, endAngle: start + step, clockwise: false)
        context.closePath()
        context.fillPath()
    }
    context.setAlpha(1)
    context.setBlendMode(.clear)
    context.setLineWidth(18)
    context.setLineCap(.butt)
    for slice in 0..<slices {
        let angle = CGFloat.pi / 2 + CGFloat(slice) * step
        context.move(to: hub)
        context.addLine(to: CGPoint(x: hub.x + cos(angle) * (wheel + 4), y: hub.y + sin(angle) * (wheel + 4)))
    }
    context.strokePath()
    // The hub: a clear ring round an ink centre.
    context.addArc(center: hub, radius: 62, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    context.fillPath()
    // The gap round the pointer.
    let pointer = CGMutablePath()
    pointer.move(to: CGPoint(x: hub.x, y: hub.y + wheel - 78))
    pointer.addLine(to: CGPoint(x: hub.x - 54, y: hub.y + wheel + 46))
    pointer.addLine(to: CGPoint(x: hub.x + 54, y: hub.y + wheel + 46))
    pointer.closeSubpath()
    context.addPath(pointer)
    context.setLineWidth(40)
    context.setLineJoin(.round)
    context.strokePath()
    context.endTransparencyLayer()

    context.setBlendMode(.normal)
    context.setFillColor(ink)
    context.addArc(center: hub, radius: 34, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    context.fillPath()
    context.setFillColor(accent)
    context.setStrokeColor(accent)
    context.setLineWidth(10)
    context.setLineJoin(.round)
    context.addPath(pointer)
    context.drawPath(using: .fillStroke)
}

/// App Store icons must have no alpha channel.
func icon(size: Int, style: Style) -> CGImage {
    let context = makeContext(size, size, opaque: style == .square)
    context.scaleBy(x: CGFloat(size) / 1024, y: CGFloat(size) / 1024)
    var pixels = CGFloat(size)
    switch style {
    case .square:
        drawPaper(context, width: 1024, height: 1024)
    case .round:
        context.addEllipse(in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
        context.clip()
        drawPaper(context, width: 1024, height: 1024)
        context.translateBy(x: 512, y: 512)
        context.scaleBy(x: 0.92, y: 0.92)
        context.translateBy(x: -512, y: -512)
        pixels *= 0.92
    case .layer, .monochrome:
        context.translateBy(x: 512, y: 512)
        context.scaleBy(x: 0.74, y: 0.74)
        context.translateBy(x: -512, y: -512)
        pixels *= 0.74
    }
    drawBadge(context, pixels: pixels, mono: style == .monochrome)
    return context.makeImage()!
}

/// The 1024x500 banner at the top of the Google Play listing.
func featureGraphic() -> CGImage {
    let context = makeContext(1024, 500, opaque: true)
    drawPaper(context, width: 1024, height: 500)
    context.saveGState()
    context.translateBy(x: 598, y: 68)
    context.scaleBy(x: 0.36, y: 0.36)
    drawBadge(context, pixels: 1024 * 0.36, mono: false)
    context.restoreGState()

    func line(_ text: String, x: CGFloat, y: CGFloat, size: CGFloat, weight: NSFont.Weight, _ fill: CGColor) {
        let string = NSAttributedString(string: text, attributes: [
            .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: NSColor(cgColor: fill)!])
        context.textPosition = CGPoint(x: x, y: y)
        CTLineDraw(CTLineCreateWithAttributedString(string), context)
    }
    line("LahLah Spin", x: 72, y: 288, size: 66, weight: .bold, ink)
    line("Spin the wheel, pick a winner", x: 74, y: 232, size: 30, weight: .bold, color(0.76, 0.32, 0.11))
    line("Add up to 20 choices, spin, then remove", x: 74, y: 180, size: 23, weight: .regular, color(0.27, 0.26, 0.24))
    line("the winner so the next spin is a new pick.", x: 74, y: 147, size: 23, weight: .regular, color(0.27, 0.26, 0.24))
    return context.makeImage()!
}

func write(_ image: CGImage, to path: String) {
    let url = URL(fileURLWithPath: path)
    try! FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, image, nil)
    precondition(CGImageDestinationFinalize(destination))
    print("Wrote \(path)")
}

// iOS rounds the icon itself, so it is an opaque square.
write(icon(size: 1024, style: .square), to: "Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png")

let android = CommandLine.arguments.dropFirst().first ?? "../../Android/lahlahspinapp"
if FileManager.default.fileExists(atPath: android) {
    let res = "\(android)/app/src/main/res"
    write(icon(size: 432, style: .layer), to: "\(res)/drawable-nodpi/ic_launcher_foreground.png")
    write(icon(size: 432, style: .monochrome), to: "\(res)/drawable-nodpi/ic_launcher_monochrome.png")
    // Android 7 (below adaptive icons) still reads the per-density launcher images.
    for (density, size) in [("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)] {
        write(icon(size: size, style: .square), to: "\(res)/mipmap-\(density)/ic_launcher.png")
        write(icon(size: size, style: .round), to: "\(res)/mipmap-\(density)/ic_launcher_round.png")
    }
    write(icon(size: 512, style: .square), to: "\(android)/distribution/play-store-icon.png")
    write(featureGraphic(), to: "\(android)/distribution/feature-graphic.png")
}
