import Foundation

// TODO(verify): exact field names against a live GET to
// https://www.mp3quran.net/api/v3/reciters?language=eng
// (blocked from the dev sandbox that drafted this; confirm on the Mac).
struct ReciterResponse: Codable {
    let reciters: [Reciter]
}

struct Reciter: Codable, Identifiable {
    let id: Int
    let name: String
    let letter: String?
    let moshaf: [Moshaf]
}
