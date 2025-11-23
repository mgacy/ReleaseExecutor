//
//  ReleaseProvider.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 3/6/24.
//

import Foundation

/// A class of types that provide release information.
public protocol ReleaseProvider: Sendable {    
    /// Returns the version of the latest release.
    ///
    /// - Returns: The latest release version string.
    func latest() async throws -> String

    /// Returns a release asset for the specified platform and version.
    ///
    /// - Parameters:
    ///   - platform: The platform for which to retrieve the asset.
    ///   - version: The version of the release.
    /// - Returns: The release asset.
    func asset(_ platform: Platform, version: ReleaseVersion) async throws -> ReleaseAsset
}
