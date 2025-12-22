//
//  Mock.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 2/22/25.
//

import Foundation
import ReleaseExecutor

enum Mock {
    static var githubReleases: [GitHubRelease] {
        decode([GitHubRelease].self, from: gitHubReleasesJSON)
    }

    static var githubUser: GitHubUser {
        decode(GitHubUser.self, from: gitHubUserJSON)
    }

    static var latestGitHubRelease: GitHubRelease {
        decode(GitHubRelease.self, from: latestGitHubReleaseJSON)
    }

    // MARK: - Edge Case Fixtures

    /// Release with no assets (edge case)
    static var gitHubReleaseWithNoAssets: GitHubRelease {
        decode(GitHubRelease.self, from: releaseWithNoAssetsJSON)
    }

    /// Release with version tag that includes "v" prefix
    static var gitHubReleaseWithVPrefix: GitHubRelease {
        decode(GitHubRelease.self, from: releaseWithVPrefixJSON)
    }

    /// Release with multiple assets matching the same platform (should return first match)
    static var gitHubReleaseWithDuplicateAssets: GitHubRelease {
        decode(GitHubRelease.self, from: releaseWithDuplicateAssetsJSON)
    }

    /// Windows x64 release for cross-platform testing
    static var gitHubWindowsRelease: GitHubRelease {
        decode(GitHubRelease.self, from: windowsReleaseJSON)
    }
}

extension Mock {
    static func gitHubReleaseAsset(named name: String) -> GitHubRelease.Asset {
        GitHubRelease.Asset(
            url: "https://example.com",
            id: 1,
            nodeID: "test",
            name: name,
            label: "",
            uploader: Mock.githubUser,
            contentType: "application/octet-stream",
            state: "uploaded",
            size: 1000,
            downloadCount: 0,
            createdAt: Date(),
            updatedAt: Date(),
            browserDownloadURL: "https://example.com/download"
        )
    }
}

// swiftlint:disable file_length
private extension Mock {
    static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    static func decode<T: Decodable>(_ type: T.Type, from jsonString: String) -> T {
        // swiftlint:disable:next force_try
        try! decoder.decode(type, from: jsonString.data(using: .utf8)!)
    }

