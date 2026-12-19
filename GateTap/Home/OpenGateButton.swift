import SwiftUI

/// A button that asks before it moves the gate and reports how it went.
struct OpenGateButton: View {
    private enum Phase: Equatable {
        case idle
        case sending
        case sent
        case failed(String)
    }

    let title: LocalizedStringKey
    let gateName: String
    let open: () async throws -> Void

    @State private var phase = Phase.idle
    @State private var isConfirming = false

    var body: some View {
        Button(title, systemImage: "door.garage.open") { isConfirming = true }
            .disabled(phase == .sending)
            .confirmationDialog(
                Text(verbatim: gateName),
                isPresented: $isConfirming,
                titleVisibility: .visible
            ) {
                Button("Open now") { Task { await send() } }
            } message: {
                Text("The gate will move. Make sure nobody is near it.")
            }
        status
    }

    @ViewBuilder
    private var status: some View {
        switch phase {
        case .idle:
            EmptyView()
        case .sending:
            HStack {
                ProgressView()
                Text("Sending…")
            }
        case .sent:
            Label("Order sent", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
        case .failed(let message):
            Label {
                Text(verbatim: message)
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill")
            }
            .foregroundStyle(.red)
        }
    }

    private func send() async {
        phase = .sending
        do {
            try await open()
            phase = .sent
        } catch {
            phase = .failed(error.localizedDescription)
        }
    }
}
