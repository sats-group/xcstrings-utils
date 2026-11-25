import Foundation

public enum CatalogFinder {
    static let skippedDirectories: Set<String> = [".build", "DerivedData", "Pods", "Carthage", "node_modules"]
    static let skippedBundleExtensions: Set<String> = ["xcodeproj", "xcworkspace"]

    /// Recursively finds all `.xcstrings` files under `root`, sorted by path.
    public static func findCatalogs(in root: URL) -> [URL] {
        guard let enumerator = FileManager.default.enumerator(
            at: root,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles],
        ) else { return [] }

        var results: [URL] = []
        for case let url as URL in enumerator {
            let isDirectory = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            if isDirectory {
                if skippedDirectories.contains(url.lastPathComponent)
                    || skippedBundleExtensions.contains(url.pathExtension)
                {
                    enumerator.skipDescendants()
                }
                continue
            }
            if url.pathExtension == "xcstrings" {
                results.append(url)
            }
        }
        return results.sorted { $0.path < $1.path }
    }

    /// Path of `url` relative to `root`, falling back to the full path.
    public static func relativePath(of url: URL, to root: URL) -> String {
        let rootPath = root.standardizedFileURL.resolvingSymlinksInPath().path
        let path = url.standardizedFileURL.resolvingSymlinksInPath().path
        let prefix = rootPath.hasSuffix("/") ? rootPath : rootPath + "/"
        return path.hasPrefix(prefix) ? String(path.dropFirst(prefix.count)) : path
    }
}
