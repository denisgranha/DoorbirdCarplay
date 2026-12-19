import DoorStationKit
import SwiftUI

struct CredentialsStep: View {
    @Bindable var setup: SetupModel

    var body: some View {
        Section {
            TextField("Username", text: $setup.username)
                .textContentType(.username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.asciiCapable)
            PasswordField(password: $setup.password)
            if setup.passwordHasOuterSpaces {
                Label("The password starts or ends with a space. Check that it belongs there.", systemImage: "exclamationmark.triangle")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }
        } header: {
            Text("The user you just created")
        } footer: {
            usernameHint
        }
    }

    @ViewBuilder
    private var usernameHint: some View {
        if setup.username.isEmpty || setup.usernameCheck == .valid {
            Text("The username looks like abcdef0006.")
        } else if setup.usernameCheck == .administrator {
            Text("This is the administrator. Use the new user instead, so that the app holds as few permissions as possible.")
                .foregroundStyle(.red)
        } else {
            Text("A DoorBird username has six characters and four digits, like abcdef0006.")
                .foregroundStyle(.red)
        }
    }
}
