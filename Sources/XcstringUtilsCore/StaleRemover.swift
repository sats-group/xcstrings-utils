import Foundation

public enum StaleRemover {
    public enum Error: Swift.Error, LocalizedError {
        case notACatalog

        public var errorDescription: String? {
            switch self {
            case .notACatalog: "Not a string catalog (expected a JSON object with a \"strings\" object)."
            }
        }
    }

    /// Removes every entry whose `extractionState` is `stale`.
    ///
    /// Works on the raw JSON so fields not modeled by `StringCatalog` are preserved, and writes it
    /// back in Xcode's own format (2-space indent, `"key" : value`, sorted keys, trailing newline).
    /// Returns the input unchanged when nothing is stale.
    public static func removeStale(from data: Data) throws -> (data: Data, removedKeys: [String]) {
        guard var root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              var strings = root["strings"] as? [String: Any]
        else { throw Error.notACatalog }

        let staleKeys = strings.compactMap { key, value in
            (value as? [String: Any])?["extractionState"] as? String == "stale" ? key : nil
        }.sorted()

        guard !staleKeys.isEmpty else { return (data, []) }

        for key in staleKeys {
            strings.removeValue(forKey: key)
        }
        root["strings"] = strings

        var output = try JSONSerialization.data(
            withJSONObject: root,
            options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes],
        )
        output.append(contentsOf: Array("\n".utf8))
        return (output, staleKeys)
    }

    /// Removes stale entries from the file at `url`, writing only when something changed.
    /// - Returns: the removed keys, sorted.
    @discardableResult
    public static func removeStale(at url: URL, dryRun: Bool) throws -> [String] {
        let (data, removed) = try removeStale(from: Data(contentsOf: url))
        if !removed.isEmpty, !dryRun {
            try data.write(to: url, options: .atomic)
        }
        return removed
    }
}
