# Acknowledgments & Fork Lineage

## Upstream Project

**Klean** is a modified fork of **[Ice](https://github.com/jordanbaird/Ice)**, created and maintained by **Jordan Baird** and the Ice contributors, licensed under the **GNU General Public License v3.0** ([LICENSE](LICENSE)).

- **Upstream Repository**: https://github.com/jordanbaird/Ice
- **Fork Base Commit**: `7e736a0` (`2025-01-22`)
- **Fork Date**: `2026-12-23`

All credit for the original macOS menu bar management architecture, CoreGraphics/Accessibility bridging, section layout model, search panel, and appearance engine belongs to Jordan Baird and upstream Ice contributors.

## Summary of Modifications in Klean (`2026-12-23` – `2026-12-25`)

In accordance with GNU GPL-3.0 Section 5(a), Klean carries the following prominent changes relative to upstream Ice:

- **Pure SwiftPM Build Pipeline**: Migrated from Xcode project packaging to a standalone `Package.swift` buildable with Apple Command Line Tools alone (`scripts/build-app.sh`, `scripts/release.sh`, Homebrew Cask distribution).
- **Feature Trimming**: Removed Sparkle auto-updater, background update checks, legacy migration paths, and notification bloat.
- **macOS 15 Sequoia Hardening**: Tuned event-tap and frame-change timeouts, added progressive retry backoff on synthetic menu bar item moves, and added automatic re-indexing after wake and display hot-plug.
- **3-Tier Interaction Model**: Default left-click inline collapse/expand, hover floating Klean Bar underneath, and right-click/double-click menu with signature `#1A7F37` chevron indicator.
- **Redesigned UI & Permissions Flow**: Redesigned Settings window and 2-step Permissions setup sheet, detached post-exit Relaunch handling (including macOS 15 System Settings "Quit & Reopen" interception), 1-click stale TCC entry recovery, and optional local Login Keychain code signing (`scripts/setup-local-signing.sh`).

## Third-Party Packages

- **[AXSwift](https://github.com/tmandry/AXSwift)** (`0.3.2`) — MIT License
- **[CompactSlider](https://github.com/buh/CompactSlider)** (`1.1.6`) — MIT License
- **[Ifrit](https://github.com/ukushu/Ifrit)** (`2.0.3`) — MIT License
