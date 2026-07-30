import AppKit
import SwiftData
import SwiftUI

struct CaptureView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var content = ""
    @State private var type: NoteType = .note

    let close: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Capture rapide", systemImage: "sparkles")
                    .font(.headline)
                    .foregroundStyle(.primary)
                Spacer()
                Picker("Type", selection: $type) {
                    ForEach(NoteType.allCases) { noteType in
                        Label(noteType.label, systemImage: noteType.symbol).tag(noteType)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                .frame(width: 124)
            }

            CaptureTextEditor(text: $content, onSubmit: save, onCancel: cancel)
                .frame(minHeight: 104)
                .background(.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .stroke(.primary.opacity(0.11), lineWidth: 0.75)
                }

            HStack(spacing: 14) {
                keyHint("↩", "Enregistrer")
                keyHint("⇧↩", "Nouvelle ligne")
                keyHint("esc", "Fermer")
                Spacer()
            }
        }
        .padding(16)
        .frame(width: 540, height: 224)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.primary.opacity(0.14), lineWidth: 0.75)
        }
    }

    private func keyHint(_ key: String, _ label: String) -> some View {
        HStack(spacing: 5) {
            Text(key)
                .font(.caption2.monospaced().weight(.medium))
                .padding(.horizontal, 5)
                .padding(.vertical, 2)
                .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 4))
                .overlay {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(.primary.opacity(0.12), lineWidth: 0.5)
                }
            Text(label)
                .font(.caption2)
        }
        .foregroundStyle(.secondary)
    }

    private func save() {
        guard let normalized = ContentValidator.normalized(content) else { return }
        modelContext.insert(Note(content: normalized, type: type))
        do {
            try modelContext.save()
            content = ""
            close()
        } catch {
            NSSound.beep()
        }
    }

    private func cancel() {
        content = ""
        close()
    }
}
