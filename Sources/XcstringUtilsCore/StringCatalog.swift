import Foundation

/// Decodable model of an Xcode String Catalog (`.xcstrings`) file.
/// Only the fields needed for reporting are modeled; unknown keys are ignored.
public struct StringCatalog: Decodable, Sendable {
    public var sourceLanguage: String
    public var strings: [String: Entry]

    public struct Entry: Decodable, Sendable {
        public var extractionState: String?
        public var shouldTranslate: Bool?
        public var localizations: [String: Localization]?
    }

    public struct Localization: Decodable, Sendable {
        public var stringUnit: StringUnit?
        /// e.g. `["plural": ["one": ..., "other": ...]]` or `["device": ["iphone": ...]]`
        public var variations: [String: [String: Localization]]?
        public var substitutions: [String: Substitution]?

        /// All string-unit states contained in this localization, including nested ones.
        public var allStates: [String] {
            var states: [String] = []
            if let stringUnit {
                states.append(stringUnit.state)
            }
            for cases in (variations ?? [:]).values {
                for loc in cases.values {
                    states.append(contentsOf: loc.allStates)
                }
            }
            for sub in (substitutions ?? [:]).values {
                for cases in (sub.variations ?? [:]).values {
                    for loc in cases.values {
                        states.append(contentsOf: loc.allStates)
                    }
                }
            }
            return states
        }
    }

    public struct Substitution: Decodable, Sendable {
        public var variations: [String: [String: Localization]]?
    }

    public struct StringUnit: Decodable, Sendable {
        public var state: String
        public var value: String?
    }

    public static func load(from url: URL) throws -> StringCatalog {
        try decode(Data(contentsOf: url))
    }

    public static func decode(_ data: Data) throws -> StringCatalog {
        try JSONDecoder().decode(StringCatalog.self, from: data)
    }
}
