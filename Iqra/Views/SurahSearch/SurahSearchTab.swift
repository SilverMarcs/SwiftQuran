import SwiftUI

struct SurahSearchTab: View {
    @Environment(QuranDataManager.self) private var dataManager
    @State private var searchText = ""

    private func matchingSurahs(_ term: String) -> [Surah] {
        if term.isEmpty { return dataManager.surahs }
        return dataManager.surahs.filter { surah in
            // Most translated titles start with "The". Match it only as part of a longer title.
            let skipArticle = surah.translation.hasPrefix("The ") && !term.hasPrefix("the ")
            let title = surah.translation.dropFirst(skipArticle ? 4 : 0)
            return surah.transliteration.localizedCaseInsensitiveContains(term) ||
                title.localizedCaseInsensitiveContains(term) ||
                VerseSearch.normalized(surah.name).contains(term) ||
                String(surah.id).contains(term)
        }
    }

    var body: some View {
        let query = VerseSearch.normalized(searchText)
        SearchResults(query: query, surahs: matchingSurahs(query))
            .id(query)
            .navigationDestination(for: VerseSearch.Match.self) { match in
                if let surah = dataManager.surah(id: match.surahNumber) {
                    SurahDetailView(
                        surah: surah, dataManager: dataManager,
                        initialVerseNumberToScrollTo: match.verseNumber
                    )
                }
            }
            .searchable(text: $searchText, prompt: "Search surahs and verses")
            .searchPresentationToolbarBehavior(.avoidHidingContent)
            .navigationTitle("Search")
            .toolbarTitleDisplayMode(.inlineLarge)
    }
}

private struct SearchResults: View {
    private static let pageSize = 30

    @Environment(QuranDataManager.self) private var dataManager
    @State private var matches: [VerseSearch.Match]?
    @State private var searchFailed = false
    @State private var visibleCount = pageSize

    let query: String
    let surahs: [Surah]

    private var searchesVerses: Bool {
        query.count >= 2 && query.contains(where: \.isLetter)
    }

    var body: some View {
        let arabic = VerseSearch.Language(query: query) == .arabic
        List {
            if !surahs.isEmpty {
                Section {
                    ForEach(surahs) { surah in
                        NavigationLink(value: surah) {
                            SurahRow(surah: surah)
                        }
                    }
                } header: {
                    if !query.isEmpty { Text("Surahs") }
                }
            }

            if searchesVerses {
                if searchFailed {
                    Text("Couldn’t search verses.")
                } else if matches == nil {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                } else if let matches, !matches.isEmpty {
                    Section("Verses (\(matches.count))") {
                        ForEach(matches.prefix(visibleCount)) { match in
                            if let surah = dataManager.surah(id: match.surahNumber) {
                                NavigationLink(value: match) {
                                    VerseSearchRow(match: match, surah: surah, arabic: arabic)
                                }
                            }
                        }
                        if matches.count > visibleCount {
                            Button("Show More") { visibleCount += Self.pageSize }
                        }
                    }
                }
            }
        }
        .contentMargins(.top, 10)
        .scrollDismissesKeyboard(.immediately)
        .overlay {
            if surahs.isEmpty && (!searchesVerses || matches?.isEmpty == true) {
                ContentUnavailableView.search(text: query)
            }
        }
        .task {
            guard searchesVerses, matches == nil else { return }
            do {
                try await Task.sleep(for: .milliseconds(150))
                matches = try await dataManager.verseSearch.matches(for: query)
            } catch {
                if !Task.isCancelled { searchFailed = true }
            }
        }
    }
}

private struct VerseSearchRow: View {
    @Environment(\.showEnglishTranslation) private var showEnglishTranslation
    @AppStorage("useSerifTranslationFont") private var useSerifTranslationFont = true

    let match: VerseSearch.Match
    let surah: Surah
    let arabic: Bool

    var body: some View {
        let showExcerpt = arabic || showEnglishTranslation
        VStack(alignment: .leading, spacing: 6) {
            Text("\(surah.transliteration) \(surah.id):\(match.verseNumber)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(showExcerpt ? .secondary : .primary)
            if showExcerpt {
                Text(excerpt)
                    .font(arabic ? .title3 : .body)
                    .fontDesign(!arabic && useSerifTranslationFont ? .serif : .default)
                    .lineLimit(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .environment(\.layoutDirection, arabic ? .rightToLeft : .leftToRight)
            }
        }
        .padding(.vertical, 4)
    }

    private var excerpt: AttributedString {
        let text = match.text
        let words = text.split(whereSeparator: \.isWhitespace).filter {
            !arabic || !VerseSearch.normalized(String($0)).isEmpty
        }
        let range = match.matchedWords
        guard range.upperBound <= words.count else { return AttributedString(text) }

        // Slice the original so pause marks between matched words remain visible.
        let start = max(0, range.lowerBound - 5)
        let lower = words[range.lowerBound].startIndex
        let upper = words[range.upperBound - 1].endIndex
        var excerpt = AttributedString(start > 0 ? "… " : "")
        excerpt += AttributedString(text[words[start].startIndex..<lower])
        var hit = AttributedString(text[lower..<upper])
        hit.inlinePresentationIntent = .stronglyEmphasized
        hit.foregroundColor = .accentColor
        excerpt += hit
        excerpt += AttributedString(text[upper...])
        return excerpt
    }
}

#Preview {
    SurahSearchTab()
        .environment(QuranDataManager())
        .environment(ReadingProgressManager())
}
