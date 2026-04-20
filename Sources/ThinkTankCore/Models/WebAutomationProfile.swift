import Foundation

/// Stores CSS selectors that the web automation layer uses to find each site's controls.
public struct WebAutomationProfile: Codable, Hashable, Sendable {
    /// Candidate selectors for the main prompt editor.
    public var inputSelectors: [String]

    /// Candidate selectors for an explicit submit button.
    public var submitSelectors: [String]

    /// Candidate selectors for rendered assistant responses.
    public var responseSelectors: [String]

    /// Candidate selectors that indicate the provider is still generating.
    public var busySelectors: [String]

    /// Maximum amount of time to wait for a stable response snapshot.
    public var responseTimeoutSeconds: Double

    public init(
        inputSelectors: [String],
        submitSelectors: [String],
        responseSelectors: [String],
        busySelectors: [String] = [],
        responseTimeoutSeconds: Double = 120
    ) {
        self.inputSelectors = inputSelectors
        self.submitSelectors = submitSelectors
        self.responseSelectors = responseSelectors
        self.busySelectors = busySelectors
        self.responseTimeoutSeconds = responseTimeoutSeconds
    }
}
