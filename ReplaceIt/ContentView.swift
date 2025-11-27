import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ReplaceIt")
                .font(.largeTitle)
                .bold()

            Text("Use the macOS Services menu to add text replacements. Select text in any app, choose Services -> Add Text Replacement..., and the panel will appear here.")
                .fixedSize(horizontal: false, vertical: true)

            Divider()

            Text("Tip: keep this app in your Applications folder and enable the service from System Settings -> Keyboard -> Keyboard Shortcuts -> Services.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(minWidth: 420)
    }
}

#Preview {
    ContentView()
}
