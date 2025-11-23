//
//  Networking.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 3/6/24.
//

import AsyncHTTPClient
import Foundation
import NIOCore
import enum NIOHTTP1.HTTPResponseStatus

/// A networking client.
public struct Networking: Sendable {
    let decoder: JSONDecoder
    var requestExecutor: @Sendable (HTTPClientRequest) async throws -> ByteBuffer

    /// Creates a new networking client.
    ///
    /// - Parameters:
    ///   - decoder: The JSON decoder.
    ///   - requestExecutor: A closure that executes the request.
    public init(decoder: JSONDecoder, requestExecutor: @escaping @Sendable (HTTPClientRequest) async throws -> ByteBuffer) {
        self.decoder = decoder
        self.requestExecutor = requestExecutor
    }

    /// Executes a request and decodes the response.
    ///
    /// - Parameter request: The request to execute.
    /// - Returns: The decoded response.
    public func execute<T: Decodable>(_ request: HTTPClientRequest) async throws -> T {
        let data = try await requestExecutor(request)
        return try decoder.decode(T.self, from: data)
    }
}

public extension Networking {
    /// Creates a live implementation of the networking client.
    ///
    /// - Parameters:
    ///   - decoder: The JSON decoder.
    ///   - timeout: The request timeout.
    ///   - errorProvider: A closure that provides an error for a given response.
    /// - Returns: A new networking client.
    static func live(
        decoder: JSONDecoder = .init(),
        timeout: TimeAmount = .seconds(30),
        errorProvider: @escaping @Sendable (ByteBuffer, HTTPResponseStatus) -> Error = { _, _ in ReleaseExecutorError.networkError(message: "Network request failed", underlying: nil) }
    ) -> Self {
        .init(
            decoder: decoder,
            requestExecutor: { request in
                let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
                let response = try await httpClient.execute(request, timeout: timeout)
                let data = try await response.body.collect(upTo: 1024 * 1024)
                try await httpClient.shutdown()

                guard response.status == .ok else {
                    throw errorProvider(data, response.status)
                }

                return data
            })
    }
}
