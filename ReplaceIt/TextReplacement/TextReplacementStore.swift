import CoreFoundation
import Foundation
import OSLog

enum TextReplacementError: LocalizedError {
    case emptyShortcut
    case persistenceFailed

    var errorDescription: String? {
        switch self {
        case .emptyShortcut:
            return "Shortcut cannot be empty."
        case .persistenceFailed:
            return "macOS declined to save the text replacement."
        }
    }
}

final class TextReplacementStore {
    static let shared = TextReplacementStore()

    private let replacementsKey = "NSUserDictionaryReplacementItems"
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "ReplaceIt", category: "TextReplacement")

    func addReplacement(phrase: String, shortcut: String) throws {
        let sanitizedPhrase = phrase
        let sanitizedShortcut = shortcut.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !sanitizedShortcut.isEmpty else {
            throw TextReplacementError.emptyShortcut
        }

        var entries = loadEntries()
        entries.removeAll { entry in
            guard let existingPhrase = entry["phrase"] as? String,
                  let existingShortcut = entry["shortcut"] as? String else {
                return false
            }

            return existingPhrase.caseInsensitiveCompare(sanitizedPhrase) == .orderedSame ||
                existingShortcut.caseInsensitiveCompare(sanitizedShortcut) == .orderedSame
        }

        entries.append([
            "phrase": sanitizedPhrase,
            "shortcut": sanitizedShortcut
        ])

        guard save(entries) else {
            logger.error("Failed to persist NSUserDictionaryReplacementItems")
            throw TextReplacementError.persistenceFailed
        }

        refreshPreferencesDaemon()
    }

    private func loadEntries() -> [[String: Any]] {
        guard let value = CFPreferencesCopyValue(
            replacementsKey as CFString,
            kCFPreferencesAnyApplication,
            kCFPreferencesCurrentUser,
            kCFPreferencesAnyHost
        ) as? [[String: Any]] else {
            return []
        }

        return value
    }

    private func save(_ entries: [[String: Any]]) -> Bool {
        CFPreferencesSetValue(
            replacementsKey as CFString,
            entries as CFPropertyList,
            kCFPreferencesAnyApplication,
            kCFPreferencesCurrentUser,
            kCFPreferencesAnyHost
        )

        return CFPreferencesSynchronize(
            kCFPreferencesAnyApplication,
            kCFPreferencesCurrentUser,
            kCFPreferencesAnyHost
        )
    }

    private func refreshPreferencesDaemon() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
        process.arguments = ["-HUP", "cfprefsd"]
        try? process.run()
    }
}
