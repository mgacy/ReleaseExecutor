//
//  StringProtocol+Utils.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/17/23.
//

import Foundation

public extension StringProtocol {
    /// Returns `true` if `other` is non-empty, and contained within `self` by case-insensitive,
    /// non-literal search. Otherwise, returns `false`.
    func caseInsensitiveContains<T: StringProtocol>(_ other: T) -> Bool {
        let compareString = other
            .lowercased()
            .trimmingCharacters(in: .whitespaces)

        return lowercased()
            .contains(compareString)
    }
}
