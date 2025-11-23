//
//  Utils.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 2/22/25.
//

import TSCBasic

/// Returns a closure that returns `Void` when invoked.
///
/// - Returns: A closure that returns `Void` when invoked.
public func mocked() -> @Sendable () -> Void {
    { }
}

/// Returns a closure that returns the given value when invoked.
///
/// - Parameter result: The value to return.
/// - Returns: A closure that returns a given value when invoked.
public func mocked<Result: Sendable>(
    _ result: Result
) -> @Sendable () -> Result {
    { result }
}

/// Returns a closure that returns `Void` when invoked.
///
/// - Returns: A closure that returns `Void` when invoked.
public func mocked<A>() -> @Sendable (A) -> Void {
    { _ in }
}

/// Returns a closure that returns the given value when invoked.
///
/// - Parameter result: The value to return.
/// - Returns: A closure that returns a given value when invoked.
public func mocked<A, Result: Sendable>(
    _ result: Result
) -> @Sendable (A) -> Result {
    { _ in result }
}

/// Returns a closure that returns `Void` when invoked.
///
/// - Returns: A closure that returns `Void` when invoked.
public func mocked<A, B>() -> @Sendable (A, B) -> Void {
    { _, _ in }
}

/// Returns a closure that returns the given value when invoked.
///
/// - Parameter result: The value to return.
/// - Returns: A closure that returns a given value when invoked.
public func mocked<A, B, Result: Sendable>(
    _ result: Result
) -> @Sendable (A, B) -> Result {
    { _, _ in result }
}

/// Returns a closure that returns the given value when invoked.
///
/// - Parameter result: The value to return.
/// - Returns: A closure that returns a given value when invoked.
public func mocked<A, B, C, Result: Sendable>(
    _ result: Result
) -> @Sendable (A, B, C) -> Result {
    { _, _, _ in result }
}

/// Returns a closure that returns the given value when invoked.
///
/// - Parameter result: The value to return.
/// - Returns: A closure that returns a given value when invoked.
public func mocked<A, B, C, D, Result: Sendable>(
    _ result: Result
) -> @Sendable (A, B, C, D) -> Result {
    { _, _, _, _ in result }
}

/// Returns a closure that returns the given value when invoked.
///
/// - Parameter result: The value to return.
/// - Returns: A closure that returns a given value when invoked.
public func mocked<A, B, C, D, E, Result: Sendable>(
    _ result: Result
) -> @Sendable (A, B, C, D, E) -> Result {
    { _, _, _, _, _ in result }
}

/// Returns a closure that returns the given value when invoked.
///
/// - Parameter result: The value to return.
/// - Returns: A closure that returns a given value when invoked.
public func mocked<A, B, C, D, E, F, Result: Sendable>(
    _ result: Result
) -> @Sendable (A, B, C, D, E, F) -> Result {
    { _, _, _, _, _, _ in result }
}

// MARK: - File System Helpers

/// Creates an in-memory file system for testing
func createTestFileSystem() -> InMemoryFileSystem {
    InMemoryFileSystem()
}

/// Creates a file with executable permissions in the given file system
///
/// - Parameters:
///   - path: The absolute path where the file should be created
///   - contents: The file contents (defaults to empty)
///   - fileSystem: The file system to create the file in
func createExecutableFile(
    at path: AbsolutePath,
    contents: String = "",
    in fileSystem: FileSystem
) throws {
    // Create parent directory if needed
    let parentDir = path.parentDirectory
    if !fileSystem.exists(parentDir) {
        try fileSystem.createDirectory(parentDir, recursive: true)
    }

    // Write file
    try fileSystem.writeFileContents(path, bytes: ByteString(encodingAsUTF8: contents))

    // Set executable permissions
    try fileSystem.chmod(.executable, path: path)
}

/// Creates a regular (non-executable) file in the given file system
///
/// - Parameters:
///   - path: The absolute path where the file should be created
///   - contents: The file contents (defaults to empty)
///   - fileSystem: The file system to create the file in
func createFile(
    at path: AbsolutePath,
    contents: String = "",
    in fileSystem: FileSystem
) throws {
    // Create parent directory if needed
    let parentDir = path.parentDirectory
    if !fileSystem.exists(parentDir) {
        try fileSystem.createDirectory(parentDir, recursive: true)
    }

    // Write file
    try fileSystem.writeFileContents(path, bytes: ByteString(encodingAsUTF8: contents))
}
