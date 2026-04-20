import SwiftUI
import ThinkTankCore

/// Central place for selecting providers and editing local command settings without crowding the Ask tab.
struct ProviderControlCenterView: View {
    @ObservedObject var viewModel: WorkspaceViewModel
    let onOpenSessions: () -> Void

    private let columns = [
        GridItem(.adaptive(minimum: 360, maximum: 520), spacing: 16),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(viewModel.providerItems, id: \.id) { item in
                        providerCard(for: item)
                    }
                }
            }
            .padding(20)
        }
    }

    private var header: some View {
        PanelCard {
            HStack(alignment: .top, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Provider Control Center")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.primaryText)
                    Text("Enable providers, edit local command settings, and open the Sessions tab when you need to log into or inspect a web provider.")
                        .font(.callout)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 16)

                Button {
                    viewModel.addLocalProvider()
                } label: {
                    Label("Add Local Provider", systemImage: "plus.circle.fill")
                }
                .buttonStyle(.borderedProminent)
                .help("Add a new configurable local provider.")
            }
        }
    }

    @ViewBuilder
    private func providerCard(for item: ProviderWorkspaceItem) -> some View {
        PanelCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Toggle(isOn: Binding(
                            get: { item.isSelected },
                            set: { viewModel.setSelection($0, for: item) }
                        )) {
                            Label(item.provider.displayName, systemImage: AppTheme.providerSymbol(for: item.id))
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundStyle(AppTheme.providerTint(for: item.id))
                        }
                        .help("Enable or disable \(item.provider.displayName) for the next prompt round.")

                        Text(item.provider.summary)
                            .font(.footnote)
                            .foregroundStyle(AppTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 12)

                    StatusChipView(state: item.executionState)
                }

                switch item.provider.kind {
                case .web:
                    webControls(for: item)
                case .localCommand:
                    localControls(for: item)
                }
            }
        }
    }

    private func webControls(for item: ProviderWorkspaceItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Button("Login") {
                    viewModel.openLogin(for: item)
                }
                .buttonStyle(.bordered)
                .help("Open the provider's login page in the managed session.")

                Button("Chat") {
                    viewModel.openChat(for: item)
                }
                .buttonStyle(.bordered)
                .help("Open the provider's main chat page in the managed session.")

                Button("Reload") {
                    viewModel.reloadProvider(item)
                }
                .buttonStyle(.bordered)
                .help("Reload the provider's current managed page.")

                Button("Open Session Tab") {
                    viewModel.selectSessionProvider(item)
                    onOpenSessions()
                }
                .buttonStyle(.borderedProminent)
                .help("Jump to the Sessions tab for this provider.")
            }

            Text("Web sessions are isolated per provider and only shown in the Sessions tab so the main workflow stays uncluttered.")
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func localControls(for item: ProviderWorkspaceItem) -> some View {
        let commandBinding = Binding(
            get: { item.localCommandLine },
            set: { item.localCommandLine = $0 }
        )
        let inputModeBinding = Binding(
            get: { item.localInputMode },
            set: { item.localInputMode = $0 }
        )

        return VStack(alignment: .leading, spacing: 10) {
            TextField("Command", text: commandBinding)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 13, weight: .regular, design: .monospaced))
                .help("Enter a direct executable command. Shell operators like pipes and redirects are intentionally blocked for safety.")

            Picker("Prompt Delivery", selection: inputModeBinding) {
                Text("stdin").tag(LocalCommandInputMode.standardInput)
                Text("append arg").tag(LocalCommandInputMode.appendAsArgument)
                Text("replace placeholder").tag(LocalCommandInputMode.replacePlaceholder)
            }
            .pickerStyle(.segmented)
            .help("Choose how the prompt is passed to the local executable.")

            Text("Security note: local commands now run as direct processes without going through `zsh -lc`.")
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            if item.isCustom {
                Button(role: .destructive) {
                    viewModel.removeProvider(item)
                } label: {
                    Label("Remove Local Provider", systemImage: "trash")
                }
                .buttonStyle(.bordered)
                .help("Remove this custom local provider.")
            }
        }
    }
}
