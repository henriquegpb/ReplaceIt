import SwiftUI

struct AddReplacementPanelView: View {
    let phrase: String
    let onSubmit: (String) -> Void
    let onCancel: () -> Void

    @State private var shortcut: String = ""
    @FocusState private var isShortcutFieldFocused: Bool
    @State private var validationMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Phrase:")
                    .font(.headline)
                Text(phrase)
                    .lineLimit(3)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
                    .background(Color(nsColor: .windowBackgroundColor))
                    .cornerRadius(6)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Shortcut:")
                    .font(.headline)
                TextField("Type the shortcut", text: $shortcut)
                    .textFieldStyle(.roundedBorder)
                    .focused($isShortcutFieldFocused)
                    .onSubmit(submit)
            }

            if let message = validationMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            HStack {
                Spacer()
                Button("Cancel", action: onCancel)
                Button("Add", action: submit)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!isShortcutValid)
            }
        }
        .padding(20)
        .frame(width: 420)
        .onAppear {
            isShortcutFieldFocused = true
        }
    }

    private var isShortcutValid: Bool {
        !shortcut.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func submit() {
        let trimmed = shortcut.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            validationMessage = "Shortcut cannot be empty."
            return
        }
        validationMessage = nil
        onSubmit(trimmed)
    }
}

#Preview {
    AddReplacementPanelView(phrase: "Thanks so much!", onSubmit: { _ in }, onCancel: {})
}
