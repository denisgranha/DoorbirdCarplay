import AppIntents
import DoorStationKit
import SwiftUI
import WidgetKit

struct GateWidgetView: View {
    let entry: GateEntry

    var body: some View {
        Group {
            if let gateName = entry.gateName {
                Button(intent: TapGateIntent()) { content(title: gateName) }
                    .buttonStyle(.plain)
            } else {
                Text("Open GateTap to finish the setup.")
                    .font(.headline)
                    .multilineTextAlignment(.center)
            }
        }
        .containerBackground(.background, for: .widget)
    }

    /// State is shown by icon and words as well as color, because tinted
    /// Home Screens remove the color.
    private func content(title: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: entry.phase.icon)
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(entry.phase.color)
                .widgetAccentable()
            Text(verbatim: title)
                .font(.headline)
                .lineLimit(1)
            Text(verbatim: entry.phase.status)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(entry.phase.color)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .invalidatableContent()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
    }
}

private extension GateButton.Phase {
    var icon: String {
        switch self {
        case .idle: "door.garage.closed"
        case .armed: "hand.tap.fill"
        case .sending: "ellipsis.circle"
        case .sent: "checkmark.circle.fill"
        case .failed: "exclamationmark.triangle.fill"
        }
    }

    var status: String {
        switch self {
        case .idle: String(localized: "Open")
        case .armed: String(localized: "Tap again")
        case .sending: String(localized: "Sending…")
        case .sent: String(localized: "Order sent")
        case .failed(let error): error.shortDescription
        }
    }

    var color: Color {
        switch self {
        case .idle: .accentColor
        case .armed: .orange
        case .sending: .secondary
        case .sent: .green
        case .failed: .red
        }
    }
}
