import SwiftUI

/// Keeps full embedded provider browsers available, but out of the way of the primary ask flow.
struct SessionsWorkbenchView: View {
    @ObservedObject var viewModel: WorkspaceViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            sessionHeader

            if let item = viewModel.selectedSessionItem {
                sessionContent(for: item)
            } else {
                PanelCard {
                    Text("No web providers are available. Add or enable a hosted provider to use the Sessions tab.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(20)
    }

    private var sessionHeader: some View {
        PanelCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Managed Browser Sessions")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.primaryText)

                Text("Use this tab when you need to log in, switch models, inspect a provider page, or recover from a selector/UI change.")
                    .font(.callout)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                Picker("Session", selection: $viewModel.selectedSessionProviderID) {
                    ForEach(viewModel.webProviderItems, id: \.id) { item in
                        Text(item.provider.displayName).tag(Optional(item.id))
                    }
                }
                .help("Choose which provider session to inspect.")
            }
        }
    }

    private func sessionContent(for item: ProviderWorkspaceItem) -> some View {
        let session = viewModel.session(for: item.provider)

        return PanelCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Button("Login") {
                        viewModel.openLogin(for: item)
                    }
                    .buttonStyle(.bordered)
                    .help("Open the login page for the selected provider.")

                    Button("Chat") {
                        viewModel.openChat(for: item)
                    }
                    .buttonStyle(.bordered)
                    .help("Open the chat page for the selected provider.")

                    Button("Reload") {
                        viewModel.reloadProvider(item)
                    }
                    .buttonStyle(.bordered)
                    .help("Reload the selected provider page.")

                    Spacer()

                    StatusChipView(state: item.executionState)
                }

                ProviderWebView(session: session)
                    .frame(minHeight: 620)
                    .clipShape(
                        RoundedRectangle(cornerRadius: AppTheme.webCornerRadius, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.webCornerRadius, style: .continuous)
                            .stroke(Color.black.opacity(0.08), lineWidth: 1)
                    )
                    .help("Interact directly with the selected provider's embedded browser session.")

                Label(session.lastAutomationNote, systemImage: session.isPageLoading ? "arrow.triangle.2.circlepath.circle.fill" : "checkmark.circle")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .help("Shows the latest managed-session status.")
            }
        }
    }
}
