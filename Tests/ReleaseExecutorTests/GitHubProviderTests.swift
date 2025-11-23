//
//  GitHubProviderTests.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 11/22/24.
//

@testable import ReleaseExecutor
import Foundation
import Testing

@Suite("GitHub ReleaseProvider Tests")
struct GitHubProviderTests {

    // MARK: - latest() Tests

    @Test("GitHub.latest returns tag name from latest release")
    func latestReturnsTagName() async throws {
        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.latestGitHubRelease),
            releases: mocked([])
        )

        let github = GitHub(owner: "mgacy", repo: "TurndownCLI", client: mockClient)

        let version = try await github.latest()

        #expect(version == "0.3.0")
    }

    @Test("GitHub.latest propagates errors")
    func latestPropagatesErrors() async {
        struct TestError: Error {}

        let mockClient = GitHubClient(
            latestRelease: { _, _ in throw TestError() },
            releases: mocked([])
        )

        let github = GitHub(owner: "owner", repo: "repo", client: mockClient)

        await #expect(throws: TestError.self) {
            _ = try await github.latest()
        }
    }

    // MARK: - asset() with .latest Tests

    @Test("GitHub.asset returns asset for latest release with matching platform")
    func assetReturnsLatestReleaseAsset() async throws {
        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.latestGitHubRelease),
            releases: mocked([])
        )

        let github = GitHub(owner: "mgacy", repo: "TurndownCLI", client: mockClient)

        let asset = try await github.asset(Platform(os: .macOS, architecture: .arm64), version: .latest)

        #expect(asset.version == "0.3.0")
        #expect(asset.name == "turndown-cli-macos-arm64")
        #expect(asset.url.absoluteString.contains("releases/download"))
    }

    @Test("GitHub.asset throws when platform not found in latest release")
    func assetThrowsWhenPlatformNotFoundInLatest() async {
        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.latestGitHubRelease),
            releases: mocked([])
        )

        let github = GitHub(owner: "owner", repo: "repo", client: mockClient)

        // Try to get Windows asset which doesn't exist in mock data
        await #expect(throws: ReleaseExecutorError.self) {
            _ = try await github.asset(Platform(os: .windows, architecture: .x86_64), version: .latest)
        }
    }

    // MARK: - asset() with .exact Tests

    @Test("GitHub.asset returns asset for exact version with matching platform")
    func assetReturnsExactVersionAsset() async throws {
        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.latestGitHubRelease),
            releases: { _, _, page in
                // Return releases on first page
                page == 0 ? Mock.githubReleases : []
            }
        )

        let github = GitHub(owner: "mgacy", repo: "TurndownCLI", client: mockClient)

        let asset = try await github.asset(Platform(os: .macOS, architecture: .arm64), version: .exact("0.2.0"))

        #expect(asset.version == "0.2.0")
        #expect(asset.name.contains("macos") || asset.name.contains("darwin"))
    }

    @Test("GitHub.asset throws when exact version not found")
    func assetThrowsWhenVersionNotFound() async {
        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.latestGitHubRelease),
            releases: { _, _, page in
                page == 0 ? Mock.githubReleases : []
            }
        )

        let github = GitHub(owner: "owner", repo: "repo", client: mockClient)

        await #expect(throws: ReleaseExecutorError.self) {
            _ = try await github.asset(Platform(os: .macOS, architecture: .arm64), version: .exact("99.99.99"))
        }
    }

    @Test("GitHub.asset throws when platform not found in exact version")
    func assetThrowsWhenPlatformNotFoundInExactVersion() async {
        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.latestGitHubRelease),
            releases: { _, _, page in
                page == 0 ? Mock.githubReleases : []
            }
        )

        let github = GitHub(owner: "owner", repo: "repo", client: mockClient)

        // Try to get Windows asset which doesn't exist in mock data
        await #expect(throws: ReleaseExecutorError.self) {
            _ = try await github.asset(Platform(os: .windows, architecture: .x86_64), version: .exact("0.2.0"))
        }
    }

    // MARK: - release(version:) Pagination Tests

    @Test("GitHub.release finds version on first page")
    func releaseFindVersionOnFirstPage() async throws {
        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.latestGitHubRelease),
            releases: { _, _, page in
                page == 0 ? Mock.githubReleases : []
            }
        )

        let github = GitHub(owner: "owner", repo: "repo", client: mockClient)

        let release = try await github.release(version: "0.3.0")

        #expect(release != nil)
        #expect(release?.tagName == "0.3.0")
    }

    @Test("GitHub.release searches multiple pages until found")
    func releaseSearchesMultiplePagesUntilFound() async throws {
        actor PageTracker {
            var pagesRequested: [Int] = []

            func append(_ page: Int) { pagesRequested.append(page) }
            func getPages() -> [Int] { pagesRequested }
        }

        let tracker = PageTracker()

        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.latestGitHubRelease),
            releases: { _, _, page in
                await tracker.append(page)

                // Simulate: v0.1.6 on page 2
                switch page {
                case 0: return [Mock.githubReleases[0]]  // 0.3.0
                case 1: return [Mock.githubReleases[1]]  // 0.2.0
                case 2: return [Mock.githubReleases[2]]  // 0.1.6
                default: return []
                }
            }
        )

        let github = GitHub(owner: "owner", repo: "repo", client: mockClient)

        let release = try await github.release(version: "0.1.6")

        let pagesRequested = await tracker.getPages()
        #expect(release != nil)
        #expect(release?.tagName == "0.1.6")
        #expect(pagesRequested == [0, 1, 2])
    }

    @Test("GitHub.release returns nil when version not found")
    func releaseReturnsNilWhenVersionNotFound() async throws {
        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.latestGitHubRelease),
            releases: { _, _, page in
                page == 0 ? Mock.githubReleases : []
            }
        )

        let github = GitHub(owner: "owner", repo: "repo", client: mockClient)

        let release = try await github.release(version: "99.99.99")

        #expect(release == nil)
    }

    @Test("GitHub.release stops pagination at empty page")
    func releaseStopsPaginationAtEmptyPage() async throws {
        actor PageTracker {
            var pagesRequested: [Int] = []

            func append(_ page: Int) { pagesRequested.append(page) }
            func getPages() -> [Int] { pagesRequested }
        }

        let tracker = PageTracker()

        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.latestGitHubRelease),
            releases: { _, _, page in
                await tracker.append(page)

                switch page {
                case 0: return [Mock.githubReleases[0]]
                case 1: return [Mock.githubReleases[1]]
                case 2: return []  // Empty page - end of pagination
                default: return []
                }
            }
        )

        let github = GitHub(owner: "owner", repo: "repo", client: mockClient)

        let release = try await github.release(version: "99.99.99")

        let pagesRequested = await tracker.getPages()
        #expect(release == nil)
        #expect(pagesRequested == [0, 1, 2])  // Should stop at empty page
    }

    // MARK: - Version Matching Tests

    @Test("GitHub.release handles v-prefix in tag name")
    func releaseHandlesVPrefixInTagName() async throws {
        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.latestGitHubRelease),
            releases: { _, _, page in
                page == 0 ? [Mock.gitHubReleaseWithVPrefix] : []
            }
        )

        let github = GitHub(owner: "owner", repo: "repo", client: mockClient)

        // Search with v prefix should match release with v prefix
        let release = try await github.release(version: "v2.0.0")

        #expect(release != nil)
        #expect(release?.tagName == "v2.0.0")
    }

    @Test("GitHub.release matches version regardless of v-prefix")
    func releaseMatchesVersionRegardlessOfVPrefix() async throws {
        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.latestGitHubRelease),
            releases: { _, _, page in
                page == 0 ? [Mock.gitHubReleaseWithVPrefix] : []
            }
        )

        let github = GitHub(owner: "owner", repo: "repo", client: mockClient)

        // Search without v prefix should match release with v prefix (2.0.0 matches v2.0.0)
        let releaseWithoutV = try await github.release(version: "2.0.0")

        #expect(releaseWithoutV != nil)
        #expect(releaseWithoutV?.tagName == "v2.0.0")
    }

    @Test("GitHub.asset works with release containing v-prefix")
    func assetWorksWithVPrefixRelease() async throws {
        let mockClient = GitHubClient(
            latestRelease: mocked(Mock.gitHubReleaseWithVPrefix),
            releases: { _, _, page in
                page == 0 ? [Mock.gitHubReleaseWithVPrefix] : []
            }
        )

        let github = GitHub(owner: "owner", repo: "repo", client: mockClient)

        // Should work with both .latest and .exact (releaseWithVPrefix has version v2.0.0)
        let latestAsset = try await github.asset(Platform(os: .macOS, architecture: .arm64), version: .latest)
        #expect(latestAsset.version == "v2.0.0")

        let exactAsset = try await github.asset(Platform(os: .macOS, architecture: .arm64), version: .exact("v2.0.0"))
        #expect(exactAsset.version == "v2.0.0")
    }
}
