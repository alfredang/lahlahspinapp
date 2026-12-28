import SwiftUI

/// Single source of truth for the app's colorful, delightful palette.
/// Always reference these tokens — never hardcoded `Color` literals in views.
enum Theme {
    /// Primary accent — used for the tab tint, key buttons, active states.
    static let primary = Color(red: 0.45, green: 0.30, blue: 0.95)   // vivid violet
    static let secondary = Color(red: 1.00, green: 0.42, blue: 0.62) // playful pink
    static let highlight = Color(red: 1.00, green: 0.78, blue: 0.20) // sunny gold

    /// Brand alias used by the feedback/about house-style tabs.
    static let accent = primary

    /// Deep, dreamy background gradient for a delightful feel.
    static let bgTop = Color(red: 0.16, green: 0.11, blue: 0.34)
    static let bgBottom = Color(red: 0.33, green: 0.16, blue: 0.52)

    /// Card / grouped surface on the dark background.
    static let card = Color.white.opacity(0.10)
    static let cardStroke = Color.white.opacity(0.16)

    /// Text.
    static let ink = Color.white
    static let mutedInk = Color.white.opacity(0.65)

    /// The festive segment colors for the wheel, cycled across labels.
    static let wheelColors: [Color] = [
        Color(red: 0.96, green: 0.26, blue: 0.41), // red
        Color(red: 1.00, green: 0.58, blue: 0.20), // orange
        Color(red: 1.00, green: 0.81, blue: 0.25), // yellow
        Color(red: 0.36, green: 0.80, blue: 0.50), // green
        Color(red: 0.25, green: 0.72, blue: 0.85), // sky
        Color(red: 0.40, green: 0.45, blue: 0.95), // indigo
        Color(red: 0.69, green: 0.40, blue: 0.93), // purple
        Color(red: 1.00, green: 0.45, blue: 0.72), // pink
    ]

    /// The 3D push button in the middle of the wheel.
    static let buttonRing = [Color(white: 1.0), Color(white: 0.70)]
    static let buttonWell = [Color(white: 0.16), Color(white: 0.42)]
    static let buttonTop = [Color(red: 1.00, green: 0.52, blue: 0.70), Color(red: 0.93, green: 0.16, blue: 0.44)]
    static let buttonSide = Color(red: 0.56, green: 0.05, blue: 0.25)
    static let buttonOffTop = [Color(white: 0.68), Color(white: 0.50)]
    static let buttonOffSide = Color(white: 0.32)

    /// App background gradient.
    static var background: LinearGradient {
        LinearGradient(colors: [bgTop, bgBottom],
                       startPoint: .top, endPoint: .bottom)
    }
}

/// Reusable elevated card surface modifier.
extension View {
    func appCard(padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.cardStroke, lineWidth: 1)
            )
    }
}
