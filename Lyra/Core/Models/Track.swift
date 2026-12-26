import Foundation

struct Track: Identifiable, Codable, Equatable {
    let id: Int
    let title: String
    let artist: String
    let album: String
    let artworkURL: URL?
    let previewURL: URL?

    enum CodingKeys: String, CodingKey {
        case id = "trackId"
        case title = "trackName"
        case artist = "artistName"
        case album = "collectionName"
        case artworkURL = "artworkUrl100"
        case previewURL = "previewUrl"
    }

    static func == (lhs: Track, rhs: Track) -> Bool {
        lhs.id == rhs.id
    }
}
