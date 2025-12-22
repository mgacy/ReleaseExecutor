//
//  Extensions.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/17/23.
//

import Foundation
import NIOCore

public extension Collection {
    /// A Boolean value indicating whether the collection contains elements.
    var isNotEmpty: Bool {
        !isEmpty
    }
}

extension DecodingError.Context {
    var codingPathStringRepresentation: String {
        codingPath
            .map(\.stringValue)
            .joined(separator: ".")
    }
}

public extension DecodingError {
    /// Returns a string with a human-readable reason for json decoding failure.
    var userDescription: String {
        switch self {
        case .dataCorrupted(let context):
            return context.debugDescription
        case let .keyNotFound(key, context):
            return "The JSON attribute `\(context.codingPathStringRepresentation).\(key.stringValue)` is missing."
        case let .typeMismatch(type, context):
            return "The JSON attribute `\(context.codingPathStringRepresentation)` was not expected type \(type)."
        case let .valueNotFound(_, context):
            return "The JSON attribute `\(context.codingPathStringRepresentation)` is null."
        @unknown default:
            return localizedDescription
        }
    }
}

public extension JSONDecoder {
    /// Returns a value of the type you specify, decoded from a JSON object.
    ///
    /// - Parameters:
    ///   - type: The type of the value to decode from the supplied JSON object.
    ///   - jsonString: A string containing the JSON object to decode.
    func decode<T: Decodable>(_ type: T.Type, from jsonString: String) throws -> T {
        try decode(type, from: Data(jsonString.utf8))
    }

    /// Returns a value of the type you specify, decoded from a ByteBuffer.
    ///
    /// - Parameters:
    ///   - type: The type of the value to decode from the supplied buffer.
    ///   - buffer: A ByteBuffer containing the JSON data to decode.
    func decode<T: Decodable>(_ type: T.Type, from buffer: ByteBuffer) throws -> T {
        guard let data = buffer.getData(at: buffer.readerIndex, length: buffer.readableBytes) else {
            throw DecodingError.dataCorrupted(
                .init(codingPath: [], debugDescription: "Failed to read data from ByteBuffer")
            )
        }
        return try decode(type, from: data)
    }
}

public extension Optional {
    /// Convienence method to `throw` if an optional type has a `nil` value.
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
