import Foundation
import AVFoundation

enum PlaybackState {
    case idle
    case playingQuran(surahId: Int)
    case azanInterrupting(resumeQuranAfter: Bool, savedSurahId: Int?, savedPosition: CMTime?)
}

/// Owns the single AVPlayer instance the whole app shares, and the
/// interrupt/resume state machine described in ARCHITECTURE.md.
@MainActor
final class AudioPlayerService: ObservableObject {
    @Published private(set) var state: PlaybackState = .idle

    private var player: AVPlayer?

    func playQuran(surahId: Int, url: URL) {
        let item = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: item)
        player = newPlayer
        newPlayer.play()
        state = .playingQuran(surahId: surahId)
    }

    func pause() {
        player?.pause()
    }

    /// Called when a prayer time hits while Quran audio may or may not be
    /// playing. Saves current position (if any) so we can resume exactly
    /// after the azan finishes.
    func interruptForAzan(azanURL: URL) {
        var savedSurahId: Int?
        var savedPosition: CMTime?
        var wasPlaying = false

        if case .playingQuran(let surahId) = state {
            savedSurahId = surahId
            savedPosition = player?.currentTime()
            wasPlaying = true
        }

        player?.pause()
        let item = AVPlayerItem(url: azanURL)
        let azanPlayer = AVPlayer(playerItem: item)
        player = azanPlayer
        azanPlayer.play()

        state = .azanInterrupting(
            resumeQuranAfter: wasPlaying,
            savedSurahId: savedSurahId,
            savedPosition: savedPosition
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(azanDidFinish),
            name: .AVPlayerItemDidPlayToEndTime,
            object: item
        )
    }

    @objc private func azanDidFinish() {
        NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: nil)

        guard case .azanInterrupting(let resume, let surahId, let position) = state else { return }

        if resume, let surahId, let position {
            // TODO(verify): needs the actual audio URL for `surahId` —
            // wire this through from ReciterAPIService/Moshaf once the
            // ViewModel layer holds the current reciter/moshaf selection.
            _ = (surahId, position)
            state = .idle
        } else {
            state = .idle
        }
    }
}
