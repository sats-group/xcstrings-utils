import Foundation

public struct LanguageProgress: Sendable, Equatable {
    public var code: String
    public var translated: Int
    public var expected: Int

    public var missing: Int {
        expected - translated
    }

    public var isComplete: Bool {
        translated >= expected
    }

    public var percentage: Double {
        expected == 0 ? 100 : Double(translated) / Double(expected) * 100
    }
}

public struct CatalogReport: Sendable, Equatable {
    public var totalKeys: Int
    public var staleCount: Int
    /// Strings that are not stale and not marked `shouldTranslate: false`.
    public var translatableCount: Int
    /// Non-source languages found in the catalog, sorted.
    public var targetLanguages: [String]
    /// Progress per target language, sorted by language code.
    public var perLanguage: [LanguageProgress]
    /// (string, language) pairs that are fully translated.
    public var translatedUnits: Int
    /// (string, language) pairs that should be translated.
    public var expectedUnits: Int

    /// Percentage 0...100, or nil when there is nothing to translate.
    public var translatedPercentage: Double? {
        expectedUnits == 0 ? nil : Double(translatedUnits) / Double(expectedUnits) * 100
    }

    public var isFullyTranslated: Bool {
        translatedUnits >= expectedUnits
    }

    /// No stale strings and nothing left to translate.
    public var isComplete: Bool {
        staleCount == 0 && isFullyTranslated
    }

    public init(catalog: StringCatalog) {
        let entries = catalog.strings.values
        self.totalKeys = entries.count
        self.staleCount = entries.filter { $0.extractionState == "stale" }.count

        var languages = Set<String>()
        for entry in entries {
            languages.formUnion((entry.localizations ?? [:]).keys)
        }
        languages.remove(catalog.sourceLanguage)
        self.targetLanguages = languages.sorted()

        let translatable = entries.filter { $0.extractionState != "stale" && $0.shouldTranslate != false }
        self.translatableCount = translatable.count

        self.perLanguage = targetLanguages.map { language in
            let translated = translatable.filter { entry in
                guard let loc = entry.localizations?[language] else { return false }
                let states = loc.allStates
                return !states.isEmpty && states.allSatisfy { $0 == "translated" }
            }.count
            return LanguageProgress(code: language, translated: translated, expected: translatable.count)
        }

        self.expectedUnits = perLanguage.reduce(0) { $0 + $1.expected }
        self.translatedUnits = perLanguage.reduce(0) { $0 + $1.translated }
    }
}
