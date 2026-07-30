import AppKit
import SwiftData
import SwiftUI

struct NoteDetailView: View {
    @Environment(\.modelContext) private var modelContext

    let note: Note
    let didDelete: () -> Void

    @State private var content: String
    @State private var type: NoteType
    @State private var confirmsDeletion = false
    @State private var validationMessage: String?

    init(note: Note, didDelete: @escaping () -> Void) {
        self.note = note
        self.didDelete = didDelete
        _content = State(initialValue: note.content)
        _type = State(initialValue: note.type)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Picker("Type", selection: $type) {
                    ForEach(NoteType.allCases) { type in
                        Label(type.label, systemImage: type.symbol).tag(type)
                    }
                }
                .frame(width: 150)
                Spacer()
                Button(
                    note.archivedAt == nil ? "Archiver" : "Restaurer",
                    systemImage: note.archivedAt == nil ? "archivebox" : "arrow.uturn.backward"
                ) {
                    note.archivedAt = note.archivedAt == nil ? .now : nil
                    note.updatedAt = .now
                    saveContext()
                }
                Button("Supprimer", systemImage: "trash", role: .destructive) {
                    confirmsDeletion = true
                }
            }

            TextEditor(text: $content)
                .font(.body)
                .scrollContentBackground(.hidden)
                .padding(10)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(.primary.opacity(0.1), lineWidth: 0.75)
                }

            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Créée le \(note.createdAt.formatted(date: .abbreviated, time: .shortened))")
                    Text("Modifiée le \(note.updatedAt.formatted(date: .abbreviated, time: .shortened))")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                Spacer()
                if let validationMessage {
                    Text(validationMessage).font(.caption).foregroundStyle(.red)
                }
                Button("Enregistrer", action: save)
                    .keyboardShortcut("s", modifiers: .command)
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
        .alert("Supprimer définitivement cette note ?", isPresented: $confirmsDeletion) {
            Button("Annuler", role: .cancel) {}
            Button("Supprimer", role: .destructive, action: delete)
        } message: {
            Text("Cette action est irréversible.")
        }
    }

    private func save() {
        guard let normalized = ContentValidator.normalized(content) else {
            validationMessage = "Le contenu ne peut pas être vide."
            return
        }
        note.content = normalized
        note.type = type
        note.updatedAt = .now
        content = normalized
        validationMessage = nil
        saveContext()
    }

    private func delete() {
        modelContext.delete(note)
        saveContext()
        didDelete()
    }

    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            validationMessage = "L’enregistrement a échoué."
            NSSound.beep()
        }
    }
}
