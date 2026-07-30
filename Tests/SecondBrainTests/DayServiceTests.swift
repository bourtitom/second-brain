import XCTest
@testable import SecondBrain

final class DayServiceTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    func testMovesAcrossCalendarDays() throws {
        let service = DayService(calendar: calendar)
        let date = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 7, day: 30, hour: 18)))
        let previous = service.day(byAdding: -1, to: date)

        XCTAssertEqual(calendar.component(.day, from: previous), 29)
        XCTAssertEqual(calendar.component(.hour, from: previous), 0)
    }

    func testRelativeLabels() throws {
        let service = DayService(calendar: calendar)
        let today = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 7, day: 30)))

        XCTAssertEqual(service.label(for: today, relativeTo: today), "Aujourd’hui")
        XCTAssertEqual(service.label(for: service.day(byAdding: -1, to: today), relativeTo: today), "Hier")
        XCTAssertEqual(service.label(for: service.day(byAdding: -2, to: today), relativeTo: today), "Avant-hier")
    }
}
