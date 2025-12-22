//
//  PlatformMatchingTests.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/22/25.
//

@testable import ReleaseExecutor
import Foundation
import Testing

// MARK: - CPUArchitecture Name Variants Tests

@Suite("CPUArchitecture Name Variants Tests")
struct CPUArchitectureNameVariantsTests {

    @Test("x86_64 name variants")
    func x86_64NameVariants() {
        #expect(Platform.CPUArchitecture.x86_64.nameVariants == ["x86_64", "x64", "amd64"])
    }

    @Test("arm64 name variants")
    func arm64NameVariants() {
        #expect(Platform.CPUArchitecture.arm64.nameVariants == ["arm64", "aarch64"])
    }

    @Test("armv7 name variants")
    func armv7NameVariants() {
        #expect(Platform.CPUArchitecture.armv7.nameVariants == ["armv7", "arm32"])
    }
}

// MARK: - Platform Matching with Name Variants Tests

@Suite("Platform matching with name variants")
struct PlatformMatchingVariantsTests {

    @Test("x86_64 matches x64 variant")
    func x86_64MatchesX64() throws {
        let assets = [Mock.gitHubReleaseAsset(named: "app-macos-x64")]
        let match = try assets.platform(.macOSX64)
        #expect(match?.name == "app-macos-x64")
    }

    @Test("x86_64 matches amd64 variant")
    func x86_64MatchesAmd64() throws {
        let assets = [Mock.gitHubReleaseAsset(named: "app-linux-amd64")]
        let match = try assets.platform(.linuxX64)
        #expect(match?.name == "app-linux-amd64")
    }

    @Test("x86_64 matches x86_64 variant")
    func x86_64MatchesX86_64() throws {
        let assets = [Mock.gitHubReleaseAsset(named: "app-linux-x86_64")]
        let match = try assets.platform(.linuxX64)
        #expect(match?.name == "app-linux-x86_64")
    }

    @Test("arm64 matches aarch64 variant")
    func arm64MatchesAarch64() throws {
        let assets = [Mock.gitHubReleaseAsset(named: "app-linux-aarch64")]
        let match = try assets.platform(.linuxArm64)
        #expect(match?.name == "app-linux-aarch64")
    }

    @Test("arm64 matches arm64 variant")
    func arm64MatchesArm64() throws {
        let assets = [Mock.gitHubReleaseAsset(named: "app-macos-arm64")]
        let match = try assets.platform(.macOSArm64)
        #expect(match?.name == "app-macos-arm64")
    }

    @Test("armv7 matches arm32 variant")
    func armv7MatchesArm32() throws {
        let assets = [Mock.gitHubReleaseAsset(named: "app-linux-arm32")]
        let match = try assets.platform(Platform(os: .linux, architecture: .armv7))
        #expect(match?.name == "app-linux-arm32")
    }
}

// MARK: - Delimiter Behavior Tests

@Suite("Delimiter behavior tests")
struct DelimiterBehaviorTests {

    @Test("variant in project name does not match - requires delimiter prefix")
    func variantInProjectNameNoMatch() throws {
        // x64 appears at start, not after delimiter
        let assets = [Mock.gitHubReleaseAsset(named: "x64-encoder-linux-arm64")]
        let match = try assets.platform(.linuxX64)
        #expect(match == nil)
    }

    @Test("underscore delimiter matches")
    func underscoreDelimiterMatches() throws {
        let assets = [Mock.gitHubReleaseAsset(named: "app_linux_x64")]
        let match = try assets.platform(.linuxX64)
        #expect(match?.name == "app_linux_x64")
    }

    @Test("hyphen delimiter matches")
    func hyphenDelimiterMatches() throws {
        let assets = [Mock.gitHubReleaseAsset(named: "app-linux-x64")]
        let match = try assets.platform(.linuxX64)
        #expect(match?.name == "app-linux-x64")
    }

    @Test("mixed delimiters - underscore for arch, hyphen for os")
    func mixedDelimitersUnderscoreArch() throws {
        let assets = [Mock.gitHubReleaseAsset(named: "app-linux_x64")]
        let match = try assets.platform(.linuxX64)
        #expect(match?.name == "app-linux_x64")
    }
}

// MARK: - Case Insensitivity Tests

@Suite("Case insensitivity tests")
struct CaseInsensitivityTests {

    @Test("case insensitive matching - uppercase")
    func caseInsensitiveMatchingUppercase() throws {
        let assets = [Mock.gitHubReleaseAsset(named: "app-LINUX-AMD64")]
        let match = try assets.platform(.linuxX64)
        #expect(match?.name == "app-LINUX-AMD64")
    }

    @Test("case insensitive matching - mixed case")
    func caseInsensitiveMatchingMixedCase() throws {
        let assets = [Mock.gitHubReleaseAsset(named: "App-MacOS-X64")]
        let match = try assets.platform(.macOSX64)
        #expect(match?.name == "App-MacOS-X64")
    }

    @Test("case insensitive matching - AARCH64")
    func caseInsensitiveMatchingAARCH64() throws {
        let assets = [Mock.gitHubReleaseAsset(named: "app-linux-AARCH64")]
        let match = try assets.platform(.linuxArm64)
        #expect(match?.name == "app-linux-AARCH64")
    }
}
