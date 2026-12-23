import XCTest
@testable import FloatingKeyboard

/// The keyboard is two tables: what is drawn (KeyLayout) and what each key sends
/// (KeySimulator). These tests keep the two in step. They post no key events.
final class KeyLayoutTests: XCTestCase {

    private let layers: [(name: String, rows: [[KeyDef]])] = [
        ("basic", KeyLayout.basicRows),
        ("extended", KeyLayout.extendedRows),
    ]

    private let toggles: Set<String> = ["toggle_extended", "toggle_basic", "toggle_cursor"]

    private func keys(_ rows: [[KeyDef]]) -> [KeyDef] {
        return rows.flatMap { $0 }
    }

    /// A key that is drawn but mapped to nothing looks alive and types nothing.
    func testEveryKeyDoesSomething() {
        for layer in layers {
            for key in keys(layer.rows) {
                if key.isModifier {
                    XCTAssertNotNil(key.modifierFlag, "\(layer.name): modifier \(key.label) has no flag")
                } else if !toggles.contains(key.keyName) {
                    let hasCode = KeySimulator.virtualKeyCodes[key.keyName] != nil
                    let hasUnicode = KeySimulator.unicodeKeys[key.keyName] != nil
                    XCTAssertTrue(hasCode || hasUnicode,
                                  "\(layer.name): key \(key.label) (\(key.keyName)) types nothing")
                }
            }
        }
    }

    func testBasicLayerHasLettersDigitsAndSwedishLetters() {
        let labels = Set(keys(KeyLayout.basicRows).map { $0.label })
        for letter in "ABCDEFGHIJKLMNOPQRSTUVWXYZÅÄÖ" {
            XCTAssertTrue(labels.contains(String(letter)), "missing letter \(letter)")
        }
        for digit in "0123456789" {
            XCTAssertTrue(labels.contains(String(digit)), "missing digit \(digit)")
        }
    }

    /// Everything a web address or a sentence needs must be on some layer.
    func testCommonPunctuationCanBeTyped() {
        var reachable = Set<String>()
        for layer in layers {
            for key in keys(layer.rows) {
                reachable.insert(key.label)
                if let shifted = key.shiftLabel { reachable.insert(shifted) }
            }
        }
        for symbol in [".", ",", ":", ";", "/", "?", "!", "@", "-", "_", "=", "+", "&", "#", "%", "'", "\"", "(", ")"] {
            XCTAssertTrue(reachable.contains(symbol), "no key types \(symbol)")
        }
    }

    /// Every character key that has a key code is also on the keyboard.
    func testNoCharacterKeyIsLeftOffTheKeyboard() {
        let onKeyboard = Set(layers.flatMap { keys($0.rows) }.map { $0.keyName })
        let functionKeysNotShown: Set<String> = ["f9", "f10", "f11", "f12"]
        for name in KeySimulator.virtualKeyCodes.keys where !functionKeysNotShown.contains(name) {
            XCTAssertTrue(onKeyboard.contains(name), "\(name) has a key code but no key")
        }
    }

    /// SwiftUI tells keys apart by id. Two keys with the same id in a row draw wrong.
    func testKeyIdsAreUniqueWithinEachLayer() {
        for layer in layers {
            let ids = keys(layer.rows).map { $0.id }
            XCTAssertEqual(ids.count, Set(ids).count, "\(layer.name): two keys share an id")
        }
    }

    func testEachLayerCanSwitchToTheOtherAndHasSpaceAndReturn() {
        let basic = Set(keys(KeyLayout.basicRows).map { $0.keyName })
        let extended = Set(keys(KeyLayout.extendedRows).map { $0.keyName })
        XCTAssertTrue(basic.contains("toggle_extended"))
        XCTAssertTrue(extended.contains("toggle_basic"))
        for name in ["space", "return"] {
            XCTAssertTrue(basic.contains(name), "basic layer lacks \(name)")
            XCTAssertTrue(extended.contains(name), "extended layer lacks \(name)")
        }
        XCTAssertTrue(basic.contains("delete"))
    }

    func testEveryRowHasKeysWithRealWidth() {
        for layer in layers {
            for row in layer.rows {
                XCTAssertFalse(row.isEmpty, "\(layer.name): empty row")
                for key in row {
                    XCTAssertGreaterThan(key.width, 0, "\(layer.name): \(key.label) has no width")
                }
            }
        }
    }

    func testSwedishLettersAreSentAsCharacters() {
        XCTAssertEqual(KeySimulator.unicodeKeys["sv_aa"]?.normal, "å")
        XCTAssertEqual(KeySimulator.unicodeKeys["sv_aa"]?.shifted, "Å")
        XCTAssertEqual(KeySimulator.unicodeKeys["sv_ae"]?.normal, "ä")
        XCTAssertEqual(KeySimulator.unicodeKeys["sv_ae"]?.shifted, "Ä")
        XCTAssertEqual(KeySimulator.unicodeKeys["sv_oe"]?.normal, "ö")
        XCTAssertEqual(KeySimulator.unicodeKeys["sv_oe"]?.shifted, "Ö")
    }
}
