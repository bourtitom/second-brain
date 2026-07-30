import SwiftData
import SwiftUI

struct HistoryView: View {
    @Query(sort: \Note.createdAt, order: .reverse) private var notes: [Note]
    @ObservedObject var state: HistoryState

    @State private var searchText = ""
    @State private var selectedType: NoteType?
    @State private var includesArchived = false
    @State private var selection: UUID?

    private let dayService = DayService()

    init(state: HistoryState) {
        self.state = state
    }

    private var filteredNotes: [Note] {
        NoteFilter(
            day: state.selectedDay,
            searchText: searchText,
            type: selectedType,
            includesArchived: includesArchived
        ).apply(to: notes, dayService: dayService)
    }

    var body: some View {
        NavigationSplitView {
            VStack(spacing: 0) {
                dayHeader
                Divider()
                filters
                Divider()
                noteList
            }
            .navigationSplitViewColumnWidth(min: 310, ideal: 365)
        } detail: {
            if let note = notes.first(where: { $0.id == selection }) {
                NoteDetailView(note: note) { selection = nil }
                    .id(note.id)
            } else {
                ContentUnavailableView(
                    "Sélectionnez une note",
                    systemImage: "brain.head.profile",
                    description: Text("Le contenu et les actions apparaîtront ici.")
                )
            }
        }
        .frame(minWidth: 850, minHeight: 540)
        .onChange(of: state.selectedDay) { selection = nil }
        .onChange(of: filteredNotes.map(\.id)) {
            if let selection, !filteredNotes.contains(where: { $0.id == selection }) {
                self.selection = nil
            }
        }
    }

    private var dayHeader: some View {
        VStack(spacing: 10) {
            HStack {
                Button("Jour précédent", systemImage: "chevron.left") { state.move(by: -1) }
                    .labelStyle(.iconOnly)
                    .help("Jour précédent (Q ou ⌘←)")

                VStack(spacing: 2) {
                    Text(dayService.label(for: state.selectedDay)).font(.headline)
                    Text("\(filteredNotes.count) \(filteredNotes.count > 1 ? "éléments" : "élément")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)

                Button("Jour suivant", systemImage: "chevron.right") { state.move(by: 1) }
                    .labelStyle(.iconOnly)
                    .help("Jour suivant (E ou ⌘→)")
            }

            DatePicker("Jour", selection: $state.selectedDay, displayedComponents: .date)
                .datePickerStyle(.compact)
        }
        .padding(12)
        .background(.thinMaterial)
    }

    private var filters: some View {
        VStack(spacing: 8) {
            TextField("Rechercher", text: $searchText)
                .textFieldStyle(.roundedBorder)
            HStack {
                Picker("Type", selection: $selectedType) {
                    Text("Tous les types").tag(NoteType?.none)
                    ForEach(NoteType.allCases) { type in
                        Text(type.label).tag(Optional(type))
                    }
                }
                Toggle("Archivées", isOn: $includesArchived)
                    .toggleStyle(.checkbox)
            }
        }
        .padding(12)
        .background(.thinMaterial)
    }

    private var noteList: some View {
        List(filteredNotes, selection: $selection) { note in
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    TypeBadge(type: note.type)
                    if note.archivedAt != nil {
                        Image(systemName: "archivebox").foregroundStyle(.secondary).help("Archivée")
                    }
                    Spacer()
                    Text(note.createdAt, format: .dateTime.hour().minute())
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text(note.content)
                    .lineLimit(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 5)
            .tag(note.id)
        }
        .overlay {
            if filteredNotes.isEmpty { ContentUnavailableView.search(text: searchText) }
        }
    }
}
