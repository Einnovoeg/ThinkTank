import AppKit
import Combine
import Foundation
import WebKit
import ThinkTankCore

/// Owns a single `WKWebView` and handles prompt injection plus response extraction for one provider.
@MainActor
final class WebAutomationSession: NSObject, ObservableObject, WKNavigationDelegate {
    enum Error: LocalizedError {
        case missingAutomationProfile
        case missingDestination
        case untrustedPage
        case injectionFailed(String)
        case responseTimedOut
        case invalidJavaScriptResult

        var errorDescription: String? {
            switch self {
            case .missingAutomationProfile:
                return "This provider does not have a web automation profile."
            case .missingDestination:
                return "This provider does not have a login or chat URL."
            case .untrustedPage:
                return "Open the provider's trusted chat page before sending a prompt."
            case let .injectionFailed(message):
                return "The page automation did not complete: \(message)"
            case .responseTimedOut:
                return "Timed out while waiting for the provider's response."
            case .invalidJavaScriptResult:
                return "The page returned an unexpected automation payload."
            }
        }
    }

    private struct ResponseSnapshot: Decodable {
        let busy: Bool
        let text: String
    }

    let provider: AIProvider
    let webView: WKWebView
    private let allowedHosts: Set<String>

    @Published private(set) var currentURL: URL?
    @Published private(set) var isPageLoading = false
    @Published private(set) var lastAutomationNote = "Open the provider and sign in."
    @Published private(set) var lastCapturedResponse = ""

    init(provider: AIProvider) {
        self.provider = provider
        self.allowedHosts = Set(
            [
                provider.homepageURL?.host,
                provider.loginURL?.host,
                provider.chatURL?.host,
            ]
            .compactMap { $0?.lowercased() }
        )

        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.websiteDataStore = .default()
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false

        self.webView = WKWebView(frame: .zero, configuration: configuration)
        super.init()

        webView.allowsBackForwardNavigationGestures = true
        webView.navigationDelegate = self
        openChatPage()
    }

    func openLoginPage() {
        guard let url = provider.loginURL ?? provider.homepageURL else {
            lastAutomationNote = Error.missingDestination.localizedDescription
            return
        }

        webView.load(URLRequest(url: url))
    }

    func openChatPage() {
        guard let url = provider.chatURL ?? provider.homepageURL else {
            lastAutomationNote = Error.missingDestination.localizedDescription
            return
        }

        webView.load(URLRequest(url: url))
    }

    func reloadPage() {
        webView.reload()
    }

    func send(prompt: String) async throws -> String {
        guard let profile = provider.webAutomation else {
            throw Error.missingAutomationProfile
        }

        // A nil URL usually means the web view has never been navigated. In that case we
        // take the user to the provider's official chat page before attempting automation.
        if webView.url == nil {
            openChatPage()
        }

        guard let currentURL = webView.url, isTrustedPageURL(currentURL) else {
            throw Error.untrustedPage
        }

        lastAutomationNote = "Injecting the prompt into \(provider.displayName)."

        let injectionPayload = try makeJSONPayload([
            "prompt": prompt,
            "inputSelectors": profile.inputSelectors,
            "submitSelectors": profile.submitSelectors,
        ])

        let injectionResult = try await evaluateJavaScript(
            script: Self.injectionScript(payload: injectionPayload)
        )

        guard let injectionData = injectionResult.data(using: .utf8),
              let injectionObject = try JSONSerialization.jsonObject(with: injectionData) as? [String: Any] else {
            throw Error.invalidJavaScriptResult
        }

        if let ok = injectionObject["ok"] as? Bool, !ok {
            throw Error.injectionFailed(injectionObject["error"] as? String ?? "Unknown page error")
        }

        lastAutomationNote = "Waiting for \(provider.displayName) to finish responding."

        let captured = try await waitForStableResponse(using: profile)
        lastAutomationNote = "Captured the latest response from \(provider.displayName)."
        lastCapturedResponse = captured
        return captured
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        isPageLoading = true
        currentURL = webView.url
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        isPageLoading = false
        currentURL = webView.url
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Swift.Error) {
        isPageLoading = false
        currentURL = webView.url
        lastAutomationNote = error.localizedDescription
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Swift.Error) {
        isPageLoading = false
        currentURL = webView.url
        lastAutomationNote = error.localizedDescription
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping @MainActor @Sendable (WKNavigationActionPolicy) -> Void
    ) {
        guard let destinationURL = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }

        // Only keep the embedded browser on the provider's trusted HTTPS hosts.
        // Everything else is either blocked or opened externally for safety.
        guard isTrustedPageURL(destinationURL) else {
            let scheme = destinationURL.scheme?.lowercased() ?? "unknown"
            if navigationAction.navigationType == .linkActivated,
               scheme == "http" || scheme == "https" {
                NSWorkspace.shared.open(destinationURL)
                lastAutomationNote = "Opened an external link in the default browser for safety."
            } else {
                lastAutomationNote = "Blocked navigation to an untrusted destination."
            }

            decisionHandler(.cancel)
            return
        }

