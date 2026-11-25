import ArgumentParser
import Foundation

struct ScanOptions: ParsableArguments {
    @Argument(help: "Folder to scan (defaults to the current folder).")
    var path: String = FileManager.default.currentDirectoryPath

    @Flag(help: "Disable colored output. Color is also off when output is not a terminal or NO_COLOR is set.")
    var noColor = false

    var root: URL {
        URL(fileURLWithPath: path, isDirectory: true)
    }

    var useColor: Bool {
        !noColor
            && isatty(STDOUT_FILENO) != 0
            && ProcessInfo.processInfo.environment["NO_COLOR"] == nil
    }
}

func printError(_ message: String) {
    FileHandle.standardError.write(Data("\(message)\n".utf8))
}
