import Foundation

enum Token: Equatable {
    case word(String)
    case pipe
    case redirectOut
    case redirectAppend
    case redirectIn
    case background
}

enum LexError: Error, CustomStringConvertible {
    case unmatchedQuote
    case emptyCommand

    var description: String {
        switch self {
        case .unmatchedQuote:
            return "Unmatched quote in command line."
        case .emptyCommand:
            return "No command provided."
        }
    }
}
