//
//  GitHubModels.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/17/23.
//

import Foundation

/// A user on GitHub.
public struct GitHubUser: Codable, Sendable {
    /// The login of the user.
    public let login: String

    /// The ID of the user.
    public let id: Int

    /// The node ID of the user.
    public let nodeID: String

    /// The URL for the user's avatar.
    public let avatarURL: URL

    /// The gravatar ID of the user.
    public let gravatarID: String

    /// The URL for the user's profile.
    public let url: URL

    /// The URL for the user's profile on GitHub.
    public let htmlURL: URL

    /// The URL for the user's followers.
    public let followersURL: URL

    /// The URL for the user's following.
    public let followingURL: String

    /// The URL for the user's gists.
    public let gistsURL: String

    /// The URL for the user's starred items.
    public let starredURL: String

    /// The URL for the user's subscriptions.
    public let subscriptionsURL: URL

    /// The URL for the user's organizations.
    public let organizationsURL: URL

    /// The URL for the user's repositories.
    public let reposURL: URL

    /// The URL for the user's events.
    public let eventsURL: String

    /// The URL for the user's received events.
    public let receivedEventsURL: URL

    /// The type of the user.
    public let type: String

    /// Indicates whether the user is a site administrator.
    public let siteAdmin: Bool

    /// Creates a new instance of `GitHubUser`.
    ///
    /// - Parameters:
    ///   - login: The login of the user.
    ///   - id: The ID of the user.
    ///   - nodeID: The node ID of the user.
    ///   - avatarURL: The URL for the user's avatar.
    ///   - gravatarID: The gravatar ID of the user.
    ///   - url: The URL for the user's profile.
    ///   - htmlURL: The URL for the user's profile on GitHub.
    ///   - followersURL: The URL for the user's followers.
    ///   - followingURL: The URL for the user's following.
    ///   - gistsURL: The URL for the user's gists.
    ///   - starredURL: The URL for the user's starred items.
    ///   - subscriptionsURL: The URL for the user's subscriptions.
    ///   - organizationsURL: The URL for the user's organizations.
    ///   - reposURL: The URL for the user's repositories.
    ///   - eventsURL: The URL for the user's events.
    ///   - receivedEventsURL: The URL for the user's received events.
    ///   - type: The type of the user.
    ///   - siteAdmin: Indicates whether the user is a site administrator.
    public init(
        login: String,
        id: Int,
        nodeID: String,
        avatarURL: URL,
        gravatarID: String,
        url: URL,
        htmlURL: URL,
        followersURL: URL,
        followingURL: String,
        gistsURL: String,
        starredURL: String,
        subscriptionsURL: URL,
        organizationsURL: URL,
        reposURL: URL,
        eventsURL: String,
        receivedEventsURL: URL,
        type: String,
        siteAdmin: Bool
    ) {
        self.login = login
        self.id = id
        self.nodeID = nodeID
        self.avatarURL = avatarURL
        self.gravatarID = gravatarID
        self.url = url
        self.htmlURL = htmlURL
        self.followersURL = followersURL
        self.followingURL = followingURL
        self.gistsURL = gistsURL
        self.starredURL = starredURL
        self.subscriptionsURL = subscriptionsURL
        self.organizationsURL = organizationsURL
        self.reposURL = reposURL
        self.eventsURL = eventsURL
        self.receivedEventsURL = receivedEventsURL
        self.type = type
        self.siteAdmin = siteAdmin
    }

    private enum CodingKeys: String, CodingKey {
        case login
        case id
        case nodeID = "node_id"
        case avatarURL = "avatar_url"
        case gravatarID = "gravatar_id"
        case url
        case htmlURL = "html_url"
        case followersURL = "followers_url"
        case followingURL = "following_url"
        case gistsURL = "gists_url"
        case starredURL = "starred_url"
        case subscriptionsURL = "subscriptions_url"
        case organizationsURL = "organizations_url"
        case reposURL = "repos_url"
        case eventsURL = "events_url"
        case receivedEventsURL = "received_events_url"
        case type
        case siteAdmin = "site_admin"
    }
}

/// A GitHub release.
public struct GitHubRelease: Codable, Sendable {

    /// An asset associated with a GitHub release.
    public struct Asset: Codable, Sendable {
        /// The URL for the asset.
        public let url: URL

        /// The ID of the asset.
        public let id: Int

        /// The node ID of the asset.
        public let nodeID: String

        /// The name of the asset.
        public let name: String

        /// The label of the asset.
        public let label: String

        /// The user who uploaded the asset.
        public let uploader: GitHubUser

        /// The content type of the asset.
        public let contentType: String

        /// The state of the asset.
        public let state: String

        /// The size of the asset.
        public let size: Int

        /// The number of times the asset has been downloaded.
        public let downloadCount: Int

        /// The date the asset was created.
        public let createdAt: Date

        /// The date the asset was updated.
        public let updatedAt: Date

        /// The URL for downloading the asset in the browser.
        public let browserDownloadURL: URL

        /// Creates a new instance of `Asset`.
        ///
        /// - Parameters:
        ///   - url: The URL for the asset.
        ///   - id: The ID of the asset.
        ///   - nodeID: The node ID of the asset.
        ///   - name: The name of the asset.
        ///   - label: The label of the asset.
        ///   - uploader: The user who uploaded the asset.
        ///   - contentType: The content type of the asset.
        ///   - state: The state of the asset.
        ///   - size: The size of the asset.
        ///   - downloadCount: The number of times the asset has been downloaded.
        ///   - createdAt: The date the asset was created.
        ///   - updatedAt: The date the asset was updated.
        ///   - browserDownloadURL: The URL for downloading the asset in the browser.
        public init(
            url: URL,
            id: Int,
            nodeID: String,
            name: String,
            label: String,
            uploader: GitHubUser,
            contentType: String,
            state: String,
            size: Int,
            downloadCount: Int,
            createdAt: Date,
            updatedAt: Date,
            browserDownloadURL: URL
        ) {
            self.url = url
            self.id = id
            self.nodeID = nodeID
            self.name = name
            self.label = label
            self.uploader = uploader
            self.contentType = contentType
            self.state = state
            self.size = size
            self.downloadCount = downloadCount
            self.createdAt = createdAt
            self.updatedAt = updatedAt
            self.browserDownloadURL = browserDownloadURL
        }

