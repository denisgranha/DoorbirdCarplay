import AppIntents
import DoorStationKit

/// One tap on the widget: arms it, or opens the gate when it is already armed.
///
/// WidgetKit reloads the timeline when `perform()` returns.
struct TapGateIntent: AppIntent {
    static let title: LocalizedStringResource = "Tap the gate button"
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        if await GateButtonStore.shared.tap() == .open {
            await GateButtonStore.shared.finish(error: await open())
        }
        return .result()
    }

    private func open() async -> DoorStationError? {
        do {
            try await GateOpener.open()
            return nil
        } catch {
            return error as? DoorStationError ?? .unreachable
        }
    }
}
