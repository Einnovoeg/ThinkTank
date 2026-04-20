import SwiftUI

/// Reusable card styling for the workspace panels and provider panes.
struct PanelCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                    .fill(AppTheme.panelBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                            .stroke(AppTheme.panelBorder, lineWidth: 1)
                    )
                    .shadow(color: AppTheme.shadowColor, radius: 18, x: 0, y: 10)
            )
    }
}
