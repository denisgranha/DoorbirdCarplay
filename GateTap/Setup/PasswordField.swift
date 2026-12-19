import SwiftUI

/// A password field with a button to show what was typed.
struct PasswordField: View {
    private enum Field { case hidden, visible }

    @Binding var password: String

    @State private var isRevealed = false
    @FocusState private var focus: Field?

    var body: some View {
        HStack {
            Group {
                if isRevealed {
                    TextField("Password", text: $password)
                        .focused($focus, equals: .visible)
                        .keyboardType(.asciiCapable)
                } else {
                    SecureField("Password", text: $password)
                        .focused($focus, equals: .hidden)
                }
            }
            .textContentType(.password)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()

            Button(action: toggle) {
                Image(systemName: isRevealed ? "eye.slash" : "eye")
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(isRevealed ? "Hide password" : "Show password")
        }
    }

    /// Keeps the keyboard open when the field is swapped while typing.
    private func toggle() {
        let wasEditing = focus != nil
        isRevealed.toggle()
        if wasEditing { focus = isRevealed ? .visible : .hidden }
    }
}
