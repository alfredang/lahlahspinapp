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
        let ring = diameter * 0.84      // inside edge of the metal ring
        let cap = diameter * 0.79
        let face = cap * 0.90

        // Every layer shares one center, the wheel's. Light and size give the depth: the cap is
        // nearer, so larger, when it is up, and shrinks into the ring when it is pressed.
        ZStack {
            // Metal ring: the outside bevel catches the light at the top, the inside at the bottom.
            Circle()
                .fill(LinearGradient(colors: Theme.buttonRing, startPoint: .top, endPoint: .bottom))
                .shadow(color: .black.opacity(0.45), radius: diameter * 0.07)
            Circle()
                .fill(LinearGradient(colors: Theme.buttonRing.reversed(), startPoint: .top, endPoint: .bottom))
                .frame(width: diameter * 0.91, height: diameter * 0.91)
            // The well the cap moves in.
            Circle()
                .fill(Theme.buttonWell)
                .frame(width: ring, height: ring)

            ZStack {
                // Side of the cap, an even band all the way round.
                Circle()
                    .fill(isEnabled ? Theme.buttonSide : Theme.buttonOffSide)
                    .frame(width: cap, height: cap)
                // Domed face.
                Circle()
                    .fill(LinearGradient(colors: isEnabled ? Theme.buttonTop : Theme.buttonOffTop,
                                         startPoint: .top, endPoint: .bottom))
                    .overlay(
                        Circle().strokeBorder(
                            LinearGradient(colors: [.white.opacity(0.8), .white.opacity(0.15)],
                                           startPoint: .top, endPoint: .bottom),
                            lineWidth: max(1.5, diameter * 0.018))
                    )
                    .overlay(alignment: .top) {
                        // Gloss.
                        Ellipse()
                            .fill(LinearGradient(colors: [.white.opacity(isDown ? 0.2 : 0.6), .white.opacity(0)],
                                                 startPoint: .top, endPoint: .bottom))
                            .frame(width: face * 0.70, height: face * 0.38)
                            .offset(y: face * 0.05)
                    }
                    .frame(width: face, height: face)
                configuration.label
                    .foregroundStyle(Theme.onEmber.opacity(isEnabled ? 1 : 0.45))
                Circle()
                    .fill(.black.opacity(isDown ? 0.18 : 0))
                    .frame(width: cap, height: cap)
            }
            .scaleEffect(isDown ? 0.91 : 1)
        }
        .frame(width: diameter, height: diameter)
        .contentShape(Circle())
        .animation(isDown ? .easeOut(duration: 0.07) : .spring(response: 0.28, dampingFraction: 0.5),
                   value: isDown)
    }
}
