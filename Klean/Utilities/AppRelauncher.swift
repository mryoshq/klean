//
//  AppRelauncher.swift
//  Klean
//

import AppKit
import Foundation

/// Reliably restarts Klean by waiting for the current process to fully exit
/// before launching a fresh instance of the app bundle.
@MainActor
enum AppRelauncher {
    private static let onboardingFlagKey = "klean_onboarding_relaunch_ts"
    private static let reopenSettingsFlagKey = "klean_reopen_settings_ts"
    private static let maxAgeSeconds: TimeInterval = 120

    private(set) static var isRelaunching = false

    static func markOnboardingInProgress() {
        UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: onboardingFlagKey)
    }

    static func clearOnboardingInProgress() {
        UserDefaults.standard.removeObject(forKey: onboardingFlagKey)
    }

    static func consumeRecentOnboardingRelaunch() -> Bool {
        let ts = UserDefaults.standard.double(forKey: onboardingFlagKey)
        UserDefaults.standard.removeObject(forKey: onboardingFlagKey)
        guard ts > 0 else { return false }
        return Date().timeIntervalSince1970 - ts <= maxAgeSeconds
    }

    static func consumeReopenSettings() -> Bool {
        let ts = UserDefaults.standard.double(forKey: reopenSettingsFlagKey)
        UserDefaults.standard.removeObject(forKey: reopenSettingsFlagKey)
        guard ts > 0 else { return false }
        return Date().timeIntervalSince1970 - ts <= maxAgeSeconds
    }

    /// Schedules a detached post-exit reopen without calling `NSApp.terminate`.
    /// Used when macOS System Settings' "Quit & Reopen" sends `kAEQuitApplication`
    /// to an `LSUIElement` app (which macOS 15 quits without reopening).
    static func schedulePostExitReopen(fromOnboarding: Bool = false, reopenSettings: Bool = false) {
        guard !isRelaunching else { return }
        isRelaunching = true

        if fromOnboarding {
            markOnboardingInProgress()
        } else {
            clearOnboardingInProgress()
        }
        if reopenSettings {
            UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: reopenSettingsFlagKey)
        } else {
            UserDefaults.standard.removeObject(forKey: reopenSettingsFlagKey)
        }
        UserDefaults.standard.synchronize()

        let pid = ProcessInfo.processInfo.processIdentifier
        let bundlePath = Bundle.main.bundleURL.path

        // Wait until this PID fully exits, then call `/usr/bin/open` (without `-n`)
        // so it launches cleanly on macOS 15 or simply activates if macOS already reopened it.
        let script = """
        pid="$1"
        app="$2"
        tries=0
        while /bin/kill -0 "$pid" 2>/dev/null && [ "$tries" -lt 100 ]; do
          /bin/sleep 0.1
          tries=$((tries + 1))
        done
        /bin/sleep 0.35
        /usr/bin/open "$app"
        """

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = ["-c", script, "klean-relaunch", "\(pid)", bundlePath]
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice

        try? process.run()
    }

    /// Terminates the running instance and relaunches the bundle cleanly once this PID exits.
    static func relaunch(fromOnboarding: Bool = false, reopenSettings: Bool = false) {
        schedulePostExitReopen(fromOnboarding: fromOnboarding, reopenSettings: reopenSettings)
        NSApp.terminate(nil)
    }
}
