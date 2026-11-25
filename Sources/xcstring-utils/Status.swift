import ArgumentParser
import Foundation
import XcstringUtilsCore

struct Status: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Report stale and translated strings for every .xcstrings file (default).",
    )

    @OptionGroup var options: ScanOptions

    func run() throws {
        let root = options.root
        let catalogs = CatalogFinder.findCatalogs(in: root)

        guard !catalogs.isEmpty else {
            print("No .xcstrings files found.")
            return
        }

        let useColor = options.useColor
        let paths = catalogs.map { CatalogFinder.relativePath(of: $0, to: root) }
        let width = (paths.map(\.count).max() ?? 0) + 4

        var failures = 0
        var blocks: [String] = []
        for (url, relative) in zip(catalogs, paths) {
            do {
                let report = try CatalogReport(catalog: StringCatalog.load(from: url))
                blocks.append(ReportPrinter.format(path: relative, report: report, width: width, useColor: useColor))
            } catch {
                failures += 1
                printError("\(relative): error: \(error.localizedDescription)")
            }
        }

        if !blocks.isEmpty {
            print(blocks.joined(separator: "\n\n") + "\n")
        }
        let count = catalogs.count
        print("\(count) catalog\(count == 1 ? "" : "s") found\(failures > 0 ? ", \(failures) failed to parse" : "").")
        if failures > 0 {
            throw ExitCode.failure
        }
    }
}
