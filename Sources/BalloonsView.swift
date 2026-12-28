import SwiftUI

/// A festive overlay of balloons rising and confetti falling, shown on a win.
struct BalloonsView: View {
    var balloons: Bool = true
    var confetti: Bool = true

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if confetti {
                    ForEach(0..<40, id: \.self) { i in
                        ConfettiPiece(index: i, size: geo.size)
                    }
                }
                if balloons {
                    ForEach(0..<14, id: \.self) { i in
                        Balloon(index: i, size: geo.size)
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }
}

private struct Balloon: View {
    let index: Int
    let size: CGSize
    @State private var rise = false

    private var palette: [Color] { Theme.partyColors }
    private var color: Color { palette[index % palette.count] }
    private var startX: CGFloat {
        let frac = CGFloat((index * 53) % 100) / 100.0
        return frac * size.width
    }
    private var drift: CGFloat { CGFloat(((index * 37) % 60)) - 30 }
    private var delay: Double { Double(index) * 0.08 }
    private var scale: CGFloat { 0.7 + CGFloat((index * 13) % 6) / 10.0 }

    var body: some View {
        ZStack {
            Ellipse()
                .fill(color.gradient)
                .frame(width: 46, height: 58)
                .overlay(
                    Ellipse()
                        .fill(.white.opacity(0.35))
                        .frame(width: 12, height: 18)
                        .offset(x: -8, y: -12)
                )
            Triangle()
                .fill(color)
                .frame(width: 12, height: 9)
                .offset(y: 32)
        }
        .scaleEffect(scale)
        .position(x: startX + (rise ? drift : 0),
                  y: rise ? -120 : size.height + 120)
        .onAppear {
            withAnimation(.easeInOut(duration: 3.2).delay(delay)) {
                rise = true
            }
        }
    }
}

private struct ConfettiPiece: View {
    let index: Int
    let size: CGSize
    @State private var fall = false

    private var color: Color { Theme.partyColors[index % Theme.partyColors.count] }
    private var startX: CGFloat { CGFloat((index * 71) % 100) / 100.0 * size.width }
    private var delay: Double { Double(index) * 0.03 }
    private var spin: Double { Double((index * 47) % 360) }

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(width: 9, height: 14)
            .rotationEffect(.degrees(fall ? spin + 360 : spin))
            .position(x: startX, y: fall ? size.height + 40 : -40)
            .onAppear {
                withAnimation(.easeIn(duration: 2.6).delay(delay)) {
                    fall = true
                }
            }
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
