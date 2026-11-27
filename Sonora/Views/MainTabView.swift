import SwiftUI

struct MainTabView: View {
    @StateObject private var firestoreService = FirestoreService()
    @StateObject private var playerService = AudioPlayerService()
    @State private var isNowPlayingExpanded: Bool = false
    @State private var selectedTab: Int = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                LibraryView(firestoreService: firestoreService, playerService: playerService)
                    .tabItem {
                        Label("Library", systemImage: "music.note.house.fill")
                    }
                    .tag(0)

                SearchView(firestoreService: firestoreService, playerService: playerService)
                    .tabItem {
                        Label("Search", systemImage: "magnifyingglass")
                    }
                    .tag(1)
            }
            .tint(.red)

            // Bottom Floating Mini Player
            if playerService.currentSong != nil {
                MiniPlayerView(playerService: playerService, isExpanded: $isNowPlayingExpanded)
                    .padding(.bottom, 54) // Just above the TabBar
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .fullScreenCover(isPresented: $isNowPlayingExpanded) {
            NowPlayingView(playerService: playerService, isExpanded: $isNowPlayingExpanded)
        }
    }
}
