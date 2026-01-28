import Foundation

enum ExecutionError: Error, CustomStringConvertible {
    case failedToLaunch(String)
    case fileError(String)
    case redirectConflict(String)

    var description: String {
        switch self {
        case .failedToLaunch(let cmd):
            return "Failed to launch command: \(cmd)"
        case .fileError(let message):
            return message
        case .redirectConflict(let message):
            return message
        }
    }
}

final class Executor {
    private let jobManager: JobManager

    init(jobManager: JobManager) {
        self.jobManager = jobManager
    }

    func run(pipeline: Pipeline) throws {
        guard !pipeline.commands.isEmpty else { return }

        var processes: [Process] = []
        var pipes: [Pipe] = []
        var previousPipe: Pipe?

        for (index, command) in pipeline.commands.enumerated() {
            let isLast = index == pipeline.commands.count - 1
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
            process.arguments = command.args
            process.standardError = FileHandle.standardError

            // Input
            if let prevPipe = previousPipe {
                if command.inputRedirect != nil {
                    throw ExecutionError.redirectConflict("Input redirection not allowed on piped commands.")
                }
                process.standardInput = prevPipe
            } else if let input = command.inputRedirect {
                guard let handle = FileHandle(forReadingAtPath: input) else {
                    throw ExecutionError.fileError("Could not read from \(input)")
                }
                process.standardInput = handle
            } else {
                process.standardInput = FileHandle.standardInput
            }

            // Output
            if !isLast {
                if command.outputRedirect != nil {
                    throw ExecutionError.redirectConflict("Output redirection only valid on last command in a pipeline.")
                }
                let pipe = Pipe()
                process.standardOutput = pipe
                previousPipe = pipe
                pipes.append(pipe)
            } else {
                if let redirect = command.outputRedirect {
                    switch redirect {
                    case .truncate(let path):
                        process.standardOutput = try openForTruncate(path)
                    case .append(let path):
                        process.standardOutput = try openForAppend(path)
                    }
                } else {
                    process.standardOutput = FileHandle.standardOutput
                }
            }

            do {
                try process.run()
            } catch {
                throw ExecutionError.failedToLaunch(command.args.first ?? "<unknown>")
            }
            processes.append(process)
        }

        if pipeline.runInBackground {
            let job = jobManager.register(
                command: pipelineDescription(pipeline),
                processes: processes
            )
            print("[\(job.id)] started in background")
        } else {
            for process in processes {
                process.waitUntilExit()
            }
        }
    }

    private func openForTruncate(_ path: String) throws -> FileHandle {
        let fm = FileManager.default
        if !fm.fileExists(atPath: path) {
            fm.createFile(atPath: path, contents: nil)
        }
        guard let handle = FileHandle(forWritingAtPath: path) else {
            throw ExecutionError.fileError("Cannot open \(path) for writing")
        }
        handle.truncateFile(atOffset: 0)
        return handle
    }

    private func openForAppend(_ path: String) throws -> FileHandle {
        let fm = FileManager.default
        if !fm.fileExists(atPath: path) {
            fm.createFile(atPath: path, contents: nil)
        }
        guard let handle = FileHandle(forWritingAtPath: path) else {
            throw ExecutionError.fileError("Cannot open \(path) for appending")
        }
        handle.seekToEndOfFile()
        return handle
    }

    private func pipelineDescription(_ pipeline: Pipeline) -> String {
        pipeline.commands
            .map { $0.args.joined(separator: " ") }
            .joined(separator: " | ")
    }
}
