import XCTest
@testable import SecondBrain

final class NoteFilterTests: XCTestCase {
    func testFiltersByDayTypeSearchAndArchiveState() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let service = DayService(calendar: calendar)
        let day = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 7, day: 30, hour: 12)))
        let otherDay = service.day(byAdding: -1, to: day)
        let notes = [
            Note(content: "Corriger la recherche", type: .bug, createdAt: day),
            Note(content: "Nouvelle recherche", type: .idea, createdAt: day),
            Note(content: "Bug archivé", type: .bug, createdAt: day, archivedAt: day),
            Note(content: "Ancien bug", type: .bug, createdAt: otherDay)
        ]

        let filter = NoteFilter(day: day, searchText: "recherche", type: .bug)
        XCTAssertEqual(filter.apply(to: notes, dayService: service).map(\.content), ["Corriger la recherche"])
    }

    func testCanIncludeArchivedNotes() {
        let day = Date()
        let archived = Note(content: "Archive", createdAt: day, archivedAt: day)
        let filter = NoteFilter(day: day, includesArchived: true)

        XCTAssertEqual(filter.apply(to: [archived]).count, 1)
    }
}
