//
//  Permission.swift
//  Klean
//

import AXSwift
import Combine
import Cocoa
import ScreenCaptureKit

// MARK: - Permission

/// Encapsulates checking, requesting, and guiding macOS privacy permissions.
@MainActor
class Permission: ObservableObject, Identifiable {
    /// Whether macOS currently reports this permission as granted.
    @Published private(set) var hasPermission = false

    /// Whether the user has triggered the permission request in this session.
    @Published private(set) var hasRequested = false

    let stepNumber: Int
    let title: String
    let subtitle: String
    let symbolName: String
    let details: [String]
    let isRequired: Bool
    let requiresRelaunchHint: Bool

    private let settingsURL: URL?
    private let check: () -> Bool
    private let request: () -> Void

    private var timerCancellable: AnyCancellable?
    private var hasPermissionCancellable: AnyCancellable?

    init(
        stepNumber: Int,
        title: String,
        subtitle: String,
        symbolName: String,
        details: [String],
        isRequired: Bool,
        requiresRelaunchHint: Bool = false,
        settingsURL: URL?,
        check: @escaping () -> Bool,
        request: @escaping () -> Void
    ) {
        self.stepNumber = stepNumber
        self.title = title
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.details = details
        self.isRequired = isRequired
        self.requiresRelaunchHint = requiresRelaunchHint
        self.settingsURL = settingsURL
        self.check = check
        self.request = request
        self.hasPermission = check()
        configureCancellables()
    }

    private func configureCancellables() {
        let timer = Timer.publish(every: 0.5, on: .main, in: .default)
            .autoconnect()
            .map { _ in () }
        let appActive = NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
            .map { _ in () }
        timerCancellable = Publishers.Merge3(Just(()), timer, appActive)
            .sink { [weak self] _ in
                self?.refreshNow()
            }
    }

    func startCheckingIfNeeded() {
        if timerCancellable == nil {
            configureCancellables()
        } else {
            refreshNow()
        }
    }

    func refreshNow() {
        let granted = check()
        if hasPermission != granted {
            hasPermission = granted
        }
    }

    /// Triggers the native macOS permission prompt without immediately covering it
    /// with System Settings. On a repeat click, jumps directly to System Settings.
    func performRequest() {
        AppRelauncher.markOnboardingInProgress()
        if hasRequested {
            openSystemSettings()
            return
        }
        hasRequested = true
        request()
        refreshNow()
    }

    /// Opens the corresponding Privacy & Security pane directly in System Settings.
    func openSystemSettings() {
        AppRelauncher.markOnboardingInProgress()
        hasRequested = true
        if let settingsURL {
            NSWorkspace.shared.open(settingsURL)
        }
    }

    /// Asynchronously waits for the app to be granted this permission.
    func waitForPermission() async {
        startCheckingIfNeeded()
        guard !hasPermission else {
            return
        }
        return await withCheckedContinuation { continuation in
            hasPermissionCancellable = $hasPermission.sink { [weak self] granted in
                guard let self else {
                    continuation.resume()
                    return
                }
                if granted {
                    hasPermissionCancellable?.cancel()
                    hasPermissionCancellable = nil
                    continuation.resume()
                }
            }
        }
    }

    /// Stops running the polling check once onboarding is complete.
    func stopCheck() {
        timerCancellable?.cancel()
        timerCancellable = nil
        hasPermissionCancellable?.cancel()
        hasPermissionCancellable = nil
    }
}

// MARK: - AccessibilityPermission

final class AccessibilityPermission: Permission {
    init() {
        super.init(
            stepNumber: 1,
            title: "Accessibility",
            subtitle: "Required · Activates immediately without restart",
            symbolName: "accessibility",
            details: [
                "Inspect menu bar items and their positions.",
                "Hide, reveal, and arrange menu bar icons cleanly.",
            ],
            isRequired: true,
            requiresRelaunchHint: false,
            settingsURL: URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"),
            check: {
                checkIsProcessTrusted()
            },
            request: {
                checkIsProcessTrusted(prompt: true)
            }
        )
    }
}

// MARK: - ScreenRecordingPermission

final class ScreenRecordingPermission: Permission {
    init() {
        super.init(
            stepNumber: 2,
            title: "Screen Recording",
            subtitle: "Recommended for Klean Bar · Requires relaunch after enabling",
            symbolName: "rectangle.dashed.badge.record",
            details: [
                "Render live icon previews inside the floating Klean Bar.",
                "Support custom menu bar tint, border, and shape styling.",
            ],
            isRequired: false,
            requiresRelaunchHint: true,
            settingsURL: URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"),
            check: {
                ScreenCapture.checkPermissions()
            },
            request: {
                ScreenCapture.requestPermissions()
            }
        )
    }
}