    static let gitHubReleasesJSON = """
        [
          {
            "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/201856491",
            "assets_url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/201856491/assets",
            "upload_url": "https://uploads.github.com/repos/mgacy/TurndownCLI/releases/201856491/assets{?name,label}",
            "html_url": "https://github.com/mgacy/TurndownCLI/releases/tag/0.3.0",
            "id": 201856491,
            "author": {
              "login": "github-actions[bot]",
              "id": 41898282,
              "node_id": "MDM6Qm90NDE4OTgyODI=",
              "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
              "gravatar_id": "",
              "url": "https://api.github.com/users/github-actions%5Bbot%5D",
              "html_url": "https://github.com/apps/github-actions",
              "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
              "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
              "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
              "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
              "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
              "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
              "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
              "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
              "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
              "type": "Bot",
              "user_view_type": "public",
              "site_admin": false
            },
            "node_id": "RE_kwDOKpSZH84MCBXr",
            "tag_name": "0.3.0",
            "target_commitish": "main",
            "name": "0.3.0",
            "draft": false,
            "prerelease": false,
            "created_at": "2025-02-22T17:59:25Z",
            "published_at": "2025-02-22T18:00:01Z",
            "assets": [
              {
                "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/assets/231627389",
                "id": 231627389,
                "node_id": "RA_kwDOKpSZH84Nzlp9",
                "name": "turndown-cli-linux-arm64",
                "label": "",
                "uploader": {
                  "login": "github-actions[bot]",
                  "id": 41898282,
                  "node_id": "MDM6Qm90NDE4OTgyODI=",
                  "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
                  "gravatar_id": "",
                  "url": "https://api.github.com/users/github-actions%5Bbot%5D",
                  "html_url": "https://github.com/apps/github-actions",
                  "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
                  "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
                  "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
                  "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
                  "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
                  "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
                  "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
                  "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
                  "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
                  "type": "Bot",
                  "user_view_type": "public",
                  "site_admin": false
                },
                "content_type": "application/octet-stream",
                "state": "uploaded",
                "size": 46908448,
                "download_count": 0,
                "created_at": "2025-02-22T18:00:01Z",
                "updated_at": "2025-02-22T18:00:04Z",
                "browser_download_url": "https://github.com/mgacy/TurndownCLI/releases/download/0.3.0/turndown-cli-linux-arm64"
              },
              {
                "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/assets/231627388",
                "id": 231627388,
                "node_id": "RA_kwDOKpSZH84Nzlp8",
                "name": "turndown-cli-macos-arm64",
                "label": "",
                "uploader": {
                  "login": "github-actions[bot]",
                  "id": 41898282,
                  "node_id": "MDM6Qm90NDE4OTgyODI=",
                  "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
                  "gravatar_id": "",
                  "url": "https://api.github.com/users/github-actions%5Bbot%5D",
                  "html_url": "https://github.com/apps/github-actions",
                  "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
                  "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
                  "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
                  "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
                  "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
                  "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
                  "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
                  "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
                  "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
                  "type": "Bot",
                  "user_view_type": "public",
                  "site_admin": false
                },
                "content_type": "application/octet-stream",
                "state": "uploaded",
                "size": 48722464,
                "download_count": 0,
                "created_at": "2025-02-22T18:00:01Z",
                "updated_at": "2025-02-22T18:00:04Z",
                "browser_download_url": "https://github.com/mgacy/TurndownCLI/releases/download/0.3.0/turndown-cli-macos-arm64"
              },
              {
                "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/assets/231627387",
                "id": 231627387,
                "node_id": "RA_kwDOKpSZH84Nzlp7",
                "name": "turndown-cli-macos-x64",
                "label": "",
                "uploader": {
                  "login": "github-actions[bot]",
                  "id": 41898282,
                  "node_id": "MDM6Qm90NDE4OTgyODI=",
                  "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
                  "gravatar_id": "",
                  "url": "https://api.github.com/users/github-actions%5Bbot%5D",
                  "html_url": "https://github.com/apps/github-actions",
                  "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
                  "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
                  "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
                  "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
                  "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
                  "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
                  "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
                  "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
                  "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
                  "type": "Bot",
                  "user_view_type": "public",
                  "site_admin": false
                },
                "content_type": "application/octet-stream",
                "state": "uploaded",
                "size": 53807728,
                "download_count": 0,
                "created_at": "2025-02-22T18:00:01Z",
                "updated_at": "2025-02-22T18:00:04Z",
                "browser_download_url": "https://github.com/mgacy/TurndownCLI/releases/download/0.3.0/turndown-cli-macos-x64"
              }
            ],
            "tarball_url": "https://api.github.com/repos/mgacy/TurndownCLI/tarball/0.3.0",
            "zipball_url": "https://api.github.com/repos/mgacy/TurndownCLI/zipball/0.3.0",
            "body": ""
          },
          {
            "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/173988284",
            "assets_url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/173988284/assets",
            "upload_url": "https://uploads.github.com/repos/mgacy/TurndownCLI/releases/173988284/assets{?name,label}",
            "html_url": "https://github.com/mgacy/TurndownCLI/releases/tag/0.2.0",
            "id": 173988284,
            "author": {
              "login": "github-actions[bot]",
              "id": 41898282,
              "node_id": "MDM6Qm90NDE4OTgyODI=",
              "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
              "gravatar_id": "",
              "url": "https://api.github.com/users/github-actions%5Bbot%5D",
              "html_url": "https://github.com/apps/github-actions",
              "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
              "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
              "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
              "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
              "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
              "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
              "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
              "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
              "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
              "type": "Bot",
              "user_view_type": "public",
              "site_admin": false
            },
            "node_id": "RE_kwDOKpSZH84KXtm8",
            "tag_name": "0.2.0",
            "target_commitish": "main",
            "name": "0.2.0",
            "draft": false,
            "prerelease": false,
            "created_at": "2024-09-07T23:32:07Z",
            "published_at": "2024-09-07T23:32:45Z",
            "assets": [
              {
                "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/assets/191145084",
                "id": 191145084,
                "node_id": "RA_kwDOKpSZH84LZKR8",
                "name": "turndown-cli-linux-arm64",
                "label": "",
                "uploader": {
                  "login": "github-actions[bot]",
                  "id": 41898282,
                  "node_id": "MDM6Qm90NDE4OTgyODI=",
                  "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
                  "gravatar_id": "",
                  "url": "https://api.github.com/users/github-actions%5Bbot%5D",
                  "html_url": "https://github.com/apps/github-actions",
                  "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
                  "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
                  "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
                  "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
                  "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
                  "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
                  "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
                  "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
                  "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
                  "type": "Bot",
                  "user_view_type": "public",
                  "site_admin": false
                },
                "content_type": "application/octet-stream",
                "state": "uploaded",
                "size": 46905175,
                "download_count": 1,
                "created_at": "2024-09-07T23:32:45Z",
                "updated_at": "2024-09-07T23:32:48Z",
                "browser_download_url": "https://github.com/mgacy/TurndownCLI/releases/download/0.2.0/turndown-cli-linux-arm64"
              },
              {
                "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/assets/191145086",
                "id": 191145086,
                "node_id": "RA_kwDOKpSZH84LZKR-",
                "name": "turndown-cli-macos-arm64",
                "label": "",
                "uploader": {
                  "login": "github-actions[bot]",
                  "id": 41898282,
                  "node_id": "MDM6Qm90NDE4OTgyODI=",
                  "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
                  "gravatar_id": "",
                  "url": "https://api.github.com/users/github-actions%5Bbot%5D",
                  "html_url": "https://github.com/apps/github-actions",
                  "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
                  "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
                  "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
                  "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
                  "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
                  "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
                  "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
                  "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
                  "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
                  "type": "Bot",
                  "user_view_type": "public",
                  "site_admin": false
                },
                "content_type": "application/octet-stream",
                "state": "uploaded",
                "size": 48719168,
                "download_count": 2,
                "created_at": "2024-09-07T23:32:45Z",
                "updated_at": "2024-09-07T23:32:47Z",
                "browser_download_url": "https://github.com/mgacy/TurndownCLI/releases/download/0.2.0/turndown-cli-macos-arm64"
              },
              {
                "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/assets/191145089",
                "id": 191145089,
                "node_id": "RA_kwDOKpSZH84LZKSB",
                "name": "turndown-cli-macos-x64",
                "label": "",
                "uploader": {
                  "login": "github-actions[bot]",
                  "id": 41898282,
                  "node_id": "MDM6Qm90NDE4OTgyODI=",
                  "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
                  "gravatar_id": "",
                  "url": "https://api.github.com/users/github-actions%5Bbot%5D",
                  "html_url": "https://github.com/apps/github-actions",
                  "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
                  "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
                  "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
                  "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
                  "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
                  "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
                  "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
                  "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
                  "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
                  "type": "Bot",
                  "user_view_type": "public",
                  "site_admin": false
                },
                "content_type": "application/octet-stream",
                "state": "uploaded",
                "size": 53804416,
                "download_count": 1,
                "created_at": "2024-09-07T23:32:45Z",
                "updated_at": "2024-09-07T23:32:48Z",
                "browser_download_url": "https://github.com/mgacy/TurndownCLI/releases/download/0.2.0/turndown-cli-macos-x64"
              }
            ],
            "tarball_url": "https://api.github.com/repos/mgacy/TurndownCLI/tarball/0.2.0",
            "zipball_url": "https://api.github.com/repos/mgacy/TurndownCLI/zipball/0.2.0",
            "body": ""
          },
          {
            "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/134237802",
            "assets_url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/134237802/assets",
            "upload_url": "https://uploads.github.com/repos/mgacy/TurndownCLI/releases/134237802/assets{?name,label}",
            "html_url": "https://github.com/mgacy/TurndownCLI/releases/tag/0.1.6",
            "id": 134237802,
            "author": {
              "login": "github-actions[bot]",
              "id": 41898282,
              "node_id": "MDM6Qm90NDE4OTgyODI=",
              "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
              "gravatar_id": "",
              "url": "https://api.github.com/users/github-actions%5Bbot%5D",
              "html_url": "https://github.com/apps/github-actions",
              "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
              "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
              "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
              "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
              "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
              "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
              "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
              "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
              "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
              "type": "Bot",
              "user_view_type": "public",
              "site_admin": false
            },
            "node_id": "RE_kwDOKpSZH84IAE5q",
            "tag_name": "0.1.6",
            "target_commitish": "main",
            "name": "0.1.6",
            "draft": false,
            "prerelease": false,
            "created_at": "2023-12-17T22:56:24Z",
            "published_at": "2023-12-17T22:56:56Z",
            "assets": [
              {
                "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/assets/141180766",
                "id": 141180766,
                "node_id": "RA_kwDOKpSZH84Iaj9e",
                "name": "turndown-cli-linux-arm64",
                "label": "",
                "uploader": {
                  "login": "github-actions[bot]",
                  "id": 41898282,
                  "node_id": "MDM6Qm90NDE4OTgyODI=",
                  "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
                  "gravatar_id": "",
                  "url": "https://api.github.com/users/github-actions%5Bbot%5D",
                  "html_url": "https://github.com/apps/github-actions",
                  "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
                  "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
                  "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
                  "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
                  "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
                  "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
                  "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
                  "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
                  "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
                  "type": "Bot",
                  "user_view_type": "public",
                  "site_admin": false
                },
                "content_type": "application/octet-stream",
                "state": "uploaded",
                "size": 46900201,
                "download_count": 3,
                "created_at": "2023-12-17T22:56:56Z",
                "updated_at": "2023-12-17T22:56:59Z",
                "browser_download_url": "https://github.com/mgacy/TurndownCLI/releases/download/0.1.6/turndown-cli-linux-arm64"
              },
              {
                "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/assets/141180765",
                "id": 141180765,
                "node_id": "RA_kwDOKpSZH84Iaj9d",
                "name": "turndown-cli-macos-arm64",
                "label": "",
                "uploader": {
                  "login": "github-actions[bot]",
                  "id": 41898282,
                  "node_id": "MDM6Qm90NDE4OTgyODI=",
                  "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
                  "gravatar_id": "",
                  "url": "https://api.github.com/users/github-actions%5Bbot%5D",
                  "html_url": "https://github.com/apps/github-actions",
                  "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
                  "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
                  "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
                  "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
                  "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
                  "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
                  "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
                  "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
                  "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
                  "type": "Bot",
                  "user_view_type": "public",
                  "site_admin": false
                },
                "content_type": "application/octet-stream",
                "state": "uploaded",
                "size": 48714160,
                "download_count": 15,
                "created_at": "2023-12-17T22:56:56Z",
                "updated_at": "2023-12-17T22:56:58Z",
                "browser_download_url": "https://github.com/mgacy/TurndownCLI/releases/download/0.1.6/turndown-cli-macos-arm64"
              },
              {
                "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/assets/141180767",
                "id": 141180767,
                "node_id": "RA_kwDOKpSZH84Iaj9f",
                "name": "turndown-cli-macos-x64",
                "label": "",
                "uploader": {
                  "login": "github-actions[bot]",
                  "id": 41898282,
                  "node_id": "MDM6Qm90NDE4OTgyODI=",
                  "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
                  "gravatar_id": "",
                  "url": "https://api.github.com/users/github-actions%5Bbot%5D",
                  "html_url": "https://github.com/apps/github-actions",
                  "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
                  "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
                  "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
                  "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
                  "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
                  "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
                  "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
                  "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
                  "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
                  "type": "Bot",
                  "user_view_type": "public",
                  "site_admin": false
                },
                "content_type": "application/octet-stream",
                "state": "uploaded",
                "size": 53799472,
                "download_count": 4,
                "created_at": "2023-12-17T22:56:56Z",
                "updated_at": "2023-12-17T22:56:59Z",
                "browser_download_url": "https://github.com/mgacy/TurndownCLI/releases/download/0.1.6/turndown-cli-macos-x64"
              }
            ],
            "tarball_url": "https://api.github.com/repos/mgacy/TurndownCLI/tarball/0.1.6",
            "zipball_url": "https://api.github.com/repos/mgacy/TurndownCLI/zipball/0.1.6",
            "body": ""
          }
        ]
        """

