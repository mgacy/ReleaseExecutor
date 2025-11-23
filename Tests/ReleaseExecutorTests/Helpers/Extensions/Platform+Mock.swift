//
//  Platform+Mock.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 11/22/25.
//

import Foundation
import ReleaseExecutor

extension Platform {
    /// macOS on Apple Silicon
    static var macOSArm64: Self {
        Platform(os: .macOS, architecture: .arm64)
    }

    /// macOS on Intel
    static var macOSX64: Self {
        Platform(os: .macOS, architecture: .x86_64)
    }

    /// Linux on ARM64
    static var linuxArm64: Self {
        Platform(os: .linux, architecture: .arm64)
    }

    /// Linux on x86_64
    static var linuxX64: Self {
        Platform(os: .linux, architecture: .x86_64)
    }

    /// Windows on x86_64
    static var windowsX64: Self {
        Platform(os: .windows, architecture: .x86_64)
    }
}
