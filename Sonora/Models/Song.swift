import Foundation
import FirebaseFirestore

struct Song: Identifiable, Codable, Hashable {
    @DocumentID var id: String?
    var title: String
    var artist: String
    var album: String
    var duration: Double
    var audioUrl: String
    var artworkUrl: String
    var genre: String?
    var lyrics: [LyricLine]?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case artist
        case album
        case duration
        case audioUrl
        case artworkUrl
        case genre
        case lyrics
    }
}

struct LyricLine: Codable, Hashable {
    var time: Double
    var text: String
}
