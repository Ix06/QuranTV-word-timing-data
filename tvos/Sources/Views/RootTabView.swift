import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            ReciterListView()
                .tabItem { Text("tab.reciters") }   // TODO(verify): tvOS tab
                                                     // bar image usage + localization key

            PlaylistView()
                .tabItem { Text("tab.playlists") }

            SettingsView()
                .tabItem { Text("tab.settings") }
        }
    }
}
