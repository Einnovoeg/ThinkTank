import AppKit
import SwiftUI

/// Entry point for the native macOS workspace.
@main
struct ThinkTankApp: App {
    @StateObject private var viewModel = WorkspaceViewModel()

    var body: some Scene {
        WindowGroup {
            WorkspaceView(viewModel: viewModel)
                .frame(minWidth: 1480, minHeight: 920)
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 1600, height: 980)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("About \(BuildInfo.appName)") {
                    NSApp.orderFrontStandardAboutPanel(
                        options: [
                            .applicationName: BuildInfo.appName,
                            .applicationVersion: BuildInfo.version,
                            .credits: NSAttributedString(string: BuildInfo.marketingTagline),
                        ]
                    )
                }
            }
        }
    }
}
