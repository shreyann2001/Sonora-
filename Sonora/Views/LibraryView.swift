import SwiftUI
import UIKit

struct LibraryView: View {
    @ObservedObject var firestoreService: FirestoreService
    @ObservedObject var playerService: AudioPlayerService

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Quick Filter Sections (Playlists, Artists, Albums, Songs)
                    VStack(spacing: 0) {
                        LibraryRow(icon: "music.note.list", title: "Playlists")
                        Divider().padding(.leading, 48)
                        LibraryRow(icon: "music.mic", title: "Artists")
                        Divider().padding(.leading, 48)
                        LibraryRow(icon: "square.stack", title: "Albums")
                        Divider().padding(.leading, 48)
                        LibraryRow(icon: "music.note", title: "Songs")
                    }
                    .background(Color(uiColor: .secondarySystemGroupedBackground))
                    .cornerRadius(12)
                    .padding(.horizontal)

                    // Recently Added Section Title
                    Text("Recently Added")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                        .padding(.top, 10)

                    // Songs Grid / List
                    if firestoreService.isLoading && firestoreService.songs.isEmpty {
                        HStack {
                            Spacer()
                            ProgressView("Loading tracks from cloud...")
                                .padding(.vertical, 40)
                            Spacer()
                        }
                    } else if firestoreService.songs.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "music.note.house")
                                .font(.system(size: 48))
                                .foregroundColor(.secondary)
                            Text("No Songs in Library")
                                .font(.headline)
                            Text("Add songs to your Firebase Firestore 'songs' collection.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                        .padding(.horizontal)
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(firestoreService.songs) { song in
                                SongRowView(song: song, isPlayingThis: playerService.currentSong?.id == song.id)
                                    .onTapGesture {
                                        playerService.playSong(song, inQueue: firestoreService.songs)
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.top, 8)
                // Extra bottom padding so MiniPlayer doesn't cover content
                .padding(.bottom, 80)
            }
            .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Library")
        }
    }
}

struct LibraryRow: View {
    var icon: String
    var title: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.red)
                .frame(width: 24)

            Text(title)
                .font(.system(size: 17))
                .foregroundColor(.primary)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(uiColor: .tertiaryLabel))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }
}

struct SongRowView: View {
    var song: Song
    var isPlayingThis: Bool

    var body: some View {
        HStack(spacing: 12) {
            // Artwork Thumbnail
            AsyncImage(url: URL(string: song.artworkUrl)) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .overlay(Image(systemName: "music.note").foregroundColor(.secondary))
                }
            }
            .frame(width: 50, height: 50)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            // Details
            VStack(alignment: .leading, spacing: 3) {
                Text(song.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isPlayingThis ? .red : .primary)
                    .lineLimit(1)

                Text(song.artist)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            if isPlayingThis {
                Image(systemName: "waveform")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.red)
            }

            Button(action: {}) {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
                    .frame(width: 30, height: 30)
            }
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .cornerRadius(8)
    }
}
