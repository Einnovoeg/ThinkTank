# Changelog

All notable changes to this project will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-04-19

### Added

- Native macOS SwiftUI desktop application for coordinating multiple AI providers without remote API keys
- Embedded browser sessions for hosted providers such as ChatGPT, Claude, Gemini, Perplexity, Grok, and DeepSeek
- Local command-backed provider support for tools such as Ollama
- Generated native macOS application icon bundled into the packaged `.app`
- Public documentation covering installation, limitations, dependencies, and contribution expectations
- MIT license and third-party attribution documentation

### Changed

- Reworked the UI around a single primary ask surface with separate Responses, Providers, and Sessions sections
- Added deterministic synopsis generation after each multi-provider round
- Hardened local model execution to avoid `zsh -lc` and reject shell operators such as pipes and redirects
- Tightened embedded browser navigation to trusted provider HTTPS hosts
- Cleaned the repository for public publication by excluding local-only files and old artifacts

### Fixed

- Reduced the risk of unsafe in-app navigation in managed provider sessions
- Improved comments and maintainability in the core orchestration and execution paths
