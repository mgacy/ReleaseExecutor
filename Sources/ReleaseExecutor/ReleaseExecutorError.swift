//
//  ReleaseExecutorError.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 11/22/24.
//

import Foundation
import TSCBasic

/// Errors that can occur during release execution workflow.
public enum ReleaseExecutorError: Error, LocalizedError {
    /// Asset not found for the specified platform and version.
    case assetNotFound(platform: Platform, version: String)
    /// Invalid URL provided.
    case invalidURL(String)
    /// Multiple asset candidates found when expecting one.
    case multipleAssetCandidates([String])
    /// Network error occurred during HTTP request.
    case networkError(message: String, underlying: Error?)
    /// Unknown CPU architecture detected.
    case unknownArchitecture(String)
    /// Failed to resolve version (e.g., network error fetching latest version).
    case versionResolutionFailed(underlying: Error)

    public var errorDescription: String? {
        switch self {
        case .assetNotFound(let platform, let version):
            "Asset not found for platform \(platform) and version \(version)"
        case .invalidURL(let urlString):
            "Invalid URL: \(urlString)"
        case .multipleAssetCandidates(let candidates):
            "Multiple asset candidates found: \(candidates.joined(separator: ", "))"
        case .networkError(let message, let underlying):
            underlying.map { "\(message): \($0.localizedDescription)" } ?? message
        case .unknownArchitecture(let output):
            "Unable to determine CPU architecture from output: \(output)"
        case .versionResolutionFailed(let error):
            "Failed to resolve version: \(error.localizedDescription)"
        }
    }

    public var failureReason: String? {
        switch self {
        case .assetNotFound:
            "No matching release asset was found for your platform"
        case .invalidURL:
            "The provided URL string is not valid"
        case .multipleAssetCandidates:
            "Expected a single asset but found multiple matches"
        case .networkError:
            "An HTTP request failed"
        case .unknownArchitecture:
            "The CPU architecture could not be determined"
        case .versionResolutionFailed:
            "The release provider could not determine the latest version"
        }
    }
}
