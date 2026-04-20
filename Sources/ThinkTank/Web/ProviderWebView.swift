import AppKit
import SwiftUI

/// Hosts an existing `WKWebView` inside SwiftUI without recreating the web session on every update.
struct ProviderWebView: NSViewRepresentable {
    let session: WebAutomationSession

    func makeNSView(context: Context) -> WebViewContainer {
        WebViewContainer(webView: session.webView)
    }

    func updateNSView(_ nsView: WebViewContainer, context: Context) {
        nsView.attach(webView: session.webView)
    }
}

final class WebViewContainer: NSView {
    private weak var hostedView: NSView?

    init(webView: NSView) {
        super.init(frame: .zero)
        attach(webView: webView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func attach(webView: NSView) {
        guard hostedView !== webView else {
            return
        }

        hostedView?.removeFromSuperview()
        hostedView = webView

        webView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(webView)

        NSLayoutConstraint.activate([
            webView.leadingAnchor.constraint(equalTo: leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: trailingAnchor),
            webView.topAnchor.constraint(equalTo: topAnchor),
            webView.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }
}
