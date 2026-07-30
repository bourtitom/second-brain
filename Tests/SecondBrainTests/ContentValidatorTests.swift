import XCTest
@testable import SecondBrain

final class ContentValidatorTests: XCTestCase {
    func testRejectsEmptyAndWhitespaceOnlyContent() {
        XCTAssertNil(ContentValidator.normalized(""))
        XCTAssertNil(ContentValidator.normalized("  \n\t "))
    }

    func testTrimsValidContent() {
        XCTAssertEqual(ContentValidator.normalized("  Une idée\n"), "Une idée")
    }
}
