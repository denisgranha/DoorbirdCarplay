import SwiftUI

struct CreateUserStep: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        Section {
            InstructionRow(1, "Open the DoorBird app and go to Settings → Administration.")
            InstructionRow(2, "Log in to the **door station**, not the indoor monitor, with the username that ends in 0000.")
            InstructionRow(3, "Under Users, add a new user for this app only.")
            InstructionRow(4, "Save its password now. DoorBird will not show it again.")
            InstructionRow(5, "Open the user's permissions and set them as shown below, then save every screen.")
        } footer: {
            Text("With its own user you can revoke this app at any time without touching the others.")
        }
        Section("Permissions") {
            PermissionRow("Watch always", reason: "Opens even when nobody has rung.", isOn: true)
            PermissionRow("API operator", reason: "Some firmware versions need it to list the relays.", isOn: true)
            PermissionRow("Relay access", reason: "Only the relay of your gate. Keep all if unsure.", isOn: true)
            PermissionRow("History, Motion and Geofencing", reason: "Not needed.", isOn: false)
        }
        Section {
            Button("Open the DoorBird app", systemImage: "arrow.up.forward.app", action: openDoorBird)
        }
    }

    private func openDoorBird() {
        openURL(ExternalLink.doorBirdApp) { accepted in
            if !accepted { openURL(ExternalLink.doorBirdAppStore) }
        }
    }
}

private struct PermissionRow: View {
    private let name: LocalizedStringKey
    private let reason: LocalizedStringKey
    private let isOn: Bool

    init(_ name: LocalizedStringKey, reason: LocalizedStringKey, isOn: Bool) {
        self.name = name
        self.reason = reason
        self.isOn = isOn
    }

    var body: some View {
        Label {
            VStack(alignment: .leading) {
                Text(name)
                Text(reason)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: isOn ? "checkmark.square.fill" : "square")
                .foregroundStyle(isOn ? Color.accentColor : Color.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(isOn ? "On" : "Off")
    }
}
