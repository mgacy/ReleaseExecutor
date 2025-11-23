//
//  Logger+Utils.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 2/25/24.
//

import Foundation
import Logging

extension Logger {
    static let cacheManager = Logger(label: "com.mgacy.CacheManager")
    static let downloader = Logger(label: "com.mgacy.Downloader")
    static let entryPoint = Logger(label: "com.mgacy.ReleaseExecutor")
    static let executor = Logger(label: "com.mgacy.Executor")
}
