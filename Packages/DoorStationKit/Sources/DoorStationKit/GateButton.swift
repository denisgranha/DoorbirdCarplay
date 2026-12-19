import Foundation

/// The two-tap logic of the widget: the first tap arms it, the second one opens.
///
/// Taps are ignored while an order is on its way and shortly after it, because
/// on many motors a second pulse stops the gate or closes it again.
public struct GateButton: Codable, Equatable, Sendable {
    public enum Phase: Codable, Equatable, Sendable {
        case idle
        case armed
        case sending
        case sent
        case failed(DoorStationError)
    }

    public enum TapResult: Equatable, Sendable {
        case armed
        case open
        case ignored
    }

    static let armedDuration: TimeInterval = 8
    /// Outlasts the two requests of an order, and frees the button if the widget
    /// process is killed while sending.
    static let sendingDuration: TimeInterval = 35
    static let resultDuration: TimeInterval = 8

    private var lastPhase = Phase.idle
    public private(set) var expiry = Date.distantPast

    public init() {}

    public func phase(at date: Date) -> Phase {
        date < expiry ? lastPhase : .idle
    }

    public mutating func tap(at date: Date) -> TapResult {
        switch phase(at: date) {
        case .idle, .failed:
            enter(.armed, for: Self.armedDuration, at: date)
            return .armed
        case .armed:
            enter(.sending, for: Self.sendingDuration, at: date)
            return .open
        case .sending, .sent:
            return .ignored
        }
    }

    public mutating func finish(error: DoorStationError?, at date: Date) {
        enter(error.map(Phase.failed) ?? .sent, for: Self.resultDuration, at: date)
    }

    private mutating func enter(_ newPhase: Phase, for duration: TimeInterval, at date: Date) {
        lastPhase = newPhase
        expiry = date.addingTimeInterval(duration)
    }
}
