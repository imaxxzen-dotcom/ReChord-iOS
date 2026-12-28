import AVFoundation
import MediaPlayer
import SwiftUI

@MainActor
final class PlayerManager: ObservableObject {
    @Published private(set) var currentTrack: Track?
    @Published private(set) var isPlaying = false
    @Published private(set) var duration: Double = 0
    @Published private(set) var currentTime: Double = 0
    @Published var queue: [Track] = []

    private var player: AVPlayer?
    private var timeObserver: Any?

    func play(_ track: Track, from library: LibraryStore) {
        stopObserver()
        currentTrack = track
        let item = AVPlayerItem(url: library.fileURL(for: track))
        player = AVPlayer(playerItem: item)
        configureAudioSession()
        player?.play()
        isPlaying = true
        observeTime()
        Task { await readDuration(from: item) }
    }

    func togglePlayback() {
        guard let player else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
    }

    func seek(to value: Double) {
        let safe = max(0, min(value, duration))
        player?.seek(to: CMTime(seconds: safe, preferredTimescale: 600))
        currentTime = safe
    }

    func skip(by seconds: Double) {
        seek(to: currentTime + seconds)
    }

    func playNext(from library: LibraryStore) {
        guard let currentTrack,
              let index = queue.firstIndex(of: currentTrack),
              queue.indices.contains(index + 1) else { return }
        play(queue[index + 1], from: library)
    }

    func playPrevious(from library: LibraryStore) {
        guard let currentTrack,
              let index = queue.firstIndex(of: currentTrack),
              index > 0 else { return }
        play(queue[index - 1], from: library)
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Audio session error: \(error)")
        }
    }

    private func readDuration(from item: AVPlayerItem) async {
        do {
            let value = try await item.asset.load(.duration)
            let seconds = CMTimeGetSeconds(value)
            duration = seconds.isFinite ? seconds : 0
        } catch {
            duration = 0
        }
    }

    private func observeTime() {
        guard let player else { return }
        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.5, preferredTimescale: 600),
            queue: .main
        ) { [weak self] time in
            Task { @MainActor in self?.currentTime = CMTimeGetSeconds(time) }
        }
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.isPlaying = false }
        }
    }

    private func stopObserver() {
        if let timeObserver, let player {
            player.removeTimeObserver(timeObserver)
        }
        timeObserver = nil
        NotificationCenter.default.removeObserver(self)
    }

}
