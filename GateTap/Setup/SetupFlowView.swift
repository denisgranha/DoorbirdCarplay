import DoorStationKit
import SwiftUI

/// Shows one setup step at a time, with the progress and the buttons to move on.
struct SetupFlowView: View {
    @Environment(AppModel.self) private var app
    @State private var setup: SetupModel
    @State private var saveError: String?

    init(setup: SetupModel) {
        _setup = State(initialValue: setup)
    }

    var body: some View {
        NavigationStack {
            Form { stepContent }
                .id(setup.step)
                .navigationTitle(title)
                .toolbar { toolbar }
                .safeAreaInset(edge: .top) {
                    ProgressView(value: setup.step.progress)
                        .padding(.horizontal)
                        .accessibilityLabel("Setup progress")
                }
                .safeAreaInset(edge: .bottom) { continueButton }
        }
        .errorAlert("Could not save", message: $saveError)
    }

    @ViewBuilder
    private var stepContent: some View {
        switch setup.step {
        case .welcome: WelcomeStep()
        case .createUser: CreateUserStep()
        case .credentials: CredentialsStep(setup: setup)
        case .station: StationStep(setup: setup)
        case .relay: RelayStep(setup: setup)
        case .remoteAccess: RemoteAccessGuide(address: setup.address)
        case .carPlay: CarPlayGuide()
        }
    }

    private var title: LocalizedStringKey {
        switch setup.step {
        case .welcome: "Welcome"
        case .createUser: "Create a user"
        case .credentials: "User details"
        case .station: "Find the station"
        case .relay: "Choose the relay"
        case .remoteAccess: "Access from the car"
        case .carPlay: "CarPlay and Siri"
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        if let previous = setup.step.previous {
            ToolbarItem(placement: .topBarLeading) {
                Button("Back") { setup.step = previous }
            }
        }
        if app.configuration != nil {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Close") { app.isSettingUp = false }
            }
        }
    }

    private var continueButton: some View {
        Button(action: advance) {
            Text(setup.step.next == nil ? "Done" : "Continue")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .disabled(!setup.canContinue)
        .padding()
        .background(.bar)
    }

    private func advance() {
        do {
            if setup.step == .relay, let configuration = setup.configuration {
                try app.save(configuration)
            }
        } catch {
            saveError = error.localizedDescription
            return
        }
        if let next = setup.step.next {
            setup.step = next
        } else {
            app.isSettingUp = false
        }
    }
}
