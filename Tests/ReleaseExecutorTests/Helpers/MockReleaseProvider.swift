//
//  MockReleaseProvider.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 11/22/24.
//

import Foundation
import ReleaseExecutor

/// Mock implementation of ReleaseProvider for testing.
///
/// Supports configurable responses for both success and error cases.
/// Uses spy pattern to track method calls for verification.
final class MockReleaseProvider: ReleaseProvider, @unchecked Sendable {
    // MARK: - Configuration

    /// Result to return from `latest()` calls
    var latestResult: Result<String, Error> = .success("1.0.0")

    /// Result to return from `asset(_:version:)` calls
    var assetResult: Result<ReleaseAsset, Error> = .success(
        ReleaseAsset(
            version: "1.0.0",
            name: "test-asset",
            url: URL(string: "https://example.com/test-asset")!
        )
    )

    // MARK: - Spy Properties

    private(set) var latestCallCount = 0
    private(set) var assetCallCount = 0
    private(set) var lastAssetPlatform: Platform?
    private(set) var lastAssetVersion: ReleaseVersion?

    // MARK: - ReleaseProvider

    func latest() async throws -> String {
        latestCallCount += 1
        return try latestResult.get()
    }

    func asset(_ platform: Platform, version: ReleaseVersion) async throws -> ReleaseAsset {
        assetCallCount += 1
        lastAssetPlatform = platform
        lastAssetVersion = version
        return try assetResult.get()
    }

    // MARK: - Test Helpers

    /// Reset all spy properties
    func reset() {
        latestCallCount = 0
        assetCallCount = 0
        lastAssetPlatform = nil
        lastAssetVersion = nil
    }
}
