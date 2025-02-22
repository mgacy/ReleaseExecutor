//
//  GitHubModels.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/17/23.
//

import Foundation

public struct GitHubUser: Codable, Sendable {
    public let login: String
    public let id: Int
    public let nodeID: String
    public let avatarURL: URL
    public let gravatarID: String
    public let url: URL
    public let htmlURL: URL
    public let followersURL: URL
    public let followingURL: String
    public let gistsURL: String
    public let starredURL: String
    public let subscriptionsURL: URL
    public let organizationsURL: URL
    public let reposURL: URL
    public let eventsURL: String
    public let receivedEventsURL: URL
    public let type: String
    public let siteAdmin: Bool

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

public struct GitHubRelease: Codable {

    public struct Asset: Codable, Sendable {
        public let url: URL
        public let id: Int
        public let nodeID: String
        public let name: String
        public let label: String
        public let uploader: GitHubUser
        public let contentType: String
        public let state: String
        public let size: Int
        public let downloadCount: Int
        public let createdAt: Date
        public let updatedAt: Date
        public let browserDownloadURL: URL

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

    public let url: URL
    public let assetsURL: URL
    public let uploadURL: String
    public let htmlURL: URL
    public let id: Int
    public let author: GitHubUser
    public let nodeID: String
    public let tagName: String
    public let targetCommitish: String
    public let name: String
    public let draft: Bool
    public let prerelease: Bool
    public let createdAt: Date
    public let publishedAt: Date
    public let assets: [Asset]
    public let tarballURL: URL
    public let zipballURL: URL
    public let body: String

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
        first { $0.tagName == version || $0.tagName == "v\(version)" }
    }
}

extension Array where Element == GitHubRelease.Asset {
    func platform(_ platform: Platform) throws -> GitHubRelease.Asset? {
        let matches = filter { $0.name.contains("-" + platform.os.rawValue) && $0.name.contains(platform.architecture.rawValue) }
        if matches.count > 1 {
            let candidates = matches.map { $0.name }
            throw "Found multiple binary candidates: \(candidates)"
        }
        return matches.first
    }
}
