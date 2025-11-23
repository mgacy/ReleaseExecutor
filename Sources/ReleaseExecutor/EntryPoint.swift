//
//  EntryPoint.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 3/6/24.
//

import Foundation
import Logging
import TSCBasic


/// Coordinates the full workflow: version resolution, cache checking, downloading, and execution.
struct EntryPoint {
    let releaseProvider: any ReleaseProvider
    let download: (URL, AbsolutePath) async throws -> Void
    let executor: Executing
    let executableName: String
    let version: ReleaseVersion
    let cacheDirectory: AbsolutePath
    let fileSystem: FileSystem
    let logger: Logger
    let cacheManager: CacheManager

    /// Creates a new EntryPoint.
    ///
    /// - Parameters:
    ///   - releaseProvider: Provides release information (e.g., GitHub, Chrome for Testing).
    ///   - executor: Executes the downloaded binary.
    ///   - executableName: Name for cache isolation (e.g., "turndown", "chrome", "chromedriver").
    ///   - version: Which version to run (`.latest` or `.exact("1.0.0")`).
    ///   - cacheDirectory: Where to cache downloaded binaries.
    ///   - download: Closure that downloads from URL to path.
    ///   - fileSystem: File system abstraction for testing.
    ///   - logger: Logger for structured logging.
    init<T: ReleaseProvider>(
        releaseProvider: T,
        executor: Executing,
        executableName: String,
        version: ReleaseVersion,
        cacheDirectory: AbsolutePath,
        download: @escaping (URL, AbsolutePath) async throws -> Void,
        fileSystem: FileSystem,
        logger: Logger
    ) {
        self.releaseProvider = releaseProvider
        self.download = download
        self.executor = executor
        self.executableName = executableName
        self.version = version
        self.cacheDirectory = cacheDirectory
        self.fileSystem = fileSystem
        self.logger = logger
        self.cacheManager = CacheManager(fileSystem: fileSystem, logger: logger)
    }

    /// Runs the executable with the given arguments.
    ///
    /// - Parameters:
    ///   - arguments: Command-line arguments to pass to the executable.
    ///   - workingDirectory: Directory where the executable should run.
    func run(arguments: [String], directory workingDirectory: AbsolutePath) async throws {
        let platform = try PlatformDetector.live.current()

        // Get the desired version; if it is `.latest`, we need to see what that version is
        let versionString: String
        switch version {
        case .latest:
            // versionString = try await releaseProvider.latest(platform)
            versionString = try await releaseProvider.latest()
        case .exact(let string):
            versionString = string
        }

        logger.info("Version: \(versionString)")

        // Check if we have already downloaded the executable
        let cacheDir = cacheDirectory.appending(components: [executableName, versionString])
        let cachedExecutablePath = cacheManager.findExecutable(in: cacheDir)

        // Download if not cached
        let executablePath: AbsolutePath
        if let cached = cachedExecutablePath {
            executablePath = cached
        } else {
            logger.info("Downloading executable...")
            // Get asset information from release provider
            let asset = try await releaseProvider.asset(platform, version: version)
            logger.debug("Asset: \(asset.name) from version \(asset.version)")

            // Construct cache path
            let cachePath = cacheDir.appending(component: asset.name)
            logger.debug("Will download to: \(cachePath.pathString)")

            // Create parent directory if needed
            if !fileSystem.exists(cacheDir) {
                logger.debug("Creating cache directory: \(cacheDir.pathString)")
                try fileSystem.createDirectory(cacheDir, recursive: true)
            }

            // Download the binary
            logger.info("Downloading from \(asset.url)...")
            try await download(asset.url, cachePath)

            // Set executable permissions
            logger.debug("Setting executable permissions...")
            try fileSystem.chmod(.executable, path: cachePath)

            executablePath = cachePath
            logger.info("Download complete: \(executablePath.pathString)")
        }

        // Execute the binary
        logger.debug("Executing: \(executablePath.pathString) with arguments: \(arguments)")
        try await executor.run(executablePath: executablePath, directory: workingDirectory, arguments: arguments)
        logger.debug("Execution complete")
    }
}
