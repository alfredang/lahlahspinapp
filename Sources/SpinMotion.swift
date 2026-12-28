import SwiftUI

/// How the wheel turns: one easing curve shared by the animation and the sound, so every click
/// is heard as a peg passes the pointer. The Android app uses the same numbers.
enum SpinMotion {
    static let duration: Double = 5.0
    static let fullTurns: Double = 5

    // Cubic bezier control points: a quick start, then a long, natural slow-down to a stop.
    private static let x1 = 0.25, y1 = 0.5, x2 = 0.6, y2 = 1.0

    static var animation: Animation { .timingCurve(x1, y1, x2, y2, duration: duration) }

    /// Pegs on the rim: one on every segment border, plus evenly spaced extras so that a wheel
    /// with few choices still clicks often enough. Always 12 or more.
    static func pegCount(labels: Int) -> Int {
        let n = max(labels, 1)
        return n * Int((12.0 / Double(n)).rounded(.up))
    }

    /// Seconds after the start at which a peg passes the pointer, for a turn between two angles.
    static func tickTimes(from start: Double, to end: Double, pegs: Int) -> [Double] {
        guard end > start, pegs > 0 else { return [] }
        let spacing = 360.0 / Double(pegs)
        var times: [Double] = []
        var k = (start / spacing).rounded(.down) + 1
        while k * spacing < end {
            times.append(time(atProgress: (k * spacing - start) / (end - start)))
            k += 1
        }
        return times
    }

    /// Wheel speed at a moment, from 1 at the start to 0 at rest.
    static func relativeSpeed(at time: Double) -> Double {
        let s = solve(min(max(time / duration, 0), 1), x1, x2)
        let dx = slope(s, x1, x2)
        guard dx > 0 else { return 0 }
        return min(1, max(0, slope(s, y1, y2) / dx / (y1 / x1)))
    }

    static func time(atProgress progress: Double) -> Double {
        bezier(solve(min(max(progress, 0), 1), y1, y2), x1, x2) * duration
    }

    // MARK: - Cubic bezier from (0,0) to (1,1)

    private static func bezier(_ s: Double, _ a: Double, _ b: Double) -> Double {
        let u = 1 - s
        return 3 * u * u * s * a + 3 * u * s * s * b + s * s * s
    }

    private static func slope(_ s: Double, _ a: Double, _ b: Double) -> Double {
        let u = 1 - s
        return 3 * u * u * a + 6 * u * s * (b - a) + 3 * s * s * (1 - b)
    }

    /// The curve parameter at which one axis reaches `value` (both axes only ever rise).
    private static func solve(_ value: Double, _ a: Double, _ b: Double) -> Double {
        var low = 0.0, high = 1.0
        for _ in 0..<40 {
            let mid = (low + high) / 2
            if bezier(mid, a, b) < value { low = mid } else { high = mid }
        }
        return (low + high) / 2
    }
}

/// Mixes the sound of one spin: a click per peg, over soft air that fades as the wheel slows.
enum SpinTrack {
    static let sampleRate = 44_100

    static func mix(tick: [Int16], whoosh: [Int16], tickTimes: [Double]) -> [Int16] {
        let count = Int(SpinMotion.duration * Double(sampleRate))
        var mixed = [Float](repeating: 0, count: count)

        if !whoosh.isEmpty {
            let block = 441   // the speed is worked out every 10 ms and blended in between
            var gain = whooshGain(at: 0)
            for start in stride(from: 0, to: count, by: block) {
                let next = whooshGain(at: Double(start + block) / Double(sampleRate))
                for i in start..<min(start + block, count) {
                    let blend = Float(i - start) / Float(block)
                    mixed[i] = Float(whoosh[i % whoosh.count]) * (gain + (next - gain) * blend)
                }
                gain = next
            }
        }
        for time in tickTimes {
            // Fast clicks are softer, so they purr; the last slow ones stand out.
            let gain = Float(0.85 - 0.45 * SpinMotion.relativeSpeed(at: time))
            let start = Int(time * Double(sampleRate))
            for (offset, sample) in tick.enumerated() where start + offset < count {
                mixed[start + offset] += Float(sample) * gain
            }
        }
        return mixed.map { Int16(max(-32_767, min(32_767, $0))) }
    }

    private static func whooshGain(at time: Double) -> Float {
        0.22 * Float(SpinMotion.relativeSpeed(at: time))
    }

    /// Samples of a 16-bit mono WAV written by tools/make_sounds.py (a plain 44-byte header).
    static func samples(fromWAV data: Data) -> [Int16] {
        let body = [UInt8](data.dropFirst(44))
        return stride(from: 0, to: body.count - 1, by: 2).map {
            Int16(bitPattern: UInt16(body[$0]) | UInt16(body[$0 + 1]) << 8)
        }
    }

    static func wav(from samples: [Int16]) -> Data {
        var data = Data()
        func append<T: FixedWidthInteger>(_ value: T) {
            withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
        }
        let bytes = UInt32(samples.count * 2)
        data.append(contentsOf: Array("RIFF".utf8)); append(36 + bytes)
        data.append(contentsOf: Array("WAVEfmt ".utf8)); append(UInt32(16))
        append(UInt16(1)); append(UInt16(1))                       // PCM, mono
        append(UInt32(sampleRate)); append(UInt32(sampleRate * 2)) // samples and bytes a second
        append(UInt16(2)); append(UInt16(16))                      // block size, bits
        data.append(contentsOf: Array("data".utf8)); append(bytes)
        samples.withUnsafeBytes { data.append(contentsOf: $0) }
        return data
    }
}
