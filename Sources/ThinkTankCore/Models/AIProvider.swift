import Foundation

/// Represents one AI service that can receive prompts from the workspace.
public struct AIProvider: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var displayName: String
    public var kind: ProviderKind
    public var summary: String
    public var homepageURL: URL?
    public var loginURL: URL?
    public var chatURL: URL?
    public var webAutomation: WebAutomationProfile?
    public var localCommand: LocalCommandProfile?

    public init(
        id: String,
        displayName: String,
        kind: ProviderKind,
        summary: String,
        homepageURL: URL? = nil,
        loginURL: URL? = nil,
        chatURL: URL? = nil,
        webAutomation: WebAutomationProfile? = nil,
        localCommand: LocalCommandProfile? = nil
    ) {
        self.id = id
        self.displayName = displayName
        self.kind = kind
        self.summary = summary
        self.homepageURL = homepageURL
        self.loginURL = loginURL
        self.chatURL = chatURL
        self.webAutomation = webAutomation
        self.localCommand = localCommand
    }
}
