import Foundation
import Testing
@testable import XcstringUtilsCore

private func report(_ json: String) throws -> CatalogReport {
    try CatalogReport(catalog: StringCatalog.decode(Data(json.utf8)))
}

@Test func countsStaleAndTranslated() throws {
    let content = try report("""
    {
      "sourceLanguage": "en", "version": "1.0",
      "strings": {
        "a": { "localizations": {
          "en": { "stringUnit": { "state": "translated", "value": "A" } },
          "nb": { "stringUnit": { "state": "translated", "value": "A" } },
          "sv": { "stringUnit": { "state": "needs_review", "value": "A" } }
        } },
        "b": { "localizations": {
          "nb": { "stringUnit": { "state": "translated", "value": "B" } }
        } },
        "old": { "extractionState": "stale", "localizations": {
          "nb": { "stringUnit": { "state": "translated", "value": "O" } }
        } },
        "brand": { "shouldTranslate": false }
      }
    }
    """)
    #expect(content.totalKeys == 4)
    #expect(content.staleCount == 1)
    #expect(content.targetLanguages == ["nb", "sv"])
    // a, b × nb, sv = 4 expected; a/nb and b/nb translated.
    #expect(content.expectedUnits == 4)
    #expect(content.translatedUnits == 2)
    #expect(content.translatedPercentage == 50)
    #expect(content.translatableCount == 2)
    #expect(content.perLanguage == [
        LanguageProgress(code: "nb", translated: 2, expected: 2),
        LanguageProgress(code: "sv", translated: 0, expected: 2),
    ])
    #expect(content.perLanguage[1].missing == 2)
    #expect(!content.isComplete)
}

@Test func pluralVariationsRequireAllCasesTranslated() throws {
    let content = try report("""
    {
      "sourceLanguage": "en",
      "strings": {
        "%lld items": { "localizations": {
          "nb": { "variations": { "plural": {
            "one": { "stringUnit": { "state": "translated", "value": "1" } },
            "other": { "stringUnit": { "state": "translated", "value": "n" } }
          } } },
          "sv": { "variations": { "plural": {
            "one": { "stringUnit": { "state": "translated", "value": "1" } },
            "other": { "stringUnit": { "state": "new", "value": "" } }
          } } }
        } }
      }
    }
    """)
    #expect(content.expectedUnits == 2)
    #expect(content.translatedUnits == 1)
}

@Test func noTargetLanguagesIsNotApplicable() throws {
    let content = try report("""
    { "sourceLanguage": "en", "strings": { "a": {} } }
    """)
    #expect(content.translatedPercentage == nil)
}
