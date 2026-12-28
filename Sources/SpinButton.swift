import SwiftUI

/// The raised push button in the middle of the wheel. It sinks when pressed and stays down
/// until the wheel stops. It sits above the dial, so it does not turn with it.
struct SpinButton: View {
    let diameter: CGFloat
    let isSpinning: Bool
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("SPIN")
                .font(.system(size: diameter * 0.23, weight: .black, design: .rounded))
        }
        .buttonStyle(PushButtonStyle(diameter: diameter, isHeldDown: isSpinning, isEnabled: isEnabled))
        .disabled(isSpinning || !isEnabled)
        .accessibilityLabel("Spin the wheel")
        .accessibilityIdentifier("spinButton")
    }
}

private struct PushButtonStyle: ButtonStyle {
    let diameter: CGFloat
    let isHeldDown: Bool
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        let isDown = configuration.isPressed || isHeldDown
        let cap = diameter * 0.76
        let depth = diameter * 0.085          // how far the cap stands out of the ring
        let sink = isDown ? depth * 0.85 : 0

        ZStack {
            // Metal ring, lit from above.
            Circle()
                .fill(LinearGradient(colors: Theme.buttonRing, startPoint: .top, endPoint: .bottom))
                .shadow(color: .black.opacity(0.45), radius: diameter * 0.07, y: diameter * 0.05)
            Circle()
                .strokeBorder(.white.opacity(0.9), lineWidth: 1)
            // The well the cap moves in.
            Circle()
                .fill(LinearGradient(colors: Theme.buttonWell, startPoint: .top, endPoint: .bottom))
                .frame(width: cap * 1.09, height: cap * 1.09)

            // Side of the cap: stays put, and shows less as the top sinks.
            Circle()
                .fill(isEnabled ? Theme.buttonSide : Theme.buttonOffSide)
                .frame(width: cap, height: cap)
                .offset(y: depth / 2)

            // Top of the cap.
            Circle()
                .fill(RadialGradient(colors: isEnabled ? Theme.buttonTop : Theme.buttonOffTop,
                                     center: UnitPoint(x: 0.5, y: 0.2),
                                     startRadius: 0, endRadius: cap * 0.85))
                .overlay(
                    Circle().strokeBorder(
                        LinearGradient(colors: [.white.opacity(0.75), .white.opacity(0.05)],
                                       startPoint: .top, endPoint: .bottom),
                        lineWidth: max(1.5, diameter * 0.018))
                )
                .overlay(alignment: .top) {
                    // Gloss.
                    Ellipse()
                        .fill(LinearGradient(colors: [.white.opacity(isDown ? 0.25 : 0.55), .white.opacity(0)],
                                             startPoint: .top, endPoint: .bottom))
                        .frame(width: cap * 0.66, height: cap * 0.36)
                        .offset(y: cap * 0.06)
                }
                .overlay(
                    configuration.label
                        .foregroundStyle(.white.opacity(isEnabled ? 1 : 0.6))
                        .shadow(color: .black.opacity(0.4), radius: 1, y: 1.5)
                )
                .overlay(Circle().fill(.black.opacity(isDown ? 0.14 : 0)))
                .frame(width: cap, height: cap)
                .offset(y: -depth / 2 + sink)
        }
        .frame(width: diameter, height: diameter)
        .contentShape(Circle())
        .animation(isDown ? .easeOut(duration: 0.07) : .spring(response: 0.28, dampingFraction: 0.5),
                   value: isDown)
    }
}
