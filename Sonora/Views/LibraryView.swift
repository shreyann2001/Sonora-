import SwiftUI
import UIKit

struct LibraryView: View {
    @ObservedObject var firestoreService: FirestoreService
    @ObservedObject var playerService: AudioPlayerService

    // 2-column grid layout for Recently Added
    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    // Top Horizontal Quick-Access Carousel
                    if !firestoreService.songs.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(firestoreService.songs.prefix(6)) { song in
                                    VStack(alignment: .leading, spacing: 6) {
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
                                        .frame(width: 105, height: 105)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                        .shadow(color: .black.opacity(0.12), radius: 5, x: 0, y: 3)

                                        Text(song.title)
                                            .font(.system(size: 13, weight: .semibold))
                                            .lineLimit(1)
                                            .frame(width: 105, alignment: .leading)
                                    }
                                    .onTapGesture {
                                        playerService.playSong(song, inQueue: firestoreService.songs)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

                    // Main Library Categories
                    VStack(spacing: 0) {
                        LibraryRow(icon: "music.note.list", title: "Playlists")
                        Divider().padding(.leading, 50)
                        LibraryRow(icon: "music.mic", title: "Artists")
                        Divider().padding(.leading, 50)
                        LibraryRow(icon: "square.stack", title: "Albums")
                        Divider().padding(.leading, 50)
                        LibraryRow(icon: "music.note", title: "Songs")
                    }
                    .background(Color(uiColor: .secondarySystemGroupedBackground))
                    .cornerRadius(12)
                    .padding(.horizontal)

                    // Recently Added Header
                    Text("Recently Added")
                        .font(.system(size: 22, weight: .bold))
                        .padding(.horizontal)

                    // 2-Column Square Grid
                    if firestoreService.isLoading && firestoreService.songs.isEmpty {
                        HStack {
                            Spacer()
                            ProgressView("Loading library...")
                                .padding(.vertical, 30)
                            Spacer()
                        }
                    } else if firestoreService.songs.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "music.note.house")
                                .font(.system(size: 46))
                                .foregroundColor(.secondary)
                            Text("No Songs in Library")
                                .font(.headline)
                            Text("Add songs to your Firestore 'songs' collection to stream.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 30)
                        .padding(.horizontal)
                    } else {
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(firestoreService.songs) { song in
                                AlbumCardView(song: song, isPlaying: playerService.currentSong?.id == song.id)
                                    .onTapGesture {
                                        playerService.playSong(song, inQueue: firestoreService.songs)
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.top, 4)
                .padding(.bottom, 90) // clearance for MiniPlayer
            }
            .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Library")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 14) {
                        Button(action: {}) {
                            Image(systemName: "ellipsis.circle")
                                .font(.system(size: 19))
                                .foregroundColor(.red)
                        }

                        // Profile Avatar
                        Circle()
                            .fill(LinearGradient(colors: [.red.opacity(0.8), .orange], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 28, height: 28)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white)
                            )
                    }
                }
            }
        }
    }
}

// 2-Column Square Album Card
struct AlbumCardView: View {
    var song: Song
    var isPlaying: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .bottomTrailing) {
                AsyncImage(url: URL(string: song.artworkUrl)) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } else {
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .overlay(Image(systemName: "music.note").font(.system(size: 32)).foregroundColor(.secondary))
                    }
                }
                .aspectRatio(1.0, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 3)

                if isPlaying {
                    Image(systemName: "waveform")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .padding(6)
                        .background(.black.opacity(0.6))
                        .clipShape(Circle())
                        .padding(6)
                }
            }

            Text(song.title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(isPlaying ? .red : .primary)
                .lineLimit(1)

            Text(song.artist)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
    }
}

struct LibraryRow: View {
    var icon: String
    var title: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 19))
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
