//
//  MenuBarLayoutSettingsPane.swift
//  Klean
//

import SwiftUI

struct MenuBarLayoutSettingsPane: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        if !ScreenCapture.cachedCheckPermissions() {
            missingScreenRecordingPermission
        } else if appState.menuBarManager.isMenuBarHiddenBySystemUserDefaults {
            cannotArrange
        } else {
            IceForm(alignment: .leading, spacing: 18) {
                KleanSettingsPaneHeader(
                    "Layout",
                    subtitle: "Drag icons between your Visible bar, Collapsible strip, and floating Klean Bar."
                )

                tipBanner
                layoutBars
            }
        }
    }

    @ViewBuilder
    private var tipBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "command.square.fill")
                .font(.system(size: 15))
                .foregroundStyle(KleanTheme.accent)
            Text("You can also drag icons directly in the top menu bar while holding Command.")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(KleanTheme.accentSoft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(KleanTheme.accent.opacity(0.25), lineWidth: 0.75)
        )
    }

    @ViewBuilder
    private var layoutBars: some View {
        VStack(spacing: 20) {
            ForEach(MenuBarSection.Name.allCases, id: \.self) { section in
                layoutBar(for: section)
            }
        }
    }

    @ViewBuilder
    private var cannotArrange: some View {
        VStack(spacing: 10) {
            Image(systemName: "menubar.arrow.up.rectangle")
                .font(.system(size: 32))
                .foregroundStyle(.secondary)
            Text("Klean cannot arrange menu bar items in automatically hidden menu bars")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .padding(32)
    }

    @ViewBuilder
    private var missingScreenRecordingPermission: some View {
        VStack(spacing: 12) {
            Image(systemName: "rectangle.dashed.badge.record")
                .font(.system(size: 34))
                .foregroundStyle(KleanTheme.accent)
            Text("Layout editor requires Screen Recording permission")
                .font(.title3.weight(.semibold))
            Text("Enable Screen Recording in System Settings so Klean can preview individual menu bar icons.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)

            Button("Open Advanced Permissions") {
                appState.navigationState.settingsNavigationIdentifier = .advanced
            }
            .buttonStyle(.borderedProminent)
            .tint(KleanTheme.accent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .padding(32)
    }

    private func sectionSubtitle(for name: MenuBarSection.Name) -> String {
        switch name {
        case .visible:
            "Always visible to the right of Klean"
        case .hidden:
            if appState.settingsManager.generalSettingsManager.usesInlineLeftCollapse {
                "Collapsible strip left of Klean (toggled inline on left-click)"
            } else {
                "Hidden from the menu bar until revealed"
            }
        case .alwaysHidden:
            "Dedicated second bar (floating Klean Bar on hover)"
        }
    }

    private func sectionAccent(for name: MenuBarSection.Name) -> Color {
        switch name {
        case .visible: KleanTheme.accent
        case .hidden: KleanTheme.teal
        case .alwaysHidden: Color.blue.opacity(0.85)
        }
    }

    @ViewBuilder
    private func layoutBar(for section: MenuBarSection.Name) -> some View {
        if
            let section = appState.menuBarManager.section(withName: section),
            section.isEnabled
        {
            let count = appState.itemManager.itemCache.managedItems(for: section.name).count

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .center, spacing: 8) {
                    Circle()
                        .fill(sectionAccent(for: section.name))
                        .frame(width: 7, height: 7)

                    Text("\(section.name.displayString) Section")
                        .font(.system(size: 13.5, weight: .semibold))

                    Text(sectionSubtitle(for: section.name))
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    Spacer(minLength: 8)

                    Text("\(count) \(count == 1 ? "item" : "items")")
                        .font(.system(size: 10.5, weight: .medium).monospacedDigit())
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(KleanTheme.cardFill, in: Capsule())
                }
                .padding(.horizontal, 2)

                LayoutBar(section: section)
                    .environmentObject(appState.imageCache)
            }
        }
    }
}
