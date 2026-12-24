<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/brand/klean-lockup-transparent-light-text.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/brand/klean-lockup-transparent-dark-text.png">
  <img alt="Klean" src="assets/brand/klean-lockup-dark.png" width="420">
</picture>

<h3>Hide clutter. Reveal on demand. Effortless control for your macOS menu bar.</h3>

<p>
  A lean, de-bloated macOS menu bar manager forked from <a href="https://github.com/jordanbaird/Ice">Ice</a> — built natively with SwiftPM (no Xcode IDE required), hardened for macOS 15 Sequoia, and free of background updater bloat.
</p>

<p>
  <a href="https://github.com/mryoshq/klean/releases/latest"><img alt="Release v1.0.2" src="https://img.shields.io/badge/Release-v1.0.2-0ea5e9?style=flat-square"></a>
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0f172a?style=flat-square&logo=apple&logoColor=white">
  <img alt="SwiftPM Native" src="https://img.shields.io/badge/Build-SwiftPM%20(No%20Xcode)-14b8a6?style=flat-square&logo=swift&logoColor=white">
  <img alt="macOS 15 Hardened" src="https://img.shields.io/badge/macOS%2015-Hardened-38bdf8?style=flat-square">
  <img alt="License MIT" src="https://img.shields.io/badge/License-MIT-22c55e?style=flat-square">
</p>

<p>
  <a href="#showcase">Showcase</a> &middot;
  <a href="#what-changed-vs-ice">What Changed</a> &middot;
  <a href="#quick-start">Quick Start</a> &middot;
  <a href="#release-packaging">Release Packaging</a> &middot;
  <a href="#permissions">Permissions</a>
</p>

</div>

---

## Showcase

<div align="center">
  <img alt="Klean collapsed and expanded menu bar, layout editor, and de-bloated core" src="assets/screenshots/klean-showcase.png" width="880">
</div>

<br>

<table>
  <tr>
    <td width="50%" valign="top">
      <strong>3-Tier Controls &amp; Floating Klean Bar</strong><br>
      <strong>Left-click</strong> <code>&lt;|</code> to collapse/expand icons to its left inline, <strong>hover</strong> over <code>&lt;|</code> to reveal the floating <strong>Klean Bar</strong> underneath, and <strong>right-click or double-click</strong> to open the Klean menu (all configurable in Settings).
    </td>
    <td width="50%" valign="top">
      <strong>Hardened for macOS 15 Sequoia</strong><br>
      Raised Ice's <code>50ms</code> event-tap and frame-change timeouts to <code>250ms</code>, added progressive retry backoff on synthetic moves, removed CPU busy-wait loops, and added auto re-indexing on wake and display hot-plug.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <strong>Appearance, Search &amp; Hotkeys</strong><br>
      Customize menu bar tinting, borders, shadows, split shapes, and item spacing; fuzzy-search and click any hidden menu bar item instantly via global hotkey.
    </td>
    <td width="50%" valign="top">
      <strong>Pure SwiftPM — Zero Xcode Needed</strong><br>
      Stripped <code>Ice.xcodeproj</code>, <code>.xcassets</code>, Sparkle, and external LaunchAtLogin packages. Builds cleanly in seconds using Apple Command Line Tools alone.
    </td>
  </tr>
</table>

---

## What Changed vs Ice

| Area | Upstream Ice | Klean |
| :--- | :--- | :--- |
| **Updater & Notifications** | Bundles Sparkle `.xcframework` + `UserNotifications` reminders | Removed completely (zero background appcast checks) |
| **Legacy Migrations** | 418-line `MigrationManager` for Ice `0.8`–`0.11` | Removed on clean `com.mryoshq.klean` bundle ID |
| **Launch at Login** | External `LaunchAtLogin-Modern` dependency | Native `SMAppService.mainApp` (~25 lines) |
| **macOS 15 Drag Stability** | Hardcoded `50ms` timeouts + busy-spin loops | `250ms` timeouts, `60ms * n` retry backoff, `5ms`/`10ms` sleeps, wake/display re-index |
| **Toolchain** | Requires full 12 GB Xcode (`xcodebuild` + `actool`) | Pure SwiftPM (`Package.swift` + `scripts/build-app.sh`) |
| **Branding** | Ice Cube icon + donate/funding links | Custom `Klean.icns` + collapsed/expanded Retina template glyphs |

---

## Quick Start

Requires **macOS 14 (Sonoma)+** (Apple Silicon).

### Install via Homebrew (Recommended)

```bash
brew install --cask mryoshq/tap/klean
```

*(If Homebrew prompts about third-party tap trust, run `brew trust mryoshq/tap` first. Because Klean is open-source and ad-hoc signed, if macOS Gatekeeper flags first launch, clear quarantine once with `xattr -dr com.apple.quarantine /Applications/Klean.app`.)*

You can also download `Klean-1.0.2-arm64.dmg` directly from [GitHub Releases](https://github.com/mryoshq/klean/releases/latest).

### Build From Source

Requires Apple Command Line Tools (`xcode-select --install`) — no Xcode IDE needed:

```bash
git clone https://github.com/mryoshq/klean.git
cd klean
./scripts/build-app.sh --install
open ~/Applications/Klean.app
```

If switching from Ice, quit Ice first so both managers do not compete for the menu bar:

```bash
pkill -x Ice || true
open /Applications/Klean.app
```

---

## Release Packaging

Build a signed `.app`, macOS `.dmg`, `.zip`, `SHA256SUMS.txt`, and ready-to-publish Homebrew Cask locally:

```bash
./scripts/release.sh 1.0.0
```

Outputs are written to `dist/release/`:
- `Klean-1.0.0-arm64.dmg`
- `Klean-1.0.0-arm64.zip`
- `SHA256SUMS.txt`
- `klean.rb` (Homebrew Cask template)

---

## Permissions

- **Accessibility** (required): Enables section toggling, layout reordering, and clicking hidden items.
- **Screen Recording** (optional): Enables item previews inside the Klean Bar, Layout Editor, and Search panel. Klean runs in limited mode without it and never transmits or stores screen data.

---

<details>
<summary><strong>Development &amp; Project Structure</strong></summary>

<br>

```text
klean/
├── Package.swift                  # Pure SwiftPM manifest (AXSwift, CompactSlider, Ifrit)
├── Ice/                           # Core Swift source modules + BrandResources
├── assets/
│   ├── brand/                     # Klean.icns, lockups, transparent marks, OG banner & SVGs
│   └── screenshots/               # Retina showcase renders
└── scripts/
    ├── build-app.sh               # Release build, dylib bundling, .app packaging & ad-hoc sign
    └── release.sh                 # DMG, ZIP, SHA256SUMS & Homebrew Cask generator
```

</details>

---

<div align="center">
  <img alt="Klean Mark" src="assets/brand/klean-mark-transparent-256px.png" width="32"><br>
  <sub>MIT License — forked from <a href="https://github.com/jordanbaird/Ice">Ice</a> by Jordan Baird. See <a href="LICENSE">LICENSE</a>.</sub>
</div>
