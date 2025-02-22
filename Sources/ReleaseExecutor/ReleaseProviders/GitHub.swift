//
//  GitHub.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/17/23.
//

import AsyncHTTPClient
import Foundation
import Logging
import NIOCore
import NIOFoundationCompat
import TSCBasic

/// A `ReleaseProvider` that retrieves release information from GitHub.
public struct GitHub: ReleaseProvider, Sendable {
    let logger: Logger
    let networking: Networking
    let owner: String
    let repo: String

    static var userAgent: String { "Release-Executor/\(Version.number)" }

    /// Create a new instance of `GitHub`.
    ///
    /// - Parameters:
    ///   - logger: The logger to use for logging.
    ///   - networking: The networking client to use for making requests.
    ///   - owner: The owner of the repository.
    ///   - repo: The name of the repository.
    public init(
        logger: Logger,
        networking: Networking,
        owner: String,
        repo: String
    ) {
        self.logger = logger
        self.networking = networking
        self.owner = owner
        self.repo = repo
    }

    /// Returns the tag name of the latest release.
    ///
    /// - Returns: The tag name of the latest release.
    public func latest() async throws -> String {
        try await latestRelease().tagName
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
            matchingRelease = try await latestRelease()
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
    static func live(owner: String, repo: String) -> Self {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        return .init(
            logger: .downloader,
            networking: .live(
                decoder: decoder,
                errorProvider: { _, status in
                    "Unexpected status from Github: \(status)"
                }
            ),
            owner: owner,
            repo: repo)
    }
}

extension GitHub {
    // https://docs.github.com/en/rest/releases/releases?apiVersion=2022-11-28#list-releases
    func releases(limit: Int = 30, page: Int = 0) async throws -> [GitHubRelease] {
        var components = URLComponents(string: "https://api.github.com/repos/\(owner)/\(repo)/releases")
        components?.queryItems = [
            URLQueryItem(name: "per_page", value: "\(limit)"),
            URLQueryItem(name: "page", value: "\(page)")
        ]
        guard let url = components?.url else {
            throw "Invalid URL"
        }

        let request = HTTPClientRequest(url: url, headers: .accept(.github), .userAgent(Self.userAgent))

        return try await networking.execute(request)
    }

    // https://docs.github.com/en/rest/releases/releases?apiVersion=2022-11-28#get-the-latest-release
    func latestRelease() async throws -> GitHubRelease {
        let url = URL(string: "https://api.github.com/repos/\(owner)/\(repo)/releases/latest")!
        let request = HTTPClientRequest(url: url, headers: .accept(.github), .userAgent(Self.userAgent))

        return try await networking.execute(request)
    }

    func release(version: String) async throws -> GitHubRelease? {
        var currentPage = 0
        var matchingRelease: GitHubRelease?
        while matchingRelease == nil {
            let releases = try await releases(page: currentPage)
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
