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
    let fileSystem: FileSystem
    let logger: Logger

    /// Finds an executable file in the specified directory.
    ///
    /// Searches the directory for files with executable permissions and returns the first one
    /// found. Logs cache hits and misses for debugging.
    ///
    /// - Parameter directory: The cache directory to search in.
    /// - Returns: Path to the first executable file found, or nil if none exists.
    func findExecutable(in directory: AbsolutePath) -> AbsolutePath? {
        // Check if directory exists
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
