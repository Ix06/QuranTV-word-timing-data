import Foundation

// A "moshaf" is one riwayah (recitation style/narration) offered by a
// reciter — a single reciter can have multiple moshaf entries.
// TODO(verify): field names against a live API response.
struct Moshaf: Codable, Identifiable {
    let id: Int
    let name: String            // e.g. "Hafs A'n Assem"
    let server: String          // base URL to prefix onto surah file names
    let surahTotal: Int
    let moshafType: Int
    /// Space-separated surah numbers this moshaf covers, per the API's
    /// documented format — parse with `surahNumbers`.
    let surahList: String

    enum CodingKeys: String, CodingKey {
        case id, name, server
        case surahTotal = "surah_total"
        case moshafType = "moshaf_type"
        case surahList = "surah_list"
    }

    var surahNumbers: [Int] {
        surahList.split(separator: ",").compactMap { Int($0) }
    }

    /// Streaming URL for a given surah number, zero-padded to 3 digits
    /// per mp3quran.net's file naming convention.
    /// TODO(verify): confirm exact file naming (e.g. "001.mp3") on a real
    /// server URL before relying on this.
    func audioURL(forSurah surahNumber: Int) -> URL? {
        let padded = String(format: "%03d", surahNumber)
        return URL(string: server + padded + ".mp3")
    }
}
