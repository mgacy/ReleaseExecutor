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
    let cacheManager: CacheManager
    let executor: Executor
    let executableName: String
    let version: ReleaseVersion
    let logger: Logger
    let download: (URL, AbsolutePath) async throws -> Void

    /// Creates a new EntryPoint.
    ///
    /// - Parameters:
    ///   - releaseProvider: Provides release information (e.g., GitHub, Chrome for Testing).
    ///   - cacheManager: Manages cache operations for downloaded executables.
    ///   - executor: Executes the downloaded binary.
    ///   - executableName: Name for cache isolation (e.g., "turndown", "chrome", "chromedriver").
    ///   - version: Which version to run (`.latest` or `.exact("1.0.0")`).
    ///   - logger: Logger for structured logging.
    ///   - download: Closure that downloads from URL to path.
    init<T: ReleaseProvider>(
        releaseProvider: T,
        cacheManager: CacheManager,
        executor: Executor,
        executableName: String,
        version: ReleaseVersion,
        logger: Logger,
        download: @escaping (URL, AbsolutePath) async throws -> Void,
    ) {
        self.releaseProvider = releaseProvider
        self.cacheManager = cacheManager
        self.executor = executor
        self.executableName = executableName
        self.version = version
        self.logger = logger
        self.download = download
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

        // Download if not cached
        let executablePath: AbsolutePath
        if let cached = cacheManager.findExecutable(name: executableName, version: versionString) {
            executablePath = cached
        } else {
            logger.info("Downloading executable...")
            let asset = try await releaseProvider.asset(platform, version: version)
            logger.debug("Asset: \(asset.name) from version \(asset.version)")

            let cachePath = try cacheManager.prepareCachePath(
                name: executableName,
                version: versionString,
                assetName: asset.name
            )
            logger.debug("Will download to: \(cachePath.pathString)")

            logger.info("Downloading from \(asset.url)...")
            try await download(asset.url, cachePath)

            try cacheManager.makeExecutable(cachePath)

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
    ///   - cacheDirectory: The cache directory path.
    ///   - executor: The executor to use for running the executable.
    /// - Returns: A configured `EntryPoint` instance.
    static func gitHub(
        owner: String,
        repo: String,
        executableName: String,
        version: ReleaseVersion = .latest,
        cacheDirectory: AbsolutePath,
        executor: Executor = .live,
    ) -> Self {
        let logger = Logger.entryPoint
        return .init(
            releaseProvider: GitHub(owner: owner, repo: repo, client: .live()),
            cacheManager: CacheManager(
                cacheDirectory: cacheDirectory,
                fileSystem: localFileSystem,
                logger: .cacheManager
            ),
            executor: executor,
            executableName: executableName,
            version: version,
            logger: logger,
            download: { url, path in
                let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)

                var clientRequest = try HTTPClient.Request(url: url, method: .GET)
                clientRequest.headers.add([.userAgent()])

                let delegate = try FileDownloadDelegate(path: path.pathString, reportProgress: { progress in
                    if let totalBytes = progress.totalBytes {
                        print("Total bytes: \(totalBytes)")
                    }
                })

                logger.debug("Starting download...")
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
            }
        )
    }
}
