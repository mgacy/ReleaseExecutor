//
//  JSONDecoder+Utils.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 12/22/25.
//

import Foundation
import NIOCore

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
        let data = Data(buffer.readableBytesView)
        return try decode(type, from: data)
    }
}
