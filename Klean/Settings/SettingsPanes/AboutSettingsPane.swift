//
//  AboutSettingsPane.swift
//  Klean
//

import SwiftUI

struct AboutSettingsPane: View {
    @Environment(\.openURL) private var openURL

    private var repoURL: URL {
        URL(string: "https://github.com/mryoshq/klean")!
    }

    private var releasesURL: URL {
        repoURL.appendingPathComponent("releases")
    }

    private var issuesURL: URL {
        repoURL.appendingPathComponent("issues")
    }

    var body: some View {
        VStack(spacing: 18) {
            Spacer(minLength: 8)

            heroCard

            actionBar

            Spacer(minLength: 8)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private var heroCard: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(KleanTheme.accent.opacity(0.20))
                    .frame(width: 112, height: 112)
                    .blur(radius: 18)

                if let nsImage = NSImage(named: NSImage.applicationIconName) {
                    Image(nsImage: nsImage)
                        .resizable()
                        .interpolation(.high)
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 96, height: 96)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .shadow(color: .black.opacity(0.25), radius: 12, y: 4)
                }
            }

            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Text("Klean")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(.primary)

                    Text("v\(Constants.versionString)")
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundStyle(KleanTheme.accent)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(KleanTheme.accentSoft, in: Capsule())
                }

                Text("Hide clutter. Reveal on demand. Native macOS menu bar control.")
                    .font(.system(size: 13.5))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 10) {
                capabilityBadge("3-Tier Controls", symbol: "menubar.rectangle")
                capabilityBadge("Native Swift", symbol: "bolt.fill")
                capabilityBadge("Zero Telemetry", symbol: "lock.shield.fill")
            }

            Divider()
                .opacity(0.5)
                .padding(.horizontal, 12)

            Text(Constants.copyrightString)
                .font(.system(size: 11.5))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 34)
        .padding(.vertical, 30)
        .frame(maxWidth: 540)
        .background(KleanTheme.cardFill, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(KleanTheme.cardBorder, lineWidth: 0.75)
        )
    }

    @ViewBuilder
    private func capabilityBadge(_ label: String, symbol: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(KleanTheme.accent)
            Text(label)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.primary.opacity(0.045), in: Capsule())
    }

    @ViewBuilder
    private var actionBar: some View {
        HStack(spacing: 10) {
            Button {
                openURL(repoURL)
            } label: {
                Label("GitHub", systemImage: "chevron.left.forwardslash.chevron.right")
            }
            .buttonStyle(.bordered)

            Button {
                openURL(releasesURL)
            } label: {
                Label("Releases", systemImage: "shippingbox")
            }
            .buttonStyle(.bordered)

            Button {
                openURL(issuesURL)
            } label: {
                Label("Report Bug", systemImage: "ladybug")
            }
            .buttonStyle(.bordered)

            Spacer()

            Button {
                AppRelauncher.relaunch(reopenSettings: true)
            } label: {
                Label("Relaunch", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.bordered)

            Button(role: .destructive) {
                NSApp.terminate(nil)
            } label: {
                Text("Quit Klean")
            }
            .buttonStyle(.bordered)
        }
        .controlSize(.regular)
        .frame(maxWidth: 540)
    }
}
