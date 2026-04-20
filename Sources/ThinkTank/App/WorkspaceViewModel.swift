import AppKit
import Combine
import Foundation
import ThinkTankCore

/// Coordinates prompt fan-out, web session ownership, and synthesis rounds for the window.
@MainActor
final class WorkspaceViewModel: ObservableObject {
    enum Error: LocalizedError {
        case viewModelReleased
        case missingLocalProfile
        case missingSynthesisTarget

        var errorDescription: String? {
            switch self {
            case .viewModelReleased:
                return "The workspace closed while the request was still running."
            case .missingLocalProfile:
                return "This local provider is missing its command configuration."
            case .missingSynthesisTarget:
                return "Choose a synthesis target before running the second round."
            }
        }
    }

    @Published var promptText = ""
    @Published var synopsisText = ""
    @Published var comparisonReportText = ""
    @Published var synthesisPromptText = ""
    @Published var synthesisResultText = ""
    @Published var activityMessage = "Log into the web providers you want, then send one prompt to all of them."
    @Published var providerItems: [ProviderWorkspaceItem]
    @Published var synthesisTargetProviderID: String?
    @Published var selectedSessionProviderID: String?
    @Published var isDispatching = false
    @Published var isRunningSynthesis = false

    private let promptCoordinator = PromptCoordinator()
    private let synthesisComposer = SynthesisComposer()
    private let localCommandRunner = LocalCommandRunner()
    private let webSessionStore = WebSessionStore()
    private var itemCancellables: [String: AnyCancellable] = [:]

    init() {
        self.providerItems = ProviderCatalog.defaultProviders().map { ProviderWorkspaceItem(provider: $0) }
        self.synthesisTargetProviderID = providerItems.first?.id
        self.selectedSessionProviderID = providerItems.first(where: { $0.provider.kind == .web })?.id
        bindItems()
    }

    var selectedItems: [ProviderWorkspaceItem] {
        providerItems.filter(\.isSelected)
    }

    var selectedProviderCount: Int {
        selectedItems.count
    }

    var hasSelectedProviders: Bool {
        !selectedItems.isEmpty
    }

    var successfulProviderCount: Int {
        providerItems.filter { $0.executionState == .completed }.count
    }

    var failedProviderCount: Int {
        providerItems.filter { $0.executionState == .failed }.count
    }

    var completedResponseItems: [ProviderWorkspaceItem] {
        providerItems.filter { !$0.lastResponse.isEmpty || $0.errorMessage != nil }
    }

    var webProviderItems: [ProviderWorkspaceItem] {
        providerItems.filter { $0.provider.kind == .web }
    }

    var selectedSessionItem: ProviderWorkspaceItem? {
        if let selectedSessionProviderID {
            return webProviderItems.first(where: { $0.id == selectedSessionProviderID })
        }

        return webProviderItems.first
    }

    func session(for provider: AIProvider) -> WebAutomationSession {
        webSessionStore.session(for: provider)
    }

    func sendPrompt() {
        let trimmedPrompt = promptText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPrompt.isEmpty else {
            activityMessage = "Enter a prompt before starting a provider round."
            return
        }

        let targets = selectedItems
        guard !targets.isEmpty else {
            activityMessage = "Select at least one provider first."
            return
        }

        synopsisText = ""
        comparisonReportText = ""
        synthesisPromptText = ""
        synthesisResultText = ""
        isDispatching = true
        activityMessage = "Dispatching to \(targets.count) provider\(targets.count == 1 ? "" : "s")."

        for item in targets {
            item.prepareForRun()
        }

        // Freeze the current selection into concrete executors so the active round is stable
        // even if the user toggles providers while responses are still arriving.
        let executors = targets.map { makeExecutor(for: $0) }

        Task {
            let outcomes = await promptCoordinator.run(prompt: trimmedPrompt, executors: executors)

            await MainActor.run {
                // Apply the round atomically so every derived panel in the UI reflects
                // the same set of provider outputs.
                for outcome in outcomes {
                    providerItems.first(where: { $0.id == outcome.provider.id })?.apply(outcome: outcome)
                }

                comparisonReportText = synthesisComposer.comparisonReport(
                    for: trimmedPrompt,
                    outcomes: outcomes
                )
                synopsisText = synthesisComposer.synopsis(
                    for: trimmedPrompt,
                    outcomes: outcomes
                )
                synthesisPromptText = synthesisComposer.synthesisPrompt(
                    for: trimmedPrompt,
                    outcomes: outcomes
                )
                refreshSynthesisTarget()
                refreshSessionSelection()
                isDispatching = false

                let successCount = outcomes.filter(\.succeeded).count
                activityMessage = "Round complete. Captured \(successCount) successful response\(successCount == 1 ? "" : "s")."
            }
        }
    }

