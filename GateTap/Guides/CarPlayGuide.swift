import SwiftUI

struct CarPlayGuide: View {
    var body: some View {
        Section {
            InstructionRow(1, "With the car parked, open Settings → General → CarPlay on the iPhone and choose your car.")
            InstructionRow(2, "Under Widgets, add the GateTap widget.")
            InstructionRow(3, "In the car, swipe to the widgets, left of the CarPlay dashboard.")
            InstructionRow(4, "Tap once to arm it and again to open.")
        } header: {
            Text("Button in CarPlay")
        } footer: {
            Text("Needs iOS 26 or later and a car with a touchscreen. The same widget works on the Home Screen.")
        }
        Section {
            Text("Say \"Hey Siri, open the garage with GateTap\".")
            Text("For a shorter phrase, create a shortcut with the \"Open Gate\" action in the Shortcuts app and give it the name you want to say.")
        } header: {
            Text("Siri")
        } footer: {
            Text("Siri opens without a second confirmation, also while the iPhone is locked.")
        }
    }
}
