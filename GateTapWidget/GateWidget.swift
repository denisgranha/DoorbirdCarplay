import DoorStationKit
import SwiftUI
import WidgetKit

struct GateWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "GateWidget", provider: GateProvider()) { entry in
            GateWidgetView(entry: entry)
        }
        .configurationDisplayName("Open Gate")
        .description("Tap once to arm it and again to open.")
        // CarPlay shows the small size.
        .supportedFamilies([.systemSmall])
    }
}

struct GateEntry: TimelineEntry {
    let date: Date
    /// Nil until the setup is finished.
    let gateName: String?
    let phase: GateButton.Phase
}

struct GateProvider: TimelineProvider {
    func placeholder(in context: Context) -> GateEntry {
        GateEntry(date: .now, gateName: String(localized: "Garage"), phase: .idle)
    }

    func getSnapshot(in context: Context, completion: @escaping (GateEntry) -> Void) {
        if context.isPreview {
            completion(placeholder(in: context))
        } else {
            getTimeline(in: context) { completion($0.entries[0]) }
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GateEntry>) -> Void) {
        Task {
            let button = await GateButtonStore.shared.current()
            let gateName = ConfigurationStore.load()?.gateName
            let now = Date.now

            var entries = [GateEntry(date: now, gateName: gateName, phase: button.phase(at: now))]
            if button.expiry > now {
                entries.append(GateEntry(date: button.expiry, gateName: gateName, phase: .idle))
            }
            completion(Timeline(entries: entries, policy: .never))
        }
    }
}
