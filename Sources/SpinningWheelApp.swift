import SwiftUI

@main
struct SpinningWheelApp: App {
    @StateObject private var store = WheelStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(store)
                .preferredColorScheme(.light)
        }
    }
}
