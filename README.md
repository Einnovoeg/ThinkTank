# ThinkTank

ThinkTank is a native macOS workspace for coordinating multiple AI services without remote API keys. You sign into each web service directly inside the app, use one primary prompt box to query several providers at once, review an automatically generated synopsis, and optionally run a second synthesis round through one selected provider. Local AI is supported through user-configurable direct commands such as `ollama run llama3.2`.

This repository is a clean-room SwiftUI/WebKit implementation inspired by the workflow demonstrated in [linuxhsj/openclaw-zero-token](https://github.com/linuxhsj/openclaw-zero-token). No third-party source code is vendored here.

## Status

This is the `1.0.0` public release.

It is usable today for side-by-side prompting across hosted web AI tools and local command-backed models, but it is not finished. Hosted web automation is still sensitive to provider UI changes, and there are still missing product features listed in the `What Doesn't Work Yet` section below.

## What It Does

- Runs a native macOS desktop UI built with SwiftUI, AppKit, and WebKit.
- Embeds separate browser sessions for providers such as ChatGPT, Claude, Gemini, Perplexity, Grok, and DeepSeek.
- Lets you log into each provider directly in-app instead of storing API credentials.
- Fans one prompt out to multiple selected providers concurrently.
- Keeps the main workflow centered on a single Ask tab instead of exposing every provider control at once.
- Generates a deterministic aggregated synopsis immediately after each multi-provider round.
- Captures the latest response from each provider and presents a comparison report.
- Generates a synthesis prompt and can send that second-round prompt through any selected provider.
- Supports local AI through configurable shell commands, with no remote API dependency required.
- Adds hover tooltips to interactive controls across the GUI.

## Requirements

- macOS 14 or newer
- Xcode 26.3 or newer
- Apple Swift 6.2 or newer
- A supported web provider account for each service you want to use
- Optional local model runner such as Ollama if you want offline or private local AI

## Quick Start

1. Clone the repository.
2. Build the app:

   ```bash
   swift build
   ```

3. Launch the app from the Swift package:

   ```bash
   swift run ThinkTank
   ```

4. Inside the app, use the `Providers` tab or `Sessions` tab to sign into each web provider you want to use.
5. Enable the providers you want.
6. Go to the `Ask` tab, enter a prompt in the single query box, and run a provider round.
7. Review the aggregated synopsis on the `Ask` tab.
8. Use the `Responses` tab if you want the raw outputs, comparison report, or optional AI merge round.

## Installation

### Build A Local App Bundle

```bash
./scripts/make-app.sh
```

The built app bundle will be available at:

```text
dist/ThinkTank.app
```

### Optional Release Zip

```bash
./scripts/release.sh
```

This creates a versioned release folder and zip in `dist/`.

## Build a macOS App Bundle

Create a local `.app` bundle:

```bash
./scripts/make-app.sh
```

Create a versioned release folder plus a distributable zip:

```bash
./scripts/release.sh
```

The release output is written to `dist/`.

## Local AI Configuration

The default local provider is configured for Ollama:

```text
ollama run llama3.2
```

You can replace that command directly in the UI. Three prompt delivery modes are supported:

- `stdin`: writes the prompt to standard input
- `append arg`: appends the prompt to the end of the command
- `replace placeholder`: replaces `{{PROMPT}}` inside the command

Examples:

```text
ollama run qwen2.5-coder:7b
```

```text
python3 local_model.py --prompt {{PROMPT}}
```

For security, local commands now run as direct child processes without going through `zsh -lc`. Shell operators such as pipes, redirects, and inline shell expansions are intentionally rejected.

## What Doesn't Work Yet

- Hosted web automation can break when a provider changes its DOM, button labels, or editor structure.
- There is no durable persisted workspace state yet for provider selection, command presets, or prompt history.
- There is no native export/import workflow for transcripts or summaries.
- There is no signed/notarized distribution workflow yet.
- The UI has been cleaned up, but it still needs more runtime usability review across all tabs.

## What Needs Work Next

- Runtime QA against every hosted provider flow
- Better failure messages when a provider page is logged out or partially loaded
- Persistence for settings and recent history
- More validation around response capture edge cases
- More public-facing packaging and distribution polish

## Security Notes

- ThinkTank does not require remote API keys for hosted providers.
- Local model commands are executed as direct child processes rather than through a shell.
- Shell operators such as pipes, redirects, and inline shell expansions are intentionally blocked in local command configuration.
- Embedded browser sessions only keep navigation inside trusted provider HTTPS hosts; untrusted links are blocked or opened externally.
- This project does not bypass provider authentication or access controls.

## Install Notes

- There are no remote API keys to configure for hosted web providers.
- Local models are optional and only work if the required software is already installed on your Mac.
- Unsigned local app bundles may trigger standard macOS warnings when moved to another machine.

## Repository Layout

- `Sources/ThinkTank`: SwiftUI/AppKit/WebKit macOS app
- `Sources/ThinkTankCore`: provider models, orchestration, synthesis, and local command runner
- `scripts`: app-bundle and release scripts
- `docs/releases`: versioned release notes

## Help Wanted

If you use this repository and hit bugs, fragile provider selectors, confusing UI, or rough edges, please help fix them.

- Open an issue with steps to reproduce the problem.
- Submit a pull request if you can improve a provider selector, a UI workflow, or a safety check.
- If a hosted provider changes its interface, contributions to keep automation working are especially valuable.

## Support

- Buy Me a Coffee: [buymeacoffee.com/einnovoeg](https://buymeacoffee.com/einnovoeg)

## License

This project is released under the MIT License. See [LICENSE](LICENSE).

## Third-Party Credits

See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for attribution and compliance notes.
