import Foundation

/// Represents a validated local process launch request after parsing user input.
struct PreparedLocalCommand: Equatable, Sendable {
    let command: String
    let arguments: [String]
    let writesPromptToStandardInput: Bool
}
