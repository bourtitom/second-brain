import Foundation

struct NoteFilter: Sendable {
    var day: Date
    var searchText = ""
    var type: NoteType?
    var includesArchived = false

    func apply(to notes: [Note], dayService: DayService = DayService()) -> [Note] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        return notes.filter { note in
            dayService.contains(note.createdAt, inDay: day)
                && (includesArchived || note.archivedAt == nil)
                && (type == nil || note.type == type)
                && (query.isEmpty || note.content.localizedCaseInsensitiveContains(query))
        }
    }
}
