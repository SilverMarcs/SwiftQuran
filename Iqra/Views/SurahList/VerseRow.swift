import SwiftUI

struct VerseRow: View {
    let verse: Verse
    let verses: [Verse]
    let surah: Surah

    @AppStorage("arabicTextFontSize") private var arabicTextFontSize: Double = 26
    @Environment(\.showEnglishTranslation) private var showEnglishTranslation
    @Environment(ReadingProgressManager.self) private var progressManager
    @Environment(SavedVersesManager.self) private var savedVersesManager
    @Environment(AudioPlayerManager.self) private var audioPlayer

    private var isPlaying: Bool { audioPlayer.currentVerse?.id == verse.id && audioPlayer.isPlaying }
    private var isSaved: Bool { savedVersesManager.isSaved(verse: verse) }
    private var isMarked: Bool { progressManager.isProgress(for: verse) }

    var body: some View {
        NavigationLink(value: verse) {
            VStack(spacing: 16) {
                Text(verse.text)
                    #if os(macOS)
                    .opacity(0.9)
                    #else
                    .opacity(0.8)
                    #endif
                    .lineSpacing(15)
                    .fontDesign(.serif)
                    .font(.system(size: arabicTextFontSize))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .environment(\.layoutDirection, .rightToLeft)

                if showEnglishTranslation {
                    VerseTranslation(verse: verse)
                        .textSelection(.enabled)
                }

                HStack {
                    Button {
                        savedVersesManager.toggleSaved(verse: verse)
                    } label: {
                        Image(systemName: isSaved ? "heart.fill" : "heart")
                            .frame(width: 20, height: 20)
                    }
                    .foregroundStyle(isSaved ? .red : .secondary)
                    .accessibilityLabel(isSaved ? "Remove from Saved" : "Save ayah")

                    VerseReferenceIndicators(verse: verse)

                    if verse.isProstrationVerse {
                        Text("Sajdah")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button {
                        progressManager.toggleProgress(for: verse)
                    } label: {
                        Image(systemName: isMarked ? "bookmark.fill" : "bookmark")
                            .frame(width: 20, height: 20)
                    }
                    .foregroundStyle(isMarked ? .accent : .secondary)
                    .accessibilityLabel(isMarked ? "Clear reading progress" : "Mark reading progress")

                    Button(action: togglePlayback) {
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                            .frame(width: 20, height: 20)
                    }
                    .foregroundStyle(isPlaying ? .accent : .secondary)
                    .accessibilityLabel(isPlaying ? "Pause ayah \(verse.verseIndex)" : "Play ayah \(verse.verseIndex)")
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(.primary)
        .navigationLinkIndicatorVisibility(.hidden)
    }

    private func togglePlayback() {
        if isPlaying {
            audioPlayer.pause()
        } else {
            audioPlayer.play(verse: verse, in: verses, surah: surah)
        }
    }
}

#Preview {
    VerseRow(verse: Mock.verse, verses: [Mock.verse], surah: Mock.surah)
        .padding()
        .environment(QuranDataManager())
        .environment(ReadingProgressManager())
        .environment(SavedVersesManager())
        .environment(AudioPlayerManager())
}
