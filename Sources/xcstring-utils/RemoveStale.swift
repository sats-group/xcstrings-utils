import ArgumentParser
import Foundation
import XcstringUtilsCore

struct RemoveStale: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Remove stale strings from every .xcstrings file that has them.",
    )

    @OptionGroup var options: ScanOptions

    @Flag(help: "Show what would be removed without changing any files.")
    var dryRun = false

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
        let verb = dryRun ? "would remove" : "removed"

        var failures = 0
        var changedFiles = 0
        var removedTotal = 0
        var blocks: [String] = []

        for (url, relative) in zip(catalogs, paths) {
            do {
                let removed = try StaleRemover.removeStale(at: url, dryRun: dryRun)
                guard !removed.isEmpty else { continue }
                changedFiles += 1
                removedTotal += removed.count

                let dots = String(repeating: ".", count: max(3, width - relative.count))
                let header = "\(relative) \(dots) \(verb) \(removed.count) stale \(plural(removed.count))"
                let keys = removed.map { " - \"\($0)\"" }
                blocks.append(([ANSI.yellow(header, enabled: useColor)] + keys).joined(separator: "\n"))
            } catch {
                failures += 1
                printError("\(relative): error: \(error.localizedDescription)")
            }
        }

        if dryRun {
            print("Dry run: no files were changed.\n")
        }
        if !blocks.isEmpty {
            print(blocks.joined(separator: "\n\n") + "\n")
        }

        let count = catalogs.count
        let catalogsNoun = "catalog\(count == 1 ? "" : "s")"
        if removedTotal == 0 {
            print(ANSI.green("No stale strings found in \(count) \(catalogsNoun).", enabled: useColor))
        } else {
            let lead = dryRun ? "Would remove" : "Removed"
            print("\(lead) \(removedTotal) stale \(plural(removedTotal)) from \(changedFiles) of \(count) \(catalogsNoun).")
        }
        if failures > 0 {
            print("\(failures) \(failures == 1 ? "catalog" : "catalogs") failed to parse.")
            throw ExitCode.failure
        }
    }

    private func plural(_ n: Int) -> String {
        n == 1 ? "string" : "strings"
    }
}
