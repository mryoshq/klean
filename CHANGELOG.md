# Changelog

All notable changes to **Klean** are documented in this file.

## [1.2.1] - 2026-12-25
### Fixed
- Intercepted macOS 15 System Settings' **Quit & Reopen** `Quit AppleEvent` for `LSUIElement` menu bar apps and scheduled a detached post-exit reopen so System Settings restarts Klean reliably.
- Automatically opens the exact System Settings Privacy pane when macOS suppresses the native grant dialog for an already-listed app, plus added a 1-click **Reset Entry** (`tccutil reset`) recovery action for stale signatures.
- Fixed window activation ordering so Klean's Setup and Settings windows open cleanly in front of System Settings.

## [1.2.0] - 2026-12-25
### Added
- Redesigned 2-step **Klean Setup** permissions sheet matching Klean's card theme (`#1A7F37` accent) with synchronous state checks and macOS 15 Screen Recording relaunch guidance.
- Reliable detached post-exit `AppRelauncher` wired across Permissions, Settings footer, About pane, and menu bar menus.
- Free persistent local Login Keychain code signing helper (`scripts/setup-local-signing.sh`) so local upgrades preserve macOS Accessibility & Screen Recording grants.

## [1.1.0] - 2026-12-24
### Changed
- Redesigned Klean Settings UI and removed all legacy user-facing upstream references.
- Applied `#1A7F37` green chevron accent and refined 3-tier menu bar gestures (left-click collapse, hover Klean Bar, right/double-click menu).

## [1.0.0] - 2026-12-23
### Added
- Initial pure-SwiftPM fork of [jordanbaird/Ice](https://github.com/jordanbaird/Ice) (GNU GPL-3.0) with Sparkle/updater/notification bloat removed, macOS 15 event-tap timeout hardening, Klean brand kit, and Homebrew Cask distribution.
