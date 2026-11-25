import Foundation

public enum ANSI {
    public static func green(_ text: String, enabled: Bool) -> String {
        enabled ? "\u{1B}[32m\(text)\u{1B}[0m" : text
    }

    public static func yellow(_ text: String, enabled: Bool) -> String {
        enabled ? "\u{1B}[33m\(text)\u{1B}[0m" : text
    }
}

public enum ReportPrinter {
    /// Formats one catalog: a summary line, plus detail lines only when something needs attention.
    /// - Parameter width: column at which the dot leader ends, so percentages line up.
    public static func format(path: String, report: CatalogReport, width: Int, useColor: Bool) -> String {
        let pct = report.translatedPercentage.map(formatPercent) ?? "n/a"
        let dots = String(repeating: ".", count: max(3, width - path.count))
        let summary = "\(path) \(dots) \(pct)"

        var lines = [
            report.isComplete
                ? ANSI.green(summary, enabled: useColor)
                : ANSI.yellow(summary, enabled: useColor),
        ]

        if !report.isFullyTranslated {
            lines.append(" - \(report.translatableCount) strings in total")
            for language in report.perLanguage {
                let name = languageName(language.code)
                if language.isComplete {
                    lines.append(" - \(name): 100%")
                } else {
                    let noun = language.missing == 1 ? "string" : "strings"
                    let line = " - \(name): \(formatPercent(language.percentage)) - \(language.missing) \(noun) to translate"
                    lines.append(ANSI.yellow(line, enabled: useColor))
                }
            }
        }

        if report.staleCount > 0 {
            let noun = report.staleCount == 1 ? "string" : "strings"
            lines.append(ANSI.yellow(" - \(report.staleCount) stale \(noun)!", enabled: useColor))
        }

        return lines.joined(separator: "\n")
    }

    /// Whole-number percentage, rounded down so anything short of complete never shows as 100%.
    public static func formatPercent(_ value: Double) -> String {
        "\(Int(value.rounded(.down)))%"
    }

    /// English display name for a language code (e.g. `da` → "Danish"), falling back to the code.
    public static func languageName(_ code: String) -> String {
        Locale(identifier: "en").localizedString(forIdentifier: code) ?? code
    }
}
