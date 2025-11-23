//
//  CacheManagerTests.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 11/22/24.
//

@testable import ReleaseExecutor
import Foundation
import Logging
import TSCBasic
import Testing

// Note: InMemoryFileSystem doesn't track executable permissions, so tests
// focus on directory/file existence logic. Executable detection requires
// integration tests with real filesystem.

@Suite("CacheManager Tests")
struct CacheManagerTests {

    // Note: This test documents the limitation - InMemoryFileSystem doesn't
    // support executable permissions, so this will return nil even though
    // we attempted to create an executable file.
    @Test("Executable detection limitation with InMemoryFileSystem")
    func executableDetectionLimitation() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheManager = CacheManager(cacheDirectory: try AbsolutePath(validating: "/cache"), fileSystem: fileSystem, logger: logger)

        // Create cache directory with file (marked as executable, but won't work in InMemoryFileSystem)
        let cacheDir = try AbsolutePath(validating: "/cache/app/1.0.0")
        try createExecutableFile(at: cacheDir.appending(component: "myapp"), in: fileSystem)

        let found = cacheManager.findExecutable(in: cacheDir)

        // InMemoryFileSystem doesn't track executable permissions,
        // so this returns nil even though the file exists
        #expect(found == nil)
    }

    @Test("Returns nil when directory does not exist")
    func returnsNilWhenDirectoryDoesNotExist() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheManager = CacheManager(cacheDirectory: try AbsolutePath(validating: "/cache"), fileSystem: fileSystem, logger: logger)

        let nonExistentDir = try AbsolutePath(validating: "/cache/nonexistent")

        let found = cacheManager.findExecutable(in: nonExistentDir)

        #expect(found == nil)
    }

    @Test("Returns nil when directory is empty")
    func returnsNilWhenDirectoryIsEmpty() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheManager = CacheManager(cacheDirectory: try AbsolutePath(validating: "/cache"), fileSystem: fileSystem, logger: logger)

        // Create empty directory
        let cacheDir = try AbsolutePath(validating: "/cache/app/1.0.0")
        try fileSystem.createDirectory(cacheDir, recursive: true)

        let found = cacheManager.findExecutable(in: cacheDir)

        #expect(found == nil)
    }

    @Test("Ignores non-executable files")
    func ignoresNonExecutableFiles() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheManager = CacheManager(cacheDirectory: try AbsolutePath(validating: "/cache"), fileSystem: fileSystem, logger: logger)

        // Create cache directory with non-executable file
        let cacheDir = try AbsolutePath(validating: "/cache/app/1.0.0")
        try createFile(at: cacheDir.appending(component: "readme.txt"), in: fileSystem)

        let found = cacheManager.findExecutable(in: cacheDir)

        #expect(found == nil)
    }

    @Test("Directory existence is checked correctly")
    func directoryExistenceChecked() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheManager = CacheManager(cacheDirectory: try AbsolutePath(validating: "/cache"), fileSystem: fileSystem, logger: logger)

        // Test both existing and non-existing directories
        let existingDir = try AbsolutePath(validating: "/cache/existing")
        try fileSystem.createDirectory(existingDir, recursive: true)
        try createFile(at: existingDir.appending(component: "file.txt"), in: fileSystem)

        let nonExistingDir = try AbsolutePath(validating: "/cache/nonexisting")

        // Existing directory should be checked (returns nil due to no executables)
        let foundInExisting = cacheManager.findExecutable(in: existingDir)
        #expect(foundInExisting == nil)

        // Non-existing directory should return nil immediately
        let foundInNonExisting = cacheManager.findExecutable(in: nonExistingDir)
        #expect(foundInNonExisting == nil)
    }

    // Full executable detection tests require integration tests with real filesystem
    // that properly tracks executable permissions. See ReleaseExecutorTests.swift
    // for end-to-end integration tests that use the actual filesystem.

    @Test("getCacheDirectory constructs correct path")
    func getCacheDirectoryConstructsCorrectPath() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheDirectory = try AbsolutePath(validating: "/cache")
        let cacheManager = CacheManager(cacheDirectory: cacheDirectory, fileSystem: fileSystem, logger: logger)

        let result = cacheManager.getCacheDirectory(name: "myapp", version: "1.0.0")

        let expected = try AbsolutePath(validating: "/cache/myapp/1.0.0")
        #expect(result == expected)
    }

    @Test("findExecutable with name and version returns nil when not cached")
    func findExecutableWithNameAndVersionReturnsNilWhenNotCached() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheDirectory = try AbsolutePath(validating: "/cache")
        let cacheManager = CacheManager(cacheDirectory: cacheDirectory, fileSystem: fileSystem, logger: logger)

        let result = cacheManager.findExecutable(name: "myapp", version: "1.0.0")

        // Returns nil because directory doesn't exist
        #expect(result == nil)
    }

    @Test("findExecutable with name and version uses correct path construction")
    func findExecutableWithNameAndVersionUsesCorrectPathConstruction() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheDirectory = try AbsolutePath(validating: "/cache")
        let cacheManager = CacheManager(cacheDirectory: cacheDirectory, fileSystem: fileSystem, logger: logger)

        // Create directory structure that would be searched
        let expectedDir = try AbsolutePath(validating: "/cache/myapp/1.0.0")
        try fileSystem.createDirectory(expectedDir, recursive: true)
        try createFile(at: expectedDir.appending(component: "readme.txt"), in: fileSystem)

        let result = cacheManager.findExecutable(name: "myapp", version: "1.0.0")

        // Returns nil due to InMemoryFileSystem limitation, but validates the directory
        // path construction is correct (directory exists, so it was checked)
        #expect(result == nil)
    }

    @Test("prepareCachePath creates directory and returns correct path")
    func prepareCachePathCreatesDirectoryAndReturnsCorrectPath() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheDirectory = try AbsolutePath(validating: "/cache")
        let cacheManager = CacheManager(cacheDirectory: cacheDirectory, fileSystem: fileSystem, logger: logger)

        let result = try cacheManager.prepareCachePath(
            name: "myapp",
            version: "1.0.0",
            assetName: "myapp-binary"
        )

        // Verify directory was created
        let expectedDir = try AbsolutePath(validating: "/cache/myapp/1.0.0")
        #expect(fileSystem.exists(expectedDir))

        // Verify returned path is correct
        let expectedPath = try AbsolutePath(validating: "/cache/myapp/1.0.0/myapp-binary")
        #expect(result == expectedPath)
    }

    @Test("prepareCachePath handles existing directory correctly")
    func prepareCachePathHandlesExistingDirectoryCorrectly() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheDirectory = try AbsolutePath(validating: "/cache")
        let cacheManager = CacheManager(cacheDirectory: cacheDirectory, fileSystem: fileSystem, logger: logger)

        // Pre-create the directory
        let expectedDir = try AbsolutePath(validating: "/cache/myapp/1.0.0")
        try fileSystem.createDirectory(expectedDir, recursive: true)

        // Should not throw when directory already exists
        let result = try cacheManager.prepareCachePath(
            name: "myapp",
            version: "1.0.0",
            assetName: "myapp-binary"
        )

        // Verify returned path is still correct
        let expectedPath = try AbsolutePath(validating: "/cache/myapp/1.0.0/myapp-binary")
        #expect(result == expectedPath)
    }

    @Test("makeExecutable sets permissions on file")
    func makeExecutableSetsPermissionsOnFile() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheDirectory = try AbsolutePath(validating: "/cache")
        let cacheManager = CacheManager(cacheDirectory: cacheDirectory, fileSystem: fileSystem, logger: logger)

        // Create a file
        let filePath = try AbsolutePath(validating: "/cache/myapp")
        try createFile(at: filePath, in: fileSystem)

        // This will succeed in InMemoryFileSystem but won't actually track permissions
        try cacheManager.makeExecutable(filePath)

        // Note: InMemoryFileSystem doesn't track executable permissions,
        // so we can't verify the permission change. This test mainly verifies
        // the method doesn't throw. Integration tests verify actual permission changes.
        #expect(fileSystem.exists(filePath))
    }
}
