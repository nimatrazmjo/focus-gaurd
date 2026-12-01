import DeviceActivity
import ManagedSettings
import XCTest

final class SharedModelTests: XCTestCase {
    func testScheduleCodableRoundTrip() throws {
        let schedule = Schedule(start: DateComponents(hour: 9, minute: 0),
                                end: DateComponents(hour: 17, minute: 30),
                                isEnabled: true)
        let data = try JSONEncoder().encode(schedule)
        XCTAssertEqual(try JSONDecoder().decode(Schedule.self, from: data), schedule)
    }

    func testStoreAndActivityNamesAreStable() {
        // Extensions and app must agree on these raw values across processes.
        XCTAssertEqual(ManagedSettingsStore.Name.focus.rawValue, "focus")
        XCTAssertEqual(DeviceActivityName.dailyFocus.rawValue, "dailyFocus")
    }

    func testAppGroupIDMatchesEntitlements() throws {
        XCTAssertEqual(AppGroupStore.groupID, "group.com.nimat.focusguard")
    }
}
