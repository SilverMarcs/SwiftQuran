import SwiftUI

extension EnvironmentValues {
    @Entry var showEnglishTranslation = true
}

@main
struct IqraApp: App {
    @AppStorage("showEnglishTranslation") private var showEnglishTranslation = true
    let quranDataManager = QuranDataManager()
    let savedVersesManager = SavedVersesManager()
    let progressManager = ReadingProgressManager()
    let audioPlayerManager = AudioPlayerManager()

    init() {
        TipStore.start()
        _ = PrayerNotificationManager.shared
    }

    var body: some Scene {
        #if os(macOS)
        Window("Quran", id: "main") {
            MacContentView()
                .environment(\.showEnglishTranslation, showEnglishTranslation)
                .environment(quranDataManager)
                .environment(savedVersesManager)
                .environment(progressManager)
                .environment(audioPlayerManager)
        }
        .commands { MenuCommands() }

        SwiftUI.Settings {
            SettingsView()
                .environment(audioPlayerManager)
                .frame(width: 460, height: 540)
        }

        Window("Prayer Times", id: "prayer-times") {
            PrayerTimesTab()
        }
        .restorationBehavior(.disabled)
        .defaultSize(width: 360, height: 470)

        Window("Support Iqra", id: "support") {
            SupportView(appName: "Iqra")
        }
        .restorationBehavior(.disabled)
        .defaultSize(width: 460, height: 520)
        #else
        WindowGroup {
            ContentView()
                .environment(\.showEnglishTranslation, showEnglishTranslation)
                .environment(quranDataManager)
                .environment(savedVersesManager)
                .environment(progressManager)
                .environment(audioPlayerManager)
        }
        .commands { MenuCommands() }
        #endif
    }
}
