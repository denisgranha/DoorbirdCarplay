import SwiftUI

struct WelcomeStep: View {
    var body: some View {
        Section {
            Text("Open your gate from the car, with a button in CarPlay or with Siri.")
                .font(.title3)
        }
        Section("What you need") {
            Label("A DoorBird door station on your home network", systemImage: "video.doorbell")
            Label("Its administrator login, whose username ends in 0000", systemImage: "key")
            Label("The iPhone on your home Wi-Fi during setup", systemImage: "wifi")
            Label("A VPN to your home, to open from outside", systemImage: "lock.shield")
        }
        Section {
            Text("Your details stay in this iPhone's Keychain. The app talks only to your door station.")
        } footer: {
            Text("Independent project, not affiliated with DoorBird.")
        }
    }
}
