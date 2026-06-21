import SwiftUI

/// Draws the colorful segmented wheel with a label per segment.
/// Local angles are measured clockwise from the top (12 o'clock).
struct WheelDial: View {
    let labels: [String]
    let colorFor: (Int) -> Color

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
                        ctx.fill(path, with: .color(colorFor(i)))
                    }
                }

                // Labels, rotated to sit along each segment.
                ForEach(0..<n, id: \.self) { i in
                    let mid = Double(i) * seg + seg / 2          // clockwise from top
                    Text(labels.indices.contains(i) ? labels[i] : "")
                        .font(.system(size: labelFontSize(n: n, radius: radius),
                                      weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.35), radius: 1, y: 1)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                        .frame(width: radius * 0.78, alignment: .trailing)
                        .rotationEffect(.degrees(mid - 90))      // text reads outward
                        .position(x: center.x + CGFloat(cos((mid - 90) * .pi / 180)) * radius * 0.52,
                                  y: center.y + CGFloat(sin((mid - 90) * .pi / 180)) * radius * 0.52)
                }
            }
            .frame(width: side, height: side)
            .clipShape(Circle())
            .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 6))
            .overlay(Circle().stroke(.black.opacity(0.12), lineWidth: 1).padding(3))
            // Center hub — lives in the wheel's own coordinate space so it is always centered.
            .overlay(
                Circle()
                    .fill(.white)
                    .frame(width: side * 0.16, height: side * 0.16)
                    .overlay(Circle().fill(Theme.primary).frame(width: side * 0.085, height: side * 0.085))
                    .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
            )
            .shadow(color: .black.opacity(0.45), radius: 18, y: 10)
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
