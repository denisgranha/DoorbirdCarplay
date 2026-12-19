import DoorStationKit
import SwiftUI

struct RelayStep: View {
    @Bindable var setup: SetupModel

    var body: some View {
        Section {
            if setup.relays.isEmpty {
                Text("The station lists no relay for this user. Give it relay access in the DoorBird app, then go back and search again.")
            } else {
                Picker("Relay", selection: $setup.relay) {
                    ForEach(setup.relays) { relay in
                        Text(verbatim: relay.displayName).tag(Optional(relay))
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }
        } footer: {
            Text("A name with two parts is a relay on a paired device, such as an indoor monitor or a door controller.")
        }
        Section("Name") {
            TextField("Gate name", text: $setup.gateName)
        }
        if let configuration = setup.configuration {
            Section {
                OpenGateButton(title: "Test this relay", gateName: configuration.gateName) {
                    try await DoorStationClient(
                        address: configuration.address,
                        credential: configuration.credential
                    ).trigger(configuration.relay)
                }
                .id(configuration.relay)
            } footer: {
                Text("This moves the real gate. Keep it in sight and clear.")
            }
        }
    }
}