    static let gitHubUserJSON = """
        {
          "login": "test",
          "id": 1,
          "node_id": "test",
          "avatar_url": "https://example.com",
          "gravatar_id": "",
          "url": "https://example.com",
          "html_url": "https://example.com",
          "followers_url": "https://example.com",
          "following_url": "https://example.com",
          "gists_url": "https://example.com",
          "starred_url": "https://example.com",
          "subscriptions_url": "https://example.com",
          "organizations_url": "https://example.com",
          "repos_url": "https://example.com",
          "events_url": "https://example.com",
          "received_events_url": "https://example.com",
          "type": "User",
          "site_admin": false
        }
        """

    static let latestGitHubReleaseJSON = """
        {
          "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/201856491",
          "assets_url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/201856491/assets",
          "upload_url": "https://uploads.github.com/repos/mgacy/TurndownCLI/releases/201856491/assets{?name,label}",
          "html_url": "https://github.com/mgacy/TurndownCLI/releases/tag/0.3.0",
          "id": 201856491,
          "author": {
            "login": "github-actions[bot]",
            "id": 41898282,
            "node_id": "MDM6Qm90NDE4OTgyODI=",
            "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
            "gravatar_id": "",
            "url": "https://api.github.com/users/github-actions%5Bbot%5D",
            "html_url": "https://github.com/apps/github-actions",
            "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
            "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
            "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
            "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
            "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
            "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
            "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
            "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
            "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
            "type": "Bot",
            "user_view_type": "public",
            "site_admin": false
          },
          "node_id": "RE_kwDOKpSZH84MCBXr",
          "tag_name": "0.3.0",
          "target_commitish": "main",
          "name": "0.3.0",
          "draft": false,
          "prerelease": false,
          "created_at": "2025-02-22T17:59:25Z",
          "published_at": "2025-02-22T18:00:01Z",
          "assets": [
            {
              "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/assets/231627389",
              "id": 231627389,
              "node_id": "RA_kwDOKpSZH84Nzlp9",
              "name": "turndown-cli-linux-arm64",
              "label": "",
              "uploader": {
                "login": "github-actions[bot]",
                "id": 41898282,
                "node_id": "MDM6Qm90NDE4OTgyODI=",
                "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
                "gravatar_id": "",
                "url": "https://api.github.com/users/github-actions%5Bbot%5D",
                "html_url": "https://github.com/apps/github-actions",
                "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
                "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
                "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
                "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
                "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
                "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
                "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
                "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
                "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
                "type": "Bot",
                "user_view_type": "public",
                "site_admin": false
              },
              "content_type": "application/octet-stream",
              "state": "uploaded",
              "size": 46908448,
              "download_count": 0,
              "created_at": "2025-02-22T18:00:01Z",
              "updated_at": "2025-02-22T18:00:04Z",
              "browser_download_url": "https://github.com/mgacy/TurndownCLI/releases/download/0.3.0/turndown-cli-linux-arm64"
            },
            {
              "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/assets/231627388",
              "id": 231627388,
              "node_id": "RA_kwDOKpSZH84Nzlp8",
              "name": "turndown-cli-macos-arm64",
              "label": "",
              "uploader": {
                "login": "github-actions[bot]",
                "id": 41898282,
                "node_id": "MDM6Qm90NDE4OTgyODI=",
                "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
                "gravatar_id": "",
                "url": "https://api.github.com/users/github-actions%5Bbot%5D",
                "html_url": "https://github.com/apps/github-actions",
                "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
                "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
                "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
                "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
                "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
                "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
                "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
                "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
                "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
                "type": "Bot",
                "user_view_type": "public",
                "site_admin": false
              },
              "content_type": "application/octet-stream",
              "state": "uploaded",
              "size": 48722464,
              "download_count": 0,
              "created_at": "2025-02-22T18:00:01Z",
              "updated_at": "2025-02-22T18:00:04Z",
              "browser_download_url": "https://github.com/mgacy/TurndownCLI/releases/download/0.3.0/turndown-cli-macos-arm64"
            },
            {
              "url": "https://api.github.com/repos/mgacy/TurndownCLI/releases/assets/231627387",
              "id": 231627387,
              "node_id": "RA_kwDOKpSZH84Nzlp7",
              "name": "turndown-cli-macos-x64",
              "label": "",
              "uploader": {
                "login": "github-actions[bot]",
                "id": 41898282,
                "node_id": "MDM6Qm90NDE4OTgyODI=",
                "avatar_url": "https://avatars.githubusercontent.com/in/15368?v=4",
                "gravatar_id": "",
                "url": "https://api.github.com/users/github-actions%5Bbot%5D",
                "html_url": "https://github.com/apps/github-actions",
                "followers_url": "https://api.github.com/users/github-actions%5Bbot%5D/followers",
                "following_url": "https://api.github.com/users/github-actions%5Bbot%5D/following{/other_user}",
                "gists_url": "https://api.github.com/users/github-actions%5Bbot%5D/gists{/gist_id}",
                "starred_url": "https://api.github.com/users/github-actions%5Bbot%5D/starred{/owner}{/repo}",
                "subscriptions_url": "https://api.github.com/users/github-actions%5Bbot%5D/subscriptions",
                "organizations_url": "https://api.github.com/users/github-actions%5Bbot%5D/orgs",
                "repos_url": "https://api.github.com/users/github-actions%5Bbot%5D/repos",
                "events_url": "https://api.github.com/users/github-actions%5Bbot%5D/events{/privacy}",
                "received_events_url": "https://api.github.com/users/github-actions%5Bbot%5D/received_events",
                "type": "Bot",
                "user_view_type": "public",
                "site_admin": false
              },
              "content_type": "application/octet-stream",
              "state": "uploaded",
              "size": 53807728,
              "download_count": 0,
              "created_at": "2025-02-22T18:00:01Z",
              "updated_at": "2025-02-22T18:00:04Z",
              "browser_download_url": "https://github.com/mgacy/TurndownCLI/releases/download/0.3.0/turndown-cli-macos-x64"
            }
          ],
          "tarball_url": "https://api.github.com/repos/mgacy/TurndownCLI/tarball/0.3.0",
          "zipball_url": "https://api.github.com/repos/mgacy/TurndownCLI/zipball/0.3.0",
          "body": ""
        }
        """

