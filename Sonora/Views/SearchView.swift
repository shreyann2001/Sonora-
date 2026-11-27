import SwiftUI
import UIKit

struct SearchView: View {
    @ObservedObject var firestoreService: FirestoreService
    @ObservedObject var playerService: AudioPlayerService
    @State private var searchText: String = ""

    var filteredSongs: [Song] {
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return firestoreService.songs
        } else {
            return firestoreService.songs.filter { song in
                song.title.localizedCaseInsensitiveContains(searchText) ||
                song.artist.localizedCaseInsensitiveContains(searchText) ||
                song.album.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(filteredSongs) { song in
                        SongRowView(song: song, isPlayingThis: playerService.currentSong?.id == song.id)
                            .onTapGesture {
                                playerService.playSong(song, inQueue: filteredSongs)
                            }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 80)
            }
            .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Search")
            .searchable(text: $searchText, prompt: "Artists, Songs, Lyrics, and More")
        }
    }
}
