# CarKeyboard — Claude Context

## Project
Floating on-screen keyboard for macOS, designed for touchscreen car setups.
Provides a draggable, always-on-top soft keyboard so the CX101 touchscreen can input text without a physical keyboard.
Repo: CodexVLSP/CarKeyboard (public)

## Hardware / Environment
- macOS 13+ (Ventura or later)
- CX101 touchscreen display at 1280×800 (car dashboard setup)
- Swift Package executable — built and run via terminal or LaunchAgent

## Architecture
- `Sources/FloatingKeyboard/` — Swift Package executable (macOS 13+)
  - Links against `Cocoa` and `Carbon` frameworks
  - `NSPanel`-based floating window (always-on-top, non-activating)
  - Touch-friendly key sizing optimized for the 1280×800 display
- `scripts/` — helper scripts (build, install, etc.)
- `.github/` — GitHub Actions CI

## Current Status (last updated: 2026-12-23)
- Version 1.4.0 (9) in Info.plist; latest release tag v1.4.2 (2026-04-25), built by GitHub Actions, not signed or notarized
- Full-screen keyboard with preview strip, edge tab, menu bar icon, cursor toggle
- Starts at login by itself: `SMAppService.mainApp.register()` in `AppDelegate` (no LaunchAgent needed)
- Tests: `swift test` checks `KeyLayout` against `KeySimulator` (added 2026-12-23). They post no key events. Not compiled yet when written: run them on a Mac
- The GitHub workflow `Build & Release` is switched off (disabled_manually). Do not turn it on without asking
- This repo is public. Keep private notes, account names and links to private repos out of it

## Next Steps / Known Issues
- Symbol keys send US key positions; with a Swedish input source some type another character than shown
- `CursorManager` hides the pointer on every mouse event but only un-hides twice — check on the Mac that 🖱 brings it back
- Test key event injection works in all target apps (Safari, terminal)
- Adjust key layout and sizing for fat-finger touch use at 1280×800
- Consider an auto-hide trigger (e.g. hide when a text field loses focus)

## Key File Locations
- `Sources/FloatingKeyboard/` — all Swift source
- `Package.swift` — Swift Package definition
- `scripts/` — build/install helpers
