import SwiftUI

/// Draws the colorful segmented wheel with a label per segment.
/// Local angles are measured clockwise from the top (12 o'clock).
struct WheelDial: View {
    let labels: [String]
    let segmentFor: (Int) -> Theme.Segment

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let radius = side / 2
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let n = max(labels.count, 1)
            let seg = 360.0 / Double(n)

            ZStack {
                // Segments
                Canvas { ctx, _ in
                    for i in 0..<n {
                        // Local angles clockwise from top; convert to standard math angle.
                        let start = Angle.degrees(Double(i) * seg - 90)
                        let end = Angle.degrees(Double(i + 1) * seg - 90)
                        var path = Path()
                        path.move(to: center)
                        path.addArc(center: center, radius: radius,
                                    startAngle: start, endAngle: end, clockwise: false)
                        path.closeSubpath()
                        ctx.fill(path, with: .color(segmentFor(i).fill))
                        ctx.stroke(path, with: .color(Theme.background), lineWidth: 1.5)
                    }
                    // Rim, with the pegs that click past the pointer.
                    let band = radius * 0.09
                    ctx.stroke(Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius,
                                                      width: side, height: side)
                                        .insetBy(dx: band / 2, dy: band / 2)),
                               with: .color(Theme.rim), lineWidth: band)
                    let pegs = SpinMotion.pegCount(labels: n)
                    let size = radius * 0.045
                    for k in 0..<pegs {
                        let angle = (Double(k) * 360 / Double(pegs) - 90) * .pi / 180
                        let spot = CGPoint(x: center.x + CGFloat(cos(angle)) * (radius - band / 2),
                                           y: center.y + CGFloat(sin(angle)) * (radius - band / 2))
                        let peg = CGRect(x: spot.x - size / 2, y: spot.y - size / 2, width: size, height: size)
                        ctx.fill(Path(ellipseIn: peg), with: .color(Theme.peg))
                    }
                }

                // Labels, rotated to sit along each segment.
                ForEach(0..<n, id: \.self) { i in
                    let mid = Double(i) * seg + seg / 2          // clockwise from top
                    Text(labels.indices.contains(i) ? labels[i] : "")
                        .font(.system(size: labelFontSize(n: n, radius: radius),
                                      weight: .bold, design: .rounded))
                        .foregroundStyle(segmentFor(i).text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                        .frame(width: radius * 0.49, alignment: .trailing)
                        .rotationEffect(.degrees(mid - 90))      // text reads outward
                        // Between the center button and the tip of the pointer.
                        .position(x: center.x + CGFloat(cos((mid - 90) * .pi / 180)) * radius * 0.555,
                                  y: center.y + CGFloat(sin((mid - 90) * .pi / 180)) * radius * 0.555)
                }
            }
            .frame(width: side, height: side)
            .clipShape(Circle())
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }

    private func labelFontSize(n: Int, radius: CGFloat) -> CGFloat {
        switch n {
        case 0...6: return min(22, radius * 0.13)
        case 7...10: return min(18, radius * 0.11)
        case 11...15: return min(15, radius * 0.095)
        default: return min(12, radius * 0.08)
        }
    }
}
