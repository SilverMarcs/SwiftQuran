import SwiftUI

struct SettingsView: View {
    @Environment(AudioPlayerManager.self) private var audioManager
    @Environment(\.dismiss) private var dismiss
    @AppStorage("arabicTextFontSize") private var arabicTextFontSize: Double = 26
    @AppStorage("translationFontSize") private var translationFontSize: Double = 18
    @AppStorage("useSerifTranslationFont") private var useSerifTranslationFont = true
    @AppStorage("showEnglishTranslation") private var showEnglishTranslation = true

    var body: some View {
        @Bindable var audioManager = audioManager

        NavigationStack {
            Form {
                Section {
                    Toggle("Continuous Playback", isOn: $audioManager.continuousPlayback)
                } header: {
                    Text("Playback")
                } footer: {
                    Text("Play from the selected ayah to the end of the surah.")
                }

                Section("Arabic Text") {
                    Text("بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ")
                        .font(.system(size: arabicTextFontSize, design: .serif))
                    Slider(value: $arabicTextFontSize, in: 10...60, step: 1)
                        .accessibilityLabel("Arabic text size")
                }

                Section {
                    Toggle("Show English Translation", isOn: $showEnglishTranslation)
                    if showEnglishTranslation {
                        Toggle("Use Serif Font", isOn: $useSerifTranslationFont)
                        Text("Beginning with the name of ALLAH - the Most Gracious, the Most Merciful.")
                            .font(.system(size: translationFontSize, design: useSerifTranslationFont ? .serif : .default))
                            .lineSpacing(3)
                        Slider(value: $translationFontSize, in: 10...60, step: 1)
                            .accessibilityLabel("Translation text size")
                    }
                }

                Section {
                    Button("Reset Font Sizes", role: .destructive) {
                        arabicTextFontSize = 21
                        #if os(iOS)
                        translationFontSize = 18
                        #else
                        translationFontSize = 13
                        #endif
                    }
                }

                Section {
                    SupportButton(appName: "Iqra")
                }
            }
            .formStyle(.grouped)
            .navigationTitle("Settings")
            .toolbarTitleDisplayMode(.inline)
            #if os(iOS)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
            }
            #endif
        }
    }
}

#Preview {
    SettingsView()
        .environment(AudioPlayerManager())
}
