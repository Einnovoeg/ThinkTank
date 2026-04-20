import SwiftUI

/// Houses raw provider outputs plus the optional second-round merge controls.
struct ResponsesWorkspaceView: View {
    @ObservedObject var viewModel: WorkspaceViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                mergeCard
                comparisonCard
                responsesCard
            }
            .padding(20)
        }
    }

    private var mergeCard: some View {
        PanelCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Advanced Merge")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.primaryText)

                Text("Use this only when you want one provider to synthesize the already-collected outputs into a single final answer.")
                    .font(.callout)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                Picker("Merge Target", selection: $viewModel.synthesisTargetProviderID) {
                    ForEach(viewModel.selectedItems, id: \.id) { item in
                        Text(item.provider.displayName).tag(Optional(item.id))
                    }
                }
                .help("Choose the provider that should perform the second-round merge.")

                HStack(spacing: 10) {
                    Button {
                        viewModel.runSynthesisRound()
                    } label: {
                        Label(viewModel.isRunningSynthesis ? "Merging..." : "Run AI Merge", systemImage: "wand.and.stars")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.isRunningSynthesis || viewModel.selectedItems.isEmpty)
                    .help("Send the generated merge prompt through the selected provider.")

                    Button("Copy Merge Prompt") {
                        viewModel.copySynthesisPrompt()
                    }
                    .buttonStyle(.bordered)
                    .help("Copy the generated merge prompt.")

                    Button("Copy Merge Result") {
                        viewModel.copySynthesisResult()
                    }
                    .buttonStyle(.bordered)
                    .help("Copy the latest merge result.")
                }

                ReadOnlyTextBlock(
                    text: viewModel.synthesisResultText.isEmpty
                        ? "No merge result yet."
                        : viewModel.synthesisResultText,
                    minHeight: 170
                )
            }
        }
    }

    private var comparisonCard: some View {
        PanelCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Comparison Report")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppTheme.primaryText)

                    Spacer()

                    Button("Copy") {
                        viewModel.copyComparisonReport()
                    }
                    .buttonStyle(.bordered)
                    .help("Copy the full comparison report.")
                }

                ReadOnlyTextBlock(
                    text: viewModel.comparisonReportText.isEmpty
                        ? "Run a prompt round to populate the report."
                        : viewModel.comparisonReportText,
                    minHeight: 220
                )
            }
        }
    }

    private var responsesCard: some View {
        PanelCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Raw Provider Responses")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.primaryText)

                if viewModel.completedResponseItems.isEmpty {
                    Text("No provider responses yet.")
                        .font(.callout)
                        .foregroundStyle(AppTheme.secondaryText)
                } else {
                    ForEach(viewModel.completedResponseItems, id: \.id) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(item.provider.displayName)
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))

                                Spacer()

                                StatusChipView(state: item.executionState)
                            }

                            Text(item.responsePreview)
                                .font(.system(size: 14, weight: .regular, design: .default))
                                .foregroundStyle(AppTheme.primaryText)
                                .lineSpacing(4)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .textSelection(.enabled)
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(AppTheme.editorBackground)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                .stroke(AppTheme.panelBorder, lineWidth: 1)
                                        )
                                )
                        }

                        if item.id != viewModel.completedResponseItems.last?.id {
                            Divider()
                        }
                    }
                }
            }
        }
    }
}
