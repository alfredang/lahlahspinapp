import SwiftUI

/// Holds the wheel's labels and the user's celebration settings, persisted with @AppStorage-style UserDefaults.
@MainActor
final class WheelStore: ObservableObject {
    static let maxLabels = 20

    @Published var labels: [String] { didSet { persistLabels() } }
    /// Winners taken off the wheel after a spin. They can be put back at any time.
    @Published var removedLabels: [String] { didSet { defaults.set(removedLabels, forKey: Keys.removed) } }
    @Published var musicEnabled: Bool { didSet { defaults.set(musicEnabled, forKey: Keys.music) } }
    @Published var balloonsEnabled: Bool { didSet { defaults.set(balloonsEnabled, forKey: Keys.balloons) } }
    @Published var soundEnabled: Bool { didSet { defaults.set(soundEnabled, forKey: Keys.sound) } }

    private let defaults = UserDefaults.standard
    private enum Keys {
        static let labels = "wheel.labels"
        static let removed = "wheel.removedLabels"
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
        removedLabels = defaults.stringArray(forKey: Keys.removed) ?? []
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

    /// Takes the winning choice off the wheel so it cannot win the next spin.
    /// `index` is where the winner was when the wheel stopped; the list may have been edited since.
    @discardableResult
    func removeWinner(_ winner: String, at index: Int?) -> Bool {
        let position: Int
        if let index, labels.indices.contains(index), labels[index] == winner {
            position = index
        } else if let found = labels.firstIndex(of: winner) {
            position = found
        } else {
            return false
        }
        labels.remove(at: position)
        removedLabels.append(winner)
        return true
    }

    /// Puts removed winners back on the wheel, as many as fit under the limit.
    func restoreRemoved() {
        let room = max(0, Self.maxLabels - labels.count)
        let back = Array(removedLabels.prefix(room))
        guard !back.isEmpty else { return }
        labels.append(contentsOf: back)
        removedLabels.removeFirst(back.count)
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
