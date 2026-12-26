import Foundation

enum MusicSearchError: LocalizedError {
    case invalidResponse
    case noResults

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "The music service returned an invalid response."
        case .noResults: return "No songs were found."
        }
    }
}

final class MusicSearchService {
    func search(_ query: String) async throws -> [Track] {
        var components = URLComponents(string: "https://itunes.apple.com/search")!
        components.queryItems = [
            URLQueryItem(name: "term", value: query),
            URLQueryItem(name: "entity", value: "song"),
            URLQueryItem(name: "limit", value: "35")
        ]

        guard let url = components.url else { throw MusicSearchError.invalidResponse }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw MusicSearchError.invalidResponse
        }

        let decoded = try JSONDecoder().decode(SearchResponse.self, from: data)
        return decoded.results
    }
}

private struct SearchResponse: Decodable {
    let results: [Track]
}
