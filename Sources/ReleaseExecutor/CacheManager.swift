//
//  CacheManager.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 11/22/24.
//

import Foundation
import Logging
import TSCBasic

/// Manages cache operations for downloaded executables.
struct CacheManager: Sendable {
    let cacheDirectory: AbsolutePath
    let fileSystem: FileSystem
    let logger: Logger

    /// Finds an executable for the given name and version in the cache.
    ///
    /// - Parameters:
    ///   - name: The executable name.
    ///   - version: The version string.
    /// - Returns: Path to the executable if found, or nil if not cached.
    func findExecutable(name: String, version: String) -> AbsolutePath? {
        let directory = getCacheDirectory(name: name, version: version)
        return findExecutable(in: directory)
    }

    /// Prepares a cache path for downloading an asset.
    ///
    /// Creates the cache directory structure if it doesn't exist and returns the full path where
    /// the asset should be downloaded. This method ensures the directory is ready for writing
    /// before the download begins.
    ///
    /// - Parameters:
    ///   - name: The executable name.
    ///   - version: The version string.
    ///   - assetName: The asset filename to be downloaded.
    /// - Returns: The full path where the asset should be downloaded.
    /// - Throws: If directory creation fails.
    func prepareCachePath(name: String, version: String, assetName: String) throws -> AbsolutePath {
        let directory = getCacheDirectory(name: name, version: version)

        if !fileSystem.exists(directory) {
            logger.debug("Creating cache directory: \(directory.pathString)")
            try fileSystem.createDirectory(directory, recursive: true)
        }

        return directory.appending(component: assetName)
    }

    /// Sets executable permissions on a cached file.
    ///
    /// - Parameter path: The path to the file to make executable.
    /// - Throws: If setting permissions fails.
    func makeExecutable(_ path: AbsolutePath) throws {
        logger.debug("Setting executable permissions on: \(path.pathString)")
        try fileSystem.chmod(.executable, path: path)
    }
}

extension CacheManager {
    /// Constructs the cache directory path for a given executable name and version.
    ///
    /// - Parameters:
    ///   - name: The executable name.
    ///   - version: The version string.
    /// - Returns: The full cache directory path following the pattern `cacheDirectory/name/version`.
    func getCacheDirectory(name: String, version: String) -> AbsolutePath {
        cacheDirectory.appending(components: [name, version])
    }

    /// Finds an executable file in the specified directory.
    ///
    /// Searches the directory for files with executable permissions and returns the first one
    /// found. Logs cache hits and misses for debugging.
    ///
    /// - Parameter directory: The cache directory to search in.
    /// - Returns: Path to the first executable file found, or nil if none exists.
    func findExecutable(in directory: AbsolutePath) -> AbsolutePath? {
        guard fileSystem.exists(directory) else {
            logger.debug("Cache miss: directory does not exist \(directory.pathString)")
            return nil
        }

        logger.debug("Checking cache directory: \(directory.pathString)")

        // Get directory contents
        guard let directoryContents = try? fileSystem.getDirectoryContents(directory) else {
            logger.debug("Cache miss: unable to read directory contents \(directory.pathString)")
            return nil
        }

        // Find first executable file
        for file in directoryContents {
            let filePath = directory.appending(component: file)
            if fileSystem.exists(filePath), fileSystem.isExecutableFile(filePath) {
                logger.info("Cache hit: found executable at \(filePath.pathString)")
                return filePath
            }
        }

        logger.debug("Cache miss: no executable found in \(directory.pathString)")
        return nil
    }
}
