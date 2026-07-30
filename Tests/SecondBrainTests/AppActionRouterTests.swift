import XCTest
@testable import SecondBrain

@MainActor
final class AppActionRouterTests: XCTestCase {
    func testLaunchOpensHistory() {
        let handler = HandlerSpy()

        AppLifecycleRouter.handle(.launch, on: handler)

        XCTAssertEqual(handler.events, [.showHistory])
    }

    func testCaptureActionHidesHistoryBeforeOpeningCapture() {
        let handler = HandlerSpy()

        AppActionRouter.perform(.capture, on: handler)

        XCTAssertEqual(handler.events, [.hideHistory, .showCapture])
    }

    func testHistoryActionOnlyOpensHistory() {
        let handler = HandlerSpy()

        AppActionRouter.perform(.history, on: handler)

        XCTAssertEqual(handler.events, [.showHistory])
    }

    func testDockReopenOpensHistory() {
        let handler = HandlerSpy()

        AppLifecycleRouter.handle(.reopen, on: handler)

        XCTAssertEqual(handler.events, [.showHistory])
    }
}

@MainActor
private final class HandlerSpy: AppActionHandling {
    enum Event: Equatable {
        case hideHistory
        case showCapture
        case showHistory
    }

    private(set) var events: [Event] = []

    func hideHistory() {
        events.append(.hideHistory)
    }

    func showCapture() {
        events.append(.showCapture)
    }

    func showHistory() {
        events.append(.showHistory)
    }
}
