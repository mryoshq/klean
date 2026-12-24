//
//  KleanSettingsTheme.swift
//  Klean
//

import SwiftUI

enum KleanTheme {
    /// Signature Klean green (`#1A7F37`).
    static let accent = Color(red: 0x1A / 255.0, green: 0x7F / 255.0, blue: 0x37 / 255.0)
    static let accentSoft = Color(red: 0x1A / 255.0, green: 0x7F / 255.0, blue: 0x37 / 255.0).opacity(0.14)
    static let teal = Color(red: 0.08, green: 0.72, blue: 0.65)
    static let cardFill = Color.primary.opacity(0.035)
    static let cardBorder = Color.primary.opacity(0.085)
    static let cardCornerRadius: CGFloat = 12
}

struct KleanSettingsPaneHeader<Accessory: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let accessory: Accessory

    init(
        _ title: String,
        subtitle: String,
        @ViewBuilder accessory: () -> Accessory
    ) {
        self.title = title
        self.subtitle = subtitle
        self.accessory = accessory()
    }

    init(_ title: String, subtitle: String) where Accessory == EmptyView {
        self.title = title
        self.subtitle = subtitle
        self.accessory = EmptyView()
    }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            accessory
        }
        .padding(.bottom, 4)
    }
}
