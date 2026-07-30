import AppKit
import Carbon
import XCTest
@testable import SecondBrain

@MainActor
final class CaptureTextEditorTests: XCTestCase {
    func testEscapeCancelsWithoutChangingContent() throws {
        let textView = CaptureNSTextView()
        textView.string = "Brouillon"
        var didCancel = false
        textView.onCancel = { didCancel = true }

        textView.keyDown(with: try keyEvent(keyCode: kVK_Escape, characters: "\u{1b}"))

        XCTAssertTrue(didCancel)
        XCTAssertEqual(textView.string, "Brouillon")
    }

    func testReturnSubmitsWithoutInsertingNewline() throws {
        let textView = CaptureNSTextView()
        textView.string = "Note"
        var didSubmit = false
        textView.onSubmit = { didSubmit = true }

        textView.keyDown(with: try keyEvent(keyCode: kVK_Return, characters: "\r"))

        XCTAssertTrue(didSubmit)
        XCTAssertEqual(textView.string, "Note")
    }

    func testShiftReturnInsertsNewlineWithoutSubmitting() throws {
        let textView = CaptureNSTextView()
        textView.string = "Première ligne"
        textView.setSelectedRange(NSRange(location: textView.string.utf16.count, length: 0))
        var didSubmit = false
        textView.onSubmit = { didSubmit = true }

        textView.keyDown(with: try keyEvent(
            keyCode: kVK_Return,
            characters: "\r",
            modifiers: .shift
        ))

        XCTAssertFalse(didSubmit)
        XCTAssertEqual(textView.string, "Première ligne\n")
    }

    private func keyEvent(
        keyCode: Int,
        characters: String,
        modifiers: NSEvent.ModifierFlags = []
    ) throws -> NSEvent {
        try XCTUnwrap(NSEvent.keyEvent(
            with: .keyDown,
            location: .zero,
            modifierFlags: modifiers,
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            characters: characters,
            charactersIgnoringModifiers: characters,
            isARepeat: false,
            keyCode: UInt16(keyCode)
        ))
    }
}
