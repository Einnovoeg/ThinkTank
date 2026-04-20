import Foundation

/// Defines how a locally installed model command should be launched.
public struct LocalCommandProfile: Codable, Hashable, Sendable {
    /// The full shell command to execute, for example `ollama run llama3.2`.
    public var commandLine: String

    /// The strategy for injecting the prompt into the command.
    public var inputMode: LocalCommandInputMode

    /// Placeholder replaced when `inputMode` is `.replacePlaceholder`.
    public var promptPlaceholder: String

    /// How long to wait before terminating the child process.
    public var timeoutSeconds: Double

    public init(
        commandLine: String,
        inputMode: LocalCommandInputMode = .standardInput,
        promptPlaceholder: String = "{{PROMPT}}",
        timeoutSeconds: Double = 180
    ) {
        self.commandLine = commandLine
        self.inputMode = inputMode
        self.promptPlaceholder = promptPlaceholder
        self.timeoutSeconds = timeoutSeconds
    }
}
