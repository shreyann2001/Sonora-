import SwiftUI
import UIKit
import MediaPlayer

struct NowPlayingView: View {
    @ObservedObject var playerService: AudioPlayerService
    @Binding var isExpanded: Bool
    @State private var isDraggingSlider: Bool = false
    @State private var sliderValue: Double = 0.0
    @State private var showLyrics: Bool = false
    @State private var volume: Float = 0.5

    var body: some View {
        if let song = playerService.currentSong {
            ZStack {
                // Background Ambient Artwork Glow
                AsyncImage(url: URL(string: song.artworkUrl)) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .blur(radius: 60)
                            .opacity(0.4)
                            .ignoresSafeArea()
                    } else {
                        Color(uiColor: .systemBackground).ignoresSafeArea()
                    }
                }

                // Blur overlay for smooth dark/light glass
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    // Top Grabber & Dismiss Bar
                    HStack {
                        Button(action: {
                            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                                isExpanded = false
                            }
                        }) {
                            Image(systemName: "chevron.compact.down")
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)

                    Spacer(minLength: 10)

                    // Album Artwork with Apple Music Play/Pause Scale effect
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
                                        .font(.system(size: 60))
                                        .foregroundColor(.secondary)
                                )
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(
                        width: playerService.isPlaying ? 310 : 260,
                        height: playerService.isPlaying ? 310 : 260
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(
                        color: .black.opacity(playerService.isPlaying ? 0.35 : 0.15),
                        radius: playerService.isPlaying ? 24 : 10,
                        x: 0,
                        y: playerService.isPlaying ? 14 : 6
                    )
                    .animation(.spring(response: 0.45, dampingFraction: 0.75), value: playerService.isPlaying)

                    Spacer(minLength: 10)

                    // Song Title & Artist + Actions
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(song.title)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.primary)
                                .lineLimit(1)

                            Text(song.artist)
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }

                        Spacer()

                        Button(action: {}) {
                            Image(systemName: "ellipsis.circle.fill")
                                .font(.system(size: 26))
                                .symbolRenderingMode(.hierarchical)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal, 28)

                    // Scrubber Slider
                    VStack(spacing: 6) {
                        CustomSlider(
                            value: Binding(
                                get: { isDraggingSlider ? sliderValue : playerService.currentTime },
                                set: { newValue in
                                    sliderValue = newValue
                                }
                            ),
                            range: 0.0 ... (playerService.duration > 0 ? playerService.duration : 1.0),
                            onEditingChanged: { editing in
                                isDraggingSlider = editing
                                if !editing {
                                    playerService.seek(to: sliderValue)
                                }
                            }
                        )

                        HStack {
                            Text(formatTime(isDraggingSlider ? sliderValue : playerService.currentTime))
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary)

                            Spacer()

                            let remaining = playerService.duration - (isDraggingSlider ? sliderValue : playerService.currentTime)
                            Text("-\(formatTime(max(0.0, remaining)))")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal, 28)

                    // Playback Controls (Previous, Play/Pause, Next)
                    HStack(spacing: 50) {
                        Button(action: { playerService.previousSong() }) {
                            Image(systemName: "backward.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.primary)
                        }

                        Button(action: { playerService.togglePlayPause() }) {
                            Image(systemName: playerService.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 46))
                                .foregroundColor(.primary)
                                .frame(width: 60, height: 60)
                        }

                        Button(action: { playerService.nextSong() }) {
                            Image(systemName: "forward.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.primary)
                        }
                    }
                    .padding(.vertical, 8)

                    // Volume Slider
                    HStack(spacing: 12) {
                        Image(systemName: "speaker.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)

                        MPVolumeViewWrapper()
                            .frame(height: 32)

                        Image(systemName: "speaker.wave.3.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 28)

                    // Bottom Bar: Lyrics, AirPlay, Queue
                    HStack(spacing: 48) {
                        Button(action: { showLyrics.toggle() }) {
                            Image(systemName: "quote.bubble")
                                .font(.system(size: 20))
                                .foregroundColor(showLyrics ? .red : .secondary)
                        }

                        Button(action: {}) {
                            Image(systemName: "airplayaudio")
                                .font(.system(size: 20))
                                .foregroundColor(.secondary)
                        }

                        Button(action: {}) {
                            Image(systemName: "list.bullet")
                                .font(.system(size: 20))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.bottom, 24)
                }
            }
        }
    }

    private func formatTime(_ seconds: Double) -> String {
        guard !seconds.isNaN && !seconds.isInfinite else { return "0:00" }
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d", mins, secs)
    }
}

// Custom Apple Music Style Scrubber
struct CustomSlider: View {
    @Binding var value: Double
    var range: ClosedRange<Double>
    var onEditingChanged: (Bool) -> Void

    var body: some View {
        GeometryReader { geo in
            let rawProgress = (range.upperBound > range.lowerBound) ? ((value - range.lowerBound) / (range.upperBound - range.lowerBound)) : 0.0
            let progress = max(0.0, min(1.0, rawProgress))

            ZStack(alignment: .leading) {
                // Background Track
                Capsule()
                    .fill(Color.secondary.opacity(0.2))
                    .frame(height: 6)

                // Active Progress Track
                Capsule()
                    .fill(Color.primary.opacity(0.85))
                    .frame(width: geo.size.width * CGFloat(progress), height: 6)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        onEditingChanged(true)
                        let ratio = max(0.0, min(1.0, Double(gesture.location.x / geo.size.width)))
                        value = range.lowerBound + ratio * (range.upperBound - range.lowerBound)
                    }
                    .onEnded { _ in
                        onEditingChanged(false)
                    }
            )
        }
        .frame(height: 16)
    }
}

// Native iOS Volume View wrapper
struct MPVolumeViewWrapper: UIViewRepresentable {
    typealias UIViewType = MPVolumeView

    func makeUIView(context: Context) -> MPVolumeView {
        let volumeView = MPVolumeView(frame: .zero)
        volumeView.showsRouteButton = false
        return volumeView
    }

    func updateUIView(_ uiView: MPVolumeView, context: Context) {}
}
