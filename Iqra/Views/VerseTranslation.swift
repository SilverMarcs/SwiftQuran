import SwiftUI

struct VerseTranslation: View {
    let verse: Verse
    @AppStorage("translationFontSize") private var translationFontSize: Double = 18
    @AppStorage("useSerifTranslationFont") private var useSerifTranslationFont = true

    var body: some View {
        Text("\(verse.verseIndex) • \(verse.translation)")
            .font(.system(size: translationFontSize, design: useSerifTranslationFont ? .serif : .default))
            .lineSpacing(3)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.leading)
            .lineLimit(nil)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
