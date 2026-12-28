import AVFoundation
import UIKit

/// Plays the clicks of the turning wheel, the knock and bell as it stops, and a jingle on the win.
@MainActor
final class SoundManager {
    static let shared = SoundManager()

    private(set) var spinPlayer: AVAudioPlayer?
    private var stopPlayer: AVAudioPlayer?
    private var winPlayer: AVAudioPlayer?

    private let tick = SoundManager.samples(named: "tick")
    private let whoosh = SoundManager.samples(named: "whoosh")

    private init() {
        // .playback is heard in silent mode too (.ambient is not). The app's own switches turn the
        // sounds off, and music from other apps keeps playing.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        stopPlayer = makePlayer(named: "stop")
        winPlayer = makePlayer(named: "win")
    }

    private static func samples(named: String) -> [Int16] {
        guard let url = Bundle.main.url(forResource: named, withExtension: "wav"),
              let data = try? Data(contentsOf: url) else { return [] }
        return SpinTrack.samples(fromWAV: data)
    }

    private func makePlayer(named: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: named, withExtension: "wav") else { return nil }
        let player = try? AVAudioPlayer(contentsOf: url)
        player?.prepareToPlay()
        return player
    }

    /// Plays one spin, with a click at each of the given times.
    func startSpin(tickTimes: [Double]) {
        let track = SpinTrack.mix(tick: tick, whoosh: whoosh, tickTimes: tickTimes)
        spinPlayer = try? AVAudioPlayer(data: SpinTrack.wav(from: track))
        spinPlayer?.play()
    }

    func stopSpin() {
        spinPlayer?.stop()
        spinPlayer = nil
    }

    func playStop() {
        guard let p = stopPlayer else { return }
        p.currentTime = 0
        p.play()
    }

    func playWin() {
        guard let p = winPlayer else { return }
        p.currentTime = 0
        p.volume = 1.0
        p.play()
    }

    // MARK: - Haptics

    func press() {
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
    }

    func celebrate() {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
    }
}
