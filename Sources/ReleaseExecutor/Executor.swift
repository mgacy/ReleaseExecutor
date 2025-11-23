//
//  MIT License
//
//  Copyright (c) 2023 Pedro Piñera Buendía
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in all
//  copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
//  SOFTWARE.
//

import Foundation
import TSCBasic
import Logging

/// Executing describes the interface to run system processes. Executors are used by `SwiftyTailwind` to run the Tailwind executable using system processes.
protocol Executing {
    /// Runs a system process using the given executable path and arguments.
    /// - Parameters:
    ///   - executablePath: The absolute path to the executable to run.
    ///   - directory: The working directory from to run the executable.
    ///   - arguments: The arguments to pass to the executable.
    func run(
        executablePath: AbsolutePath,
        directory: AbsolutePath,
        arguments: [String]
    ) async throws
}

class Executor: Executing {
    let logger: Logger

    /// Creates a new instance of `Executor`.
    init() {
        self.logger = Logger(label: "io.tuist.SwiftyTailwind.Executor")
    }

    func run(
        executablePath: AbsolutePath,
        directory: AbsolutePath,
        arguments: [String]
    ) async throws {
        try await withCheckedThrowingContinuation { [logger] continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let arguments = [executablePath.pathString] + arguments
                logger.info("Arguments: \(arguments.joined(separator: " "))")

                let process = Process(
                    arguments: arguments,
                    workingDirectory: directory,
                    outputRedirection: .stream(
                        stdout: { output in
                            if let outputString = String(bytes: output, encoding: .utf8) {
                                print(outputString)
                                logger.info("\(outputString)")
                            }
                        }, stderr: { error in
                            if let errorString = String(bytes: error, encoding: .utf8) {
                                // We don't use `logger.error` here because some useful warnings are sent through the standard error.
                                logger.info("\(errorString)")
                            }
                        }
                    ), 
                    startNewProcessGroup: false
                )

                do {
                    try process.launch()
                    try process.waitUntilExit()
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}
