import SwiftUI

/// Playback screen: art/title + transport controls + ClockOverlayView.
/// TODO: flesh out once AudioPlayerService is wired to a live ViewModel
/// (see ARCHITECTURE.md's PlayerViewModel).
struct PlayerView: View {
    let reciter: Reciter
    let surah: Surah

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack {
                Text(surah.name)
                Text(reciter.name)
                // transport controls go here
            }
            ClockOverlayView()
                .padding()
        }
    }
}

struct PlaylistView: View {
    var body: some View {
        Text("playlists.placeholder") // TODO: scheduled daily auto-play times, see ARCHITECTURE.md
    }
}

struct SettingsView: View {
    var body: some View {
        Text("settings.placeholder") // TODO: language, AzanAlertMode picker, calculation method, city
    }
}
