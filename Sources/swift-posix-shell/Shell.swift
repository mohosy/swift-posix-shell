import Foundation

final class Shell {
    private let tokenizer = Tokenizer()
    private let parser = Parser()
    private let jobManager = JobManager()
    private lazy var executor = Executor(jobManager: jobManager)
    private var history: [String] = []
    private var shouldExit = false

    func runOnce(_ command: String) {
        let trimmed = command.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        history.append(trimmed)
        do {
            let tokens = try tokenizer.tokenize(trimmed)
            let pipeline = try parser.parse(tokens)
            let handled = try handleBuiltinsIfNeeded(pipeline)
            if !handled {
                try executor.run(pipeline: pipeline)
            }
        } catch let error as CustomStringConvertible {
            fputs("swiftsh: \(error.description)\n", stderr)
        } catch {
            fputs("swiftsh: \(error.localizedDescription)\n", stderr)
        }
    }

    func run() {
        while !shouldExit {
            announceCompletedJobs()
            let prompt = promptText()
            print(prompt, terminator: "")
            guard var line = readLine() else {
                print()
                break
            }
            line = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty {
                continue
            }
            history.append(line)

            do {
                let tokens = try tokenizer.tokenize(line)
                let pipeline = try parser.parse(tokens)
                if try handleBuiltinsIfNeeded(pipeline) {
                    continue
                }
                try executor.run(pipeline: pipeline)
            } catch LexError.emptyCommand {
                continue
            } catch let error as CustomStringConvertible {
                fputs("swiftsh: \(error.description)\n", stderr)
            } catch {
                fputs("swiftsh: \(error.localizedDescription)\n", stderr)
            }
        }
    }

    private func promptText() -> String {
        let cwd = FileManager.default.currentDirectoryPath
        let suffix = URL(fileURLWithPath: cwd).lastPathComponent
        return "swiftsh:\(suffix)$ "
    }

    private func handleBuiltinsIfNeeded(_ pipeline: Pipeline) throws -> Bool {
        guard pipeline.commands.count == 1 else { return false }
        let command = pipeline.commands[0]
        guard let keyword = command.args.first else { return false }

        if pipeline.runInBackground {
            throw ParseError.unexpectedToken("Built-ins cannot run in background.")
        }

        switch keyword {
        case "cd":
            let target = command.args.count > 1 ? command.args[1] : NSHomeDirectory()
            if FileManager.default.changeCurrentDirectoryPath(target) {
                return true
            } else {
                fputs("swiftsh: cd: no such file or directory: \(target)\n", stderr)
                return true
            }
        case "pwd":
            print(FileManager.default.currentDirectoryPath)
            return true
        case "exit", "quit":
            shouldExit = true
            return true
        case "history":
            for (idx, entry) in history.enumerated() {
                print(String(format: "%3d  %@", idx + 1, entry))
            }
            return true
        case "jobs":
            let jobs = jobManager.describeActiveJobs()
            if jobs.isEmpty {
                print("No active background jobs.")
            } else {
                jobs.forEach { print($0) }
            }
            return true
        case "help":
            print("""
            Built-ins:
              cd [dir]     change directory
              pwd          print working directory
              history      show command history
              jobs         list running background jobs
              exit/quit    terminate shell
            """)
            return true
        default:
            return false
        }
    }

    private func announceCompletedJobs() {
        let finished = jobManager.pruneCompleted()
        for job in finished {
            print("[\(job.id)] completed \(job.command)")
        }
    }
}
