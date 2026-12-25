//
//  SettingsView.swift
//  Klean
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var navigationState: AppNavigationState

    private let sidebarWidth: CGFloat = 216

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            detailContainer
        }
        .navigationTitle("")
        .tint(KleanTheme.accent)
    }

    @ViewBuilder
    private var sidebar: some View {
        VStack(spacing: 0) {
            sidebarHeader
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 10)

            List(selection: $navigationState.settingsNavigationIdentifier) {
                ForEach(SettingsNavigationIdentifier.allCases, id: \.self) { identifier in
                    sidebarItem(for: identifier)
                        .tag(identifier)
                }
            }
            .listStyle(.sidebar)
            .scrollDisabled(true)

            Spacer(minLength: 8)

            sidebarFooter
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
        }
        .removeSidebarToggle()
        .navigationSplitViewColumnWidth(sidebarWidth)
    }

    @ViewBuilder
    private var sidebarHeader: some View {
        HStack(spacing: 10) {
            if let nsImage = NSImage(named: NSImage.applicationIconName) {
                Image(nsImage: nsImage)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 34, height: 34)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .shadow(color: .black.opacity(0.18), radius: 3, y: 1)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Klean")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.primary)

                HStack(spacing: 5) {
                    Circle()
                        .fill(KleanTheme.accent)
                        .frame(width: 6, height: 6)
                    Text("v\(Constants.versionString)")
                        .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var sidebarFooter: some View {
        let hasA11y = appState.permissionsManager.accessibilityPermission.hasPermission
        let hasScreen = appState.permissionsManager.screenRecordingPermission.hasPermission

        HStack(spacing: 6) {
            Button {
                if !(hasA11y && hasScreen) {
                    appState.bringPermissionsWindowToFront()
                }
            } label: {
                HStack(spacing: 5) {
                    Circle()
                        .fill(hasA11y ? KleanTheme.accent : Color.orange)
                        .frame(width: 6, height: 6)
                    Circle()
                        .fill(hasScreen ? KleanTheme.teal : Color.secondary.opacity(0.4))
                        .frame(width: 6, height: 6)
                    Text(hasA11y && hasScreen ? "Active" : (hasA11y ? "Limited" : "Setup"))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)
            .help(hasA11y && hasScreen
                ? "Accessibility & Screen Recording granted"
                : "Click to open Klean Permissions setup")

            Spacer()

            Button {
                AppRelauncher.relaunch(reopenSettings: true)
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 24, height: 24)
                    .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            }
            .buttonStyle(.plain)
            .help("Relaunch Klean")

            Button {
                NSApp.terminate(nil)
            } label: {
                Image(systemName: "power")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 24, height: 24)
                    .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            }
            .buttonStyle(.plain)
            .help("Quit Klean")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(KleanTheme.cardFill, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .strokeBorder(KleanTheme.cardBorder, lineWidth: 0.75)
        )
    }

    @ViewBuilder
    private var detailContainer: some View {
        VStack(spacing: 0) {
            LinearGradient(
                colors: [KleanTheme.accent.opacity(0.75), KleanTheme.teal.opacity(0.65), .clear],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(height: 2)

            detailView
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    @ViewBuilder
    private var detailView: some View {
        switch navigationState.settingsNavigationIdentifier {
        case .general:
            GeneralSettingsPane()
        case .menuBarLayout:
            MenuBarLayoutSettingsPane()
        case .menuBarAppearance:
            MenuBarAppearanceSettingsPane()
        case .hotkeys:
            HotkeysSettingsPane()
        case .advanced:
            AdvancedSettingsPane()
        case .about:
            AboutSettingsPane()
        }
    }

    @ViewBuilder
    private func sidebarItem(for identifier: SettingsNavigationIdentifier) -> some View {
        let isSelected = navigationState.settingsNavigationIdentifier == identifier

        HStack(spacing: 9) {
            Image(systemName: symbolName(for: identifier))
                .font(.system(size: 11.5, weight: .semibold))
                .foregroundStyle(isSelected ? .white : KleanTheme.accent)
                .frame(width: 22, height: 22)
                .background(
                    isSelected ? KleanTheme.accent : KleanTheme.accentSoft,
                    in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                )

            Text(identifier.localized)
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(.primary)
        }
        .padding(.vertical, 3)
    }

    private func symbolName(for identifier: SettingsNavigationIdentifier) -> String {
        switch identifier {
        case .general: "slider.horizontal.3"
        case .menuBarLayout: "rectangle.topthird.inset.filled"
        case .menuBarAppearance: "paintpalette"
        case .hotkeys: "command"
        case .advanced: "gearshape.2"
        case .about: "info.circle"
        }
    }
}
