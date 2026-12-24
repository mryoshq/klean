//
//  SettingsWindow.swift
//  Klean
//

import SwiftUI

struct SettingsWindow: Scene {
    @ObservedObject var appState: AppState

    var body: some Scene {
        Window(Constants.settingsWindowTitle, id: Constants.settingsWindowID) {
            SettingsView()
                .readWindow { window in
                    guard let window else {
                        return
                    }
                    appState.assignSettingsWindow(window)
                }
                .frame(minWidth: 860, minHeight: 560)
        }
        .commandsRemoved()
        .windowResizability(.contentSize)
        .defaultSize(width: 920, height: 650)
        .environmentObject(appState)
        .environmentObject(appState.navigationState)
    }
}
