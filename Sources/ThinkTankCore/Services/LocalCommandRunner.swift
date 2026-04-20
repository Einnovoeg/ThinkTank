import Foundation

/// Executes local model commands without requiring any remote API credentials.
public actor LocalCommandRunner {
    public enum Error: LocalizedError {
        case emptyCommand
        case missingPlaceholder(String)
        case unsupportedShellSyntax(String)
        case timedOut
        case nonZeroExit(code: Int32, stderr: String)
        case unreadableOutput

        public var errorDescription: String? {
            switch self {
            case .emptyCommand:
                return "The local command is empty."
            case let .missingPlaceholder(placeholder):
                return "The command does not include the required placeholder \(placeholder)."
            case let .unsupportedShellSyntax(details):
                return details
            case .timedOut:
                return "The local command timed out before producing a response."
            case let .nonZeroExit(code, stderr):
                let trimmed = stderr.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.isEmpty {
                    return "The local command exited with code \(code)."
                }
                return "The local command exited with code \(code): \(trimmed)"
            case .unreadableOutput:
                return "The local command finished, but its output could not be decoded as UTF-8."
            }
        }
    }

    public init() {}

    public func dispatch(
        prompt: String,
        with profile: LocalCommandProfile
    ) async throws -> String {
        let trimmedCommand = profile.commandLine.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedCommand.isEmpty else {
            throw Error.emptyCommand
        }

        let preparedCommand = try preparedCommand(
            prompt: prompt,
            profile: profile,
            commandLine: trimmedCommand
        )

        return try await runProcess(
            command: preparedCommand,
            prompt: prompt,
            timeoutSeconds: profile.timeoutSeconds
        )
    }

    func preparedCommand(
        prompt: String,
        profile: LocalCommandProfile,
        commandLine: String
    ) throws -> PreparedLocalCommand {
        // Parse user input into a concrete executable/arguments pair so normal runs never
        // need a shell and therefore never inherit shell expansion or pipeline behavior.
        let tokens: [String]

        do {
            tokens = try CommandLineTokenizer.tokenize(commandLine)
        } catch let parsingError as CommandLineTokenizer.Error {
            throw Error.unsupportedShellSyntax(parsingError.localizedDescription)
        }

        guard let command = tokens.first else {
            throw Error.emptyCommand
        }

        let baseArguments = Array(tokens.dropFirst())

        switch profile.inputMode {
        case .standardInput:
            return PreparedLocalCommand(
                command: command,
                arguments: baseArguments,
                writesPromptToStandardInput: true
            )

        case .appendAsArgument:
            return PreparedLocalCommand(
                command: command,
                arguments: baseArguments + [prompt],
                writesPromptToStandardInput: false
            )

        case .replacePlaceholder:
            let replacedArguments = try replacePlaceholder(
                prompt: prompt,
                placeholder: profile.promptPlaceholder,
                command: command,
                arguments: baseArguments
            )

            return replacedArguments
        }
    }

    private func replacePlaceholder(
        prompt: String,
        placeholder: String,
        command: String,
        arguments: [String]
    ) throws -> PreparedLocalCommand {
        // Replacement is applied token-by-token after parsing so a placeholder cannot
        // smuggle in extra shell operators by altering the command structure.
        var foundPlaceholder = false

        let resolvedCommand: String
        if command.contains(placeholder) {
            resolvedCommand = command.replacingOccurrences(of: placeholder, with: prompt)
            foundPlaceholder = true
        } else {
            resolvedCommand = command
        }

        let resolvedArguments = arguments.map { argument in
            if argument.contains(placeholder) {
                foundPlaceholder = true
                return argument.replacingOccurrences(of: placeholder, with: prompt)
            }

            return argument
        }

        guard foundPlaceholder else {
            throw Error.missingPlaceholder(placeholder)
        }

        return PreparedLocalCommand(
            command: resolvedCommand,
            arguments: resolvedArguments,
            writesPromptToStandardInput: false
        )
    }

    private func runProcess(
        command: PreparedLocalCommand,
        prompt: String,
        timeoutSeconds: Double
    ) async throws -> String {
        let process = Process()
        // Launch through `/usr/bin/env` so commands found via PATH still work while
        // keeping the execution model as a direct child process instead of a shell.
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = [command.command] + command.arguments

        let stdout = Pipe()
        let stderr = Pipe()
        process.standardOutput = stdout
        process.standardError = stderr

        let stdin: Pipe? = command.writesPromptToStandardInput ? Pipe() : nil
        process.standardInput = stdin

        let completionTask = Task<String, Swift.Error> {
            try await withCheckedThrowingContinuation { continuation in
                process.terminationHandler = { finishedProcess in
                    let stdoutData = stdout.fileHandleForReading.readDataToEndOfFile()
                    let stderrData = stderr.fileHandleForReading.readDataToEndOfFile()
                    let stderrString = String(data: stderrData, encoding: .utf8) ?? ""

                    guard finishedProcess.terminationStatus == 0 else {
                        continuation.resume(throwing: Error.nonZeroExit(code: finishedProcess.terminationStatus, stderr: stderrString))
                        return
                    }

                    guard let output = String(data: stdoutData, encoding: .utf8) else {
                        continuation.resume(throwing: Error.unreadableOutput)
                        return
                    }

                    continuation.resume(returning: output.trimmingCharacters(in: .whitespacesAndNewlines))
                }

                do {
                    try process.run()

                    if let stdin {
                        let data = Data(prompt.utf8)
                        stdin.fileHandleForWriting.write(data)
                        try? stdin.fileHandleForWriting.close()
                    }
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }

        let timeoutTask = Task<String, Swift.Error> {
            try await Task.sleep(for: .seconds(timeoutSeconds))
            if process.isRunning {
                process.terminate()
            }
            throw Error.timedOut
        }

        do {
            // Race normal completion against the timeout so the caller always gets a
            // deterministic result instead of a hanging child process.
            let response = try await withThrowingTaskGroup(of: String.self, returning: String.self) { group in
                group.addTask {
                    try await completionTask.value
                }
                group.addTask {
                    try await timeoutTask.value
                }

                let first = try await group.next() ?? ""
                group.cancelAll()
                completionTask.cancel()
                timeoutTask.cancel()
                return first
            }

            return response
        } catch {
            completionTask.cancel()
            timeoutTask.cancel()

            if process.isRunning {
                process.terminate()
            }

            throw error
        }
    }
}
