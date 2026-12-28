import SwiftUI

/// LahLah Ember, the look the LahLah apps share: warm paper, white cards, dark ink and one ember
/// accent. Always use these names, never `Color` literals in views.
enum Theme {
    /// The brand ember, for fills. Text on it is `onEmber`: white is too faint.
    static let ember = Color(hex: 0xE8743B)
    static let onEmber = Color(hex: 0x1C1B19)
    /// Deeper ember that stays readable as text, icons and links on paper.
    static let accent = Color(hex: 0xB24A18)

    static let background = Color(hex: 0xF3F1EB)
    static let card = Color.white
    static let cardStroke = Color(hex: 0xE4E0D6)

    static let ink = Color(hex: 0x1C1B19)
    static let mutedInk = Color(hex: 0x6B6961)

    /// Wheel segments, cycled across the labels. Light and dark take turns so neighbors stand apart.
    struct Segment {
        let fill: Color
        let text: Color
    }
    static let segments: [Segment] = [
        Segment(fill: Color(hex: 0xE8743B), text: ink),     // ember
        Segment(fill: Color(hex: 0x5A3420), text: .white),  // cocoa
        Segment(fill: Color(hex: 0xF2B155), text: ink),     // amber
        Segment(fill: Color(hex: 0xB24A18), text: .white),  // deep ember
        Segment(fill: Color(hex: 0xF6CBB0), text: ink),     // blush
        Segment(fill: Color(hex: 0x8A5600), text: .white),  // bronze
        Segment(fill: Color(hex: 0xF4E2B8), text: ink),     // wheat
        Segment(fill: Color(hex: 0x45423D), text: .white),  // charcoal
    ]

    /// The segment for a choice. The wheel is round, so the last one also needs to differ from the first.
    static func segment(_ index: Int, of count: Int) -> Segment {
        let repeatsFirst = index > 0 && index == count - 1 && index % segments.count == 0
        return segments[repeatsFirst ? 2 : index % segments.count]
    }

    /// The band around the wheel that carries the pegs.
    static let rim = Color(hex: 0x1C1B19)
    static let peg = Color(hex: 0xF3F1EB)

    /// Balloons and confetti: the brighter half of the palette.
    static let partyColors = [0xE8743B, 0xF2B155, 0xB24A18, 0xF6CBB0, 0xF2935F].map { Color(hex: $0) }

    /// The 3D push button in the middle of the wheel.
    static let buttonRing = [Color.white, Color(hex: 0xB3AFA5)]
    static let buttonWell = Color(hex: 0x1C1B19)
    static let buttonTop = [Color(hex: 0xF79A66), Color(hex: 0xE8743B)]
    static let buttonSide = Color(hex: 0x8E3A12)
    static let buttonOffTop = [Color(hex: 0xD8D4C9), Color(hex: 0xC4BFB3)]
    static let buttonOffSide = Color(hex: 0x8C887D)
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

/// Reusable card surface modifier.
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