        if let host = destinationURL.host?.lowercased(), isAllowed(host: host) {
            decisionHandler(.allow)
            return
        }

        lastAutomationNote = "Blocked navigation to an untrusted destination."
        decisionHandler(.cancel)
    }

    private func waitForStableResponse(using profile: WebAutomationProfile) async throws -> String {
        let responsePayload = try makeJSONPayload([
            "responseSelectors": profile.responseSelectors,
            "busySelectors": profile.busySelectors,
        ])

        let deadline = Date().addingTimeInterval(profile.responseTimeoutSeconds)
        var lastText = ""
        var stablePasses = 0

        while Date() < deadline {
            // Sample the provider output until the response has stopped changing twice in
            // a row. That reduces the chance of capturing a mid-stream partial answer.
            let snapshot = try await fetchResponseSnapshot(payload: responsePayload)

            if !snapshot.text.isEmpty {
                lastCapturedResponse = snapshot.text

                if snapshot.text == lastText && !snapshot.busy {
                    stablePasses += 1
                    if stablePasses >= 2 {
                        return snapshot.text
                    }
                } else {
                    lastText = snapshot.text
                    stablePasses = 0
                }
            }

            try await Task.sleep(for: .seconds(snapshot.busy ? 2.0 : 1.0))
        }

        if !lastText.isEmpty {
            return lastText
        }

        throw Error.responseTimedOut
    }

    private func fetchResponseSnapshot(payload: String) async throws -> ResponseSnapshot {
        let rawResult = try await evaluateJavaScript(
            script: Self.responseScript(payload: payload)
        )

        guard let resultData = rawResult.data(using: .utf8) else {
            throw Error.invalidJavaScriptResult
        }

        return try JSONDecoder().decode(ResponseSnapshot.self, from: resultData)
    }

    private func evaluateJavaScript(script: String) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            webView.evaluateJavaScript(script) { result, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: result as? String ?? "")
                }
            }
        }
    }

    private func makeJSONPayload(_ object: [String: Any]) throws -> String {
        let data = try JSONSerialization.data(withJSONObject: object, options: [])
        return String(decoding: data, as: UTF8.self)
    }

    private func isTrustedPageURL(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased(), scheme == "https",
              let host = url.host?.lowercased() else {
            return false
        }

        return isAllowed(host: host)
    }

    private func isAllowed(host: String) -> Bool {
        allowedHosts.contains { allowedHost in
            host == allowedHost || host.hasSuffix(".\(allowedHost)")
        }
    }

    private static func injectionScript(payload: String) -> String {
        """
        (function(payload) {
          const findFirst = (selectors) => {
            for (const selector of selectors) {
              const element = document.querySelector(selector);
              if (element) return element;
            }
            return null;
          };

          const setNativeValue = (element, value) => {
            if (element instanceof HTMLTextAreaElement || element instanceof HTMLInputElement) {
              const prototype = Object.getPrototypeOf(element);
              const descriptor = Object.getOwnPropertyDescriptor(prototype, 'value');
              if (descriptor && descriptor.set) {
                descriptor.set.call(element, value);
              } else {
                element.value = value;
              }
              element.dispatchEvent(new Event('input', { bubbles: true }));
              element.dispatchEvent(new Event('change', { bubbles: true }));
              return;
            }

            if (element.isContentEditable) {
              element.focus();
              element.innerHTML = '';
              element.textContent = value;
              element.dispatchEvent(new InputEvent('input', {
                bubbles: true,
                data: value,
                inputType: 'insertText'
              }));
            }
          };

          const input = findFirst(payload.inputSelectors);
          if (!input) {
            return JSON.stringify({ ok: false, error: 'Prompt input element not found. Log in and verify the page is ready.' });
          }

          setNativeValue(input, payload.prompt);

          const submit = findFirst(payload.submitSelectors);
          if (submit) {
            submit.click();
            return JSON.stringify({ ok: true });
          }

          input.dispatchEvent(new KeyboardEvent('keydown', {
            key: 'Enter',
            code: 'Enter',
            keyCode: 13,
            which: 13,
            bubbles: true
          }));
          input.dispatchEvent(new KeyboardEvent('keyup', {
            key: 'Enter',
            code: 'Enter',
            keyCode: 13,
            which: 13,
            bubbles: true
          }));
          return JSON.stringify({ ok: true });
        })(\(payload));
        """
    }

    private static func responseScript(payload: String) -> String {
        """
        (function(payload) {
          const gatherTexts = (selector) => {
            return Array.from(document.querySelectorAll(selector))
              .map(element => (element.innerText || element.textContent || '').trim())
              .filter(Boolean);
          };

          const allTexts = payload.responseSelectors.flatMap(gatherTexts);
          const latest = allTexts.length > 0 ? allTexts[allTexts.length - 1] : '';
          const busy = payload.busySelectors.some(selector => document.querySelector(selector) !== null);

          return JSON.stringify({
            busy,
            text: latest
          });
        })(\(payload));
        """
    }
}
