import XCTest
import Carbon.HIToolbox
import CoreGraphics
@testable import FloatingKeyboard

/// Key codes and the sticky modifiers. No key events are posted here:
/// that needs Accessibility permission and a screen to type into.
final class KeySimulatorTests: XCTestCase {

    /// The table in KeySimulator is typed by hand. Apple's own names catch a wrong digit.
    func testKeyCodesMatchApplesNames() {
        let apple: [String: Int] = [
            "a": kVK_ANSI_A, "b": kVK_ANSI_B, "c": kVK_ANSI_C, "d": kVK_ANSI_D,
            "e": kVK_ANSI_E, "f": kVK_ANSI_F, "g": kVK_ANSI_G, "h": kVK_ANSI_H,
            "i": kVK_ANSI_I, "j": kVK_ANSI_J, "k": kVK_ANSI_K, "l": kVK_ANSI_L,
            "m": kVK_ANSI_M, "n": kVK_ANSI_N, "o": kVK_ANSI_O, "p": kVK_ANSI_P,
            "q": kVK_ANSI_Q, "r": kVK_ANSI_R, "s": kVK_ANSI_S, "t": kVK_ANSI_T,
            "u": kVK_ANSI_U, "v": kVK_ANSI_V, "w": kVK_ANSI_W, "x": kVK_ANSI_X,
            "y": kVK_ANSI_Y, "z": kVK_ANSI_Z,
            "0": kVK_ANSI_0, "1": kVK_ANSI_1, "2": kVK_ANSI_2, "3": kVK_ANSI_3,
            "4": kVK_ANSI_4, "5": kVK_ANSI_5, "6": kVK_ANSI_6, "7": kVK_ANSI_7,
            "8": kVK_ANSI_8, "9": kVK_ANSI_9,
            "return": kVK_Return, "tab": kVK_Tab, "space": kVK_Space,
            "delete": kVK_Delete, "escape": kVK_Escape,
            "period": kVK_ANSI_Period, "comma": kVK_ANSI_Comma, "slash": kVK_ANSI_Slash,
            "semicolon": kVK_ANSI_Semicolon, "quote": kVK_ANSI_Quote,
            "minus": kVK_ANSI_Minus, "equal": kVK_ANSI_Equal,
            "leftbracket": kVK_ANSI_LeftBracket, "rightbracket": kVK_ANSI_RightBracket,
            "backslash": kVK_ANSI_Backslash, "grave": kVK_ANSI_Grave,
            "left": kVK_LeftArrow, "right": kVK_RightArrow,
            "down": kVK_DownArrow, "up": kVK_UpArrow,
            "f1": kVK_F1, "f2": kVK_F2, "f3": kVK_F3, "f4": kVK_F4,
            "f5": kVK_F5, "f6": kVK_F6, "f7": kVK_F7, "f8": kVK_F8,
            "f9": kVK_F9, "f10": kVK_F10, "f11": kVK_F11, "f12": kVK_F12,
        ]
        for (name, code) in apple {
            XCTAssertEqual(KeySimulator.virtualKeyCodes[name], CGKeyCode(code), "key code for \(name)")
        }
        XCTAssertEqual(Set(apple.keys), Set(KeySimulator.virtualKeyCodes.keys),
                       "the table has a key this test does not know, or the other way round")
    }

    func testNoTwoKeysShareAKeyCode() {
        let codes = Array(KeySimulator.virtualKeyCodes.values)
        XCTAssertEqual(codes.count, Set(codes).count)
    }

    func testModifierGoesOnThenOff() {
        let keyboard = KeySimulator()
        XCTAssertFalse(keyboard.isShiftActive)
        XCTAssertTrue(keyboard.toggleModifier(.maskShift))
        XCTAssertTrue(keyboard.isShiftActive)
        XCTAssertFalse(keyboard.toggleModifier(.maskShift))
        XCTAssertFalse(keyboard.isShiftActive)
    }

    func testModifiersDoNotAffectEachOther() {
        let keyboard = KeySimulator()
        _ = keyboard.toggleModifier(.maskCommand)
        _ = keyboard.toggleModifier(.maskAlternate)
        XCTAssertTrue(keyboard.isCommandActive)
        XCTAssertTrue(keyboard.isOptionActive)
        XCTAssertFalse(keyboard.isShiftActive)
        XCTAssertFalse(keyboard.isControlActive)
        _ = keyboard.toggleModifier(.maskCommand)
        XCTAssertFalse(keyboard.isCommandActive)
        XCTAssertTrue(keyboard.isOptionActive)
    }

    func testClearModifiersReleasesAll() {
        let keyboard = KeySimulator()
        _ = keyboard.toggleModifier(.maskShift)
        _ = keyboard.toggleModifier(.maskControl)
        keyboard.clearModifiers()
        XCTAssertFalse(keyboard.isShiftActive)
        XCTAssertFalse(keyboard.isControlActive)
    }

    /// A name with no mapping returns before any event is made, and must leave Shift as it was.
    func testUnknownKeyNameSendsNothingAndKeepsShift() {
        let keyboard = KeySimulator()
        _ = keyboard.toggleModifier(.maskShift)
        keyboard.postKey(named: "no_such_key")
        XCTAssertTrue(keyboard.isShiftActive)
    }
}