        private enum CodingKeys: String, CodingKey {
            case url
            case id
            case nodeID = "node_id"
            case name
            case label
            case uploader
            case contentType = "content_type"
            case state
            case size
            case downloadCount = "download_count"
            case createdAt = "created_at"
            case updatedAt = "updated_at"
            case browserDownloadURL = "browser_download_url"
        }
    }

    /// The URL for the release.
    public let url: URL

    /// The URL for the release's assets.
    public let assetsURL: URL

    /// The URL for uploading assets to the release.
    public let uploadURL: String

    /// The URL for the release on GitHub.
    public let htmlURL: URL

    /// The ID of the release.
    public let id: Int

    /// The user who created the release.
    public let author: GitHubUser

    /// The node ID of the release.
    public let nodeID: String

    /// The name of the tag.
    public let tagName: String

    /// Specifies the commitish value that determines where the Git tag is created from.
    public let targetCommitish: String

    /// The name of the release.
    public let name: String

    /// Indicates whether the release is a draft.
    public let draft: Bool

    /// Indicates whether the release is a prerelease.
    public let prerelease: Bool

    /// The date the release was created.
    public let createdAt: Date

    /// The date the release was published.
    public let publishedAt: Date

    /// The assets associated with the release.
    public let assets: [Asset]

    /// The URL for the release's tarball.
    public let tarballURL: URL

    /// The URL for the release's zipball.
    public let zipballURL: URL

    /// The body of the release.
    public let body: String

    /// Creates a new instance of `GitHubRelease`.
    ///
    /// - Parameters:
    ///   - url: The URL for the release.
    ///   - assetsURL: The URL for the release's assets.
    ///   - uploadURL: The URL for uploading assets to the release.
    ///   - htmlURL: The URL for the release on GitHub.
    ///   - id: The ID of the release.
    ///   - author: The user who created the release.
    ///   - nodeID: The node ID of the release.
    ///   - tagName: The name of the tag.
    ///   - targetCommitish: Specifies the commitish value that determines where the Git tag is created from.
    ///   - name: The name of the release.
    ///   - draft: Indicates whether the release is a draft.
    ///   - prerelease: Indicates whether the release is a prerelease.
    ///   - createdAt: The date the release was created.
    ///   - publishedAt: The date the release was published.
    ///   - assets: The assets associated with the release.
    ///   - tarballURL: The URL for the release's tarball.
    ///   - zipballURL: The URL for the release's zipball.
    ///   - body: The body of the release.
    public init(
        url: URL,
        assetsURL: URL,
        uploadURL: String,
        htmlURL: URL,
        id: Int,
        author: GitHubUser,
        nodeID: String,
        tagName: String,
        targetCommitish: String,
        name: String,
        draft: Bool,
        prerelease: Bool,
        createdAt: Date,
        publishedAt: Date,
        assets: [Asset],
        tarballURL: URL,
        zipballURL: URL,
        body: String
    ) {
        self.url = url
        self.assetsURL = assetsURL
        self.uploadURL = uploadURL
        self.htmlURL = htmlURL
        self.id = id
        self.author = author
        self.nodeID = nodeID
        self.tagName = tagName
        self.targetCommitish = targetCommitish
        self.name = name
        self.draft = draft
        self.prerelease = prerelease
        self.createdAt = createdAt
        self.publishedAt = publishedAt
        self.assets = assets
        self.tarballURL = tarballURL
        self.zipballURL = zipballURL
        self.body = body
    }

    private enum CodingKeys: String, CodingKey {
        case url
        case assetsURL = "assets_url"
        case uploadURL = "upload_url"
        case htmlURL = "html_url"
        case id
        case author
        case nodeID = "node_id"
        case tagName = "tag_name"
        case targetCommitish = "target_commitish"
        case name
        case draft
        case prerelease
        case createdAt = "created_at"
        case publishedAt = "published_at"
        case assets
        case tarballURL = "tarball_url"
        case zipballURL = "zipball_url"
        case body
    }
}

// MARK: - Helpers

extension Array where Element == GitHubRelease {
    func release(_ version: String) -> GitHubRelease? {
        // TODO: throw error if there are multiple matches(?)
        // filter { $0.tagName == version || $0.tagName == "v\(version)" }.first
        // TODO: simply try `contains`?
        first { $0.tagName == version || $0.tagName == "v\(version)" }
    }
}

extension Array where Element == GitHubRelease.Asset {
    func platform(_ platform: Platform) throws -> GitHubRelease.Asset? {
        let matches = filter { asset in
            let name = asset.name.lowercased()
            let os = platform.os.rawValue.lowercased()

            // OS requires delimiter prefix
            let osMatches = name.contains("-" + os) || name.contains("_" + os)

            // Architecture requires delimiter prefix (prevents false positives)
            let archMatches = platform.architecture.nameVariants.contains { variant in
                name.contains("-" + variant.lowercased())
                || name.contains("_" + variant.lowercased())
            }

            return osMatches && archMatches
        }
        if matches.count > 1 {
            let candidates = matches.map { $0.name }
            throw ReleaseExecutorError.multipleAssetCandidates(candidates)
        }
        return matches.first
    }
}
