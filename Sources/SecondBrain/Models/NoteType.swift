import SwiftUI

enum NoteType: String, CaseIterable, Codable, Identifiable, Sendable {
    case note
    case idea
    case bug
    case task

    var id: Self { self }

    var label: String {
        switch self {
        case .note: "Note"
        case .idea: "Idée"
        case .bug: "Bug"
        case .task: "Tâche"
        }
    }

    var symbol: String {
        switch self {
        case .note: "note.text"
        case .idea: "lightbulb"
        case .bug: "ladybug"
        case .task: "checkmark.circle"
        }
    }

    var color: Color {
        switch self {
        case .note: .blue
        case .idea: .yellow
        case .bug: .red
        case .task: .green
        }
    }
}
