import DoorStationKit
import SwiftUI

/// Checks the network, the user and its permission without moving the gate.
struct ConnectionCheckRow: View {
    private enum Phase: Equatable {
        case idle
        case checking
        case ready
        case failed(String)
    }

    let configuration: StationConfiguration

    @State private var phase = Phase.idle

    var body: some View {
        Button("Check connection", systemImage: "antenna.radiowaves.left.and.right") {
            Task { await check() }
        }
        .disabled(phase == .checking)

        switch phase {
        case .idle:
            EmptyView()
        case .checking:
            ProgressView()
        case .ready:
            Label("Ready to open", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
        case .failed(let message):
            Text(verbatim: message)
                .foregroundStyle(.red)
        }
    }

    private func check() async {
        phase = .checking
        do {
            try await DoorStationClient(
                address: configuration.address,
                credential: configuration.credential
            ).checkAccess()
            phase = .ready
        } catch {
            phase = .failed(error.localizedDescription)
        }
    }
}
