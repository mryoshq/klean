//
//  LaunchAtLoginHelper.swift
//  Klean
//

import ServiceManagement
import SwiftUI

struct KleanLaunchAtLoginToggle: View {
    @State private var isEnabled: Bool = {
        guard Bundle.main.bundleURL.pathExtension == "app" else { return false }
        return SMAppService.mainApp.status == .enabled
    }()

    private var isSupported: Bool {
        Bundle.main.bundleURL.pathExtension == "app"
    }

    var body: some View {
        Toggle("Launch at Login", isOn: Binding(
            get: { isEnabled },
            set: { newValue in
                guard isSupported else { return }
                do {
                    if newValue {
                        try SMAppService.mainApp.register()
                    } else {
                        try SMAppService.mainApp.unregister()
                    }
                    isEnabled = SMAppService.mainApp.status == .enabled
                } catch {
                    Logger.launchAtLogin.error("Failed to update Launch at Login: \(error)")
                    isEnabled = SMAppService.mainApp.status == .enabled
                }
            }
        ))
        .disabled(!isSupported)
    }
}

private extension Logger {
    static let launchAtLogin = Logger(category: "LaunchAtLogin")
}
