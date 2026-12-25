<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/brand/klean-lockup-transparent-light-text.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/brand/klean-lockup-transparent-dark-text.png">
  <img alt="Klean" src="assets/brand/klean-lockup-dark.png" width="420">
</picture>

<h3>Hide clutter. Reveal on demand. Effortless control for your macOS menu bar.</h3>

<p>
  A lean, native macOS menu bar manager forked from <a href="https://github.com/jordanbaird/Ice"><strong>Ice</strong></a> by Jordan Baird — built in pure SwiftPM (no Xcode IDE required), hardened for macOS 15 Sequoia, and free of background updater bloat.
</p>

<p>
  <a href="https://github.com/mryoshq/klean/releases/latest"><img alt="Release v1.2.1" src="https://img.shields.io/badge/Release-v1.2.1-1A7F37?style=flat-square"></a>
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-0f172a?style=flat-square&logo=apple&logoColor=white">
  <img alt="SwiftPM Native" src="https://img.shields.io/badge/Build-SwiftPM%20(No%20Xcode)-14b8a6?style=flat-square&logo=swift&logoColor=white">
  <img alt="macOS 15 Hardened" src="https://img.shields.io/badge/macOS%2015-Hardened-38bdf8?style=flat-square">
  <a href="LICENSE"><img alt="License GPL-3.0" src="https://img.shields.io/badge/License-GPL--3.0-22c55e?style=flat-square"></a>
</p>

<p>
  <a href="#showcase">Showcase</a> &middot;
  <a href="#controls--architecture">Controls</a> &middot;
  <a href="#quick-start">Quick Start</a> &middot;
  <a href="#release-packaging">Release Packaging</a> &middot;
  <a href="#permissions">Permissions</a>
</p>

</div>

---

## Showcase

<div align="center">
  <img alt="Klean collapsed and expanded menu bar, layout editor, and native core" src="assets/screenshots/klean-showcase.png" width="880">
</div>

<br>

<table>
  <tr>
    <td width="50%" valign="top">
      <strong>3-Tier Controls &amp; Floating Klean Bar</strong><br>
      <strong>Left-click</strong> <code>&lt;|</code> to collapse or expand icons to its left inline, <strong>hover</strong> over <code>&lt;|</code> to reveal the floating <strong>Klean Bar</strong> underneath, and <strong>right-click or double-click</strong> to open the Klean menu (all configurable in Settings).
    </td>
    <td width="50%" valign="top">
      <strong>Hardened for macOS 15 Sequoia</strong><br>
      Tuned <code>250ms</code> event-tap and frame-change timeouts, progressive retry backoff on synthetic moves, zero CPU busy-wait loops, and automatic re-indexing on wake and display hot-plug.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <strong>Appearance, Search &amp; Shortcuts</strong><br>
      Customize menu bar tinting, borders, shadows, split shapes, and item spacing; fuzzy-search and click any hidden menu bar item instantly via global shortcut.
    </td>
    <td width="50%" valign="top">
      <strong>Pure SwiftPM — Zero Bloat</strong><br>
      No background updater frameworks, no notification spam, and native <code>SMAppService</code> launch-at-login. Builds in seconds using Apple Command Line Tools alone.
    </td>
  </tr>
</table>

---

## Controls & Architecture

| Gesture on `<|` / `|>` | Default Action | Customizable |
| :--- | :--- | :--- |
| **Left-click** | Hide / show icons immediately to the left of `<|` inline in the top bar | Settings -> General |
| **Hover** | Open the floating **Klean Bar** (second bar below) and auto-close on exit | Settings -> General |
| **Right-click / Double-click** | Open the Klean menu (**Settings**, **Search**, **Quit**) | Settings -> General |
| **Command + drag** | Rearrange menu bar icons across Visible, Collapsible, and Second Bar sections | Menu Bar / Layout pane |

---

## Quick Start

Requires **macOS 14 (Sonoma)+** (Apple Silicon).

### Install via Homebrew (Recommended)

```bash
brew install --cask mryoshq/tap/klean
```

*(If Homebrew prompts about third-party tap trust, run `brew trust mryoshq/tap` first. Because Klean is open-source and ad-hoc signed, if macOS Gatekeeper flags first launch, clear quarantine once with `xattr -dr com.apple.quarantine /Applications/Klean.app`.)*

You can also download `Klean-1.2.1-arm64.dmg` directly from [GitHub Releases](https://github.com/mryoshq/klean/releases/latest).

### Build From Source

Requires Apple Command Line Tools (`xcode-select --install`) — no Xcode IDE needed:

```bash
git clone https://github.com/mryoshq/klean.git
cd klean
./scripts/build-app.sh --install
open ~/Applications/Klean.app
```

---

## Release Packaging

Build a signed `.app`, macOS `.dmg`, `.zip`, `SHA256SUMS.txt`, and Homebrew Cask locally:

```bash
./scripts/release.sh 1.2.1
```

Outputs are written to `dist/release/`:
- `Klean-1.2.1-arm64.dmg`
- `Klean-1.2.1-arm64.zip`
- `SHA256SUMS.txt`
- `klean.rb`

---

## Permissions

- **Accessibility** (required): Enables section toggling, layout reordering, and clicking hidden items.
- **Screen Recording** (optional): Enables item previews inside the Klean Bar, Layout Editor, and Search panel. Klean runs in limited mode without it and never transmits or stores screen data.
- **Preserving permissions across local upgrades (`$0`)**: Run `./scripts/setup-local-signing.sh` once to create a persistent `"Klean Local Signing"` certificate in your macOS Login Keychain. Future `./scripts/build-app.sh --install-applications` builds automatically sign with it so macOS keeps your Accessibility & Screen Recording grants across upgrades.

---

<details>
<summary><strong>Development &amp; Project Structure</strong></summary>

<br>

```text
klean/
├── Package.swift                  # Pure SwiftPM manifest (AXSwift, CompactSlider, Ifrit)
├── Klean/                         # Core Swift source modules + BrandResources
├── assets/
│   ├── brand/                     # Klean.icns, lockups, transparent marks, OG banner & SVGs
│   └── screenshots/               # Retina showcase renders
└── scripts/
    ├── build-app.sh               # Release build, dylib bundling, .app packaging & signing
    ├── release.sh                 # DMG, ZIP, SHA256SUMS & Homebrew Cask generator
    └── setup-local-signing.sh     # One-time $0 local Login Keychain code signing cert setup
```

</details>

---

## Attribution, Contributing & License

- **Upstream Origin**: Klean is an independent fork of [Ice](https://github.com/jordanbaird/Ice) by **Jordan Baird** (forked from commit `7e736a0`). See [ACKNOWLEDGMENTS.md](ACKNOWLEDGMENTS.md) for the complete fork lineage, list of modifications, and third-party package credits.
- **Contributing**: See [CONTRIBUTING.md](CONTRIBUTING.md) and [CHANGELOG.md](CHANGELOG.md) for local SwiftPM build guidelines and release history.
- **Security & Privacy**: See [SECURITY.md](SECURITY.md).
- **License**: Released under the [GNU General Public License v3.0](LICENSE) in compliance with upstream Ice.

---

<div align="center">
  <img alt="Klean Mark" src="assets/brand/klean-mark-transparent-256px.png" width="32"><br>
  <sub>Forked from <a href="https://github.com/jordanbaird/Ice">Ice</a> &middot; Released under the <a href="LICENSE">GNU GPL-3.0 License</a>.</sub>
</div>