    func runSynthesisRound() {
        let synthesisPrompt = synthesisPromptText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !synthesisPrompt.isEmpty else {
            activityMessage = "Run a provider round first so there is something to synthesize."
            return
        }

        guard let targetID = synthesisTargetProviderID,
              let targetItem = providerItems.first(where: { $0.id == targetID }) else {
            activityMessage = Error.missingSynthesisTarget.localizedDescription
            return
        }

        isRunningSynthesis = true
        activityMessage = "Running synthesis through \(targetItem.provider.displayName)."
        targetItem.prepareForRun()

        let executor = makeExecutor(for: targetItem)

        Task {
            // The merge round intentionally reuses the same coordinator so timing,
            // error handling, and output application stay identical to the first pass.
            let outcomes = await promptCoordinator.run(prompt: synthesisPrompt, executors: [executor])

            await MainActor.run {
                if let outcome = outcomes.first {
                    targetItem.apply(outcome: outcome)
                    synthesisResultText = outcome.content ?? outcome.errorMessage ?? "No synthesis response was returned."
                    activityMessage = outcome.succeeded
                        ? "Synthesis round completed through \(targetItem.provider.displayName)."
                        : "Synthesis round failed through \(targetItem.provider.displayName)."
                }

                isRunningSynthesis = false
            }
        }
    }

    func addLocalProvider() {
        let nextIndex = providerItems.filter { $0.id.hasPrefix("local-custom-") }.count + 1
        let provider = ProviderCatalog.customLocalProvider(index: nextIndex)
        let item = ProviderWorkspaceItem(provider: provider, isSelected: true, isCustom: true)
        providerItems.append(item)
        bindItems()
        synthesisTargetProviderID = item.id
        activityMessage = "Added \(provider.displayName). Configure its command before using it."
    }

    func setSelection(_ isSelected: Bool, for item: ProviderWorkspaceItem) {
        item.isSelected = isSelected
        refreshSynthesisTarget()
    }

    func toggleSelection(for item: ProviderWorkspaceItem) {
        setSelection(!item.isSelected, for: item)
    }

    func selectSessionProvider(_ item: ProviderWorkspaceItem) {
        selectedSessionProviderID = item.id
    }

    func removeProvider(_ item: ProviderWorkspaceItem) {
        providerItems.removeAll { $0.id == item.id }
        webSessionStore.removeSession(for: item.id)
        itemCancellables[item.id] = nil
        refreshSynthesisTarget()
        refreshSessionSelection()
        activityMessage = "Removed \(item.provider.displayName) from the workspace."
    }

    func openLogin(for item: ProviderWorkspaceItem) {
        session(for: item.provider).openLoginPage()
    }

    func openChat(for item: ProviderWorkspaceItem) {
        session(for: item.provider).openChatPage()
    }

    func reloadProvider(_ item: ProviderWorkspaceItem) {
        session(for: item.provider).reloadPage()
    }

    func copyComparisonReport() {
        copyToPasteboard(comparisonReportText)
    }

    func copySynopsis() {
        copyToPasteboard(synopsisText)
    }

    func copySynthesisPrompt() {
        copyToPasteboard(synthesisPromptText)
    }

    func copySynthesisResult() {
        copyToPasteboard(synthesisResultText)
    }

    private func refreshSynthesisTarget() {
        let selectedIDs = Set(selectedItems.map(\.id))

        if let synthesisTargetProviderID, selectedIDs.contains(synthesisTargetProviderID) {
            return
        }

        synthesisTargetProviderID = selectedItems.first?.id ?? providerItems.first?.id
    }

    private func refreshSessionSelection() {
        let availableSessionIDs = Set(webProviderItems.map(\.id))

        if let selectedSessionProviderID, availableSessionIDs.contains(selectedSessionProviderID) {
            return
        }

        selectedSessionProviderID = webProviderItems.first?.id
    }

    private func bindItems() {
        for item in providerItems where itemCancellables[item.id] == nil {
            // Bubble child object changes up to the window view model so SwiftUI refreshes
            // collection-driven views when a provider tile mutates internally.
            itemCancellables[item.id] = item.objectWillChange.sink { [weak self] _ in
                self?.objectWillChange.send()
            }
        }
    }

    private func makeExecutor(for item: ProviderWorkspaceItem) -> AnyProviderExecutor {
        switch item.provider.kind {
        case .web:
            let session = session(for: item.provider)
            return AnyProviderExecutor(provider: item.provider) { prompt in
                try await session.send(prompt: prompt)
            }

        case .localCommand:
            return AnyProviderExecutor(provider: item.provider) { [weak self] prompt in
                guard let self else {
                    throw Error.viewModelReleased
                }

                // Read the local command configuration on the main actor so UI edits
                // do not race with the background execution task.
                guard let profile = await MainActor.run(body: { item.effectiveLocalProfile }) else {
                    throw Error.missingLocalProfile
                }

                return try await self.localCommandRunner.dispatch(prompt: prompt, with: profile)
            }
        }
    }

    private func copyToPasteboard(_ text: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        activityMessage = "Copied text to the clipboard."
    }
}
