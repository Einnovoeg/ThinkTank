import SwiftUI

/// Main window composition for the macOS app.
struct WorkspaceView: View {
    private enum WorkspaceTab: Hashable {
        case ask
        case responses
        case providers
        case sessions
    }

    @ObservedObject var viewModel: WorkspaceViewModel
    @State private var selectedTab: WorkspaceTab = .ask

    var body: some View {
        ZStack {
            AppTheme.windowGradient
                .ignoresSafeArea()

            VStack(spacing: 18) {
                workspaceHeader
                Group {
                    switch selectedTab {
                    case .ask:
                        AskDashboardView(viewModel: viewModel)
                    case .responses:
                        ResponsesWorkspaceView(viewModel: viewModel)
                    case .providers:
                        ProviderControlCenterView(
                            viewModel: viewModel,
                            onOpenSessions: { selectedTab = .sessions }
                        )
                    case .sessions:
                        SessionsWorkbenchView(viewModel: viewModel)
                    }
                }
            }
            .padding(20)
        }
        .navigationTitle(BuildInfo.appName)
    }

    private var workspaceHeader: some View {
        PanelCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(BuildInfo.appName)
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.primaryText)
                        Text("One prompt in front. Provider details behind tabs.")
                            .font(.callout)
                            .foregroundStyle(AppTheme.secondaryText)
                    }

                    Spacer()

                    headerMetric(title: "Active", value: "\(viewModel.selectedProviderCount)")
                    headerMetric(title: "Complete", value: "\(viewModel.successfulProviderCount)")
                    headerMetric(title: "Needs Attention", value: "\(viewModel.failedProviderCount)")

                    Link(destination: BuildInfo.buyMeACoffeeURL) {
                        Label("Support", systemImage: "cup.and.saucer.fill")
                    }
                    .buttonStyle(.bordered)
                    .help("Open the support link in your default browser.")
                }

                Picker("Section", selection: $selectedTab) {
                    Text("Ask").tag(WorkspaceTab.ask)
                    Text("Responses").tag(WorkspaceTab.responses)
                    Text("Providers").tag(WorkspaceTab.providers)
                    Text("Sessions").tag(WorkspaceTab.sessions)
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .help("Switch between the main ask flow, raw responses, provider settings, and managed sessions.")
            }
        }
    }

    private func headerMetric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.secondaryText)
            Text(value)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.primaryText)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(AppTheme.subduedFill)
        )
    }
}
