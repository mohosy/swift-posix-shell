import Foundation

@main
struct SwiftPosixShell {
    static func main() {
        let args = CommandLine.arguments.dropFirst()
        let shell = Shell()
        if let first = args.first, first == "-c" {
            let command = args.dropFirst().joined(separator: " ")
            if command.isEmpty {
                fputs("swiftsh: -c expects a command string\n", stderr)
            } else {
                shell.runOnce(command)
            }
        } else {
            shell.run()
        }
    }
}
