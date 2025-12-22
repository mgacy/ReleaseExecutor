//
//  URL+Utils.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/22/25.
//

import Foundation

extension URL: @retroactive ExpressibleByExtendedGraphemeClusterLiteral {}
extension URL: @retroactive ExpressibleByUnicodeScalarLiteral {}
extension URL: @retroactive ExpressibleByStringLiteral {
    /// Creates a URL instance from the given static string.
    ///
    /// Usage:
    ///
    /// ```swift
    /// let url: URL = "https://www.swiftbysundell.com"
    /// ```
    ///
    /// - Parameter value: A URL string.
    public init(stringLiteral value: StaticString) {
        guard let url = URL(string: "\(value)") else {
            preconditionFailure("Invalid static URL string: \(value)")
        }
        self = url
    }
}
