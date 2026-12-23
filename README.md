# Klean

A lean, de-bloated macOS menu bar manager forked from [Ice](https://github.com/jordanbaird/Ice) — compiled natively via SwiftPM (no Xcode IDE required) with hardened macOS 15 event-move timeouts and zero background updater bloat.

## What Changed vs Upstream Ice

- **Removed unnecessary bloat**:
  - Stripped **Sparkle** (`Updates/`) auto-updater and background appcast checks.
  - Stripped **`UserNotifications/`** (only used for Sparkle update reminders).
  - Stripped legacy **Ice `0.8`–`0.11` `MigrationManager`** (418 lines of old UserDefaults migration code).
  - Replaced external **`LaunchAtLogin-Modern`** with native `SMAppService.mainApp`.
  - Removed donate/upstream links, `Acknowledgements.pdf`, and Xcode-only `.xcodeproj` / `.xcassets` dependencies.
- **Hardened macOS 15 Sequoia stability**:
  - Raised `MenuBarItemManager` synthetic event-tap and frame-change timeouts from `50ms` to `250ms` and replaced the busy-wait spin loop in `waitForFrameChange` with a `5ms` sleep to prevent `"Event operation timed out"` errors on macOS 15.
- **Pure SwiftPM build**:
  - Builds cleanly with Apple Command Line Tools (`swift build` + `scripts/build-app.sh`) — zero Xcode install needed.

## Features Kept

- Menu bar sections (`Visible`, `Hidden`, `Always-Hidden`) with click, hover, scroll, and auto-rehide triggers
- Drag-and-drop **Menu Bar Layout** editor
- **Klean Bar** floating drop-down panel below the menu bar
- **Menu Bar Appearance** tinting, borders, shadows, and shapes
- Global **Hotkeys**, **Menu Bar Item Search**, and **Item Spacing**

## Quick Start

Requires **macOS 14 (Sonoma)+** and Apple Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/mryoshq/klean.git
cd klean
./scripts/build-app.sh --install
open ~/Applications/Klean.app
```

## License

MIT License — retains original copyright attribution to Jordan Baird / [Ice](https://github.com/jordanbaird/Ice) in [LICENSE](LICENSE).
