//
//  EntryPoint.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 3/6/24.
//

import AsyncHTTPClient
import Foundation
import Logging
import TSCBasic


/// Coordinates the full workflow: version resolution, cache checking, downloading, and execution.
///
/// Cache follows the pattern: `cacheDirectory/executableName/version/assetName`
public struct EntryPoint {
    let releaseProvider: any ReleaseProvider
    let download: (URL, AbsolutePath) async throws -> Void
    let executor: Executor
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
    public init<T: ReleaseProvider>(
        releaseProvider: T,
        executor: Executor,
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
    public func run(arguments: [String], directory workingDirectory: AbsolutePath) async throws {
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

public extension EntryPoint {
    /// Creates a new `EntryPoint` instance for a GitHub repository.
    ///
    /// - Parameters:
    ///   - owner: The repository owner.
    ///   - repo: The repository name.
    ///   - executableName: The name of the executable to run.
    ///   - version: The version of the executable to run.
    /// - Returns: A configured `EntryPoint` instance.
    static func gitHub(
        owner: String,
        repo: String,
        executableName: String,
        cacheDirectory: AbsolutePath,
        version: ReleaseVersion = .latest
    ) -> Self {
        .init(
            releaseProvider: GitHub(owner: owner, repo: repo, client: .live()),
            executor: .live,
            executableName: executableName,
            version: version,
            cacheDirectory: cacheDirectory,
            download: { url, path in
                // TODO:
                let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)

                var clientRequest = try HTTPClient.Request(url: url, method: .GET)
                clientRequest.headers.add([.userAgent()])

                let delegate = try FileDownloadDelegate(path: path.pathString, reportProgress: { progress in
                    if let totalBytes = progress.totalBytes {
                        print("Total bytes: \(totalBytes)")
                    }
                })

                do {
                    try await withCheckedThrowingContinuation { continuation in
                        httpClient.execute(request: clientRequest, delegate: delegate).futureResult
                            .whenComplete { result in
                                switch result {
                                case .success:
                                    continuation.resume()
                                case .failure(let error):
                                    continuation.resume(throwing: error)
                                }
                            }
                    }
                } catch {
                    try await httpClient.shutdown()
                    throw error
                }
                try await httpClient.shutdown()
            },
            fileSystem: localFileSystem,
            logger: Logger.entryPoint
        )
    }
}
