import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var player: PlayerService
    @Binding var savedTracks: [Track]
    @State private var query = ""
    @State private var results: [Track] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    private let service = MusicSearchService()

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Artists, songs or albums", text: $query)
                        .submitLabel(.search)
                        .onSubmit { Task { await search() } }
                    if !query.isEmpty {
                        Button { query = ""; results = []; errorMessage = nil } label: {
                            Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(12)
                .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)

                if isLoading {
                    ProgressView("Searching…").padding()
                } else if let errorMessage {
                    ContentUnavailableView(errorMessage, systemImage: "music.note")
                } else if results.isEmpty {
                    ContentUnavailableView("Find your music", systemImage: "music.magnifyingglass",
                                           description: Text("Search for a song, artist or album."))
                } else {
                    List(results) { track in
                        TrackRow(track: track,
                                 isSaved: savedTracks.contains(track),
                                 play: { player.play(track) },
                                 save: { toggleSaved(track) })
                        .listRowBackground(Color.clear)
                    }
                    .listStyle(.plain)
                }
                Spacer(minLength: 0)
            }
            .padding(.top, 12)
            .navigationTitle("Lyra")
        }
    }

    @MainActor
    private func search() async {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            results = try await service.search(term)
            if results.isEmpty { errorMessage = "No songs found." }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func toggleSaved(_ track: Track) {
        if savedTracks.contains(track) {
            savedTracks.removeAll { $0 == track }
        } else {
            savedTracks.append(track)
        }
    }
}

private struct TrackRow: View {
    let track: Track
    let isSaved: Bool
    let play: () -> Void
    let save: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: track.artworkURL) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                RoundedRectangle(cornerRadius: 6).fill(.white.opacity(0.10))
                    .overlay(Image(systemName: "music.note").foregroundStyle(.secondary))
            }
            .frame(width: 54, height: 54)
            .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 4) {
                Text(track.title).font(.headline).lineLimit(1)
                Text(track.artist).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            Button(action: save) {
                Image(systemName: isSaved ? "heart.fill" : "heart")
                    .foregroundStyle(isSaved ? .pink : .secondary)
            }
            Button(action: play) {
                Image(systemName: "play.fill").font(.title3)
            }
            .padding(.leading, 6)
        }
        .padding(.vertical, 4)
    }
}
