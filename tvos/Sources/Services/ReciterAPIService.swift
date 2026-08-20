import Foundation

enum ReciterAPIError: Error {
    case invalidURL
    case requestFailed(Error)
    case decodingFailed(Error)
}

struct ReciterAPIService {
    private let baseURL = "https://www.mp3quran.net/api/v3"

    func fetchReciters(language: String = "eng") async throws -> [Reciter] {
        guard let url = URL(string: "\(baseURL)/reciters?language=\(language)") else {
            throw ReciterAPIError.invalidURL
        }
        let (data, _) = try await URLSession.shared.data(from: url)
        do {
            let response = try JSONDecoder().decode(ReciterResponse.self, from: data)
            return response.reciters
        } catch {
            throw ReciterAPIError.decodingFailed(error)
        }
    }

    func fetchSuwar(language: String = "eng") async throws -> [Surah] {
        guard let url = URL(string: "\(baseURL)/suwar?language=\(language)") else {
            throw ReciterAPIError.invalidURL
        }
        let (data, _) = try await URLSession.shared.data(from: url)
        do {
            let response = try JSONDecoder().decode(SurahResponse.self, from: data)
            return response.suwar
        } catch {
            throw ReciterAPIError.decodingFailed(error)
        }
    }
}
