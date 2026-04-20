import Foundation

/// Controls how the user prompt is passed to a local command.
public enum LocalCommandInputMode: String, Codable, Hashable, CaseIterable, Sendable {
    /// The prompt is written to the child process over standard input.
    case standardInput

    /// The prompt is appended as the last shell argument.
    case appendAsArgument

    /// The prompt replaces a placeholder inside the configured command line.
    case replacePlaceholder
}
