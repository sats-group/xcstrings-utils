import Foundation
import Testing
@testable import XcstringUtilsCore

/// Formatted the way Xcode writes catalogs.
private let catalogWithStale = """
{
  "sourceLanguage" : "en",
  "strings" : {
    "Keep me" : {
      "comment" : "Still used",
      "localizations" : {
        "nb" : {
          "stringUnit" : {
            "state" : "translated",
            "value" : "Behold meg"
          }
        }
      }
    },
    "Old one" : {
      "extractionState" : "stale"
    },
    "Old two" : {
      "comment" : "Gone",
      "extractionState" : "stale"
    }
  },
  "version" : "1.0"
}

"""

@Test func removesOnlyStaleEntriesAndKeepsFormat() throws {
    let (data, removed) = try StaleRemover.removeStale(from: Data(catalogWithStale.utf8))
    #expect(removed == ["Old one", "Old two"])
    #expect(String(bytes: data, encoding: .utf8) == """
    {
      "sourceLanguage" : "en",
      "strings" : {
        "Keep me" : {
          "comment" : "Still used",
          "localizations" : {
            "nb" : {
              "stringUnit" : {
                "state" : "translated",
                "value" : "Behold meg"
              }
            }
          }
        }
      },
      "version" : "1.0"
    }

    """)
}

@Test func leavesCatalogWithoutStaleUntouched() throws {
    let input = Data(#"{"sourceLanguage":"en","strings":{"a":{}}}"#.utf8)
    let (data, removed) = try StaleRemover.removeStale(from: input)
    #expect(removed.isEmpty)
    #expect(data == input)
}

@Test func rejectsNonCatalogJSON() {
    #expect(throws: StaleRemover.Error.self) {
        try StaleRemover.removeStale(from: Data("[1, 2]".utf8))
    }
}
