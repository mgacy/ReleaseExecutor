//
//  ReleaseDownloader.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 2/25/24.
//

import AsyncHTTPClient
import Foundation
import Logging
import NIOCore
import NIOFoundationCompat
import TSCBasic

/// Downloads and caches binary releases from a release provider.
///
/// Supports multi-binary providers where a single release may contain multiple executables.
public struct ReleaseDownloader: Sendable {
    /// The logger.
    let logger: Logger

    /// Executable name used for cache isolation.
    ///
    /// For single-binary releases (e.g., GitHub releases), this is typically the executable name.
    /// For multi-binary providers (e.g., Chrome for Testing), this distinguishes between different
    /// executables in the same release ('chrome', 'chromedriver', etc.).
    let name: String

    /// The cache directory.
    let cacheDirectory: AbsolutePath

    /// The release provider.
    let releaseProvider: any ReleaseProvider

    /// The file system.
    let fileSystem: FileSystem

    /// The cache manager.
    let cacheManager: CacheManager

    /// Creates an instance.
    ///
    /// - Parameters:
    ///   - logger: The logger.
    ///   - name: The executable name used for cache isolation.
    ///   - cacheDirectory: The cache directory.
    ///   - releaseProvider: The release provider.
    ///   - fileSystem: The file system.
    public init(
        logger: Logger,
        name: String,
        cacheDirectory: AbsolutePath,
        releaseProvider: any ReleaseProvider,
        fileSystem: FileSystem
    ) {
        self.logger = logger
        self.name = name
        self.cacheDirectory = cacheDirectory
        self.releaseProvider = releaseProvider
        self.fileSystem = fileSystem
        self.cacheManager = CacheManager(cacheDirectory: cacheDirectory, fileSystem: fileSystem, logger: logger)
    }

    /// Returns the executable directory for the given version.
    ///
    /// - Parameter version: The version.
    /// - Returns: The executable directory.
    func executableDirectory(version: String) -> AbsolutePath {
        cacheDirectory.appending(components: [name, version])
    }

    /// Downloads the release binary for the given version.
    ///
    /// - Parameters:
    ///   - version: The release version.
    ///   - directory: The directory to download to.
    /// - Returns: The path to the downloaded binary.
    func download(version: ReleaseVersion, to directory: AbsolutePath) async throws -> AbsolutePath {
        let versionString: String
        switch version {
        case .latest:
            versionString = try await releaseProvider.latest()
        case .exact(let value):
            versionString = value
        }

        let parentDirectory = executableDirectory(version: versionString)

        // Check for existence of binary on disk
        if let cachedPath = cacheManager.findExecutable(in: parentDirectory) {
            return cachedPath
        }

        let platform = try PlatformDetector.live.current()
        let asset = try await releaseProvider.asset(platform, version: version)
        logger.debug("Asset: \(asset)")

        let downloadPath = parentDirectory.appending(component: asset.name)
        logger.info("Downloading to \(downloadPath.pathString)")

        if !fileSystem.exists(downloadPath.parentDirectory) {
            logger.debug("Creating directory \(downloadPath.parentDirectory)")
            try fileSystem.createDirectory(downloadPath.parentDirectory, recursive: true)
        }
        try await download(asset.url, to: downloadPath.pathString)
        try fileSystem.chmod(.executable, path: downloadPath)

        return downloadPath
    }
}

// TODO: use `Networking`?
extension ReleaseDownloader {
    /// Downloads a file from a URL to a local path.
    ///
    /// - Parameters:
    ///   - url: The URL to download from.
    ///   - path: The local path to download to.
    func download(_ url: URL, to path: String) async throws {
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)

        var clientRequest = try HTTPClient.Request(url: url, method: .GET)
        clientRequest.headers.add([.userAgent()])

        let delegate = try FileDownloadDelegate(path: path, reportProgress: { [logger] in
            if let totalBytes = $0.totalBytes {
                logger.debug("Total bytes count: \(totalBytes)")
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
}
