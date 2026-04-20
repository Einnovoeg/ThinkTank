import Foundation

/// Type-erases the concrete execution mechanism so web and local providers can share one pipeline.
public struct AnyProviderExecutor: @unchecked Sendable {
    public var provider: AIProvider

    private let action: (String) async throws -> String

    public init(
        provider: AIProvider,
        action: @escaping (String) async throws -> String
    ) {
        self.provider = provider
        self.action = action
    }

    public func dispatch(prompt: String) async throws -> String {
        try await action(prompt)
    }
}
