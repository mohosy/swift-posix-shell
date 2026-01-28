import Foundation

struct Command {
    var args: [String]
    var inputRedirect: String?
    var outputRedirect: OutputRedirect?
}

enum OutputRedirect: Equatable {
    case truncate(String)
    case append(String)
}

struct Pipeline {
    var commands: [Command]
    var runInBackground: Bool
}

enum ParseError: Error, CustomStringConvertible {
    case missingCommand
    case unexpectedToken(String)
    case missingRedirectTarget
    case trailingPipe

    var description: String {
        switch self {
        case .missingCommand:
            return "Command is missing."
        case .unexpectedToken(let token):
            return "Unexpected token: \(token)"
        case .missingRedirectTarget:
            return "Redirection operator missing file target."
        case .trailingPipe:
            return "Pipeline cannot end with a pipe."
        }
    }
}

struct Parser {
    func parse(_ tokens: [Token]) throws -> Pipeline {
        var commands: [Command] = []
        var current = Command(args: [], inputRedirect: nil, outputRedirect: nil)
        var runInBackground = false
        var index = 0

        func pushCommand() throws {
            if current.args.isEmpty {
                throw ParseError.missingCommand
            }
            commands.append(current)
            current = Command(args: [], inputRedirect: nil, outputRedirect: nil)
        }

        while index < tokens.count {
            let token = tokens[index]
            switch token {
            case .word(let value):
                current.args.append(value)
            case .redirectIn:
                guard index + 1 < tokens.count, case .word(let file) = tokens[index + 1] else {
                    throw ParseError.missingRedirectTarget
                }
                current.inputRedirect = file
                index += 1
            case .redirectOut:
                guard index + 1 < tokens.count, case .word(let file) = tokens[index + 1] else {
                    throw ParseError.missingRedirectTarget
                }
                current.outputRedirect = .truncate(file)
                index += 1
            case .redirectAppend:
                guard index + 1 < tokens.count, case .word(let file) = tokens[index + 1] else {
                    throw ParseError.missingRedirectTarget
                }
                current.outputRedirect = .append(file)
                index += 1
            case .pipe:
                try pushCommand()
            case .background:
                if index != tokens.count - 1 {
                    throw ParseError.unexpectedToken("& must appear at end of command")
                }
                runInBackground = true
            }
            index += 1
        }

        if !current.args.isEmpty || current.inputRedirect != nil || current.outputRedirect != nil {
            try pushCommand()
        }

        if commands.isEmpty {
            throw ParseError.missingCommand
        }

        if tokens.last == .pipe {
            throw ParseError.trailingPipe
        }

        return Pipeline(commands: commands, runInBackground: runInBackground)
    }
}
