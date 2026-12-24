//
//  SettingsNavigationIdentifier.swift
//  Klean
//

/// An identifier used for navigation in the settings interface.
enum SettingsNavigationIdentifier: String, NavigationIdentifier {
    case general = "General"
    case menuBarLayout = "Layout"
    case menuBarAppearance = "Appearance"
    case hotkeys = "Shortcuts"
    case advanced = "Advanced"
    case about = "About"
}
