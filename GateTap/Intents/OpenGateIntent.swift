import AppIntents
import DoorStationKit

/// Opens the gate from Siri, Shortcuts or the Action button.
struct OpenGateIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Gate"
    static let description = IntentDescription("Sends the opening order to your door station.")

    /// Runs while the iPhone is locked, which is the normal state in the car.
    static let authenticationPolicy = IntentAuthenticationPolicy.alwaysAllowed

    func perform() async throws -> some IntentResult & ProvidesDialog {
        do {
            try await GateOpener.open()
        } catch {
            throw SpokenError(message: error.localizedDescription)
        }
        return .result(dialog: "Order sent")
    }
}

/// Makes Siri say the reason instead of a generic failure.
private struct SpokenError: Error, CustomLocalizedStringResourceConvertible {
    let message: String

    var localizedStringResource: LocalizedStringResource { "\(message)" }
}
