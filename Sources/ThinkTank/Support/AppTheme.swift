import SwiftUI

/// Centralizes the visual language so the workspace feels intentional instead of template-driven.
enum AppTheme {
    static let windowGradient = LinearGradient(
        colors: [
            Color(red: 0.95, green: 0.97, blue: 0.99),
            Color(red: 0.89, green: 0.93, blue: 0.98),
            Color(red: 0.93, green: 0.95, blue: 0.98),
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardCornerRadius: CGFloat = 22
    static let webCornerRadius: CGFloat = 16
    static let primaryText = Color(red: 0.10, green: 0.13, blue: 0.17)
    static let secondaryText = Color(red: 0.33, green: 0.39, blue: 0.45)
    static let panelBackground = Color(red: 0.985, green: 0.988, blue: 0.994)
    static let panelBorder = Color.black.opacity(0.08)
    static let subduedFill = Color(red: 0.94, green: 0.96, blue: 0.98)
    static let editorBackground = Color.white
    static let shadowColor = Color.black.opacity(0.06)

    static func providerSymbol(for providerID: String) -> String {
        switch providerID {
        case "chatgpt":
            return "sparkles.rectangle.stack.fill"
        case "claude":
            return "text.bubble.fill"
        case "gemini":
            return "diamond.fill"
        case "perplexity":
            return "network"
        case "grok":
            return "bolt.horizontal.circle.fill"
        case "deepseek":
            return "eyes.inverse"
        default:
            return providerID.hasPrefix("local") ? "desktopcomputer.and.sparkles" : "globe"
        }
    }

    static func providerTint(for providerID: String) -> Color {
        switch providerID {
        case "chatgpt":
            return Color(red: 0.08, green: 0.55, blue: 0.40)
        case "claude":
            return Color(red: 0.70, green: 0.42, blue: 0.19)
        case "gemini":
            return Color(red: 0.15, green: 0.41, blue: 0.90)
        case "perplexity":
            return Color(red: 0.06, green: 0.48, blue: 0.53)
        case "grok":
            return Color(red: 0.10, green: 0.10, blue: 0.12)
        case "deepseek":
            return Color(red: 0.07, green: 0.24, blue: 0.78)
        default:
            return Color(red: 0.36, green: 0.18, blue: 0.54)
        }
    }

    static func stateColor(_ state: ProviderExecutionState) -> Color {
        switch state {
        case .ready:
            return Color(red: 0.17, green: 0.39, blue: 0.60)
        case .running:
            return Color(red: 0.74, green: 0.43, blue: 0.12)
        case .completed:
            return Color(red: 0.09, green: 0.48, blue: 0.30)
        case .failed:
            return Color(red: 0.68, green: 0.17, blue: 0.13)
        }
    }
}
