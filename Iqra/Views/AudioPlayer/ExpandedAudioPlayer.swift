import SwiftUI

struct ExpandedAudioPlayer: View {
    @Environment(\.showEnglishTranslation) private var showEnglishTranslation
    @Environment(AudioPlayerManager.self) var manager
    
    private var sliderRange: ClosedRange<Double> {
        let upper = max(manager.duration, manager.currentTime)
        return 0...max(upper, 1)
    }
    
    var body: some View {
        VStack(spacing: 40) {
            GlassEffectContainer {
                HStack {
                    Button {
                        manager.skip(by: -5)
                    } label: {
                        Image(systemName: "gobackward.5")
                            .font(.title)
                            .padding(8)
                    }
                    
                    Button(action: manager.togglePlayback) {
                        Image(systemName: manager.isPlaying ? "pause.fill" : "play.fill")
                            .contentTransition(.symbolEffect(.replace))
                            .font(.largeTitle)
                            .padding(15)
                            .frame(width: 60)
                    }

                    
                    Button {
                        manager.skip(by: 5)
                    } label: {
                        Image(systemName: "goforward.5")
                            .padding(8)
                    }
                    .font(.title)
                }
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
            }
            
            Slider(value: Binding(
                get: { manager.currentTime },
                set: { manager.seek(to: $0) }
            ), in: sliderRange)
            .disabled(manager.duration <= 0)
            .padding(.horizontal)
        }
        .padding(.horizontal)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .toolbarTitleDisplayMode(.inline)
        .navigationTitle(manager.currentSurah?.title(showEnglishTranslation: showEnglishTranslation) ?? "")
        .navigationSubtitle(manager.currentAyahLabel)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                ContinuousPlaybackButton()
            }
        }
    }
}
