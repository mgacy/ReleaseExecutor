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
        let cacheManager = CacheManager(fileSystem: fileSystem, logger: logger)

        // Create cache directory with file (marked as executable, but won't work in InMemoryFileSystem)
        let cacheDir = AbsolutePath("/cache/app/1.0.0")
        try createExecutableFile(at: cacheDir.appending(component: "myapp"), in: fileSystem)

        let found = cacheManager.findExecutable(in: cacheDir)

        // InMemoryFileSystem doesn't track executable permissions,
        // so this returns nil even though the file exists
        #expect(found == nil)
    }

    @Test("Returns nil when directory does not exist")
    func returnsNilWhenDirectoryDoesNotExist() {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheManager = CacheManager(fileSystem: fileSystem, logger: logger)

        let nonExistentDir = AbsolutePath("/cache/nonexistent")

        let found = cacheManager.findExecutable(in: nonExistentDir)

        #expect(found == nil)
    }

    @Test("Returns nil when directory is empty")
    func returnsNilWhenDirectoryIsEmpty() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheManager = CacheManager(fileSystem: fileSystem, logger: logger)

        // Create empty directory
        let cacheDir = AbsolutePath("/cache/app/1.0.0")
        try fileSystem.createDirectory(cacheDir, recursive: true)

        let found = cacheManager.findExecutable(in: cacheDir)

        #expect(found == nil)
    }

    @Test("Ignores non-executable files")
    func ignoresNonExecutableFiles() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheManager = CacheManager(fileSystem: fileSystem, logger: logger)

        // Create cache directory with non-executable file
        let cacheDir = AbsolutePath("/cache/app/1.0.0")
        try createFile(at: cacheDir.appending(component: "readme.txt"), in: fileSystem)

        let found = cacheManager.findExecutable(in: cacheDir)

        #expect(found == nil)
    }

    @Test("Directory existence is checked correctly")
    func directoryExistenceChecked() throws {
        let fileSystem = InMemoryFileSystem()
        let logger = Logger(label: "test")
        let cacheManager = CacheManager(fileSystem: fileSystem, logger: logger)

        // Test both existing and non-existing directories
        let existingDir = AbsolutePath("/cache/existing")
        try fileSystem.createDirectory(existingDir, recursive: true)
        try createFile(at: existingDir.appending(component: "file.txt"), in: fileSystem)

        let nonExistingDir = AbsolutePath("/cache/nonexisting")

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
}
