import SwiftUI

struct LibraryView: View {
    @EnvironmentObject private var player: PlayerService
    @Binding var savedTracks: [Track]

    var body: some View {
        NavigationStack {
            Group {
                if savedTracks.isEmpty {
                    ContentUnavailableView("Your Library is empty",
                                           systemImage: "music.note.list",
                                           description: Text("Save songs from Search to find them here."))
                } else {
                    List(savedTracks) { track in
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(track.title).font(.headline).lineLimit(1)
                                Text(track.artist).font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button { player.play(track) } label: {
                                Image(systemName: "play.fill")
                            }
                            Button { savedTracks.removeAll { $0 == track } } label: {
                                Image(systemName: "trash").foregroundStyle(.secondary)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Your Library")
        }
    }
}
