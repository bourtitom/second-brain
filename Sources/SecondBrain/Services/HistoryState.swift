import Foundation

@MainActor
final class HistoryState: ObservableObject {
    @Published var selectedDay: Date

    private let dayService: DayService

    init(now: Date = .now, dayService: DayService = DayService()) {
        self.dayService = dayService
        self.selectedDay = dayService.startOfDay(for: now)
    }

    func move(by numberOfDays: Int) {
        selectedDay = dayService.day(byAdding: numberOfDays, to: selectedDay)
    }
}
