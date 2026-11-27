import Foundation

struct Song: Identifiable, Codable, Hashable {
    var id: String?
    var title: String
    var artist: String
    var album: String
    var duration: Double
    var audioUrl: String
    var artworkUrl: String
    var genre: String?
    var lyrics: [LyricLine]?
}

struct LyricLine: Codable, Hashable {
    var time: Double
    var text: String
}
