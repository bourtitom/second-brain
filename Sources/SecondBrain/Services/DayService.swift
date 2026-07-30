import Foundation

struct DayService: Sendable {
    let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func startOfDay(for date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    func day(byAdding value: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: value, to: startOfDay(for: date)) ?? date
    }

    func contains(_ date: Date, inDay day: Date) -> Bool {
        calendar.isDate(date, inSameDayAs: day)
    }

    func label(for date: Date, relativeTo now: Date = .now) -> String {
        let offset = calendar.dateComponents(
            [.day],
            from: startOfDay(for: date),
            to: startOfDay(for: now)
        ).day ?? 0

        switch offset {
        case 0: return "Aujourd’hui"
        case 1: return "Hier"
        case 2: return "Avant-hier"
        default: return date.formatted(.dateTime.weekday(.wide).day().month(.wide).year())
        }
    }
}
