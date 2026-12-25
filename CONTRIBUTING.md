# Contributing to Klean

Contributions, macOS compatibility fixes, and UI polish improvements are welcome.

## Project Lineage & Licensing

Klean is an independent, streamlined fork of [Ice](https://github.com/jordanbaird/Ice) by Jordan Baird (branched from upstream commit `7e736a0`), licensed under the **GNU General Public License v3.0** ([LICENSE](LICENSE)).

- All contributions to Klean are licensed under **GPL-3.0**.
- Preserve existing upstream copyright notices and file headers when modifying files derived from Ice.
- If a fix applies cleanly to upstream Ice as well, consider contributing it upstream to `jordanbaird/Ice`.
- See [ACKNOWLEDGMENTS.md](ACKNOWLEDGMENTS.md) for the complete fork lineage and list of changes.

## Local Development

Requires macOS 14 (Sonoma)+ on Apple Silicon and Apple Command Line Tools (`xcode-select --install` — no full Xcode IDE required).

```bash
# Build release binary and package dist/Klean.app
./scripts/build-app.sh

# Optional (one-time, $0): create a local Login Keychain code signing cert
# so macOS retains Accessibility and Screen Recording grants across local rebuilds
./scripts/setup-local-signing.sh

# Build, sign with local cert if present, install to /Applications/Klean.app, and clean dist/
./scripts/build-app.sh --install-applications
open -a /Applications/Klean.app
```

## Engineering Guidelines

- **Pure SwiftPM**: Keep `Package.swift` buildable with `swift build` alone (no `.xcodeproj` requirement).
- **Minimal dependencies**: Avoid adding new third-party packages or background updater frameworks.
- **macOS 15+ event-tap safety**: Keep `CGEvent` / `AXUIElement` operations non-blocking with bounded timeouts and clean sleep/wake + display-change re-indexing.
- **Privacy & zero telemetry**: Never add outbound network requests, analytics, or personal data collection.
- **Clean PR hygiene**: Never commit personal paths, machine hostnames, certificates, or build artifacts (`dist/`, `.build/`).
