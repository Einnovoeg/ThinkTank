import Foundation

/// Describes the current UI state for one provider pane.
enum ProviderExecutionState: String {
    case ready
    case running
    case completed
    case failed

    var label: String {
        switch self {
        case .ready:
            return "Ready"
        case .running:
            return "Running"
        case .completed:
            return "Complete"
        case .failed:
            return "Needs Attention"
        }
    }
}
