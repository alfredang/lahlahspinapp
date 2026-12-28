import SwiftUI

struct WheelView: View {
    @EnvironmentObject var store: WheelStore

    @State private var rotation: Double = 0
    @State private var isSpinning = false
    @State private var winner: String?
    @State private var winnerIndex: Int?
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var showCelebration = false
    @State private var showEditor = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    header

                    wheelArea
                        .padding(.top, 4)

                    resultBanner

                    settingsCard
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }

            if showCelebration {
                BalloonsView(balloons: store.balloonsEnabled, confetti: store.balloonsEnabled)
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
        }
        .sheet(isPresented: $showEditor) {
            EditLabelsView().environmentObject(store)
        }
        .onAppear {
            // Screenshot/testing aid: render the celebration state without tapping.
            if ProcessInfo.processInfo.environment["SCREENSHOT_DEMO"] == "win",
               let first = store.labels.first {
                winner = first
                winnerIndex = 0
                rotation = -180 / Double(store.labels.count)   // the winner sits under the pointer
                showCelebration = true
            }
        }
    }

    // MARK: - Sections

    private var header: some View {
        Text("Add your choices, then give it a spin!")
            .font(.subheadline)
            .foregroundStyle(Theme.mutedInk)
            .padding(.top, 12)
    }

    private var wheelArea: some View {
        // A single square frame shared by the dial and the pointer so they always
        // align on the same center, regardless of device width.
        ZStack(alignment: .top) {
            WheelDial(labels: store.labels, segmentFor: store.segment(for:))
                .rotationEffect(.degrees(rotation))
                .background(
                    // The wheel's shadow stays still while the wheel turns.
                    Circle().fill(Theme.background).shadow(color: .black.opacity(0.22), radius: 16, y: 8)
                )
                .overlay {
                    // Outside the rotation, so the button stays upright while the wheel turns.
                    SpinButton(diameter: wheelSize * 0.28, isSpinning: isSpinning,
                               isEnabled: store.canSpin, action: spin)
                }

            // Pointer at top center, pointing down into the wheel.
            Pointer()
                .fill(Theme.ember)
                .frame(width: 36, height: 42)
                .overlay(Pointer().stroke(.white, lineWidth: 2))
                .shadow(color: .black.opacity(0.3), radius: 3, y: 2)
                .offset(y: -10)
        }
        .frame(width: wheelSize, height: wheelSize)
        .frame(maxWidth: .infinity)
    }

    private var wheelSize: CGFloat {
        min(UIScreen.main.bounds.width - 64, sizeClass == .regular ? 460 : 360)
    }

    private var resultBanner: some View {
        Group {
            if let winner {
                VStack(spacing: 6) {
                    Text("🎉 Winner 🎉")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.mutedInk)
                    Text(winner)
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                    if !isSpinning {
                        Button(action: removeWinner) {
                            Label("Remove winner for next spin", systemImage: "person.fill.xmark")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 16)
                                .background(Theme.card, in: Capsule())
                                .overlay(Capsule().stroke(Theme.cardStroke, lineWidth: 1))
                        }
                        .padding(.top, 6)
                        .accessibilityIdentifier("removeWinnerButton")
                        .accessibilityHint("Takes this choice off the wheel. You can restore it later.")
                    }
                }
                .frame(maxWidth: .infinity)
                .appCard(padding: 18)
                .transition(.scale.combined(with: .opacity))
            } else {
                Text(hint)
                    .font(.subheadline)
                    .foregroundStyle(Theme.mutedInk)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
        }
    }

    private var hint: String {
        if isSpinning { return "Spinning…" }
        return store.canSpin ? "Press the center button to spin" : "Add at least 2 choices to spin"
    }

    private var settingsCard: some View {
        VStack(spacing: 0) {
            Button {
                showEditor = true
            } label: {
                HStack {
                    Label("Edit Labels", systemImage: "pencil.circle.fill")
                        .font(.body.weight(.semibold))
                    Spacer()
                    Text("\(store.labels.count)/\(WheelStore.maxLabels)")
                        .foregroundStyle(Theme.mutedInk)
                    Image(systemName: "chevron.right").foregroundStyle(Theme.mutedInk)
                }
                .foregroundStyle(Theme.ink)
                .padding(.vertical, 14)
            }
            if !store.removedLabels.isEmpty {
                Divider().overlay(Theme.cardStroke)
                Button {
                    withAnimation { store.restoreRemoved() }
                } label: {
                    HStack {
                        Label("Restore removed winners", systemImage: "arrow.uturn.backward.circle.fill")
                            .font(.body.weight(.semibold))
                        Spacer()
                        Text("\(store.removedLabels.count)")
                            .foregroundStyle(Theme.mutedInk)
                    }
                    .foregroundStyle(Theme.ink)
                    .padding(.vertical, 14)
                }
                .accessibilityIdentifier("restoreRemovedButton")
            }
            Divider().overlay(Theme.cardStroke)
            Toggle(isOn: $store.soundEnabled) {
                Label("Spinning sound", systemImage: "speaker.wave.2.fill")
            }
            .padding(.vertical, 6)
            Divider().overlay(Theme.cardStroke)
            Toggle(isOn: $store.musicEnabled) {
                Label("Celebration music", systemImage: "music.note")
            }
            .padding(.vertical, 6)
            Divider().overlay(Theme.cardStroke)
            Toggle(isOn: $store.balloonsEnabled) {
                Label("Balloons & confetti", systemImage: "party.popper.fill")
            }
            .padding(.vertical, 6)
        }
        .tint(Theme.ember)
        .foregroundStyle(Theme.ink)
        .appCard(padding: 16)
    }

    // MARK: - Spin

    private func spin() {
        guard !isSpinning, store.canSpin else { return }
        withAnimation(.easeOut(duration: 0.2)) {
            winner = nil
            winnerIndex = nil
            showCelebration = false
        }
        isSpinning = true

        let n = store.labels.count
        let seg = 360.0 / Double(n)
        let winnerIndex = Int.random(in: 0..<n)
        // Pointer reads the local angle (-rotation). Land winner's center (with slight jitter) under it.
        let jitter = Double.random(in: -seg * 0.30 ... seg * 0.30)
        let centerAngle = (Double(winnerIndex) + 0.5) * seg + jitter
        let desiredResidue = ((-centerAngle).truncatingRemainder(dividingBy: 360) + 360)
            .truncatingRemainder(dividingBy: 360)

        let start = rotation
        var target = start + SpinMotion.fullTurns * 360
        let currentResidue = (target.truncatingRemainder(dividingBy: 360) + 360)
            .truncatingRemainder(dividingBy: 360)
        var delta = desiredResidue - currentResidue
        if delta < 0 { delta += 360 }
        target += delta

        SoundManager.shared.press()
        if store.soundEnabled {
            let pegs = SpinMotion.pegCount(labels: n)
            SoundManager.shared.startSpin(tickTimes: SpinMotion.tickTimes(from: start, to: target, pegs: pegs))
        }

        withAnimation(SpinMotion.animation) { rotation = target }
        // Timed rather than withAnimation's completion: the button's press animation starts in the
        // same update and made that fire at once, announcing the winner while the wheel still turned.
        Task {
            try? await Task.sleep(for: .seconds(SpinMotion.duration))
            finishSpin(winnerIndex: winnerIndex)
        }
    }

    private func finishSpin(winnerIndex: Int) {
        isSpinning = false
        SoundManager.shared.stopSpin()
        if store.soundEnabled { SoundManager.shared.playStop() }
        let result = store.labels.indices.contains(winnerIndex) ? store.labels[winnerIndex] : nil
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            winner = result
            self.winnerIndex = result == nil ? nil : winnerIndex
            showCelebration = true
        }
        SoundManager.shared.celebrate()
        if store.musicEnabled { SoundManager.shared.playWin() }

        // Auto-hide the celebration overlay after it plays.
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.4) {
            withAnimation(.easeOut(duration: 0.6)) { showCelebration = false }
        }
    }
}

extension WheelView {
    /// Takes the winner off the wheel so the next spin picks someone else.
    fileprivate func removeWinner() {
        guard let winner, !isSpinning else { return }
        withAnimation(.easeOut(duration: 0.25)) {
            store.removeWinner(winner, at: winnerIndex)
            self.winner = nil
            winnerIndex = nil
            showCelebration = false
        }
    }
}

/// Downward-pointing pointer triangle.
struct Pointer: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.maxY))     // tip at bottom
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.closeSubpath()
        return p
    }
}