    // MARK: - Edge Case JSON Fixtures

    static let releaseWithNoAssetsJSON = """
        {
          "url": "https://api.github.com/repos/test/repo/releases/1",
          "assets_url": "https://api.github.com/repos/test/repo/releases/1/assets",
          "upload_url": "https://uploads.github.com/repos/test/repo/releases/1/assets{?name,label}",
          "html_url": "https://github.com/test/repo/releases/tag/1.0.0",
          "id": 1,
          "author": {
            "login": "test-user",
            "id": 1,
            "node_id": "MDQ6VXNlcjE=",
            "avatar_url": "https://avatars.githubusercontent.com/u/1?v=4",
            "gravatar_id": "",
            "url": "https://api.github.com/users/test-user",
            "html_url": "https://github.com/test-user",
            "followers_url": "https://api.github.com/users/test-user/followers",
            "following_url": "https://api.github.com/users/test-user/following{/other_user}",
            "gists_url": "https://api.github.com/users/test-user/gists{/gist_id}",
            "starred_url": "https://api.github.com/users/test-user/starred{/owner}{/repo}",
            "subscriptions_url": "https://api.github.com/users/test-user/subscriptions",
            "organizations_url": "https://api.github.com/users/test-user/orgs",
            "repos_url": "https://api.github.com/users/test-user/repos",
            "events_url": "https://api.github.com/users/test-user/events{/privacy}",
            "received_events_url": "https://api.github.com/users/test-user/received_events",
            "type": "User",
            "user_view_type": "public",
            "site_admin": false
          },
          "node_id": "RE_kwDOTest1",
          "tag_name": "1.0.0",
          "target_commitish": "main",
          "name": "1.0.0",
          "draft": false,
          "prerelease": false,
          "created_at": "2025-11-22T20:00:00Z",
          "published_at": "2025-11-22T20:00:00Z",
          "assets": [],
          "tarball_url": "https://api.github.com/repos/test/repo/tarball/1.0.0",
          "zipball_url": "https://api.github.com/repos/test/repo/zipball/1.0.0",
          "body": "Release with no binary assets"
        }
        """

