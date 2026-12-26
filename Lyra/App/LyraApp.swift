import SwiftUI

@main
struct LyraApp: App {
    @StateObject private var player = PlayerService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(player)
                .preferredColorScheme(.dark)
        }
    }
}
