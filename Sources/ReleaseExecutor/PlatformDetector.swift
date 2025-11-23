//
//  PlatformDetector.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 3/6/24.
//

import Foundation
import TSCBasic
import TSCUtility

/// A type that provides the current platform.
public struct PlatformDetector: Sendable {
    /// A closure that returns the current platform.
    public var current: @Sendable () throws -> Platform
}

public extension PlatformDetector {
    /// The live implementation.
    static var live: Self {
        .init(current: {
            let os: Platform.OS
            #if os(Windows)
            os = .windows
            #elseif os(Linux)
            os = .linux
            #else
            os = .macOS
            #endif

            let process = Process(arguments: ["uname", "-m"], outputRedirection: .collect)
            _ = try process.launch()
            let result = try process.waitUntilExit()
            let output = try result.utf8Output().spm_chomp()
            guard let architecture = Platform.CPUArchitecture(rawValue: output) else {
                throw ReleaseExecutorError.unknownArchitecture(output)
            }

            return Platform(os: os, architecture: architecture)
        })
    }
}
