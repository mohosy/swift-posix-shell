# swift-posix-shell

[![Swift](https://img.shields.io/badge/Swift-6.0-orange.svg)](https://swift.org) [![Build](https://img.shields.io/badge/Tests-swift%20test-brightgreen)](#tests) [![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

An educational yet production-style POSIX shell written in Swift. It tokenizes commands, builds a pipeline graph, executes processes with real pipes and file redirection, and tracks background jobs—showcasing systems programming, parsing, and process orchestration without external dependencies.

## Why this project is FAANG-ready
- Demonstrates systems fundamentals: manual tokenization, pipeline construction, POSIX process orchestration, file redirection, and background job tracking.
- Clean modular architecture: separate lexer, parser, executor, job manager, and shell loop with well-defined responsibilities.
- Robust error handling and guardrails for redirect conflicts, unmatched quotes, and invalid pipelines.
- Engineering polish: SwiftPM package, unit tests, MIT license, and a readable architecture write-up.

## Demo
```bash
$ swift run swift-posix-shell
swiftsh:~$ pwd
/Users/mo/Downloads/swift-posix-shell
swiftsh:~$ ls Sources | grep Shell
Shell.swift
swiftsh:~$ cat README.md | head -n 5
# swift-posix-shell
[![Swift](https://img.shields.io/badge/Swift-6.0-orange.svg)](https://swift.org) [![Build](https://img.shields.io/badge/Tests-swift%20test-brightgreen)](#tests) [![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
swiftsh:~$ sleep 1 &
[1] started in background
swiftsh:~$ jobs
[1] running sleep 1 (started 11:32:18 PM)
swiftsh:~$ [1] completed sleep 1
```

## Features
- **Tokenizer**: Handles quotes, escapes, pipes (`|`), redirection (`>`, `>>`, `<`), and background marker (`&`) with explicit error messages for unmatched quotes.
- **Parser**: Builds a validated pipeline (`Command` + `OutputRedirect`) ensuring no trailing pipes and enforcing redirect correctness.
- **Executor**: Launches processes via `/usr/bin/env`, wires real `Pipe` objects for streaming, supports truncate/append file output, and surfaces conflicts (e.g., redirection inside pipelines).
- **Built-ins**: `cd`, `pwd`, `history`, `jobs`, `help`, and `exit`, guarded against background execution to avoid undefined shell state.
- **Job manager**: Tracks background pipelines with start times, status reporting, and completion announcements on the next prompt.
- **Prompt**: Contextual prompt `swiftsh:<cwd>$` to mirror real shells.
- **Tests**: SwiftPM unit tests covering tokenization and parsing edge cases.

## Architecture
```
readLine()
   ↓
Tokenizer ——→ [Token]
   ↓
Parser ——→ Pipeline(commands, runInBackground)
   ↓                 ↓
 Built-ins?         Executor
   │                  │
   └→ Shell state      └→ Process graph + JobManager
```

### Components
- `Tokenizer`: O(n) scan over the command string with explicit state for quotes/escapes.
- `Parser`: Validates grammar, associates redirects with commands, and enforces background marker placement.
- `Executor`: Materializes a linear pipeline of `Process` instances wired with `Pipe`s. Detects redirect conflicts early to avoid undefined I/O.
- `JobManager`: Maintains active job list and emits completion notices; status derived from `Process.isRunning`.
- `Shell`: Ties everything together, exposes built-ins, and maintains interactive history.

### Data structures & complexity
- Tokens and pipeline are stored in contiguous arrays for cache-friendly traversal.
- Lexing & parsing are **O(n)** in the length of the input command.
- Execution uses a **linear pipeline**; background tracking is **O(j)** where *j* is number of live jobs.

## Usage
```bash
# Run interactively
swift run swift-posix-shell

# Execute a one-off command (useful for scripts)
swift run swift-posix-shell -- -c "ls | grep swift"
```

Supported syntax:
- Pipelines: `cmd1 | cmd2 | cmd3`
- Redirection: `cmd > out.txt`, `cmd >> out.txt`, `cmd < in.txt`
- Background: `cmd &` (announced and tracked as a job)
- Built-ins: `cd`, `pwd`, `history`, `jobs`, `help`, `exit`

## Tests
```bash
swift test
```

## Installation
- Requires Swift 6 (tested on macOS 14).
- Clone the repo and use Swift Package Manager; no external dependencies.

## Roadmap
- Command substitution & environment variable expansion.
- Configurable prompts and startup rc file.
- Job control with signals (Ctrl+Z / fg / bg) using POSIX `tcsetpgrp`.
- Tab completion using `readline` when building on Linux/macOS.

## License
MIT License – see [LICENSE](LICENSE).

## Author
Mo Shirmohammadi – [GitHub](https://github.com/mohosy) · [LinkedIn](https://www.linkedin.com/in/mo-shirmohammadi)
