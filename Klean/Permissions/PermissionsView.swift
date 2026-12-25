//
//  PermissionsView.swift
//  Klean
//

import SwiftUI

struct PermissionsView: View {
    @EnvironmentObject var permissionsManager: PermissionsManager

    private var grantedCount: Int {
        permissionsManager.allPermissions.filter { $0.hasPermission }.count
    }

    private var totalCount: Int {
        permissionsManager.allPermissions.count
    }

    private var canContinue: Bool {
        permissionsManager.permissionsState != .missingPermissions
    }

    private var hasAll: Bool {
        permissionsManager.permissionsState == .hasAllPermissions
    }

    private var showRelaunchBanner: Bool {
        !permissionsManager.screenRecordingPermission.hasPermission && (
            permissionsManager.screenRecordingPermission.hasRequested
            || permissionsManager.accessibilityPermission.hasPermission
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(
                colors: [KleanTheme.accent.opacity(0.85), KleanTheme.teal.opacity(0.75), .clear],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(height: 2.5)

            VStack(alignment: .leading, spacing: 14) {
                headerView
                permissionsList
                if showRelaunchBanner {
                    relaunchHintBanner
                }
                footerView
            }
            .padding(20)
        }
        .frame(width: 492)
        .fixedSize(horizontal: true, vertical: true)
        .tint(KleanTheme.accent)
        .onAppear {
            permissionsManager.startAllChecks()
        }
        .readWindow { window in
            guard let window else { return }
            window.isMovableByWindowBackground = true
            window.center()
        }
    }

    @ViewBuilder
    private var headerView: some View {
        HStack(spacing: 12) {
            if let nsImage = NSImage(named: NSImage.applicationIconName) {
                Image(nsImage: nsImage)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 50, height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: .black.opacity(0.22), radius: 5, y: 2)
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text("Klean Setup")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.primary)

                    progressPill
                }

                Text("Grant macOS menu bar permissions once. 100% local — zero data leaves your Mac.")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var progressPill: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(hasAll ? KleanTheme.accent : (canContinue ? KleanTheme.teal : Color.orange))
                .frame(width: 6, height: 6)
            Text(hasAll ? "All Set" : "\(grantedCount) of \(totalCount) Ready")
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(hasAll ? KleanTheme.accent : .secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(
            hasAll ? KleanTheme.accentSoft : Color.primary.opacity(0.06),
            in: Capsule()
        )
    }

    @ViewBuilder
    private var permissionsList: some View {
        VStack(spacing: 10) {
            ForEach(permissionsManager.allPermissions) { permission in
                PermissionStepCard(permission: permission)
            }
        }
    }

    @ViewBuilder
    private var relaunchHintBanner: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                .font(.system(size: 15))
                .foregroundStyle(KleanTheme.teal)

            Text("Already toggled Screen Recording ON in System Settings? macOS requires a quick relaunch to activate it.")
                .font(.system(size: 11.5))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 4)

            Button("Relaunch") {
                AppRelauncher.relaunch(fromOnboarding: true)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(KleanTheme.teal.opacity(0.09), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(KleanTheme.teal.opacity(0.24), lineWidth: 0.75)
        )
    }

    @ViewBuilder
    private var footerView: some View {
        HStack(spacing: 8) {
            Button("Quit") {
                AppRelauncher.clearOnboardingInProgress()
                NSApp.terminate(nil)
            }
            .buttonStyle(.bordered)

            Button {
                AppRelauncher.relaunch(fromOnboarding: true)
            } label: {
                Label("Relaunch", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.bordered)
            .help("Cleanly quit and restart Klean to apply newly toggled macOS permissions")

            Spacer(minLength: 8)

            if hasAll {
                Button {
                    finishOnboarding()
                } label: {
                    Text("Start Klean")
                        .fontWeight(.semibold)
                        .padding(.horizontal, 8)
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            } else {
                Button {
                    finishOnboarding()
                } label: {
                    Text(canContinue ? "Continue in Limited Mode" : "Start Klean")
                        .padding(.horizontal, 4)
                }
                .buttonStyle(.bordered)
                .disabled(!canContinue)
            }
        }
        .controlSize(.regular)
        .padding(.top, 2)
    }

    private func finishOnboarding() {
        guard let appState = permissionsManager.appState else { return }
        AppRelauncher.clearOnboardingInProgress()
        appState.performSetup()
        appState.dismissPermissionsWindow()
        appState.permissionsWindow?.close()
        appState.appDelegate?.openSettingsWindow()
    }
}

private struct PermissionStepCard: View {
    @EnvironmentObject var permissionsManager: PermissionsManager
    @ObservedObject var permission: Permission

    private var statusColor: Color {
        if permission.hasPermission {
            return KleanTheme.accent
        }
        return permission.isRequired ? Color.orange : KleanTheme.teal
    }

    private var statusText: String {
        if permission.hasPermission {
            return "Granted"
        }
        return permission.isRequired ? "Required" : "Recommended"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 10) {
                stepBadge

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 7) {
                        Text(permission.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.primary)

                        Text(statusText)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(statusColor)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(statusColor.opacity(0.14), in: Capsule())
                    }

                    Text(permission.subtitle)
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 6)

                actionControls
            }

            VStack(alignment: .leading, spacing: 3) {
                ForEach(permission.details, id: \.self) { detail in
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Circle()
                            .fill(Color.secondary.opacity(0.55))
                            .frame(width: 4, height: 4)
                        Text(detail)
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.leading, 38)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(KleanTheme.cardFill, in: RoundedRectangle(cornerRadius: KleanTheme.cardCornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: KleanTheme.cardCornerRadius, style: .continuous)
                .strokeBorder(
                    permission.hasPermission ? KleanTheme.accent.opacity(0.35) : KleanTheme.cardBorder,
                    lineWidth: permission.hasPermission ? 1 : 0.75
                )
        )
    }

    @ViewBuilder
    private var stepBadge: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(permission.hasPermission ? KleanTheme.accentSoft : Color.primary.opacity(0.06))
                .frame(width: 28, height: 28)

            if permission.hasPermission {
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(KleanTheme.accent)
            } else {
                Text("\(permission.stepNumber)")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
            }
        }
    }

    @ViewBuilder
    private var actionControls: some View {
        if permission.hasPermission {
            Label("Ready", systemImage: "checkmark.circle.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(KleanTheme.accent)
        } else {
            HStack(spacing: 6) {
                if permission.hasRequested {
                    Button(permission.isResetting ? "Resetting…" : "Reset Entry") {
                        permission.resetStaleEntryAndRequest()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(permission.isResetting)
                    .help("Clears a stale macOS Settings entry from an older version and re-prompts cleanly")

                    Button("Open Settings") {
                        permission.openSystemSettings()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                } else {
                    Button("Grant") {
                        triggerGrant()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
            }
        }
    }

    private func triggerGrant() {
        permission.performRequest()
        Task {
            await permission.waitForPermission()
            guard let appState = permissionsManager.appState else { return }
            appState.activate(withPolicy: .regular)
            appState.bringPermissionsWindowToFront()
        }
    }
}
