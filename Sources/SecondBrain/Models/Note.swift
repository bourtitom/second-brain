import Foundation
import SwiftData

@Model
final class Note {
    @Attribute(.unique) var id: UUID
    var content: String
    private var typeRawValue: String
    var createdAt: Date
    var updatedAt: Date
    var archivedAt: Date?

    var type: NoteType {
        get { NoteType(rawValue: typeRawValue) ?? .note }
        set { typeRawValue = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        content: String,
        type: NoteType = .note,
        createdAt: Date = .now,
        updatedAt: Date? = nil,
        archivedAt: Date? = nil
    ) {
        self.id = id
        self.content = content
        self.typeRawValue = type.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt ?? createdAt
        self.archivedAt = archivedAt
    }
}
