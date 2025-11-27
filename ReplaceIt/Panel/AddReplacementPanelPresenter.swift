import AppKit
import SwiftUI

final class AddReplacementPanelPresenter {
    private var panel: NSPanel?

    func presentPanel(for phrase: String) {
        DispatchQueue.main.async {
            self.showPanel(phrase: phrase)
        }
    }

    private func showPanel(phrase: String) {
        dismissPanel()

        let content = AddReplacementPanelView(
            phrase: phrase,
            onSubmit: { [weak self] shortcut in
                self?.persistReplacement(phrase: phrase, shortcut: shortcut)
            },
            onCancel: { [weak self] in
                self?.dismissPanel()
            }
        )

        let hostingController = NSHostingController(rootView: content)
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 220),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        panel.title = "Add Text Replacement"
        panel.becomesKeyOnlyIfNeeded = true
        panel.hidesOnDeactivate = false
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.standardWindowButton(.miniaturizeButton)?.isHidden = true
        panel.standardWindowButton(.zoomButton)?.isHidden = true
        panel.contentViewController = hostingController

        NSApp.activate(ignoringOtherApps: true)
        panel.center()
        panel.makeKeyAndOrderFront(nil)

        self.panel = panel
    }

    private func persistReplacement(phrase: String, shortcut: String) {
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try TextReplacementStore.shared.addReplacement(phrase: phrase, shortcut: shortcut)
                DispatchQueue.main.async {
                    self.dismissPanel()
                }
            } catch {
                DispatchQueue.main.async {
                    self.presentError(error)
                }
            }
        }
    }

    private func presentError(_ error: Error) {
        let alert = NSAlert()
        alert.messageText = "Unable to Add Text Replacement"
        alert.informativeText = error.localizedDescription
        alert.alertStyle = .warning
        alert.addButton(withTitle: "OK")

        if let panel {
            alert.beginSheetModal(for: panel, completionHandler: nil)
        } else {
            alert.runModal()
        }
    }

    func dismissPanel() {
        panel?.orderOut(nil)
        panel = nil
    }
}
