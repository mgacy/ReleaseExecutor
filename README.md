# ReleaseExecutor

ReleaseExecutor is a Swift package that provides functionality to download, cache, and execute specific versions of command-line tools. It manages the caching of downloaded executables to optimize performance and reduce redundant network requests.

## Features

- **Version Management**: Specify exact versions or use the latest available version.
- **Caching**: Automatically caches downloaded executables for faster subsequent access.
- **Extensible**: Easily add support for new release providers.

## Installation

Add `ReleaseExecutor` to your Swift package by including it in your `Package.swift` file:

```swift
.package(url: "https://github.com/mgacy/ReleaseExecutor.git", from: "0.1.0")
```

Then, add the product to any targets that need access to the library:

```swift
.product(name: "ReleaseExecutor", package: "ReleaseExecutor")
```

## Usage

Here's a simple example of how to use ReleaseExecutor:

```swift
import ReleaseExecutor

let entryPoint = EntryPoint.gitHub(
    owner: "mgacy",
    repo: "TurndownCLI",
    executableName: "turndown-cli",
    version: .latest,
    cacheDirectory: AbsolutePath("/path/to/cache"),
    executor: .live
)

try await entryPoint.run(arguments: ["--help"], directory: AbsolutePath("/path/to/working/directory"))
```

## Acknowledgements

This project was heavily inspired by [SwiftyTailwind](https://github.com/tuist/SwiftyTailwind).

## License

ReleaseExecutor is released under the MIT License. See [LICENSE](LICENSE) for details.
