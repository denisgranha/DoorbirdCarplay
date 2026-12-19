import DoorStationKit
import SwiftUI

struct HomeView: View {
    @Environment(AppModel.self) private var app
    @State private var isConfirmingReset = false
    @State private var resetError: String?

    let configuration: StationConfiguration

    var body: some View {
        NavigationStack {
            List {
                Section {
                    OpenGateButton(title: "Open gate", gateName: configuration.gateName) {
                        try await GateOpener.open()
                    }
                    .font(.headline)
                }
                Section {
                    ConnectionCheckRow(configuration: configuration)
                } footer: {
                    Text("Does not move the gate. Turn Wi-Fi off to test the VPN.")
                }
                Section("Guides") {
                    NavigationLink("Access from the car") {
                        Form { RemoteAccessGuide(address: configuration.address) }
                            .navigationTitle("Access from the car")
                    }
                    NavigationLink("CarPlay and Siri") {
                        Form { CarPlayGuide() }
                            .navigationTitle("CarPlay and Siri")
                    }
                }
                Section("Station") {
                    LabeledContent("IP address", value: configuration.address.description)
                    LabeledContent("Username", value: configuration.credential.username)
                    LabeledContent("Relay", value: configuration.relay.displayName)
                }
                Section {
                    Button("Run the setup again") { app.isSettingUp = true }
                    Button("Delete my details", role: .destructive) { isConfirmingReset = true }
                } footer: {
                    Text("Tip: once everything works, turn off API operator for this user and check that the gate still opens. If it does not, turn it on again.")
                }
            }
            .navigationTitle(Text(verbatim: configuration.gateName))
            .confirmationDialog(
                "Delete the station details from this iPhone?",
                isPresented: $isConfirmingReset,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive, action: reset)
            }
            .errorAlert("Could not delete", message: $resetError)
        }
    }

    private func reset() {
        do {
            try app.reset()
        } catch {
            resetError = error.localizedDescription
        }
    }
}