    static let releaseWithVPrefixJSON = """
        {
          "url": "https://api.github.com/repos/test/repo/releases/2",
          "assets_url": "https://api.github.com/repos/test/repo/releases/2/assets",
          "upload_url": "https://uploads.github.com/repos/test/repo/releases/2/assets{?name,label}",
          "html_url": "https://github.com/test/repo/releases/tag/v2.0.0",
          "id": 2,
          "author": {
            "login": "test-user",
            "id": 1,
            "node_id": "MDQ6VXNlcjE=",
            "avatar_url": "https://avatars.githubusercontent.com/u/1?v=4",
            "gravatar_id": "",
            "url": "https://api.github.com/users/test-user",
            "html_url": "https://github.com/test-user",
            "followers_url": "https://api.github.com/users/test-user/followers",
            "following_url": "https://api.github.com/users/test-user/following{/other_user}",
            "gists_url": "https://api.github.com/users/test-user/gists{/gist_id}",
            "starred_url": "https://api.github.com/users/test-user/starred{/owner}{/repo}",
            "subscriptions_url": "https://api.github.com/users/test-user/subscriptions",
            "organizations_url": "https://api.github.com/users/test-user/orgs",
            "repos_url": "https://api.github.com/users/test-user/repos",
            "events_url": "https://api.github.com/users/test-user/events{/privacy}",
            "received_events_url": "https://api.github.com/users/test-user/received_events",
            "type": "User",
            "user_view_type": "public",
            "site_admin": false
          },
          "node_id": "RE_kwDOTest2",
          "tag_name": "v2.0.0",
          "target_commitish": "main",
          "name": "v2.0.0",
          "draft": false,
          "prerelease": false,
          "created_at": "2025-11-22T21:00:00Z",
          "published_at": "2025-11-22T21:00:00Z",
          "assets": [
            {
              "url": "https://api.github.com/repos/test/repo/releases/assets/100",
              "id": 100,
              "node_id": "RA_kwDOTest100",
              "name": "app-macos-arm64",
              "label": "",
              "uploader": {
                "login": "test-user",
                "id": 1,
                "node_id": "MDQ6VXNlcjE=",
                "avatar_url": "https://avatars.githubusercontent.com/u/1?v=4",
                "gravatar_id": "",
                "url": "https://api.github.com/users/test-user",
                "html_url": "https://github.com/test-user",
                "followers_url": "https://api.github.com/users/test-user/followers",
                "following_url": "https://api.github.com/users/test-user/following{/other_user}",
                "gists_url": "https://api.github.com/users/test-user/gists{/gist_id}",
                "starred_url": "https://api.github.com/users/test-user/starred{/owner}{/repo}",
                "subscriptions_url": "https://api.github.com/users/test-user/subscriptions",
                "organizations_url": "https://api.github.com/users/test-user/orgs",
                "repos_url": "https://api.github.com/users/test-user/repos",
                "events_url": "https://api.github.com/users/test-user/events{/privacy}",
                "received_events_url": "https://api.github.com/users/test-user/received_events",
                "type": "User",
                "user_view_type": "public",
                "site_admin": false
              },
              "content_type": "application/octet-stream",
              "state": "uploaded",
              "size": 1000000,
              "download_count": 0,
              "created_at": "2025-11-22T21:00:00Z",
              "updated_at": "2025-11-22T21:00:00Z",
              "browser_download_url": "https://github.com/test/repo/releases/download/v2.0.0/app-macos-arm64"
            }
          ],
          "tarball_url": "https://api.github.com/repos/test/repo/tarball/v2.0.0",
          "zipball_url": "https://api.github.com/repos/test/repo/zipball/v2.0.0",
          "body": "Release with v prefix in version tag"
        }
        """

