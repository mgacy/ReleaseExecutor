//
//  Logger+Mock.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 2/22/25.
//

import Foundation
import Logging

extension Logger {
    static let label = "mock-logger"
    static let mock = Logger(
        label: label,
        factory: { _ in
            StreamLogHandler.standardOutput(label: label)
        }
    )
}
