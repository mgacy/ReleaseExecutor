//
//  GitHubClient.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 2/22/25.
//

import AsyncHTTPClient
import Foundation
import NIOCore

typealias Owner = String
typealias Repo = String
typealias Page = Int

enum Constants {
    static let userAgent = "Release-Executor/\(Version.number)"
}

/// A client for interacting with the GitHub API.
struct GitHubClient: Sendable {
    /// A closure that returns the latest release for the specified repository.
    ///
    /// Documentation: [Get the latest release](https://docs.github.com/en/rest/releases/releases?apiVersion=2022-11-28#get-the-latest-release)
    ///
    /// - Parameters:
    ///   - owner: The owner of the repository.
    ///   - repo: The name of the repository.
    /// - Returns: The latest release.
    var latestRelease: @Sendable (Owner, Repo) async throws -> GitHubRelease

    /// A closure that returns a list of releases for the specified repository.
    ///
    /// Documentation: [List releases](https://docs.github.com/en/rest/releases/releases?apiVersion=2022-11-28#list-releases)
    ///
    /// - Parameters:
    ///   - owner: The owner of the repository.
    ///   - repo: The name of the repository.
    ///   - page: The page number to return.
    /// - Returns: A list of releases.
    var releases: @Sendable (Owner, Repo, Page) async throws -> [GitHubRelease]
}

extension GitHubClient {
    /// Returns a live implementation of `GitHubClient`.
    ///
    /// - Parameter itemsPerPage: The number of items to return per page.
    /// - Returns: A live implementation of `GitHubClient`.
    static func live(itemsPerPage: Int = 30) -> Self {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let networking = Networking.live(
            decoder: decoder,
            errorProvider: { _, status in
                ReleaseExecutorError.networkError(message: "Unexpected status from Github: \(status)", underlying: nil)
            }
        )

        return .init(
            latestRelease: { owner, repo in
                let url = URL(string: "https://api.github.com/repos/\(owner)/\(repo)/releases/latest")!
                let request = HTTPClientRequest(url: url, headers: .accept(.github), .userAgent(Constants.userAgent))

                return try await networking.execute(request)
            },
            releases: { owner, repo, page in
                var components = URLComponents(string: "https://api.github.com/repos/\(owner)/\(repo)/releases")
                components?.queryItems = [
                    URLQueryItem(name: "per_page", value: "\(itemsPerPage)"),
                    URLQueryItem(name: "page", value: "\(page)")
                ]
                guard let url = components?.url else {
                    throw ReleaseExecutorError.invalidURL(components?.string ?? "unknown")
                }

                let request = HTTPClientRequest(url: url, headers: .accept(.github), .userAgent(Constants.userAgent))

                return try await networking.execute(request)
            }
        )
    }
}
