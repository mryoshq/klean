//
//  AppDelegate.swift
//  Klean
//

import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private weak var appState: AppState?

    // MARK: NSApplicationDelegate Methods

    func applicationWillFinishLaunching(_ notification: Notification) {
        guard let appState else {
            Logger.appDelegate.warning("Missing app state in applicationWillFinishLaunching")
            return
        }

        // Assign the delegate to the shared app state.
        appState.assignAppDelegate(self)

        // Allow the app to set the cursor in the background.
        appState.setsCursorInBackground = true
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let appState else {
            Logger.appDelegate.warning("Missing app state in applicationDidFinishLaunching")
            return
        }

        // Dismiss any restored windows cleanly before routing startup.
        appState.dismissSettingsWindow()
        appState.dismissPermissionsWindow()

        // Hide the main menu to make more space in the menu bar.
        if let mainMenu = NSApp.mainMenu {
            for item in mainMenu.items {
                item.isHidden = true
            }
        }

        let resumedFromOnboarding = AppRelauncher.consumeRecentOnboardingRelaunch()
        let reopenSettings = AppRelauncher.consumeReopenSettings()

        // Perform setup after a small delay so SwiftUI scenes finish attaching.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            guard !appState.isPreview else {
                return
            }
            appState.permissionsManager.refreshAll()

            switch appState.permissionsManager.permissionsState {
            case .hasAllPermissions:
                appState.performSetup()
                if resumedFromOnboarding || reopenSettings {
                    self.openSettingsWindow()
                }
            case .hasRequiredPermissions:
                if resumedFromOnboarding {
                    appState.activate(withPolicy: .regular)
                    appState.bringPermissionsWindowToFront()
                } else {
                    appState.performSetup()
                    if reopenSettings {
                        self.openSettingsWindow()
                    }
                }
            case .missingPermissions:
                appState.activate(withPolicy: .regular)
                appState.bringPermissionsWindowToFront()
            }
        }
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        // macOS 15 System Settings' "Quit & Reopen" button sends a Quit AppleEvent to
        // LSUIElement menu bar apps and fails to reopen them. When System Settings is
        // frontmost and terminates Klean, schedule a detached post-exit reopen cleanly.
        if !AppRelauncher.isRelaunching,
           NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.systempreferences" {
            let onboardingActive = (appState?.permissionsWindow?.isVisible == true)
                || (appState?.permissionsManager.permissionsState != .hasAllPermissions)
            AppRelauncher.schedulePostExitReopen(
                fromOnboarding: onboardingActive,
                reopenSettings: !onboardingActive
            )
        }
        return .terminateNow
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Deactivate and set the policy to accessory when all windows are closed.
        appState?.deactivate(withPolicy: .accessory)
        return false
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        guard let appState else { return true }
        appState.permissionsManager.refreshAll()
        if appState.permissionsManager.permissionsState == .missingPermissions {
            appState.activate(withPolicy: .regular)
            appState.bringPermissionsWindowToFront()
        } else {
            openSettingsWindow()
        }
        return true
    }

    // MARK: Other Methods

    /// Assigns the app state to the delegate.
    func assignAppState(_ appState: AppState) {
        guard self.appState == nil else {
            Logger.appDelegate.warning("Multiple attempts made to assign app state")
            return
        }
        self.appState = appState
    }

    /// Opens the settings window and activates the app reliably in front of other windows.
    @objc func openSettingsWindow() {
        guard let appState else {
            Logger.appDelegate.error("Failed to open settings window")
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            appState.activate(withPolicy: .regular)
            appState.openSettingsWindow()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                NSRunningApplication.current.activate(options: [.activateAllWindows])
                NSApp.activate()
                appState.settingsWindow?.orderFrontRegardless()
                appState.settingsWindow?.makeKeyAndOrderFront(nil)
            }
        }
    }

    /// Cleanly quits and relaunches Klean after this PID exits.
    @objc func relaunchApp() {
        AppRelauncher.relaunch()
    }
}

// MARK: - Logger
private extension Logger {
    static let appDelegate = Logger(category: "AppDelegate")
}
