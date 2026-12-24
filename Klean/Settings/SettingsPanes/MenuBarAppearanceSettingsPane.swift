//
//  MenuBarAppearanceSettingsPane.swift
//  Klean
//

import SwiftUI

struct MenuBarAppearanceSettingsPane: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            KleanSettingsPaneHeader(
                "Appearance",
                subtitle: "Customize menu bar tinting, borders, shadows, and rounded or split shapes."
            )
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 4)

            MenuBarAppearanceEditor(location: .settings)
                .environmentObject(appState.appearanceManager)
        }
    }
}
