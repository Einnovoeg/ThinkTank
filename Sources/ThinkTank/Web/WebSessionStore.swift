import Foundation
import ThinkTankCore

/// Keeps one browser session per provider so logins and cookies persist during the app session.
@MainActor
final class WebSessionStore {
    private var sessions: [String: WebAutomationSession] = [:]

    func session(for provider: AIProvider) -> WebAutomationSession {
        if let existing = sessions[provider.id] {
            return existing
        }

        let created = WebAutomationSession(provider: provider)
        sessions[provider.id] = created
        return created
    }

    func removeSession(for providerID: String) {
        sessions[providerID] = nil
    }
}
