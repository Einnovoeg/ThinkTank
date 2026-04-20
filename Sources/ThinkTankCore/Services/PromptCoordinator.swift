import Foundation

/// Runs the same prompt across many providers concurrently and preserves the original ordering.
public struct PromptCoordinator: Sendable {
    public init() {}

    public func run(
        prompt: String,
        executors: [AnyProviderExecutor]
    ) async -> [PromptOutcome] {
        await withTaskGroup(of: (Int, PromptOutcome).self, returning: [PromptOutcome].self) { group in
            for (index, executor) in executors.enumerated() {
                group.addTask {
                    let startedAt = Date()

                    do {
                        let content = try await executor.dispatch(prompt: prompt)
                        return (
                            index,
                            PromptOutcome(
                                provider: executor.provider,
                                startedAt: startedAt,
                                completedAt: Date(),
                                content: content,
                                errorMessage: nil
                            )
                        )
                    } catch {
                        return (
                            index,
                            PromptOutcome(
                                provider: executor.provider,
                                startedAt: startedAt,
                                completedAt: Date(),
                                content: nil,
                                errorMessage: error.localizedDescription
                            )
                        )
                    }
                }
            }

            var collected: [(Int, PromptOutcome)] = []
            for await item in group {
                collected.append(item)
            }

            return collected
                .sorted { $0.0 < $1.0 }
                .map(\.1)
        }
    }
}
