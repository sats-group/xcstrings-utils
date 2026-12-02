# xcstring-utils

A command-line tool for working with Xcode String Catalogs (`.xcstrings`) across a whole folder tree. It finds every catalog under a folder, reports how much of each is translated, and can clean out stale strings.

## Requirements

- macOS 13 or later
- Swift 6 toolchain (Xcode 16 or later)

## Installation

Build from source and install to `/usr/local/bin`:

```bash
git clone https://github.com/sats-group/xcstrings-utils.git
cd xcstrings-utils
make install
```

Use `PREFIX` to install somewhere else (for example `make install PREFIX=~/.local`), and `make uninstall` with the same `PREFIX` to remove it. If `/usr/local/bin` isn't writable, run `sudo make install`.

You can also run it without installing:

```bash
swift run xcstring-utils status path/to/project
```

## Usage

```
xcstring-utils [status | remove-stale] [<path>] [--no-color]
```

`<path>` is the folder to scan and defaults to the current folder. The search is recursive and skips hidden folders, `.build`, `DerivedData`, `Pods`, `Carthage`, `node_modules`, and the insides of `.xcodeproj` / `.xcworkspace` bundles.

### `status` (default)

Reports translation progress and stale strings for every catalog found:

```bash
xcstring-utils status ~/Code/MyApp
```

```
App/Localizable.xcstrings ............ 100%

Widgets/Localizable.xcstrings ........ 83%
 - 12 strings in total
 - Danish: 100%
 - Norwegian Bokmål: 66% - 4 strings to translate
 - 2 stale strings!

2 catalogs found.
```

Each catalog gets one summary line; details are shown only when something needs attention. Notes on how numbers are counted:

- The overall percentage counts (string, language) pairs that are translated, across all non-source languages in the catalog.
- Stale strings and strings marked *Don't translate* (`shouldTranslate: false`) are not counted as needing translation.
- A string counts as translated in a language only when every variation (plurals, device variants, substitutions) is in the `translated` state.
- Percentages are rounded down, so a catalog that is not fully done never shows 100%.

### `remove-stale`

Removes every string whose extraction state is `stale` from each catalog that has any:

```bash
xcstring-utils remove-stale ~/Code/MyApp
```

```
Widgets/Localizable.xcstrings .... removed 2 stale strings
 - "Old onboarding title"
 - "Tap to continue"

Removed 2 stale strings from 1 of 2 catalogs.
```

Use `--dry-run` to see what would be removed without changing any files.

Catalogs are rewritten in Xcode's own JSON format (2-space indent, `"key" : value`, sorted keys, trailing newline), and fields the tool doesn't know about are kept, so the resulting diff contains only the removed entries. Files with nothing stale are left untouched.

### Options

| Option | Description |
| --- | --- |
| `--no-color` | Disable colored output. Color is also off when output isn't a terminal or when `NO_COLOR` is set. |
| `--dry-run` | (`remove-stale` only) Show what would be removed without writing. |
| `-h`, `--help` | Show help for the tool or a subcommand. |

### Exit status

Both commands exit with a non-zero status if any catalog fails to parse; the error is printed to standard error and the remaining catalogs are still processed.

## Library

The logic lives in the `XcstringUtilsCore` library product, which you can use from your own Swift code:

```swift
import XcstringUtilsCore

let root = URL(fileURLWithPath: "path/to/project")
for url in CatalogFinder.findCatalogs(in: root) {
    let report = CatalogReport(catalog: try StringCatalog.load(from: url))
    print(url.lastPathComponent, report.translatedPercentage ?? 100, report.staleCount)
}
```

## Development

```bash
swift build
```

```bash
swift test
```

Sources are split into `Sources/XcstringUtilsCore` (catalog model, discovery, reporting, stale removal) and `Sources/xcstring-utils` (the command-line interface, built on [swift-argument-parser](https://github.com/apple/swift-argument-parser)).
