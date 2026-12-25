# Security & Privacy Policy

## Privacy Guarantee

- **Zero network activity**: Klean makes zero outbound network requests and includes no analytics, crash reporters, or auto-updater endpoints.
- **Local-only macOS permissions**:
  - **Accessibility** is used strictly to inspect and rearrange macOS menu bar items locally.
  - **Screen Recording** (optional) is used strictly in memory to render live menu bar icon previews inside the Klean Bar, Layout Editor, and Search panel. No frames or images are ever saved to disk or transmitted.

## Code Signing

- Public GitHub Releases and Homebrew Cask downloads are ad-hoc signed (`codesign --sign -`).
- Local source builds can optionally use a persistent self-signed Login Keychain certificate (`./scripts/setup-local-signing.sh`) so macOS retains TCC permissions across local upgrades without sharing any private keys.

## Reporting a Vulnerability

Please open a private security advisory on GitHub at https://github.com/mryoshq/klean/security/advisories/new or file an issue without exposing sensitive local data.
