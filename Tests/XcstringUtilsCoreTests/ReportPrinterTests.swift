import Foundation
import Testing
@testable import XcstringUtilsCore

private func format(_ json: String, path: String = "A.xcstrings") throws -> String {
    let report = try CatalogReport(catalog: StringCatalog.decode(Data(json.utf8)))
    return ReportPrinter.format(path: path, report: report, width: 20, useColor: false)
}

@Test func completeCatalogIsSingleLine() throws {
    let out = try format("""
    { "sourceLanguage": "en", "strings": { "a": { "localizations": {
      "da": { "stringUnit": { "state": "translated", "value": "A" } }
    } } } }
    """)
    #expect(out == "A.xcstrings ......... 100%")
}

@Test func incompleteCatalogShowsLanguageDetails() throws {
    let out = try format("""
    { "sourceLanguage": "en", "strings": {
      "a": { "localizations": {
        "da": { "stringUnit": { "state": "translated", "value": "A" } },
        "fi": { "stringUnit": { "state": "translated", "value": "A" } }
      } },
      "b": { "localizations": {
        "fi": { "stringUnit": { "state": "translated", "value": "B" } }
      } }
    } }
    """)
    #expect(out == """
    A.xcstrings ......... 75%
     - 2 strings in total
     - Danish: 50% - 1 string to translate
     - Finnish: 100%
    """)
}

@Test func staleStringsAreReported() throws {
    let out = try format("""
    { "sourceLanguage": "en", "strings": {
      "a": { "localizations": { "da": { "stringUnit": { "state": "translated", "value": "A" } } } },
      "x": { "extractionState": "stale" },
      "y": { "extractionState": "stale" }
    } }
    """)
    #expect(out == """
    A.xcstrings ......... 100%
     - 2 stale strings!
    """)
}

@Test func percentRoundsDown() {
    #expect(ReportPrinter.formatPercent(99.6) == "99%")
    #expect(ReportPrinter.formatPercent(100) == "100%")
}

@Test func colorWrapsSummaryLine() throws {
    let report = try CatalogReport(catalog: StringCatalog.decode(Data("""
    { "sourceLanguage": "en", "strings": { "x": { "extractionState": "stale" } } }
    """.utf8)))
    let out = ReportPrinter.format(path: "A", report: report, width: 5, useColor: true)
    #expect(out.hasPrefix("\u{1B}[33m"))
}
