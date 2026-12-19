/// The steps of the guided setup, in order.
enum SetupStep: Int, CaseIterable {
    case welcome
    case createUser
    case credentials
    case station
    case relay
    case remoteAccess
    case carPlay

    var previous: SetupStep? { SetupStep(rawValue: rawValue - 1) }
    var next: SetupStep? { SetupStep(rawValue: rawValue + 1) }
    var progress: Double { Double(rawValue + 1) / Double(Self.allCases.count) }
}
