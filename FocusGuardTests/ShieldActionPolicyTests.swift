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

    func testNeverDefers() {
        // `.defer` would hand the decision back to the system; FocusGuard always decides.
        for raw in 0..<8 {
            guard let action = ShieldAction(rawValue: raw) else { continue }
            XCTAssertNotEqual(ShieldActionPolicy.response(for: action), .defer, "\(action)")
        }
    }
}
