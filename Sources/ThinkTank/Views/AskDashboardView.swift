import SwiftUI

/// Primary workflow surface: one prompt box in front, aggregation and highlights underneath.
struct AskDashboardView: View {
    @ObservedObject var viewModel: WorkspaceViewModel

    private let previewColumns = [
        GridItem(.adaptive(minimum: 280, maximum: 420), spacing: 16),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                askCard
                synopsisCard
                previewGrid
            }
        }
    }

    private var askCard: some View {
        PanelCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Ask once, compare later.")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.primaryText)
                        Text("Use one clear input box. ThinkTank queries every enabled provider behind the scenes, then summarizes the outcome below.")
                            .font(.callout)
                            .foregroundStyle(AppTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 16)

                    VStack(alignment: .trailing, spacing: 10) {
                        providerMenu

                        Text(viewModel.activityMessage)
                            .font(.footnote)
                            .foregroundStyle(AppTheme.secondaryText)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: 340, alignment: .trailing)
                    }
                }

                VStack(alignment: .leading, spacing: 14) {
                    Text("Single Query Box")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppTheme.primaryText)

                    TextEditor(text: $viewModel.promptText)
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundStyle(AppTheme.primaryText)
                        .frame(minHeight: 170)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(AppTheme.editorBackground)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(AppTheme.panelBorder, lineWidth: 1)
                        )
                        .help("Enter one prompt here. ThinkTank will query every enabled provider behind the scenes.")

                    HStack(spacing: 10) {
                        Button {
                            viewModel.sendPrompt()
                        } label: {
                            Label(viewModel.isDispatching ? "Querying..." : "Ask All Enabled Providers", systemImage: "paperplane.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(viewModel.isDispatching)
                        .keyboardShortcut(.return, modifiers: [.command])
                        .help("Send the current prompt to all enabled providers.")

                        Button("Clear") {
                            viewModel.promptText = ""
                        }
                        .buttonStyle(.bordered)
                        .help("Clear the main prompt box.")

                        Spacer()

                        Text("\(viewModel.selectedProviderCount) providers enabled")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(AppTheme.primaryText)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(AppTheme.subduedFill))
                    }
                }
            }
        }
    }

    private var providerMenu: some View {
        Menu {
            ForEach(viewModel.providerItems, id: \.id) { item in
                Button {
                    viewModel.toggleSelection(for: item)
                } label: {
                    Label(
                        item.provider.displayName,
                        systemImage: item.isSelected ? "checkmark.circle.fill" : "circle"
                    )
                }
            }

            Divider()

            Button("Add Local Provider") {
                viewModel.addLocalProvider()
            }
        } label: {
            Label("Provider Set", systemImage: "line.3.horizontal.decrease.circle")
        }
        .buttonStyle(.bordered)
        .help("Quickly enable or disable providers without leaving the Ask tab.")
    }

    private var synopsisCard: some View {
        PanelCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Aggregated Synopsis")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppTheme.primaryText)

                    Spacer()

                    Button("Copy") {
                        viewModel.copySynopsis()
                    }
                    .buttonStyle(.bordered)
                    .help("Copy the deterministic synopsis to the clipboard.")
                }

                ReadOnlyTextBlock(
                    text: viewModel.synopsisText.isEmpty
                        ? "Run a prompt round to generate an aggregated synopsis."
                        : viewModel.synopsisText
                )
            }
        }
    }

    @ViewBuilder
    private var previewGrid: some View {
        if viewModel.completedResponseItems.isEmpty {
            PanelCard {
                Text("Provider previews will appear here after the first successful round.")
                    .font(.callout)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        } else {
            LazyVGrid(columns: previewColumns, spacing: 16) {
                ForEach(viewModel.completedResponseItems, id: \.id) { item in
                    PanelCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Label(item.provider.displayName, systemImage: AppTheme.providerSymbol(for: item.id))
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundStyle(AppTheme.providerTint(for: item.id))

                                Spacer()

                                StatusChipView(state: item.executionState)
                            }

                            Text(item.responsePreview)
                                .font(.system(size: 14, weight: .regular, design: .default))
                                .foregroundStyle(AppTheme.primaryText)
                                .lineSpacing(3)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .lineLimit(9)
                                .textSelection(.enabled)
                        }
                    }
                }
            }
        }
    }
}
