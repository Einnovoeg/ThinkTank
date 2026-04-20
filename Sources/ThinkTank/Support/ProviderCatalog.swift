import Foundation
import ThinkTankCore

/// Ships a practical starter catalog while keeping the implementation clean-room and configurable.
enum ProviderCatalog {
    static func defaultProviders() -> [AIProvider] {
        [
            AIProvider(
                id: "chatgpt",
                displayName: "ChatGPT",
                kind: .web,
                summary: "General reasoning, coding, and multimodal work through the ChatGPT web app.",
                homepageURL: URL(string: "https://chatgpt.com"),
                loginURL: URL(string: "https://chatgpt.com/auth/login"),
                chatURL: URL(string: "https://chatgpt.com"),
                webAutomation: WebAutomationProfile(
                    inputSelectors: [
                        "textarea",
                        "#prompt-textarea",
                        "div[contenteditable='true'][data-testid='composer-text-input']",
                    ],
                    submitSelectors: [
                        "button[data-testid='send-button']",
                        "button[aria-label='Send prompt']",
                    ],
                    responseSelectors: [
                        "article div[data-message-author-role='assistant'] .markdown",
                        "div[data-message-author-role='assistant'] .markdown",
                        "div[data-message-author-role='assistant']",
                    ],
                    busySelectors: [
                        "button[data-testid='stop-button']",
                    ]
                )
            ),
            AIProvider(
                id: "claude",
                displayName: "Claude",
                kind: .web,
                summary: "Long-form reasoning and code generation through Claude's browser UI.",
                homepageURL: URL(string: "https://claude.ai"),
                loginURL: URL(string: "https://claude.ai/login"),
                chatURL: URL(string: "https://claude.ai/chats"),
                webAutomation: WebAutomationProfile(
                    inputSelectors: [
                        "div[contenteditable='true']",
                        "textarea",
                    ],
                    submitSelectors: [
                        "button[aria-label*='Send']",
                        "button[data-testid='send-message-button']",
                    ],
                    responseSelectors: [
                        "[data-testid='assistant-message']",
                        "div.font-claude-message",
                        "div[data-is-streaming]",
                    ],
                    busySelectors: [
                        "button[aria-label*='Stop']",
                    ]
                )
            ),
            AIProvider(
                id: "gemini",
                displayName: "Gemini",
                kind: .web,
                summary: "Google Gemini for planning, research, and iterative drafting.",
                homepageURL: URL(string: "https://gemini.google.com"),
                loginURL: URL(string: "https://accounts.google.com/"),
                chatURL: URL(string: "https://gemini.google.com/app"),
                webAutomation: WebAutomationProfile(
                    inputSelectors: [
                        "rich-textarea div[contenteditable='true']",
                        "textarea",
                    ],
                    submitSelectors: [
                        "button[aria-label*='Send message']",
                        "button.send-button",
                    ],
                    responseSelectors: [
                        "message-content",
                        "div.response-content",
                        "model-response",
                    ],
                    busySelectors: [
                        "button[aria-label*='Stop generating']",
                    ]
                )
            ),
            AIProvider(
                id: "perplexity",
                displayName: "Perplexity",
                kind: .web,
                summary: "Web-grounded answers with citations through Perplexity.",
                homepageURL: URL(string: "https://www.perplexity.ai"),
                loginURL: URL(string: "https://www.perplexity.ai/login"),
                chatURL: URL(string: "https://www.perplexity.ai"),
                webAutomation: WebAutomationProfile(
                    inputSelectors: [
                        "textarea",
                        "div[contenteditable='true']",
                    ],
                    submitSelectors: [
                        "button[aria-label*='Submit']",
                        "button[type='submit']",
                    ],
                    responseSelectors: [
                        "[data-testid='answer']",
                        "div.prose",
                    ],
                    busySelectors: [
                        "button[aria-label*='Stop']",
                    ]
                )
            ),
            AIProvider(
                id: "grok",
                displayName: "Grok",
                kind: .web,
                summary: "xAI Grok for fast ideation and lightweight comparison rounds.",
                homepageURL: URL(string: "https://grok.com"),
                loginURL: URL(string: "https://grok.com"),
                chatURL: URL(string: "https://grok.com"),
                webAutomation: WebAutomationProfile(
                    inputSelectors: [
                        "textarea",
                        "div[contenteditable='true']",
                    ],
                    submitSelectors: [
                        "button[aria-label*='Send']",
                        "button[type='submit']",
                    ],
                    responseSelectors: [
                        "[data-testid='message-assistant']",
                        "article",
                    ],
                    busySelectors: [
                        "button[aria-label*='Stop']",
                    ]
                )
            ),
            AIProvider(
                id: "deepseek",
                displayName: "DeepSeek",
                kind: .web,
                summary: "DeepSeek chat for code-heavy iterations and alternative implementations.",
                homepageURL: URL(string: "https://chat.deepseek.com"),
                loginURL: URL(string: "https://chat.deepseek.com"),
                chatURL: URL(string: "https://chat.deepseek.com"),
                webAutomation: WebAutomationProfile(
                    inputSelectors: [
                        "textarea",
                        "div[contenteditable='true']",
                    ],
                    submitSelectors: [
                        "button[type='submit']",
                        "button[aria-label*='Send']",
                    ],
                    responseSelectors: [
                        ".ds-markdown",
                        "div.markdown-body",
                        "article",
                    ],
                    busySelectors: [
                        "button[aria-label*='Stop']",
                    ]
                )
            ),
            AIProvider(
                id: "local-ollama",
                displayName: "Local CLI",
                kind: .localCommand,
                summary: "Run an installed local model tool such as Ollama without using any remote API.",
                localCommand: LocalCommandProfile(
                    commandLine: "ollama run llama3.2",
                    inputMode: .standardInput,
                    timeoutSeconds: 240
                )
            ),
        ]
    }

    static func customLocalProvider(index: Int) -> AIProvider {
        AIProvider(
            id: "local-custom-\(index)",
            displayName: "Custom Local \(index)",
            kind: .localCommand,
            summary: "A user-configurable local command provider for private or offline model workflows.",
            localCommand: LocalCommandProfile(
                commandLine: "ollama run llama3.2",
                inputMode: .standardInput,
                timeoutSeconds: 240
            )
        )
    }
}
