import SwiftUI

struct VerseTranslation: View {
    let verse: Verse
    /// Compact previews use the regular body size instead of the reader's size preference.
    var compact = false
    @AppStorage("translationFontSize") private var translationFontSize: Double = 18
    @AppStorage("useSerifTranslationFont") private var useSerifTranslationFont = true

    var body: some View {
        Text("\(verse.verseIndex) • \(verse.translation)")
            .font(font)
            .lineSpacing(3)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.leading)
            .lineLimit(nil)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var font: Font {
        let design: Font.Design = useSerifTranslationFont ? .serif : .default
        return compact ? .system(.body, design: design) : .system(size: translationFontSize, design: design)
    }
}
