//
//  ReleaseExecutorTests.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/17/23.
//

@testable import ReleaseExecutor
import AsyncHTTPClient
import Foundation
import Logging
import TSCBasic
import Testing

@Suite("EntryPoint Integration Tests")
final class EntryPointIntegrationTests {
    let owner = "mgacy"
    let repo = "TurndownCLI"
    let tempDirectory: AbsolutePath

    init() throws {
        let baseTemp = try localFileSystem.tempDirectory
        tempDirectory = baseTemp.appending(component: UUID().uuidString)
        try localFileSystem.createDirectory(tempDirectory, recursive: true)
    }

    deinit {
        try? localFileSystem.removeFileTree(tempDirectory)
    }

    @Test("EntryPoint downloads and executes GitHub release")
    func gitHubEntryPoint() async throws {
        let releaseProvider = GitHub.live(owner: owner, repo: repo)
        let executor = Executor.live
        let executableName = "turndown"
        let version = ReleaseVersion.latest
        let cacheDirectory = tempDirectory.appending(component: "ReleaseExecutorTests")
        let workingDirectory = localFileSystem.currentWorkingDirectory!
        let logger = Logger(label: "ReleaseExecutor.EntryPointIntegrationTests")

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
            cacheManager: CacheManager(cacheDirectory: cacheDirectory, fileSystem: localFileSystem, logger: logger),
            executor: executor,
            executableName: executableName,
            version: version,
            logger: logger,
            download: download)

        let arguments = ["--help"]

        try await entryPoint.run(arguments: arguments, directory: workingDirectory)
    }

    @Test("EntryPoint uses cache on subsequent runs")
    func gitHubEntryPointCacheHit() async throws {
        // swiftlint:disable:previous function_body_length
        let releaseProvider = GitHub.live(owner: owner, repo: repo)
        let executor = Executor.live
        let executableName = "turndown"
        let version = ReleaseVersion.latest
        let cacheDirectory = tempDirectory.appending(component: "ReleaseExecutorCacheTest")
        let workingDirectory = localFileSystem.currentWorkingDirectory!
        let logger = Logger(label: "ReleaseExecutor.EntryPointIntegrationTests")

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
            cacheManager: CacheManager(cacheDirectory: cacheDirectory, fileSystem: localFileSystem, logger: logger),
            executor: executor,
            executableName: executableName,
            version: version,
            logger: logger,
            download: download)

        let arguments = ["--help"]

        // First run: should download
        print("\n=== First run (should download) ===")
        try await entryPoint.run(arguments: arguments, directory: workingDirectory)
        #expect(downloadCount == 1, "First run should trigger download")

        // Verify cache exists
        let versionString = try await releaseProvider.latest()
        let cacheDir = cacheDirectory.appending(components: [executableName, versionString])
        #expect(localFileSystem.exists(cacheDir), "Cache directory should exist after first run")

        // Second run: should use cache
        print("\n=== Second run (should use cache) ===")
        try await entryPoint.run(arguments: arguments, directory: workingDirectory)
        #expect(downloadCount == 1, "Second run should NOT trigger download (cache hit)")
    }
}
