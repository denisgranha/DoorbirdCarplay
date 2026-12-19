import DoorStationKit
import Observation
import WidgetKit

/// Owns the saved configuration and decides between setup and home.
@MainActor
@Observable
final class AppModel {
    private(set) var configuration: StationConfiguration?
    var isSettingUp: Bool

    init() {
        let saved = ConfigurationStore.load()
        configuration = saved
        isSettingUp = saved == nil
    }

    func save(_ newConfiguration: StationConfiguration) throws {
        try ConfigurationStore.save(newConfiguration)
        configuration = newConfiguration
        WidgetCenter.shared.reloadAllTimelines()
    }

    func reset() throws {
        try ConfigurationStore.delete()
        configuration = nil
        isSettingUp = true
        WidgetCenter.shared.reloadAllTimelines()
    }
}
