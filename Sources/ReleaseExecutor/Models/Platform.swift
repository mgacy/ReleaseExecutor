//
//  Platform.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 3/6/24.
//

import Foundation

/// The platform on which a binary is to be executed.
public struct Platform: Equatable, Sendable {

    /// The CPU architectures.
    public enum CPUArchitecture: String, Hashable, Sendable {
        /// The 64-bit version of the ARM instruction set.
        case arm64
        /// Version 7 of the ARM Architecture.
        case armv7
        /// The 64-bit version of the x86 instruction set.
        case x86_64
    }

    /// The operating systems.
    public enum OS: String, Sendable {
        /// Linux.
        case linux
        /// macOS.
        case macOS
        /// Windows.
        case windows
    }

    /// The operating system.
    public let os: OS

    /// The CPU architecture.
    public let architecture: CPUArchitecture

    /// Creates a new platform.
    ///
    /// - Parameters:
    ///   - os: The operating system.
    ///   - architecture: The CPU architecture.
    public init(os: OS, architecture: CPUArchitecture) {
        self.architecture = architecture
        self.os = os
    }
}

public extension Platform.CPUArchitecture {
    /// All name variants that identify this architecture in asset names.
    var nameVariants: [String] {
        switch self {
        case .arm64: return ["arm64", "aarch64"]
        case .armv7: return ["armv7", "arm32"]
        case .x86_64: return ["x86_64", "x64", "amd64"]
        }
    }
}
