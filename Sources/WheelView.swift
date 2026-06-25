import SwiftUI

struct WheelView: View {
    @EnvironmentObject var store: WheelStore

    @State private var rotation: Double = 0
    @State private var isSpinning = false
    @State private var winner: String?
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

                    spinButton

                    settingsCard
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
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
                showCelebration = true
            }
        }
    }

    // MARK: - Sections

    private var header: some View {
        VStack(spacing: 4) {
            Text("Spin Wheel Fun")
                .font(.system(size: 30, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.ink)
            Text("Add your choices, then give it a spin!")
                .font(.subheadline)
                .foregroundStyle(Theme.mutedInk)
        }
        .padding(.top, 8)
    }

    private var wheelArea: some View {
        // A single square frame shared by the dial and the pointer so they always
        // align on the same center, regardless of device width.
        ZStack(alignment: .top) {
            WheelDial(labels: store.labels, colorFor: store.color(for:))
                .rotationEffect(.degrees(rotation))

            // Pointer at top center, pointing down into the wheel.
            Pointer()
                .fill(Theme.highlight)
                .frame(width: 36, height: 42)
                .overlay(Pointer().stroke(.white, lineWidth: 2))
                .shadow(color: .black.opacity(0.4), radius: 3, y: 2)
                .offset(y: -10)
        }
        .frame(width: wheelSize, height: wheelSize)
        .frame(maxWidth: .infinity)
    }

    private var wheelSize: CGFloat {
        min(UIScreen.main.bounds.width - 64, 360)
    }

    private var resultBanner: some View {
        Group {
            if let winner {
                VStack(spacing: 6) {
                    Text(isSpinning ? "Spinning…" : "🎉 Winner 🎉")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.mutedInk)
                    Text(winner)
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .appCard(padding: 18)
                .transition(.scale.combined(with: .opacity))
            } else {
                Text("Press SPIN to pick a winner")
                    .font(.subheadline)
                    .foregroundStyle(Theme.mutedInk)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
        }
    }

    private var spinButton: some View {
        Button(action: spin) {
            Text(isSpinning ? "Spinning…" : "SPIN")
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 72)
                .background(
                    LinearGradient(colors: [Theme.secondary, Theme.primary],
                                   startPoint: .leading, endPoint: .trailing),
                    in: Capsule()
                )
                .shadow(color: Theme.primary.opacity(0.6), radius: 14, y: 8)
        }
        .disabled(isSpinning || !store.canSpin)
        .opacity(store.canSpin ? 1 : 0.5)
        .accessibilityLabel("Spin the wheel")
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
        .tint(Theme.secondary)
        .foregroundStyle(Theme.ink)
        .appCard(padding: 16)
    }

    // MARK: - Spin

    private func spin() {
        guard !isSpinning, store.canSpin else { return }
        withAnimation(.easeOut(duration: 0.2)) {
            winner = nil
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

        let fullTurns = 6.0
        var target = rotation + fullTurns * 360
        let currentResidue = (target.truncatingRemainder(dividingBy: 360) + 360)
            .truncatingRemainder(dividingBy: 360)
        var delta = desiredResidue - currentResidue
        if delta < 0 { delta += 360 }
        target += delta

        if store.soundEnabled { SoundManager.shared.startSpin() }

        withAnimation(.easeOut(duration: 4.3)) {
            rotation = target
        } completion: {
            finishSpin(winnerIndex: winnerIndex)
        }
    }

    private func finishSpin(winnerIndex: Int) {
        isSpinning = false
        SoundManager.shared.stopSpin()
        let result = store.labels.indices.contains(winnerIndex) ? store.labels[winnerIndex] : nil
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            winner = result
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
