import Foundation

/// Describes how a provider is reached by the app.
public enum ProviderKind: String, Codable, Hashable, Sendable {
    /// A website shown inside an embedded browser view.
    case web

    /// A locally installed command-line model runner such as Ollama.
    case localCommand
}
