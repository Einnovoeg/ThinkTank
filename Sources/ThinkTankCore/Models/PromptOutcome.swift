import Foundation

/// Captures the result of dispatching a prompt to a single provider.
public struct PromptOutcome: Identifiable, Hashable, Sendable {
    public var id: String { provider.id }
    public var provider: AIProvider
    public var startedAt: Date
    public var completedAt: Date
    public var content: String?
    public var errorMessage: String?

    public init(
        provider: AIProvider,
        startedAt: Date,
        completedAt: Date,
        content: String?,
        errorMessage: String?
    ) {
        self.provider = provider
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.content = content
        self.errorMessage = errorMessage
    }

    /// A convenience flag used by the UI when styling result cards.
    public var succeeded: Bool {
        errorMessage == nil && !(content?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    }

    /// Returns the provider round-trip time in seconds.
    public var duration: TimeInterval {
        completedAt.timeIntervalSince(startedAt)
    }
}
