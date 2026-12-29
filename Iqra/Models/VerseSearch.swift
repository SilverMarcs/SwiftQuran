import Foundation
import SQLite

actor VerseSearch {
    nonisolated enum Language: String {
        case english = "English"
        case arabic = "ArabicAmiri"

        init(query: String) {
            self = query.unicodeScalars.contains { (0x0600...0x06FF).contains($0.value) } ? .arabic : .english
        }
    }

    nonisolated struct Match: Identifiable, Hashable {
        let id: Int
        let surahNumber: Int
        let verseNumber: Int
        let text: String
        let matchedWords: Range<Int>
    }

    private struct Entry {
        let id: Int
        let surahNumber: Int
        let verseNumber: Int
        let text: String
        let key: String
    }

    private let databaseURL: URL
    private var entries: [Language: [Entry]] = [:]

    init(databaseURL: URL) {
        self.databaseURL = databaseURL
    }

    nonisolated static func normalized(_ text: String) -> String {
        var result = ""
        for scalar in text.lowercased().unicodeScalars {
            switch scalar {
            case "ـ", "\u{064B}"..."\u{065F}", "\u{0670}", "\u{06D6}"..."\u{06ED}":
                continue
            case "أ", "إ", "آ", "ٱ":
                result.append("ا")
            default:
                result.unicodeScalars.append(scalar)
            }
        }
        // A Quranic pause mark can occupy a whole word between two spaces.
        return result.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            .replacingOccurrences(of: "صلوة", with: "صلاة")
    }

    func matches(for query: String) throws -> [Match] {
        let language = Language(query: query)
        if entries[language] == nil {
            entries[language] = try loadEntries(language: language)
        }

        let wordCount = 1 + query.unicodeScalars.count { $0 == " " }
        var matches: [Match] = []
        for entry in entries[language] ?? [] {
            try Task.checkCancellation()
            guard let range = entry.key.range(of: query, options: .literal) else { continue }

            // Word positions survive removing vowel marks and tatweel from the search key.
            let first = entry.key[..<range.lowerBound].unicodeScalars.count { $0 == " " }
            matches.append(Match(
                id: entry.id, surahNumber: entry.surahNumber, verseNumber: entry.verseNumber,
                text: entry.text, matchedWords: first..<(first + wordCount)
            ))
        }
        return matches
    }

    private func loadEntries(language: Language) throws -> [Entry] {
        let database = try Connection(databaseURL.path, readonly: true)
        let sql = """
            SELECT CAST(i.ayatID AS INTEGER), CAST(i.surahID AS INTEGER),
                   CAST(i.surahAyatID AS INTEGER), v.ayatText
            FROM IndexAyat i JOIN \(language.rawValue) v ON v.ayatID = i.ayatID
            ORDER BY 1
            """
        return try database.prepare(sql).compactMap { row in
            guard let id = row[0] as? Int64, let surah = row[1] as? Int64,
                  let verse = row[2] as? Int64, let text = row[3] as? String else { return nil }
            let original = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return Entry(
                id: Int(id), surahNumber: Int(surah), verseNumber: Int(verse),
                text: original, key: language == .arabic ? Self.normalized(original) : original.lowercased()
            )
        }
    }
}
