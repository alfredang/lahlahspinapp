import AVFoundation
import UIKit

/// Plays the looping spin "whirr" while the wheel turns and a celebration jingle on the win.
@MainActor
final class SoundManager {
    static let shared = SoundManager()

    private var spinPlayer: AVAudioPlayer?
    private var winPlayer: AVAudioPlayer?

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        spinPlayer = makePlayer(named: "spin", ext: "wav", loops: -1)
        winPlayer = makePlayer(named: "win", ext: "wav", loops: 0)
    }

    private func makePlayer(named: String, ext: String, loops: Int) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: named, withExtension: ext) else { return nil }
        let player = try? AVAudioPlayer(contentsOf: url)
        player?.numberOfLoops = loops
        player?.prepareToPlay()
        return player
    }

    func startSpin() {
        guard let p = spinPlayer else { return }
        p.currentTime = 0
        p.volume = 0.8
        p.play()
    }

    func stopSpin() {
        spinPlayer?.stop()
    }

    func playWin() {
        guard let p = winPlayer else { return }
        p.currentTime = 0
        p.volume = 1.0
        p.play()
    }

    // MARK: - Haptics

    func tick() {
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred(intensity: 0.6)
    }

    func celebrate() {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
    }
}