    static let releaseWithDuplicateAssetsJSON = """
        {
          "url": "https://api.github.com/repos/test/repo/releases/3",
          "assets_url": "https://api.github.com/repos/test/repo/releases/3/assets",
          "upload_url": "https://uploads.github.com/repos/test/repo/releases/3/assets{?name,label}",
          "html_url": "https://github.com/test/repo/releases/tag/3.0.0",
          "id": 3,
          "author": {
            "login": "test-user",
            "id": 1,
            "node_id": "MDQ6VXNlcjE=",
            "avatar_url": "https://avatars.githubusercontent.com/u/1?v=4",
            "gravatar_id": "",
            "url": "https://api.github.com/users/test-user",
            "html_url": "https://github.com/test-user",
            "followers_url": "https://api.github.com/users/test-user/followers",
            "following_url": "https://api.github.com/users/test-user/following{/other_user}",
            "gists_url": "https://api.github.com/users/test-user/gists{/gist_id}",
            "starred_url": "https://api.github.com/users/test-user/starred{/owner}{/repo}",
            "subscriptions_url": "https://api.github.com/users/test-user/subscriptions",
            "organizations_url": "https://api.github.com/users/test-user/orgs",
            "repos_url": "https://api.github.com/users/test-user/repos",
            "events_url": "https://api.github.com/users/test-user/events{/privacy}",
            "received_events_url": "https://api.github.com/users/test-user/received_events",
            "type": "User",
            "user_view_type": "public",
            "site_admin": false
          },
          "node_id": "RE_kwDOTest3",
          "tag_name": "3.0.0",
          "target_commitish": "main",
          "name": "3.0.0",
          "draft": false,
          "prerelease": false,
          "created_at": "2025-11-22T22:00:00Z",
          "published_at": "2025-11-22T22:00:00Z",
          "assets": [
            {
              "url": "https://api.github.com/repos/test/repo/releases/assets/200",
              "id": 200,
              "node_id": "RA_kwDOTest200",
              "name": "app-macos-arm64",
              "label": "",
              "uploader": {
                "login": "test-user",
                "id": 1,
                "node_id": "MDQ6VXNlcjE=",
                "avatar_url": "https://avatars.githubusercontent.com/u/1?v=4",
                "gravatar_id": "",
                "url": "https://api.github.com/users/test-user",
                "html_url": "https://github.com/test-user",
                "followers_url": "https://api.github.com/users/test-user/followers",
                "following_url": "https://api.github.com/users/test-user/following{/other_user}",
                "gists_url": "https://api.github.com/users/test-user/gists{/gist_id}",
                "starred_url": "https://api.github.com/users/test-user/starred{/owner}{/repo}",
                "subscriptions_url": "https://api.github.com/users/test-user/subscriptions",
                "organizations_url": "https://api.github.com/users/test-user/orgs",
                "repos_url": "https://api.github.com/users/test-user/repos",
                "events_url": "https://api.github.com/users/test-user/events{/privacy}",
                "received_events_url": "https://api.github.com/users/test-user/received_events",
                "type": "User",
                "user_view_type": "public",
                "site_admin": false
              },
              "content_type": "application/octet-stream",
              "state": "uploaded",
              "size": 1000000,
              "download_count": 0,
              "created_at": "2025-11-22T22:00:00Z",
              "updated_at": "2025-11-22T22:00:00Z",
              "browser_download_url": "https://github.com/test/repo/releases/download/3.0.0/app-macos-arm64"
            },
            {
              "url": "https://api.github.com/repos/test/repo/releases/assets/201",
              "id": 201,
              "node_id": "RA_kwDOTest201",
              "name": "app-alternate-macos-arm64",
              "label": "",
              "uploader": {
                "login": "test-user",
                "id": 1,
                "node_id": "MDQ6VXNlcjE=",
                "avatar_url": "https://avatars.githubusercontent.com/u/1?v=4",
                "gravatar_id": "",
                "url": "https://api.github.com/users/test-user",
                "html_url": "https://github.com/test-user",
                "followers_url": "https://api.github.com/users/test-user/followers",
                "following_url": "https://api.github.com/users/test-user/following{/other_user}",
                "gists_url": "https://api.github.com/users/test-user/gists{/gist_id}",
                "starred_url": "https://api.github.com/users/test-user/starred{/owner}{/repo}",
                "subscriptions_url": "https://api.github.com/users/test-user/subscriptions",
                "organizations_url": "https://api.github.com/users/test-user/orgs",
                "repos_url": "https://api.github.com/users/test-user/repos",
                "events_url": "https://api.github.com/users/test-user/events{/privacy}",
                "received_events_url": "https://api.github.com/users/test-user/received_events",
                "type": "User",
                "user_view_type": "public",
                "site_admin": false
              },
              "content_type": "application/octet-stream",
              "state": "uploaded",
              "size": 1000000,
              "download_count": 0,
              "created_at": "2025-11-22T22:00:00Z",
              "updated_at": "2025-11-22T22:00:00Z",
              "browser_download_url": "https://github.com/test/repo/releases/download/3.0.0/app-alternate-macos-arm64"
            }
          ],
          "tarball_url": "https://api.github.com/repos/test/repo/tarball/3.0.0",
          "zipball_url": "https://api.github.com/repos/test/repo/zipball/3.0.0",
          "body": "Release with multiple assets matching same platform"
        }
        """

