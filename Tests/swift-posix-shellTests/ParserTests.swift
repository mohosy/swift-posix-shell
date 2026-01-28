import XCTest
@testable import swift_posix_shell

final class ParserTests: XCTestCase {
    func testParsesPipeline() throws {
        let tokens: [Token] = [
            .word("cat"), .word("input.txt"),
            .pipe,
            .word("grep"), .word("foo"),
            .redirectOut, .word("out.txt")
        ]
        let pipeline = try Parser().parse(tokens)
        XCTAssertEqual(pipeline.commands.count, 2)
        XCTAssertFalse(pipeline.runInBackground)
        XCTAssertEqual(pipeline.commands[0].args, ["cat", "input.txt"])
        XCTAssertEqual(pipeline.commands[1].args, ["grep", "foo"])
        XCTAssertEqual(pipeline.commands[1].outputRedirect, .truncate("out.txt"))
    }

    func testBackgroundParsing() throws {
        let tokens: [Token] = [.word("sleep"), .word("1"), .background]
        let pipeline = try Parser().parse(tokens)
        XCTAssertTrue(pipeline.runInBackground)
        XCTAssertEqual(pipeline.commands[0].args, ["sleep", "1"])
    }

    func testTrailingPipeThrows() {
        let tokens: [Token] = [.word("ls"), .pipe]
        XCTAssertThrowsError(try Parser().parse(tokens))
    }
}
