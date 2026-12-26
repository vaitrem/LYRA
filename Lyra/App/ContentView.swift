import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var player: PlayerService
    @State private var selectedTab = 0
    @State private var savedTracks: [Track] = []

    var body: some View {
        TabView(selection: $selectedTab) {
            SearchView(savedTracks: $savedTracks)
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
                .tag(0)

            LibraryView(savedTracks: $savedTracks)
                .tabItem { Label("Library", systemImage: "music.note.list") }
                .tag(1)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let track = player.currentTrack {
                MiniPlayerView(track: track, savedTracks: $savedTracks)
                    .environmentObject(player)
            }
        }
        .onAppear(perform: loadSavedTracks)
        .onChange(of: savedTracks) { _, tracks in
            saveTracks(tracks)
        }
    }

    private func loadSavedTracks() {
        guard let data = UserDefaults.standard.data(forKey: "lyra.savedTracks"),
              let tracks = try? JSONDecoder().decode([Track].self, from: data) else { return }
        savedTracks = tracks
    }

    private func saveTracks(_ tracks: [Track]) {
        guard let data = try? JSONEncoder().encode(tracks) else { return }
        UserDefaults.standard.set(data, forKey: "lyra.savedTracks")
    }
}
