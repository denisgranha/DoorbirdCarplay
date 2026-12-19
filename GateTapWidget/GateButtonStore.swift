import DoorStationKit
import Foundation

/// Keeps the button state between launches of the widget process.
///
/// An actor, so that two quick taps can never both read "armed" and open twice.
actor GateButtonStore {
    static let shared = GateButtonStore()
    private static let key = "gateButton"

    func current() -> GateButton {
        guard let data = UserDefaults.standard.data(forKey: Self.key),
              let button = try? JSONDecoder().decode(GateButton.self, from: data)
        else { return GateButton() }
        return button
    }

    func tap() -> GateButton.TapResult {
        var button = current()
        let result = button.tap(at: .now)
        save(button)
        return result
    }

    func finish(error: DoorStationError?) {
        var button = current()
        button.finish(error: error, at: .now)
        save(button)
    }

    private func save(_ button: GateButton) {
        UserDefaults.standard.set(try? JSONEncoder().encode(button), forKey: Self.key)
    }
}
