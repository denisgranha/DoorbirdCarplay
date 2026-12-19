import AppIntents

/// Phrases that work without any setup. Translations: `AppShortcuts.strings`.
struct GateShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenGateIntent(),
            phrases: [
                "Open the garage with \(.applicationName)",
                "Open the gate with \(.applicationName)",
            ],
            shortTitle: "Open Gate",
            systemImageName: "door.garage.open"
        )
    }
}
