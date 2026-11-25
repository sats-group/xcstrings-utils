import ArgumentParser

@main
struct XcstringUtils: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "xcstring-utils",
        abstract: "Utilities for Xcode String Catalogs (.xcstrings) in a folder tree.",
        subcommands: [Status.self, RemoveStale.self],
        defaultSubcommand: Status.self,
    )
}