    static let windowsReleaseJSON = """
        {
          "url": "https://api.github.com/repos/test/repo/releases/4",
          "assets_url": "https://api.github.com/repos/test/repo/releases/4/assets",
          "upload_url": "https://uploads.github.com/repos/test/repo/releases/4/assets{?name,label}",
          "html_url": "https://github.com/test/repo/releases/tag/4.0.0",
          "id": 4,
          "author": {
            "login": "test-user",
            "id": 1,
            "node_id": "MDQ6VXNlcjE=",
            "avatar_url": "https://avatars.githubusercontent.com/u/1?v=4",
            "gravatar_id": "",
            "url": "https://api.github.com/users/test-user",
            "html_url": "https://github.com/test-user",
            "followers_url": "https://api.github.com/users/test-user/followers",
            "following_url": "https://api.github.com/users/test-user/following{/other_user}",
            "gists_url": "https://api.github.com/users/test-user/gists{/gist_id}",
            "starred_url": "https://api.github.com/users/test-user/starred{/owner}{/repo}",
            "subscriptions_url": "https://api.github.com/users/test-user/subscriptions",
            "organizations_url": "https://api.github.com/users/test-user/orgs",
            "repos_url": "https://api.github.com/users/test-user/repos",
            "events_url": "https://api.github.com/users/test-user/events{/privacy}",
            "received_events_url": "https://api.github.com/users/test-user/received_events",
            "type": "User",
            "user_view_type": "public",
            "site_admin": false
          },
          "node_id": "RE_kwDOTest4",
          "tag_name": "4.0.0",
          "target_commitish": "main",
          "name": "4.0.0",
          "draft": false,
          "prerelease": false,
          "created_at": "2025-11-22T23:00:00Z",
          "published_at": "2025-11-22T23:00:00Z",
          "assets": [
            {
              "url": "https://api.github.com/repos/test/repo/releases/assets/300",
              "id": 300,
              "node_id": "RA_kwDOTest300",
              "name": "app-windows-x64.exe",
              "label": "",
              "uploader": {
                "login": "test-user",
                "id": 1,
                "node_id": "MDQ6VXNlcjE=",
                "avatar_url": "https://avatars.githubusercontent.com/u/1?v=4",
                "gravatar_id": "",
                "url": "https://api.github.com/users/test-user",
                "html_url": "https://github.com/test-user",
                "followers_url": "https://api.github.com/users/test-user/followers",
                "following_url": "https://api.github.com/users/test-user/following{/other_user}",
                "gists_url": "https://api.github.com/users/test-user/gists{/gist_id}",
                "starred_url": "https://api.github.com/users/test-user/starred{/owner}{/repo}",
                "subscriptions_url": "https://api.github.com/users/test-user/subscriptions",
                "organizations_url": "https://api.github.com/users/test-user/orgs",
                "repos_url": "https://api.github.com/users/test-user/repos",
                "events_url": "https://api.github.com/users/test-user/events{/privacy}",
                "received_events_url": "https://api.github.com/users/test-user/received_events",
                "type": "User",
                "user_view_type": "public",
                "site_admin": false
              },
              "content_type": "application/octet-stream",
              "state": "uploaded",
              "size": 1000000,
              "download_count": 0,
              "created_at": "2025-11-22T23:00:00Z",
              "updated_at": "2025-11-22T23:00:00Z",
              "browser_download_url": "https://github.com/test/repo/releases/download/4.0.0/app-windows-x64.exe"
            }
          ],
          "tarball_url": "https://api.github.com/repos/test/repo/tarball/4.0.0",
          "zipball_url": "https://api.github.com/repos/test/repo/zipball/4.0.0",
          "body": "Windows x64 release"
        }
        """
}
// swiftlint:enable file_length
