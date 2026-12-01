import DeviceActivity
import ManagedSettings
import XCTest

final class SharedModelTests: XCTestCase {
    func testScheduleCodableRoundTrip() throws {
        let schedule = Schedule(startMinutes: 9 * 60, endMinutes: 17 * 60 + 30, isEnabled: true)
        let data = try JSONEncoder().encode(schedule)
        XCTAssertEqual(try JSONDecoder().decode(Schedule.self, from: data), schedule)
    }

    func testStoreAndActivityNamesAreStable() {
        // Extensions and app must agree on these raw values across processes.
        XCTAssertEqual(ManagedSettingsStore.Name.focus.rawValue, "focus")
        XCTAssertEqual(DeviceActivityName.dailyFocus.rawValue, "dailyFocus")
    }
}
