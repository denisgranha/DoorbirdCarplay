import DoorStationKit
import SwiftUI

struct StationStep: View {
    @Bindable var setup: SetupModel

    private var isWorking: Bool { setup.connection == .working }

    var body: some View {
        Section {
            Button("Search my network", systemImage: "magnifyingglass") {
                Task { await setup.searchStation() }
            }
            .disabled(isWorking)
            result
        } footer: {
            Text("Connect to your home Wi-Fi and allow Local Network access when iOS asks. The search takes a few seconds. If you have just answered that question, search again.")
        }
        Section {
            TextField("IP address", text: $setup.manualAddress)
                .keyboardType(.numbersAndPunctuation)
                .autocorrectionDisabled()
            Button("Use this address") {
                Task { await setup.useManualAddress() }
            }
            .disabled(isWorking || setup.manualAddress.isEmpty)
        } header: {
            Text("Enter it by hand")
        } footer: {
            Text("Useful when the station is on another network. The DoorBird app shows the address under Settings → Administration → Search. Pick the door station, not the indoor monitor.")
        }
    }

    @ViewBuilder
    private var result: some View {
        switch setup.connection {
        case .none:
            EmptyView()
        case .working:
            HStack {
                ProgressView()
                Text("Connecting…")
            }
        case .connected(let info):
            Label {
                VStack(alignment: .leading) {
                    Text(verbatim: info.deviceType ?? "DoorBird")
                    Text(verbatim: setup.address?.description ?? "")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
        case .failed(let message):
            Label {
                Text(verbatim: message)
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
            }
            if !setup.triedAddresses.isEmpty {
                LabeledContent("Devices tried") {
                    Text(verbatim: setup.triedAddresses.map(\.description).joined(separator: "\n"))
                        .monospaced()
                }
            }
        }
    }
}
