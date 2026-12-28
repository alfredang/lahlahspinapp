import AVFoundation
import SwiftUI
import XCTest
@testable import SpinningWheel

final class SpinMotionTests: XCTestCase {
    func testPegsSitOnEverySegmentBorder() {
        for labels in 2...20 {
            let pegs = SpinMotion.pegCount(labels: labels)
            XCTAssertEqual(pegs % labels, 0)
            XCTAssertGreaterThanOrEqual(pegs, 12)
            XCTAssertLessThan(pegs, 24)
        }
    }

    func testOneClickPerPegAndTheyOnlySlowDown() {
        let times = SpinMotion.tickTimes(from: 15, to: 15 + 5.5 * 360, pegs: 12)
        XCTAssertEqual(times.count, 66)
        XCTAssertGreaterThan(times[0], 0)
        XCTAssertLessThan(times.last!, SpinMotion.duration)
        let gaps = zip(times.dropFirst(), times).map { $0 - $1 }
        for (later, earlier) in zip(gaps.dropFirst(), gaps) {
            XCTAssertGreaterThan(later, earlier - 0.001)
        }
        XCTAssertGreaterThan(gaps.last!, gaps[0] * 5)
    }

    /// The clicks must follow the curve SwiftUI animates with.
    func testClicksMatchTheAnimationCurve() {
        let curve = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.25, y: 0.5),
                                     endControlPoint: UnitPoint(x: 0.6, y: 1.0))
        for progress in stride(from: 0.05, to: 1.0, by: 0.05) {
            let time = SpinMotion.time(atProgress: progress) / SpinMotion.duration
            XCTAssertEqual(curve.value(at: time), progress, accuracy: 0.002)
        }
    }

    func testSpeedFallsToRest() {
        XCTAssertEqual(SpinMotion.relativeSpeed(at: 0), 1, accuracy: 0.01)
        XCTAssertEqual(SpinMotion.relativeSpeed(at: SpinMotion.duration), 0, accuracy: 0.01)
    }

    func testMixedTrackClicksOnTimeAndPlays() throws {
        let tick = [Int16](repeating: 10_000, count: 100)
        let track = SpinTrack.mix(tick: tick, whoosh: [], tickTimes: [1.0, 3.0])
        XCTAssertEqual(track.count, 220_500)
        XCTAssertEqual(track[44_099], 0)
        XCTAssertGreaterThan(track[44_100], 0)
        XCTAssertGreaterThan(track[132_300], track[44_100])   // slower clicks are louder
        XCTAssertEqual(track[132_400], 0)

        let data = SpinTrack.wav(from: track)
        XCTAssertEqual(SpinTrack.samples(fromWAV: data), track)
        XCTAssertEqual(try AVAudioPlayer(data: data).duration, SpinMotion.duration, accuracy: 0.01)
    }

    func testBundledSoundsAreThere() throws {
        for name in ["tick", "whoosh", "stop", "win"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "wav"), name)
            XCTAssertGreaterThan(SpinTrack.samples(fromWAV: try Data(contentsOf: url)).count, 1_000, name)
        }
    }
}
