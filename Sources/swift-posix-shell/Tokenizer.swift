import Foundation

struct Tokenizer {
    func tokenize(_ line: String) throws -> [Token] {
        var tokens: [Token] = []
        var current = ""
        var inSingleQuote = false
        var inDoubleQuote = false
        var escaping = false

        let scalars = Array(line)
        var index = 0

        func flushWord() {
            guard !current.isEmpty else { return }
            tokens.append(.word(current))
            current.removeAll()
        }

        while index < scalars.count {
            let ch = scalars[index]

            if escaping {
                current.append(ch)
                escaping = false
                index += 1
                continue
            }

            if ch == "\\" {
                if inSingleQuote {
                    current.append(ch)
                } else {
                    escaping = true
                }
                index += 1
                continue
            }

            if ch == "'" {
                if !inDoubleQuote {
                    inSingleQuote.toggle()
                } else {
                    current.append(ch)
                }
                index += 1
                continue
            }

            if ch == "\"" {
                if !inSingleQuote {
                    inDoubleQuote.toggle()
                } else {
                    current.append(ch)
                }
                index += 1
                continue
            }

            if inSingleQuote || inDoubleQuote {
                current.append(ch)
                index += 1
                continue
            }

            if ch.isWhitespace {
                flushWord()
                index += 1
                continue
            }

            switch ch {
            case "|":
                flushWord()
                tokens.append(.pipe)
            case "&":
                flushWord()
                tokens.append(.background)
            case "<":
                flushWord()
                tokens.append(.redirectIn)
            case ">":
                flushWord()
                if index + 1 < scalars.count && scalars[index + 1] == ">" {
                    tokens.append(.redirectAppend)
                    index += 1
                } else {
                    tokens.append(.redirectOut)
                }
            default:
                current.append(ch)
            }
            index += 1
        }

        if inSingleQuote || inDoubleQuote {
            throw LexError.unmatchedQuote
        }

        flushWord()

        if tokens.isEmpty {
            throw LexError.emptyCommand
        }

        return tokens
    }
}
