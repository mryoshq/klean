//
//  Constants.swift
//  Klean
//

import Foundation

enum Constants {
    /// The version string in the app's bundle.
    static let versionString = Bundle.main.versionString ?? "1.0.0"

    /// The build string in the app's bundle.
    static let buildString = Bundle.main.buildString ?? "1"

    /// The user-readable copyright string in the app's bundle.
    static let copyrightString = Bundle.main.copyrightString ?? "© 2023–2026 Jordan Baird & Klean Contributors (GPL-3.0)"

    /// The bundle identifier of the app.
    static let bundleIdentifier = Bundle.main.bundleIdentifier ?? "com.mryoshq.klean"

    /// The identifier for the settings window.
    static let settingsWindowID = "SettingsWindow"

    /// The identifier for the permissions window.
    static let permissionsWindowID = "PermissionsWindow"

    /// The title for the settings window.
    static let settingsWindowTitle = "Klean"

    /// The title for the permissions window.
    static let permissionsWindowTitle = "Permissions"
}
