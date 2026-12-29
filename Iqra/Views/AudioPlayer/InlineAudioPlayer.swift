import SwiftUI

struct InlineAudioPlayer: View {
    @Environment(\.showEnglishTranslation) private var showEnglishTranslation
    @Environment(AudioPlayerManager.self) var manager

    var body: some View {
        if manager.currentVerse != nil {
            HStack {
                VStack(alignment: .leading) {
                    Text(manager.currentSurah?.title(showEnglishTranslation: showEnglishTranslation) ?? "")
                        .font(.system(size: 13))
                        .lineLimit(1)

                    Text(manager.currentAyahLabel)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .fontWeight(.medium)

                Spacer()

                #if os(macOS)
                ContinuousPlaybackButton()
                #endif

                Button(action: manager.togglePlayback) {
                    Image(systemName: manager.isPlaying ? "pause.fill" : "play.fill")
                        .fontWeight(.semibold)
                        .contentTransition(.symbolEffect(.replace))
                        .foregroundStyle(.primary)
                }
            }
            .padding()
            .padding(.horizontal, 4)
            .contentShape(.rect)
        }
    }
}
