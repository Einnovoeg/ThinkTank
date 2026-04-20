import Combine
import Foundation
import ThinkTankCore

/// Owns the mutable UI state for a single provider without mutating the source catalog entry.
@MainActor
final class ProviderWorkspaceItem: ObservableObject {
    let id: String
    let provider: AIProvider
    let isCustom: Bool

    @Published var isSelected: Bool
    @Published var executionState: ProviderExecutionState = .ready
    @Published var lastResponse: String = ""
    @Published var errorMessage: String?
    @Published var lastCompletedAt: Date?
    @Published var lastDuration: TimeInterval?
    @Published var localCommandLine: String
    @Published var localInputMode: LocalCommandInputMode

    init(
        provider: AIProvider,
        isSelected: Bool = true,
        isCustom: Bool = false
    ) {
        self.id = provider.id
        self.provider = provider
        self.isSelected = isSelected
        self.isCustom = isCustom
        self.localCommandLine = provider.localCommand?.commandLine ?? ""
        self.localInputMode = provider.localCommand?.inputMode ?? .standardInput
    }

    var effectiveLocalProfile: LocalCommandProfile? {
        guard provider.kind == .localCommand else {
            return nil
        }

        var profile = provider.localCommand ?? LocalCommandProfile(commandLine: "")
        profile.commandLine = localCommandLine
        profile.inputMode = localInputMode
        return profile
    }

    func prepareForRun() {
        executionState = .running
        lastResponse = ""
        errorMessage = nil
        lastCompletedAt = nil
        lastDuration = nil
    }

    func apply(outcome: PromptOutcome) {
        lastCompletedAt = outcome.completedAt
        lastDuration = outcome.duration
        errorMessage = outcome.errorMessage

        if let content = outcome.content, !content.isEmpty {
            lastResponse = content
        }

        executionState = outcome.succeeded ? .completed : .failed
    }

    var responsePreview: String {
        if !lastResponse.isEmpty {
            return lastResponse
        }

        return errorMessage ?? "No response captured yet."
    }
}
