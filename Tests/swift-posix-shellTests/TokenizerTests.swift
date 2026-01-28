import XCTest
@testable import swift_posix_shell

final class TokenizerTests: XCTestCase {
    func testSimpleCommand() throws {
        let tokens = try Tokenizer().tokenize("ls -la")
        XCTAssertEqual(tokens, [.word("ls"), .word("-la")])
    }

    func testPipelineAndRedirection() throws {
        let tokens = try Tokenizer().tokenize("cat file.txt | grep foo >> out.txt")
        XCTAssertEqual(tokens, [
            .word("cat"),
            .word("file.txt"),
            .pipe,
            .word("grep"),
            .word("foo"),
            .redirectAppend,
            .word("out.txt")
        ])
    }

    func testQuotesAreRespected() throws {
        let tokens = try Tokenizer().tokenize("echo \"hello world\" 'swift shell'")
        XCTAssertEqual(tokens, [
            .word("echo"),
            .word("hello world"),
            .word("swift shell")
        ])
    }

    func testUnmatchedQuoteThrows() {
        XCTAssertThrowsError(try Tokenizer().tokenize("echo \"oops")) { error in
            XCTAssertTrue(error is LexError)
        }
    }
}
