# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

ReleaseExecutor is a Swift library for downloading and executing platform-specific binary releases from GitHub. It abstracts the complexity of detecting the current platform, fetching the appropriate release asset, downloading binaries, and managing executables.

## Key Commands

### Building
```bash
swift build
```

### Running Tests
```bash
# Run all tests
swift test

# Run specific test
swift test --filter ReleaseExecutorTests.testDownloadLatestExecutable
```

## Architecture

### Core Protocols

**ReleaseProvider** (`ReleaseProvider.swift`): Protocol that defines how to fetch release information from a source. Implementations must provide:
- `latest()` - Returns the latest release version string
- `asset(_ platform: Platform, version: ReleaseVersion)` - Returns a `ReleaseAsset` for a specific platform and version

**GitHub** (`ReleaseProviders/GitHub.swift`): The primary `ReleaseProvider` implementation that fetches releases from GitHub repositories via the GitHub API. Uses `GitHubClient` for API interactions.

### Platform Detection

**PlatformDetector** (`PlatformDetector.swift`): Determines the current OS (macOS/Linux/Windows) and CPU architecture (arm64/x86_64/armv7) by using compile-time flags and `uname -m` command execution.

### Downloading & Execution

**ReleaseDownloader** (`ReleaseDownloader.swift`): Manages the download of release binaries. Downloads to temporary directories organized by executable name and version. Uses AsyncHTTPClient for HTTP operations.

**EntryPoint** (`EntryPoint.swift`): Generic type that coordinates the full workflow: platform detection → version resolution → asset selection → downloading → execution. Currently has two variants (`EntryPoint` and `EntryPoint2`) as the API is being refined.

### Networking

**GitHubClient** (`ReleaseProviders/GitHubClient.swift`): Handles GitHub API requests with proper User-Agent headers. Uses dependency injection pattern with closures for testability.

**Networking** (`Networking.swift`): Generic HTTP client wrapper around AsyncHTTPClient that handles JSON decoding and error handling.

### Key Models

- **ReleaseVersion** (`Models/ReleaseVersion.swift`): `.latest` or `.exact(String)`
- **Platform** (`Models/Platform.swift`): Combines OS and CPU architecture
- **ReleaseAsset** (`Models/ReleaseAsset.swift`): Represents a downloadable release with version, name, and URL
- **GitHubRelease** (`ReleaseProviders/GitHubModels.swift`): GitHub API response models

## Testing Strategy

Tests use a mock-based approach with protocol conformance. Key test helpers:
- `Tests/ReleaseExecutorTests/Helpers/Mock.swift` - Contains mock GitHub API responses
- Extension files in `Tests/ReleaseExecutorTests/Helpers/Extensions/` provide mock implementations for protocols

Tests are integration-style and actually download executables from GitHub. For faster tests or offline development, inject mock implementations of `ReleaseProvider` and other protocols.

## Dependencies

- **swift-tools-support-core**: Provides `AbsolutePath`, file system utilities (`localFileSystem`), and `Process` execution
- **swift-log**: Logging framework
- **async-http-client**: Async HTTP client built on SwiftNIO

