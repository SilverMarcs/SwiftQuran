import AVFoundation
import Observation

@MainActor
@Observable final class AudioPlayerManager {
    @ObservationIgnored private var player: AVQueuePlayer?
    @ObservationIgnored private var itemObservation: NSKeyValueObservation?
    @ObservationIgnored private var timeObserverToken: Any?
    @ObservationIgnored private var remainingVerses: ArraySlice<Verse> = []
    @ObservationIgnored private var currentItem: AVPlayerItem?
    @ObservationIgnored private var nextItem: AVPlayerItem?

    private(set) var isPlaying = false
    private(set) var currentTime: Double = 0
    private(set) var duration: Double = 0
    private(set) var currentVerse: Verse?
    private(set) var currentSurah: Surah?

    var continuousPlayback = UserDefaults.standard.object(forKey: "continuousPlayback") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(continuousPlayback, forKey: "continuousPlayback")
            updateQueue()
        }
    }

    var currentAyahLabel: String {
        guard let verse = currentVerse else { return "" }
        return "Ayah \(verse.verseIndex)"
    }

    func play(verse: Verse, in verses: [Verse], surah: Surah) {
        if currentVerse?.id != verse.id {
            finishPlayback()
            currentVerse = verse
            currentSurah = surah
            remainingVerses = verses.drop(while: { $0.id != verse.id }).dropFirst()
        }
        resume()
    }

    func resume() {
        guard let currentVerse else { return }
        if player == nil {
            let player = AVQueuePlayer(items: [makeItem(for: currentVerse)])
            self.player = player
            currentItem = player.currentItem
            observePlayback(player)
            updateQueue()
        }
        guard let player else { return }
        player.play()
        isPlaying = true
    }

    func togglePlayback() {
        if isPlaying {
            pause()
        } else {
            resume()
        }
    }

    func pause() {
        player?.pause()
        isPlaying = false
    }

    func seek(to time: Double) {
        guard let player else { return }
        player.seek(to: CMTime(seconds: time, preferredTimescale: 600))
        currentTime = time
    }

    private func makeItem(for verse: Verse) -> AVPlayerItem {
        let base = URL(string: "https://the-quran-project.github.io/Quran-Audio/Data/1/")!
        return AVPlayerItem(url: base.appending(path: "\(verse.verseKey).mp3"))
    }

    // Keep only the next ayah buffered, even for long surahs.
    private func updateQueue() {
        guard let player else { return }
        // AVQueuePlayer may discard a failed item before its status callback runs.
        // Keep the failed ayah selected so Play retries it instead of skipping it.
        if currentItem?.status == .failed {
            finishPlayback()
            return
        }

        let item = player.currentItem
        if let nextItem, item === nextItem || (item == nil && nextItem.status == .failed) {
            currentVerse = remainingVerses.popFirst()
            currentItem = nextItem
            self.nextItem = nil
            currentTime = 0
            duration = 0
        }

        guard let item, item.status != .failed else {
            finishPlayback()
            return
        }

        if !continuousPlayback {
            if let nextItem {
                player.remove(nextItem)
                self.nextItem = nil
            }
        } else if nextItem == nil, let verse = remainingVerses.first {
            let next = makeItem(for: verse)
            player.insert(next, after: item)
            nextItem = next
        }
    }

    private func observePlayback(_ player: AVQueuePlayer) {
        // Observe both handoffs and load failures, even before the playback clock starts.
        itemObservation = player.observe(\.currentItem?.status) { [weak self] player, _ in
            Task { @MainActor in
                guard let self, self.player === player else { return }
                self.updateQueue()
            }
        }

        let interval = CMTime(seconds: 0.25, preferredTimescale: 600)
        timeObserverToken = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self, weak player] _ in
            MainActor.assumeIsolated {
                guard let self, let player, self.player === player, let item = player.currentItem else { return }
                let time = item.currentTime()
                self.currentTime = time.isNumeric ? time.seconds : 0
                self.duration = item.duration.isNumeric ? item.duration.seconds : 0
            }
        }
    }

    private func finishPlayback() {
        pause()
        itemObservation = nil
        if let timeObserverToken {
            player?.removeTimeObserver(timeObserverToken)
            self.timeObserverToken = nil
        }
        player = nil
        currentItem = nil
        nextItem = nil
        currentTime = 0
        duration = 0
    }
}
