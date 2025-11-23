//
//  ReleaseExecutorTests.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/17/23.
//

@testable import ReleaseExecutor
import AsyncHTTPClient
import Logging
import TSCBasic
import XCTest

final class ReleaseExecutorTests: XCTestCase {
    let owner = "mgacy"
    let repo = "TurndownCLI"

    // This was using SwiftTailwind's `ArchitectureDetector`
    // func testArchitectureDetection() {
    //     let sut = ArchitectureDetector()
    //     let actual = sut.architecture()
    //     XCTAssertEqual(actual, .arm64)
    // }

    // NOTE: These tests use an old ReleaseDownloader API that no longer exists.
    // The current API requires: init(logger:name:cacheDirectory:releaseProvider:)
    // and download(version:to:) method signature.
    // TODO: Update these tests to use the current API or remove them.

//    func testDownloadLatestExecutable() async throws {
//        let github = GitHub.live(owner: owner, repo: repo)
//        let downloader = ReleaseDownloader(logger: .downloader, github: github, name: "Test1")
//        let executablePath = try await downloader.download(owner: owner, repo: repo, version: .latest)
//        print("executablePath: \(executablePath)\n")
//
//        let executor = Executor()
//        let directory = localFileSystem.currentWorkingDirectory!
//
//        print("\nRunning executor...")
//        try await executor.run(executablePath: executablePath, directory: directory, arguments: ["--help"])
//    }
//
//    func testDownloadExactExecutable() async throws {
//        let github = GitHub.live(owner: owner, repo: repo)
//        let downloader = ReleaseDownloader(logger: .downloader, github: github, name: "Test2")
//        let executablePath = try await downloader.download(owner: owner, repo: repo, version: .exact("0.1.6"))
//        print("executablePath: \(executablePath)\n")
//
//        let executor = Executor()
//        let directory = localFileSystem.currentWorkingDirectory!
//
//        print("\nRunning executor...")
//        try await executor.run(executablePath: executablePath, directory: directory, arguments: ["--help"])
//    }
}

extension ReleaseExecutorTests {
    func testGitHubEntryPoint() async throws {
        let releaseProvider = GitHub.live(owner: owner, repo: repo)
        let executor = Executor()
        let executableName = "turndown"
        let version = ReleaseVersion.latest
        let cacheDirectory = try localFileSystem.tempDirectory.appending(component: "ReleaseExecutorTests")
        let workingDirectory = localFileSystem.currentWorkingDirectory!

        // Real download function using HTTPClient
        let download: (URL, AbsolutePath) async throws -> Void = { url, path in
            print("Downloading \(url) to \(path)")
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
        }

        let entryPoint = EntryPoint(
            releaseProvider: releaseProvider,
            executor: executor,
            executableName: executableName,
            version: version,
            cacheDirectory: cacheDirectory,
            download: download,
            fileSystem: localFileSystem,
            logger: Logger(label: "ReleaseExecutorTests"))

        let arguments = ["--help"]

        try await entryPoint.run(arguments: arguments, directory: workingDirectory)
    }

    func testGitHubEntryPointCacheHit() async throws {
        let releaseProvider = GitHub.live(owner: owner, repo: repo)
        let executor = Executor()
        let executableName = "turndown"
        let version = ReleaseVersion.latest
        let cacheDirectory = try localFileSystem.tempDirectory.appending(component: "ReleaseExecutorCacheTest")
        let workingDirectory = localFileSystem.currentWorkingDirectory!

        // Track download count
        var downloadCount = 0

        // Real download function with tracking
        let download: (URL, AbsolutePath) async throws -> Void = { url, path in
            downloadCount += 1
            print("Download #\(downloadCount): \(url) to \(path)")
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
        }

        let entryPoint = EntryPoint(
            releaseProvider: releaseProvider,
            executor: executor,
            executableName: executableName,
            version: version,
            cacheDirectory: cacheDirectory,
            download: download,
            fileSystem: localFileSystem,
            logger: Logger(label: "ReleaseExecutorTests"))

        let arguments = ["--help"]

        // First run: should download
        print("\n=== First run (should download) ===")
        try await entryPoint.run(arguments: arguments, directory: workingDirectory)
        XCTAssertEqual(downloadCount, 1, "First run should trigger download")

        // Verify cache exists
        let versionString = try await releaseProvider.latest()
        let cacheDir = cacheDirectory.appending(components: [executableName, versionString])
        XCTAssertTrue(localFileSystem.exists(cacheDir), "Cache directory should exist after first run")

        // Second run: should use cache
        print("\n=== Second run (should use cache) ===")
        try await entryPoint.run(arguments: arguments, directory: workingDirectory)
        XCTAssertEqual(downloadCount, 1, "Second run should NOT trigger download (cache hit)")
    }
}
