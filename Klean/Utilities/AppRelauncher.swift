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

    /// Terminates the running instance and relaunches the bundle cleanly once this PID exits.
    static func relaunch(fromOnboarding: Bool = false, reopenSettings: Bool = false) {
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

        let script = """
        pid="$1"
        app="$2"
        tries=0
        while /bin/kill -0 "$pid" 2>/dev/null && [ "$tries" -lt 100 ]; do
          /bin/sleep 0.1
          tries=$((tries + 1))
        done
        /bin/sleep 0.2
        /usr/bin/open -n "$app"
        """

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = ["-c", script, "klean-relaunch", "\(pid)", bundlePath]
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice

        do {
            try process.run()
        } catch {
            let config = NSWorkspace.OpenConfiguration()
            config.createsNewApplicationInstance = true
            NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: config)
        }

        NSApp.terminate(nil)
    }
}
