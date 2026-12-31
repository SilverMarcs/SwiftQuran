import SwiftUI

struct SavedVerseRow: View {
    @Environment(\.showEnglishTranslation) private var showEnglishTranslation
    let verse: Verse
    
    var body: some View {
        VStack(spacing: 8) {
            Text(verse.text)
                .font(.title)
                .frame(maxWidth: .infinity, alignment: .leading)
                .environment(\.layoutDirection, .rightToLeft)
                .lineLimit(1)
                .truncationMode(.tail)

            if showEnglishTranslation {
                VerseTranslation(verse: verse, compact: true)
            } else {
                Text("Ayah \(verse.verseIndex)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    SavedVerseRow(verse: Mock.verse)
        .padding()
}
