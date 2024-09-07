//
//  ReleaseAsset.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 3/6/24.
//

import Foundation

/// A release asset.
public struct ReleaseAsset: Codable, Equatable, Sendable {
    /// The version of the release.
    public let version: String

    /// The name of the asset.
    public let name: String

    /// The URL of the asset.
    public let url: URL

    /// Creates a new release asset.
    ///
    /// - Parameters:
    ///   - version: The version of the release.
    ///   - name: The name of the asset.
    ///   - url:  The URL of the asset.
    public init(version: String, name: String, url: URL) {
        self.version = version
        self.name = name
        self.url = url
    }
}
