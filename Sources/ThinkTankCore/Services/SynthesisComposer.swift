import Foundation

/// Builds a reusable synthesis prompt from the collected provider answers.
public struct SynthesisComposer: Sendable {
    public init() {}

    /// Produces a quick, deterministic digest without requiring a second AI round.
    public func synopsis(
        for originalPrompt: String,
        outcomes: [PromptOutcome]
    ) -> String {
        let successful = outcomes.filter(\.succeeded)
        let failed = outcomes.filter { !$0.succeeded }

        var sections: [String] = [
            "Quick synopsis",
            "Prompt: \(originalPrompt)",
            "Responses captured: \(successful.count)/\(outcomes.count)",
        ]

        let sharedTerms = commonTerms(from: successful)
        if !sharedTerms.isEmpty {
            sections.append("Shared themes: \(sharedTerms.joined(separator: ", "))")
        }

        let consensus = consensusSentences(from: successful)
        if !consensus.isEmpty {
            sections.append("")
            sections.append("Likely consensus:")
            sections.append(contentsOf: consensus.map { "- \($0)" })
        }

        if !successful.isEmpty {
            sections.append("")
            sections.append("Provider takeaways:")
            for outcome in successful {
                sections.append("- \(outcome.provider.displayName): \(providerTakeaway(from: outcome.content ?? ""))")
            }
        }

        if !failed.isEmpty {
            sections.append("")
            sections.append("Failures:")
            for outcome in failed {
                sections.append("- \(outcome.provider.displayName): \(outcome.errorMessage ?? "Unknown failure")")
            }
        }

        return sections.joined(separator: "\n")
    }

    public func synthesisPrompt(
        for originalPrompt: String,
        outcomes: [PromptOutcome]
    ) -> String {
        let successful = outcomes.filter(\.succeeded)
        let failed = outcomes.filter { !$0.succeeded }

        var sections: [String] = [
            "Original request:",
            originalPrompt,
            "",
            "Task:",
            "Combine the provider outputs below into one final answer.",
            "Preserve the strongest ideas, remove contradictions, and call out any unresolved uncertainty.",
            "If code is involved, prefer the safest implementation details.",
            "",
            "Provider outputs:"
        ]

        if successful.isEmpty {
            sections.append("No successful provider outputs were captured.")
        } else {
            for outcome in successful {
                sections.append("")
                sections.append("[\(outcome.provider.displayName)]")
                sections.append(outcome.content ?? "")
            }
        }

        if !failed.isEmpty {
            sections.append("")
            sections.append("Provider failures:")
            for outcome in failed {
                sections.append("- \(outcome.provider.displayName): \(outcome.errorMessage ?? "Unknown failure")")
            }
        }

        return sections.joined(separator: "\n")
    }

    public func comparisonReport(
        for originalPrompt: String,
        outcomes: [PromptOutcome]
    ) -> String {
        var lines: [String] = [
            "Prompt: \(originalPrompt)",
            ""
        ]

        for outcome in outcomes {
            lines.append("\(outcome.provider.displayName) • \(outcome.succeeded ? "completed" : "failed") • \(String(format: "%.1fs", outcome.duration))")
            lines.append(outcome.content ?? outcome.errorMessage ?? "No response captured.")
            lines.append("")
        }

        return lines.joined(separator: "\n")
    }

    private func providerTakeaway(from content: String) -> String {
        let normalized = normalizeWhitespace(content)
        guard !normalized.isEmpty else {
            return "No response text was captured."
        }

        let sentences = splitIntoSentences(normalized)
        if let first = sentences.first(where: { $0.count > 24 }) {
            return first
        }

        return String(normalized.prefix(220))
    }

    private func consensusSentences(from outcomes: [PromptOutcome]) -> [String] {
        let candidates = outcomes.flatMap { outcome in
            splitIntoSentences(outcome.content ?? "").prefix(3).map { sentence in
                (provider: outcome.provider.displayName, sentence: normalizeWhitespace(sentence))
            }
        }
        .filter { !$0.sentence.isEmpty }

        let termFrequencies = documentFrequencies(from: outcomes.map { $0.content ?? "" })

        let scored = candidates.map { candidate in
            let words = uniqueTokens(in: candidate.sentence)
            let score = words.reduce(0) { partial, word in
                partial + Double(termFrequencies[word, default: 0])
            } / Double(max(words.count, 1))

            return (candidate.provider, candidate.sentence, score)
        }
        .sorted { lhs, rhs in
            if lhs.2 == rhs.2 {
                return lhs.1.count > rhs.1.count
            }
            return lhs.2 > rhs.2
        }

        var pickedProviders = Set<String>()
        var pickedSentences: [String] = []

        for item in scored {
            guard !pickedProviders.contains(item.0) else {
                continue
            }

            pickedProviders.insert(item.0)
            pickedSentences.append(item.1)

            if pickedSentences.count == 3 {
                break
            }
        }

        return pickedSentences
    }

    private func commonTerms(from outcomes: [PromptOutcome]) -> [String] {
        let frequencies = documentFrequencies(from: outcomes.map { $0.content ?? "" })
        let threshold = max(2, Int(ceil(Double(outcomes.count) * 0.5)))

        return frequencies
            .filter { $0.value >= threshold }
            .sorted {
                if $0.value == $1.value {
                    return $0.key < $1.key
                }
                return $0.value > $1.value
            }
            .prefix(6)
            .map(\.key)
    }

    private func documentFrequencies(from contents: [String]) -> [String: Int] {
        var frequencies: [String: Int] = [:]

        for content in contents {
            for token in uniqueTokens(in: content) {
                frequencies[token, default: 0] += 1
            }
        }

        return frequencies
    }

    private func uniqueTokens(in text: String) -> Set<String> {
        let separators = CharacterSet.alphanumerics.inverted
        let parts = normalizeWhitespace(text)
            .lowercased()
            .components(separatedBy: separators)
            .filter { $0.count > 2 && !Self.stopWords.contains($0) }

        return Set(parts)
    }

    private func splitIntoSentences(_ text: String) -> [String] {
        normalizeWhitespace(text)
            .split(whereSeparator: { [".", "!", "?", "\n"].contains($0) })
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private func normalizeWhitespace(_ text: String) -> String {
        text.replacingOccurrences(
            of: #"\s+"#,
            with: " ",
            options: .regularExpression
        )
        .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static let stopWords: Set<String> = [
        "about", "after", "again", "also", "been", "being", "between", "both", "could",
        "each", "from", "have", "into", "just", "like", "more", "most", "only",
        "other", "over", "should", "than", "that", "their", "there", "these", "they",
        "this", "those", "through", "very", "what", "when", "where", "which", "while",
        "with", "would", "your", "response", "responses", "prompt"
    ]
}
