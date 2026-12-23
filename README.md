# CarKeyboard

An on-screen keyboard for macOS, made for a touchscreen in a car. Tap the tab on the right edge of the screen and a full-screen keyboard slides up; tap keys to type into whatever app has focus.

The app in the bundle is called **Floating Keyboard**.

## What it does

- **Full-screen keys.** The keyboard covers the whole display, so the keys are big enough to hit with a finger. A strip at the top shows the last 80 characters you typed.
- **Does not take focus.** The app you are typing into stays active. The keyboard is set to float above other windows, including full-screen apps.
- **Two layers.** Letters, digits and Å Ä Ö on the first. Esc, F1–F8, symbols, arrows, Tab and ⇧ ⌃ ⌥ ⌘ on the second. A modifier stays on for the next key only.
- **Show and hide.** The tab on the right edge, the **Göm** button on the keyboard, or the ⌨ menu bar icon.
- **Hide the mouse pointer.** The 🖱 key hides the pointer, for touch-only use.
- **Starts at login.** The app asks macOS to add it as a login item each time it starts from the `.app` bundle.

Typed text is kept in memory for the preview strip only. Nothing is written to disk or sent anywhere.

## Requirements

- macOS 13 or later, Intel or Apple silicon
- Accessibility permission: System Settings → Privacy & Security → Accessibility. Without it macOS drops the key presses.

## Install

Download `FloatingKeyboard.zip` from [Releases](https://github.com/CodexVLSP/CarKeyboard/releases), unzip it and move the app to Applications.

The latest release (v1.4.2) is not signed with a Developer ID and not notarized, so macOS warns the first time you open the app. Building it yourself avoids that.

## Build

```bash
swift build -c release
bash scripts/bundle.sh        # makes .build/release/FloatingKeyboard.app
open .build/release/FloatingKeyboard.app
```

Xcode 15 or later (Swift 5.9). There are no dependencies outside macOS.

## Test

```bash
swift test
```

The tests check the two tables the keyboard is built from: every key that is drawn sends something, the key codes match Apple's names, and common punctuation can be typed. They do not post key events, so they need no permissions. Whether a key press reaches another app has to be tried by hand.

## Known limits

- **Symbols follow the US layout.** Å Ä Ö are sent as characters and are always right. All other keys send US key positions. With a Swedish input source selected in macOS the letters and digits still match, but Shift with a digit and the symbol keys can type a different character than the key shows.
- **One screen.** The tab sits on the screen that had focus when the app started, and the keyboard opens on the screen that has focus when you tap it.
- **The preview strip shows everything,** passwords included.
- F9–F12 are not on the keyboard.

## Layout of the code

| File | What it holds |
| --- | --- |
| `KeyLayout.swift` | The keys on each layer |
| `KeySimulator.swift` | Key codes, sticky modifiers, posting key events |
| `KeyboardView.swift` | The SwiftUI keyboard and the preview strip |
| `KeyboardPanel.swift`, `EdgeTabWindow.swift` | The two floating windows |
| `CursorManager.swift` | Hiding the mouse pointer |
| `AppDelegate.swift` | Start-up, menu bar icon, show and hide |

`.github/workflows/build.yml` builds a universal binary and publishes it as a release when a tag `v*` is pushed. The workflow is switched off on GitHub at the moment, so nothing is built until it is turned on again.
