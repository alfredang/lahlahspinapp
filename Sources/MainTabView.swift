import SwiftUI

struct MainTabView: View {
    @State private var selection: Int = {
        // Optional screenshot/testing aid: start on a given tab.
        if let raw = ProcessInfo.processInfo.environment["SCREENSHOT_TAB"], let t = Int(raw) { return t }
        return 0
    }()

    var body: some View {
        TabView(selection: $selection) {
            WheelView()
                .tabItem { Label("Wheel", systemImage: "circle.hexagongrid.fill") }
                .tag(0)
            FeedbackView()
                .tabItem { Label("Feedback", systemImage: "bubble.left.and.bubble.right.fill") }
                .tag(1)
            AboutView()
                .tabItem { Label("About", systemImage: "info.circle.fill") }
                .tag(2)
        }
        .tint(Theme.highlight)
        .preferredColorScheme(.dark)
    }
}
