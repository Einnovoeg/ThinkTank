import SwiftUI

/// Highlights provider state without taking too much space away from the browser panes.
struct StatusChipView: View {
    let state: ProviderExecutionState

    var body: some View {
        Text(state.label)
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule(style: .continuous)
                    .fill(AppTheme.stateColor(state).opacity(0.14))
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(AppTheme.stateColor(state).opacity(0.24), lineWidth: 1)
                    )
            )
            .foregroundStyle(AppTheme.stateColor(state))
    }
}
