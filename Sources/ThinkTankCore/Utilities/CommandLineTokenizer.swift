import Foundation

/// Parses a user-supplied command line into an executable plus argument list without invoking a shell.
enum CommandLineTokenizer {
    enum Error: LocalizedError, Equatable {
        case unsupportedShellSyntax(Character)
        case unterminatedSingleQuote
        case unterminatedDoubleQuote

        var errorDescription: String? {
            switch self {
            case let .unsupportedShellSyntax(character):
                return "Unsupported shell syntax `\(character)`. Use a direct executable and arguments instead of shell operators."
            case .unterminatedSingleQuote:
                return "The command contains an unterminated single quote."
            case .unterminatedDoubleQuote:
                return "The command contains an unterminated double quote."
            }
        }
    }

    static func tokenize(_ commandLine: String) throws -> [String] {
        var tokens: [String] = []
        var currentToken = ""
        var iterator = commandLine.makeIterator()
        var inSingleQuote = false
        var inDoubleQuote = false
        var escaping = false

        while let character = iterator.next() {
            // Keep the tokenizer intentionally small and conservative. The goal is not to
            // emulate a full shell, only to support quoted arguments safely.
            if escaping {
                currentToken.append(character)
                escaping = false
                continue
            }

            if inSingleQuote {
                if character == "'" {
                    inSingleQuote = false
                } else {
                    currentToken.append(character)
                }
                continue
            }

            if inDoubleQuote {
                switch character {
                case "\"":
                    inDoubleQuote = false
                case "\\":
                    escaping = true
                default:
                    currentToken.append(character)
                }
                continue
            }

            switch character {
            case "'":
                inSingleQuote = true
            case "\"":
                inDoubleQuote = true
            case "\\":
                escaping = true
            case " ", "\t", "\n", "\r":
                if !currentToken.isEmpty {
                    tokens.append(currentToken)
                    currentToken.removeAll(keepingCapacity: true)
                }
            case "|", "&", ";", "<", ">", "`", "$":
                // Reject characters that introduce shell control flow or expansion.
                throw Error.unsupportedShellSyntax(character)
            default:
                currentToken.append(character)
            }
        }

        if escaping {
            currentToken.append("\\")
        }

        if inSingleQuote {
            throw Error.unterminatedSingleQuote
        }

        if inDoubleQuote {
            throw Error.unterminatedDoubleQuote
        }

        if !currentToken.isEmpty {
            tokens.append(currentToken)
        }

        return tokens
    }
}
