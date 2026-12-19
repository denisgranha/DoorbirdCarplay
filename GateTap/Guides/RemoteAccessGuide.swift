import DoorStationKit
import SwiftUI

/// Explains how to reach the station from outside without exposing it.
struct RemoteAccessGuide: View {
    let address: StationAddress?

    var body: some View {
        Section {
            Text("The station answers only on your home network. A WireGuard VPN lets the iPhone reach it from the street, without any server of ours.")
            Label("Never open a router port to the station itself.", systemImage: "exclamationmark.shield")
        }
        Section("On your router") {
            InstructionRow(1, "Reserve the station's IP address so that it never changes.")
            InstructionRow(2, "Compare the router's WAN address with the one a \"what is my IP\" website shows. If they differ, put your provider's router in bridge mode or ask your provider for a public address.")
            InstructionRow(3, "Turn on dynamic DNS if your public address changes.")
            InstructionRow(4, "Turn on its WireGuard server and add the iPhone as a client. If it has none, use a Raspberry Pi or a NAS.")
        }
        Section {
            InstructionRow(1, "Scan the client's QR code with the WireGuard app.")
            InstructionRow(2, "Set Allowed IPs to the value below, so that only the station goes through the VPN.")
            InstructionRow(3, "Turn on On-Demand for mobile data and for Wi-Fi, except your home Wi-Fi.")
            if let address { AllowedIPsRow(value: "\(address)/32") }
            Link("WireGuard guide", destination: ExternalLink.wireGuard)
        } header: {
            Text("On this iPhone")
        }
        Section("Check it") {
            Text("Turn Wi-Fi off and use \"Check connection\" on the main screen. It does not move the gate.")
        }
    }
}

private struct AllowedIPsRow: View {
    let value: String

    var body: some View {
        LabeledContent("Allowed IPs") {
            Text(verbatim: value)
                .monospaced()
                .textSelection(.enabled)
        }
    }
}
