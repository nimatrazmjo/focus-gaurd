import ManagedSettings
import XCTest

final class ShieldActionPolicyTests: XCTestCase {
    func testCloseButtonClosesTheShieldedApp() {
        XCTAssertEqual(ShieldActionPolicy.response(for: .primaryButtonPressed), .close)
    }

    func testSecondaryNeverUnlocksOrCloses() {
        XCTAssertEqual(ShieldActionPolicy.response(for: .secondaryButtonPressed), .none)
    }

    func testSubmenuItemsKeepShield() throws {
        guard #available(iOS 26.4, *) else { throw XCTSkip("submenu actions need iOS 26.4") }
        for action in [ShieldAction.firstSecondarySubmenuItemPressed, .secondSecondarySubmenuItemPressed,
                       .thirdSecondarySubmenuItemPressed] {
            XCTAssertEqual(ShieldActionPolicy.response(for: action), .none)
        }
    }
}
