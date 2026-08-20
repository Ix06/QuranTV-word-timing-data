import Foundation

// TODO(verify): field names against
// https://www.mp3quran.net/api/v3/suwar?language=eng
struct SurahResponse: Codable {
    let suwar: [Surah]
}

struct Surah: Codable, Identifiable {
    let id: Int
    let name: String
    let startPage: Int
    let makkia: Bool
    let count: Int   // ayah count

    enum CodingKeys: String, CodingKey {
        case id, name
        case startPage = "start_page"
        case makkia
        case count
    }
}
