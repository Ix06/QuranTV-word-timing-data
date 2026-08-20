import SwiftUI

struct ReciterListView: View {
    @StateObject private var viewModel = ReciterListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if let error = viewModel.errorMessage {
                    Text(error)
                } else {
                    // LazyVGrid reads well with the tvOS focus engine for
                    // large lists (~101 reciters) — plain List also works,
                    // pick based on how it feels once running on a device.
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 260))]) {
                            ForEach(viewModel.reciters) { reciter in
                                NavigationLink(reciter.name) {
                                    SurahListView(reciter: reciter)
                                }
                            }
                        }
                    }
                }
            }
            .task {
                await viewModel.load(language: "eng") // TODO: wire to LocalizationService
            }
        }
    }
}

// Placeholder — see ARCHITECTURE.md for the intended surah-list screen.
struct SurahListView: View {
    let reciter: Reciter
    var body: some View {
        Text(reciter.name)
    }
}
