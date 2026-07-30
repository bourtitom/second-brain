import Foundation

enum ContentValidator {
    static func normalized(_ content: String) -> String? {
        let normalized = content.trimmingCharacters(in: .whitespacesAndNewlines)
        return normalized.isEmpty ? nil : normalized
    }
}
