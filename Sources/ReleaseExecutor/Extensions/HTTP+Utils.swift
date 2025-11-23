//
//  HTTP+Utils.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/17/23.
//

import AsyncHTTPClient
import Foundation
import NIOHTTP1

/// A single HTTP header field.
public struct HTTPHeaderField: Equatable, Sendable {
    /// The HTTP header name.
    let name: String
    /// The HTTP header value.
    let value: String

    /// Creates a new instance with the given name and value.
    ///
    /// - Parameters:
    ///   - name: The name of the header field.
    ///   - value: The value of the header field.
    public init(name: String, value: String) {
        self.name = name
        self.value = value
    }
}

public extension HTTPHeaderField {
    /// Resource media type.
    enum ContentType: String, Equatable, Sendable {
        /// application/vnd.github+json
        case github = "application/vnd.github+json"
        /// "application/json".
        case json = "application/json"
        /// "application/x-www-form-urlencoded"
        case urlencoded = "application/x-www-form-urlencoded"
        /// "application/xml".
        case xml = "application/xml"
    }

    /// Returns an Accept header for the given content type.
    ///
    /// - Parameter contentType: The resource media type.
    /// - Returns: The header field.
    static func accept(_ contentType: ContentType) -> Self {
        .init(name: "accept", value: contentType.rawValue)
    }

    /// Returns a Content-Type header field for the given content type.
    ///
    /// - Parameter type: The resource media type.
    /// - Returns: The header field.
    static func contentType(_ contentType: ContentType) -> Self {
        .init(name: "content-type", value: contentType.rawValue)
    }

    /// Returns a User-Agent header field.
    ///
    /// - Parameter userAgent: An identifier for the user or application making a request.
    /// - Returns: The header field.
    static func userAgent(_ userAgent: String = "Release-Executor") -> Self {
        .init(name: "user-agent", value: userAgent)
    }
}

public extension HTTPHeaders {
    /// Adds the given HTTP header fields to the headers.
    ///
    /// - Parameter headerFields: The header fields to add.
    mutating func add(_ headerFields: [HTTPHeaderField]) {
        for field in headerFields {
            add(name: field.name, value: field.value)
        }
    }
}

// MARK: - HTTPClientRequest+Utils

public extension HTTPClientRequest {
    /// Creates a new instance.
    ///
    /// - Parameters:
    ///   - url: The URL.
    ///   - method: The request method.
    ///   - headers: The request header fields.
    init(
        url: URL,
        method: HTTPMethod = .GET,
        headers: HTTPHeaderField ...
    ) {
        self.init(url: url.absoluteString)
        self.method = method
        self.headers.add(headers)
    }
}
