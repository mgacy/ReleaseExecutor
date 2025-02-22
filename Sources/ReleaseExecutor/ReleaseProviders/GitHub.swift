//
//  GitHub.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/17/23.
//

import Foundation
import TSCBasic

/// A ``ReleaseProvider`` that retrieves release information from GitHub.
public struct GitHub: ReleaseProvider, Sendable {
    let owner: String
    let repo: String
    let client: GitHubClient

    /// Returns the tag name of the latest release.
    ///
    /// - Returns: The tag name of the latest release.
    public func latest() async throws -> String {
        try await client.latestRelease(owner, repo).tagName
    }

    /// Returns the release asset for the specified platform and version.
    ///
    /// - Parameters:
    ///   - platform: The platform for which to retrieve the asset.
    ///   - version: The version of the release.
    /// - Returns: The release asset.
    public func asset(_ platform: Platform, version: ReleaseVersion) async throws -> ReleaseAsset {
        let matchingRelease: GitHubRelease
        switch version {
        case .latest:
            matchingRelease = try await client.latestRelease(owner, repo)
        case .exact(let version):
            guard let release = try await release(version: version) else {
                throw "Unable to find release: \(version)"
            }
            matchingRelease = release
        }

        // Find matching platform
        guard let asset = try matchingRelease.assets.platform(platform) else {
            let assets = matchingRelease.assets.map { $0.name }
            throw "Unable to find specified architecture: \(platform.architecture.rawValue). Found: \(assets)"
        }

        return ReleaseAsset(
            version: matchingRelease.tagName,
            name: asset.name,
            url: asset.browserDownloadURL)
    }
}

public extension GitHub {
    /// Returns a live implementation of `GitHub`.
    ///
    /// - Parameters:
    ///   - owner: The owner of the repository.
    ///   - repo: The name of the repository.
    /// - Returns: A live implementation of `GitHub`.
    static func live(owner: String, repo: String) -> GitHub {
        .init(owner: owner, repo: repo, client: .live())
    }
}

extension GitHub {
    func release(version: String) async throws -> GitHubRelease? {
        var currentPage = 0
        var matchingRelease: GitHubRelease?
        while matchingRelease == nil {
            let releases = try await client.releases(owner, repo, currentPage)
            if releases.isEmpty {
                break
            } else if let match = releases.release(version) {
                matchingRelease = match
            }

            currentPage += 1
        }

        return matchingRelease
    }
}
