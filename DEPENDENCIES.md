# Dependencies

## Required to Build

- macOS 14 or newer
- Xcode 26.3 or newer
- Apple Swift 6.2 or newer

## Required at Runtime

- A macOS system with WebKit, SwiftUI, and AppKit available
- At least one logged-in web AI service account if you want to use hosted providers

## Optional Runtime Dependencies

- Ollama or another locally installed command-line model runner if you want local AI support

## Bundled Third-Party Packages

As of version `1.0.0`, this repository does not vendor any third-party Swift packages or third-party source trees.

## Notes

- Hosted providers require the user to bring their own accounts and sign in through the app's embedded browser sessions.
- No remote API keys are required for the hosted-provider workflow.
