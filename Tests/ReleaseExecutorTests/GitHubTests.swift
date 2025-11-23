//
//  GitHubTests.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 2/22/25.
//

@testable import ReleaseExecutor
import Foundation
import Testing

// MARK: - Release Array Extension Tests

@Suite("GitHub Release Array Helper Tests")
struct GitHubReleaseArrayTests {

    @Test("Release lookup with exact version match")
    func releaseExactVersionMatch() {
        let releases = Mock.githubReleases

        let release = releases.release("0.3.0")

        #expect(release != nil)
        #expect(release?.tagName == "0.3.0")
    }

    @Test("Release lookup with v prefix")
    func releaseWithVPrefix() {
        let release = Mock.gitHubReleaseWithVPrefix
        let releases = [release]

        // Should find release when searching with version without "v"
        let found = releases.release("2.0.0")

        #expect(found != nil)
        #expect(found?.tagName == "v2.0.0")
    }

    @Test("Release lookup when searching with v prefix on release without v")
    func releaseSearchWithVPrefixOnReleaseWithoutV() {
        let releases = Mock.githubReleases

        // The releases don't have "v" prefix, so this should NOT match
        // This tests that we don't find a match when prefixes don't align
        let release = releases.release("v0.3.0")

        #expect(release == nil)
    }

    @Test("Release lookup returns first match")
    func releaseReturnsFirstMatch() {
        let releases = Mock.githubReleases

        // Should return first matching release
        let release = releases.release("0.3.0")

        #expect(release != nil)
        #expect(release?.id == 201856491) // First release in array
    }

    @Test("Release lookup with no match returns nil")
    func releaseNoMatch() {
        let releases = Mock.githubReleases

        let release = releases.release("99.99.99")

        #expect(release == nil)
    }

    @Test("Release lookup in empty array returns nil")
    func releaseEmptyArray() {
        let releases: [GitHubRelease] = []

        let release = releases.release("1.0.0")

        #expect(release == nil)
    }
}

// MARK: - Asset Array Extension Tests

@Suite("GitHub Asset Array Helper Tests")
struct GitHubAssetArrayTests {

    @Test("Platform filter for macOS arm64")
    func platformMacOSArm64() throws {
        let release = Mock.latestGitHubRelease
        let platform = Platform.macOSArm64

        let asset = try release.assets.platform(platform)

        #expect(asset != nil)
        #expect(asset?.name == "turndown-cli-macos-arm64")
    }

    @Test("Platform filter for macOS x64 with naming mismatch")
    func platformMacOSX64() throws {
        let release = Mock.latestGitHubRelease
        let platform = Platform.macOSX64

        // Asset name uses "x64" but platform architecture rawValue is "x86_64"
        // This demonstrates the naming mismatch that can occur in real releases
        let asset = try release.assets.platform(platform)

        // Should not find a match because "x64" != "x86_64"
        #expect(asset == nil)
    }

    @Test("Platform filter for Linux arm64")
    func platformLinuxArm64() throws {
        let release = Mock.latestGitHubRelease
        let platform = Platform.linuxArm64

        let asset = try release.assets.platform(platform)

        #expect(asset != nil)
        #expect(asset?.name == "turndown-cli-linux-arm64")
    }

    @Test("Platform filter for Windows x64 with naming mismatch")
    func platformWindowsX64() throws {
        let release = Mock.gitHubWindowsRelease
        let platform = Platform.windowsX64

        // Asset name uses "x64" but platform architecture rawValue is "x86_64"
        let asset = try release.assets.platform(platform)

        // Should not find a match because "x64" != "x86_64"
        #expect(asset == nil)
    }

    @Test("Platform filter is case insensitive")
    func platformCaseInsensitive() throws {
        // Test with asset that has different casing
        let release = Mock.latestGitHubRelease
        let platform = Platform(os: .macOS, architecture: .arm64)

        // Asset name is "turndown-cli-macos-arm64" (lowercase)
        let asset = try release.assets.platform(platform)

        #expect(asset != nil)
        #expect(asset?.name.caseInsensitiveContains("macos") == true)
        #expect(asset?.name.caseInsensitiveContains("arm64") == true)
    }

    @Test("Platform filter with no match returns nil")
    func platformNoMatch() throws {
        let release = Mock.latestGitHubRelease
        // armv7 not in the release assets
        let platform = Platform(os: .linux, architecture: .armv7)

        let asset = try release.assets.platform(platform)

        #expect(asset == nil)
    }

    @Test("Platform filter in empty assets returns nil")
    func platformEmptyAssets() throws {
        let release = Mock.gitHubReleaseWithNoAssets
        let platform = Platform.macOSArm64

        let asset = try release.assets.platform(platform)

        #expect(asset == nil)
    }

    @Test("Platform filter with multiple matches throws error")
    func platformMultipleMatches() {
        let release = Mock.gitHubReleaseWithDuplicateAssets
        let platform = Platform.macOSArm64

        // Should throw error when multiple assets match
        #expect(throws: ReleaseExecutorError.self) {
            _ = try release.assets.platform(platform)
        }
    }

    @Test("Platform filter multiple matches error contains candidates")
    func platformMultipleMatchesErrorMessage() {
        let release = Mock.gitHubReleaseWithDuplicateAssets
        let platform = Platform.macOSArm64

        do {
            _ = try release.assets.platform(platform)
            Issue.record("Expected error to be thrown")
        } catch let error as ReleaseExecutorError {
            // Verify error contains candidate names
            if case .multipleAssetCandidates(let candidates) = error {
                #expect(candidates.count == 2)
                #expect(candidates.contains("app-macos-arm64"))
                #expect(candidates.contains("app-alternate-macos-arm64"))
            } else {
                Issue.record("Expected multipleAssetCandidates error")
            }
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }
}

// MARK: - Edge Cases

@Suite("GitHub Models Edge Cases")
struct GitHubModelsEdgeCases {

    @Test("Release with no assets can be decoded")
    func releaseWithNoAssets() {
        let release = Mock.gitHubReleaseWithNoAssets

        #expect(release.assets.isEmpty)
        #expect(release.tagName == "1.0.0")
    }

    @Test("Release with v prefix in tag name")
    func releaseWithVPrefixInTag() {
        let release = Mock.gitHubReleaseWithVPrefix

        #expect(release.tagName.hasPrefix("v"))
        #expect(release.tagName == "v2.0.0")
    }

    @Test("Windows release with .exe extension")
    func windowsReleaseExeExtension() {
        let release = Mock.gitHubWindowsRelease
        let asset = release.assets.first

        #expect(asset?.name.hasSuffix(".exe") == true)
    }
}
