//
//  ReleaseVersion.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/17/23.
//

import Foundation

/// The different ways to specify a release version.
public enum ReleaseVersion: Equatable, Sendable {
    /// The latest release.
    case latest
    /// An exact release version.
    case exact(String)
}
