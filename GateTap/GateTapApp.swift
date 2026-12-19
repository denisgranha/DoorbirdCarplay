import DoorStationKit
import SwiftUI

@main
struct GateTapApp: App {
    @State private var app = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(app)
        }
    }
}

private struct RootView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        if let configuration = app.configuration, !app.isSettingUp {
            HomeView(configuration: configuration)
        } else {
            SetupFlowView(setup: SetupModel(configuration: app.configuration))
        }
    }
}
