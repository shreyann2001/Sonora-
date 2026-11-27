import SwiftUI

struct MiniPlayerView: View {
    @ObservedObject var playerService: AudioPlayerService
    @Binding var isExpanded: Bool

    var body: some View {
        if let song = playerService.currentSong {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    // Artwork
                    AsyncImage(url: URL(string: song.artworkUrl)) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        case .failure(_), .empty:
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .overlay(
                                    Image(systemName: "music.note")
                                        .foregroundColor(.secondary)
                                )
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)

                    // Song & Artist Info
                    VStack(alignment: .leading, spacing: 2) {
                        Text(song.title)
                            .font(.system(size: 15, weight: .semibold))
                            .lineLimit(1)
                            .foregroundColor(.primary)

                        Text(song.artist)
                            .font(.system(size: 13))
                            .lineLimit(1)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    // Play/Pause Button
                    Button(action: {
                        playerService.togglePlayPause()
                    }) {
                        Image(systemName: playerService.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.primary)
                            .frame(width: 36, height: 36)
                    }

                    // Next Button
                    Button(action: {
                        playerService.nextSong()
                    }) {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.primary)
                            .frame(width: 36, height: 36)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)

                // Hairline Progress Indicator at Bottom
                GeometryReader { geo in
                    let progress = playerService.duration > 0 ? (playerService.currentTime / playerService.duration) : 0.0
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.secondary.opacity(0.15))
                            .frame(height: 2)

                        Rectangle()
                            .fill(Color.primary.opacity(0.6))
                            .frame(width: geo.size.width * CGFloat(progress), height: 2)
                    }
                }
                .frame(height: 2)
            }
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)
            )
            .padding(.horizontal, 12)
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                    isExpanded = true
                }
            }
        }
    }
}
