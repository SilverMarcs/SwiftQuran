import SwiftUI

struct ContinuousPlaybackButton: View {
    @Environment(AudioPlayerManager.self) private var manager
    @AppStorage("hasExplainedContinuousPlayback") private var hasExplained = false
    @State private var showingExplanation = false

    var body: some View {
        Button {
            withAnimation {
                manager.continuousPlayback.toggle()
            }
            if !hasExplained {
                showingExplanation = true
                hasExplained = true
            }
        } label: {
            Image(systemName: "infinity")
                .foregroundStyle(manager.continuousPlayback ? .accent : .primary)
        }
        .accessibilityLabel("Continuous Playback")
        .accessibilityValue(manager.continuousPlayback ? "On" : "Off")
        .help("Continuous Playback")
        .popover(isPresented: $showingExplanation, attachmentAnchor: .point(.leading), arrowEdge: .trailing) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Continuous Playback")
                    .font(.headline)
                Text(manager.continuousPlayback
                     ? "On. Playback continues to the end of the surah."
                     : "Off. Tap ∞ to play through the rest of the surah.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(width: 225, alignment: .leading)
            .padding()
            .presentationCompactAdaptation(.popover)
        }
    }
}
