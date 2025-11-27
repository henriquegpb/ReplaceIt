import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let panelPresenter = AddReplacementPanelPresenter()
    private let serviceProvider = ServiceProvider()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        serviceProvider.output = self
        NSApp.servicesProvider = serviceProvider
        NSApp.registerServicesMenuSendTypes([.string], returnTypes: [])
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            sender.windows.forEach { $0.makeKeyAndOrderFront(nil) }
        }
        return true
    }
}

extension AppDelegate: ServiceProviderOutput {
    func serviceProviderDidRequestPanel(with phrase: String) {
        panelPresenter.presentPanel(for: phrase)
    }
}
