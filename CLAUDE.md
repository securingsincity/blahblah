# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

A macOS SwiftUI application using SwiftData for persistence. Built with Xcode.

## Commands

```sh
# Build
xcodebuild build -scheme blahblah -destination 'platform=macOS'

# Run all tests
xcodebuild test -scheme blahblah -destination 'platform=macOS'

# Run a single test class
xcodebuild test -scheme blahblah -destination 'platform=macOS' -only-testing:blahblahTests/blahblahTests

# Run UI tests only
xcodebuild test -scheme blahblah -destination 'platform=macOS' -only-testing:blahblahUITests
```

## Architecture

- **blahblahApp.swift** — App entry point. Configures the SwiftData `ModelContainer` with `Item` and attaches it to the window.
- **Item.swift** — The only `@Model` class. Add new data models here or alongside it.
- **ContentView.swift** — Root view. Uses `NavigationSplitView` (sidebar + detail), `@Query` to fetch items, and `@Environment(\.modelContext)` to insert/delete.

SwiftData is injected at the app level via `.modelContainer(for:)` and accessed in views via `@Environment(\.modelContext)`. New persistent models must be registered in the `ModelContainer` initializer in `blahblahApp.swift`.
