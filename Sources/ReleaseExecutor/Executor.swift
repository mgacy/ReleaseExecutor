//
//  Executor.swift
//  ReleaseExecutor
//
//  Created by Mathew Gacy on 3/6/24.
//

import Foundation
import TSCBasic
import Logging
import Subprocess
#if canImport(System)
import System
#else
import SystemPackage
#endif

/// A type that runs system processes.
public struct Executor: Sendable {
    /// A closure that runs a system process.
    var run: @Sendable (AbsolutePath, AbsolutePath, [String]) async throws -> Void

    /// Creates an instance.
    ///
    /// - Parameter run: A closure that runs a system process.
    public init(run: @escaping @Sendable (AbsolutePath, AbsolutePath, [String]) async throws -> Void) {
        self.run = run
    }

    /// Runs a system process using the given executable path and arguments.
    ///
    /// - Parameters:
    ///   - executablePath: The absolute path to the executable to run.
    ///   - directory: The working directory from to run the executable.
    ///   - arguments: The arguments to pass to the executable.
    public func run(
        executablePath: AbsolutePath,
        directory: AbsolutePath,
        arguments: [String]
    ) async throws {
        try await run(executablePath, directory, arguments)
    }
}

public extension Executor {
    static let live: Executor = {
        let logger = Logger.executor
        return .init { executablePath, directory, arguments in
            let allArguments = [executablePath.pathString] + arguments
            logger.info("Arguments: \(allArguments.joined(separator: " "))")

            _ = try await Subprocess.run(
                .path(FilePath(executablePath.pathString)),
                arguments: Arguments(arguments),
                workingDirectory: FilePath(directory.pathString)
            ) { execution, standardInputWriter, standardOutput, standardError in
                try await withThrowingTaskGroup(of: Void.self) { group in
                    // Capture and log stdout
                    group.addTask {
                        for try await line in standardOutput.lines() {
                            print(line)
                            logger.info("\(line)")
                        }
                    }

                    // Capture and log stderr
                    // We don't use `logger.error` here because some useful warnings are sent through the standard error.
                    group.addTask {
                        for try await line in standardError.lines() {
                            logger.info("\(line)")
                        }
                    }

                    // Wait for both streams to complete
                    try await group.waitForAll()
                }
            }

        }
    }()
}
