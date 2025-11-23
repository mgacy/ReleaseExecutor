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
    /// Failed to resolve version (e.g., network error fetching latest version).
    case versionResolutionFailed(underlying: Error)
    /// Asset not found for the specified platform and version.
    case assetNotFound(platform: Platform, version: String)
    /// Download failed from the specified URL.
    case downloadFailed(url: URL, underlying: Error)
    /// Platform detection failed (couldn't determine OS or architecture).
    case platformDetectionFailed(underlying: Error)
    /// Invalid URL provided.
    case invalidURL(String)
    /// Multiple asset candidates found when expecting one.
    case multipleAssetCandidates([String])

    public var errorDescription: String? {
        switch self {
        case .versionResolutionFailed(let error):
            return "Failed to resolve version: \(error.localizedDescription)"
        case .assetNotFound(let platform, let version):
            return "Asset not found for platform \(platform) and version \(version)"
        case .downloadFailed(let url, let error):
            return "Download failed from \(url): \(error.localizedDescription)"
        case .platformDetectionFailed(let error):
            return "Failed to detect platform: \(error.localizedDescription)"
        case .invalidURL(let urlString):
            return "Invalid URL: \(urlString)"
        case .multipleAssetCandidates(let candidates):
            return "Multiple asset candidates found: \(candidates.joined(separator: ", "))"
        }
    }

    public var failureReason: String? {
        switch self {
        case .versionResolutionFailed:
            return "The release provider could not determine the latest version"
        case .assetNotFound:
            return "No matching release asset was found for your platform"
        case .downloadFailed:
            return "The binary download encountered an error"
        case .platformDetectionFailed:
            return "Could not determine the current operating system or architecture"
        case .invalidURL:
            return "The provided URL string is not valid"
        case .multipleAssetCandidates:
            return "Expected a single asset but found multiple matches"
        }
    }
}
