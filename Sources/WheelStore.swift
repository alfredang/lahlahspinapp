import SwiftUI

/// Holds the wheel's labels and the user's celebration settings, persisted with @AppStorage-style UserDefaults.
@MainActor
final class WheelStore: ObservableObject {
    static let maxLabels = 20

    @Published var labels: [String] { didSet { persistLabels() } }
    @Published var musicEnabled: Bool { didSet { defaults.set(musicEnabled, forKey: Keys.music) } }
    @Published var balloonsEnabled: Bool { didSet { defaults.set(balloonsEnabled, forKey: Keys.balloons) } }
    @Published var soundEnabled: Bool { didSet { defaults.set(soundEnabled, forKey: Keys.sound) } }

    private let defaults = UserDefaults.standard
    private enum Keys {
        static let labels = "wheel.labels"
        static let music = "wheel.musicEnabled"
        static let balloons = "wheel.balloonsEnabled"
        static let sound = "wheel.soundEnabled"
    }

    init() {
        if let saved = defaults.stringArray(forKey: Keys.labels), !saved.isEmpty {
            labels = saved
        } else {
            labels = ["Pizza 🍕", "Sushi 🍣", "Burger 🍔", "Tacos 🌮",
                      "Salad 🥗", "Pasta 🍝"]
        }
        musicEnabled = defaults.object(forKey: Keys.music) as? Bool ?? true
        balloonsEnabled = defaults.object(forKey: Keys.balloons) as? Bool ?? true
        soundEnabled = defaults.object(forKey: Keys.sound) as? Bool ?? true
    }

    var canAddMore: Bool { labels.count < Self.maxLabels }
    var canSpin: Bool { labels.count >= 2 }

    func addLabel(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, canAddMore else { return }
        labels.append(trimmed)
    }

    func removeLabel(at offsets: IndexSet) {
        labels.remove(atOffsets: offsets)
    }

    func updateLabel(at index: Int, to text: String) {
        guard labels.indices.contains(index) else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            labels.remove(at: index)
        } else {
            labels[index] = trimmed
        }
    }

    func color(for index: Int) -> Color {
        Theme.wheelColors[index % Theme.wheelColors.count]
    }

    private func persistLabels() {
        defaults.set(labels, forKey: Keys.labels)
    }
}
