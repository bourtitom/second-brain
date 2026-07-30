import SwiftUI

struct TypeBadge: View {
    let type: NoteType

    var body: some View {
        Label(type.label, systemImage: type.symbol)
            .font(.caption.weight(.medium))
            .foregroundStyle(type.color)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(type.color.opacity(0.12), in: Capsule())
    }
}
