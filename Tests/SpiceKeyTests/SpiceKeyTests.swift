@testable import SpiceKey
import XCTest

final class SpiceKeyTests: XCTestCase {
    func testKeyCombination() {
        let spiceKey = SpiceKey(KeyCombination(.a, .cmd))
        XCTAssertNotNil(spiceKey.keyCombination)
        XCTAssertNil(spiceKey.modifierFlags)
    }

    func testBothSide() {
        let spiceKey = SpiceKey(ModifierFlag.control)
        XCTAssertNil(spiceKey.keyCombination)
        XCTAssertNotNil(spiceKey.modifierFlags)
    }

    func testLongPress() throws {
        let spiceKey = try XCTUnwrap(SpiceKey(ModifierFlags.ctrlOptCmd, interval: 0.5))
        XCTAssertNil(spiceKey.keyCombination)
        XCTAssertNotNil(spiceKey.modifierFlags)
    }

    func testLongPressHandlerIsNotCalledWhenReleasedEarly() async throws {
        let longPressed = expectation(description: "long pressed")
        longPressed.isInverted = true
        let spiceKey = try XCTUnwrap(SpiceKey(ModifierFlags.cmd, interval: 0.5, modifierKeysLongPressHandler: {
            longPressed.fulfill()
        }))
        spiceKey.register()
        defer { spiceKey.unregister() }

        try sendFlagsChanged(.command)
        try await Task.sleep(for: .seconds(0.1))
        try sendFlagsChanged([])

        await fulfillment(of: [longPressed], timeout: 0.8)
    }

    func testLongPressHandlerIsCalledWhenHeld() async throws {
        let longPressed = expectation(description: "long pressed")
        let released = expectation(description: "released")
        let spiceKey = try XCTUnwrap(SpiceKey(ModifierFlags.cmd, interval: 0.5, modifierKeysLongPressHandler: {
            longPressed.fulfill()
        }, releaseKeyHandler: {
            released.fulfill()
        }))
        spiceKey.register()
        defer { spiceKey.unregister() }

        try sendFlagsChanged(.command)
        await fulfillment(of: [longPressed], timeout: 3.0)
        try sendFlagsChanged([])
        await fulfillment(of: [released], timeout: 3.0)
    }

    func testLoadImageResource() {
        let arrowImg = Bundle.module.image(forResource: "arrow")
        XCTAssertNotNil(arrowImg)

        let deleteImg = Bundle.module.image(forResource: "delete")
        XCTAssertNotNil(deleteImg)

        let deleteAltImg = Bundle.module.image(forResource: "delete_alt")
        XCTAssertNotNil(deleteAltImg)
    }

    private func sendFlagsChanged(_ modifierFlags: NSEvent.ModifierFlags) throws {
        let event = try XCTUnwrap(NSEvent.keyEvent(
            with: .flagsChanged,
            location: .zero,
            modifierFlags: modifierFlags,
            timestamp: .zero,
            windowNumber: .zero,
            context: nil,
            characters: "",
            charactersIgnoringModifiers: "",
            isARepeat: false,
            keyCode: 55
        ))
        SpiceKeyManager.shared.modFlagHandleEvent(event)
    }
}
