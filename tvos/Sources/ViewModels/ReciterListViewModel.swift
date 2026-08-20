import Foundation

@MainActor
final class ReciterListViewModel: ObservableObject {
    @Published private(set) var reciters: [Reciter] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let api = ReciterAPIService()

    func load(language: String) async {
        isLoading = true
        errorMessage = nil
        do {
            reciters = try await api.fetchReciters(language: language)
        } catch {
            errorMessage = "\(error)"
        }
        isLoading = false
    }
}
