//
//  Optional+Utils.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/22/25.
//

import Foundation

extension Optional {
    /// Convenience method to `throw` if an optional type has a `nil` value.
    ///
    /// - Parameter error: The error to throw.
    /// - Returns: The unwrapped value.
    func unwrap(or error: @autoclosure () -> LocalizedError) throws -> Wrapped {
        switch self {
        case .some(let wrapped): return wrapped
        case .none: throw error()
        }
    }
}
