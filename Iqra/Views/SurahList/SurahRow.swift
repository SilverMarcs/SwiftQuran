import SwiftUI

struct SurahRow: View {
    @Environment(\.showEnglishTranslation) private var showEnglishTranslation
    let surah: Surah
    @Environment(ReadingProgressManager.self) var progressManager

    var body: some View {
        HStack(alignment: .center) {
            Text("\(surah.id)")
                .foregroundStyle(.secondary)
                #if !(macOS)
                .padding(.trailing, 2)
                #endif

            VStack(alignment: .leading, spacing: 4) {
                Text(surah.transliteration)
                    .font(.headline)
                Text(showEnglishTranslation ? "\(surah.translation) • \(surah.name)" : surah.name)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if let markedVerse = progressManager.getProgress(for: surah.id) {
                Text("\(markedVerse)/\(surah.totalVerses)")
                    .font(.subheadline)
                    .foregroundStyle(.accent)
            } else {
                Text("\(surah.totalVerses)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .swipeActions(edge: .trailing) {
            if progressManager.getProgress(for: surah.id) != nil {
                Button(role: .destructive) {
                    progressManager.resetProgress(for: surah.id)
                } label: {
                    Label("Reset Progress", systemImage: "arrow.counterclockwise")
                }
            }
        }
    }
}

#Preview {
    SurahRow(surah: Mock.surah)
}
