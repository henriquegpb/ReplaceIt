import AppKit

protocol ServiceProviderOutput: AnyObject {
    func serviceProviderDidRequestPanel(with phrase: String)
}

final class ServiceProvider: NSObject {
    weak var output: ServiceProviderOutput?

    @objc
    func handleAddTextReplacement(_ pboard: NSPasteboard, userData: String?, error: AutoreleasingUnsafeMutablePointer<NSString?>?) {
        guard let phrase = extractPhrase(from: pboard) else {
            error?.pointee = NSString(string: "No text selection was provided")
            return
        }

        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            self.output?.serviceProviderDidRequestPanel(with: phrase)
        }
    }

    private func extractPhrase(from pasteboard: NSPasteboard) -> String? {
        let preferredTypes: [NSPasteboard.PasteboardType] = [
            .string,
            NSPasteboard.PasteboardType("public.utf8-plain-text")
        ]

        for type in preferredTypes {
            if let value = pasteboard.string(forType: type) {
                let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    return trimmed
                }
            }
        }

        return nil
    }
}
