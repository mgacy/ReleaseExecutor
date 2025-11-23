//
//  TempTests.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 2/22/25.
//

@testable import ReleaseExecutor
import AsyncHTTPClient
import Logging
import TSCBasic
import XCTest

final class TempTests: XCTestCase {
    let owner = "mgacy"
    let repo = "TurndownCLI"

    // This was using SwiftTailwind's `ArchitectureDetector`
    // func testArchitectureDetection() {
    //     let sut = ArchitectureDetector()
    //     let actual = sut.architecture()
    //     XCTAssertEqual(actual, .arm64)
    // }

    func testPlatformDetector() throws {
        let sut = PlatformDetector.live
        let actual = try sut.current()
        XCTAssertEqual(actual.architecture, .arm64)
    }

    func testFetchReleases() async throws {
        // let github = GitHub.live(owner: owner, repo: repo)
        let github = GitHubClient.live()

        let releases = try await github.releases(owner, repo, 0)
        print(releases)
    }

    func testFetchLatestRelease() async throws {
        // let github = GitHub.live(owner: owner, repo: repo)
        let github = GitHubClient.live()

        guard let release = try await github.releases(owner, repo, 0).first else {
            throw NetworkingError(message: "No releases")
        }

        print(release)
    }

    // NOTE: These tests use an old ReleaseDownloader API that no longer exists.
    // See ReleaseExecutorTests.swift for updated tests using the current API.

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

extension TempTests {
    func testGitHubEntryPoint() async throws {
        let releaseProvider = GitHub.live(owner: owner, repo: repo)
        let executor = Executor()
        let executableName = "Test3"
        let version = ReleaseVersion.latest
        let cacheDirectory = localFileSystem.currentWorkingDirectory!
        let workingDirectory = localFileSystem.currentWorkingDirectory!

        let download: (URL, AbsolutePath) async throws -> Void = { url, path in
            print("Downloading \(url) to \(path)")
        }

        let entryPoint = EntryPoint(
            releaseProvider: releaseProvider,
            executor: executor,
            executableName: executableName,
            version: version,
            cacheDirectory: cacheDirectory,
            download: download,
            fileSystem: localFileSystem,
            logger: Logger(label: "TempTests"))

        let arguments = ["--help"]

        try await entryPoint.run(arguments: arguments, directory: workingDirectory)
    }
}
