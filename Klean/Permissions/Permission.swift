//
//  Permission.swift
//  Klean
//

import AXSwift
import Combine
import Cocoa
import ScreenCaptureKit

// MARK: - Permission

/// Encapsulates checking, requesting, resetting, and guiding macOS privacy permissions.
@MainActor
class Permission: ObservableObject, Identifiable {
    /// Whether macOS currently reports this permission as granted.
    @Published private(set) var hasPermission = false

    /// Whether the user has triggered the permission request in this session.
    @Published private(set) var hasRequested = false

    /// Whether a stale TCC entry reset is currently running.
    @Published private(set) var isResetting = false

    let stepNumber: Int
    let title: String
    let subtitle: String
    let symbolName: String
    let tccServiceName: String
    let details: [String]
    let isRequired: Bool
    let requiresRelaunchHint: Bool

    private let settingsURL: URL?
    private let check: () -> Bool
    private let requestHandler: (@escaping () -> Void) -> Void

    private var timerCancellable: AnyCancellable?
    private var hasPermissionCancellable: AnyCancellable?

    init(
        stepNumber: Int,
        title: String,
        subtitle: String,
        symbolName: String,
        tccServiceName: String,
        details: [String],
        isRequired: Bool,
        requiresRelaunchHint: Bool = false,
        settingsURL: URL?,
        check: @escaping () -> Bool,
        request: @escaping (@escaping () -> Void) -> Void
    ) {
        self.stepNumber = stepNumber
        self.title = title
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.tccServiceName = tccServiceName
        self.details = details
        self.isRequired = isRequired
        self.requiresRelaunchHint = requiresRelaunchHint
        self.settingsURL = settingsURL
        self.check = check
        self.requestHandler = request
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

    /// Triggers the native macOS permission prompt. If Klean is already registered in
    /// System Settings and macOS silently suppresses the prompt, automatically falls
    /// back to opening the exact System Settings Privacy pane.
    func performRequest() {
        AppRelauncher.markOnboardingInProgress()
        if hasRequested {
            openSystemSettings()
            return
        }
        hasRequested = true
        requestHandler { [weak self] in
            Task { @MainActor [weak self] in
                guard let self, !self.hasPermission else { return }
                self.openSystemSettings()
            }
        }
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

    /// Clears a stale macOS TCC entry (e.g. from an older ad-hoc signature) and
    /// immediately triggers a clean grant prompt.
    func resetStaleEntryAndRequest() {
        guard !isResetting else { return }
        isResetting = true
        AppRelauncher.markOnboardingInProgress()
        let service = tccServiceName
        let bundleID = Constants.bundleIdentifier

        Task.detached(priority: .userInitiated) {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/tccutil")
            process.arguments = ["reset", service, bundleID]
            process.standardInput = FileHandle.nullDevice
            process.standardOutput = FileHandle.nullDevice
            process.standardError = FileHandle.nullDevice
            try? process.run()
            process.waitUntilExit()

            try? await Task.sleep(nanoseconds: 250_000_000)

            await MainActor.run { [weak self] in
                guard let self else { return }
                self.isResetting = false
                self.hasRequested = false
                self.refreshNow()
                if !self.hasPermission {
                    self.performRequest()
                }
            }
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
            tccServiceName: "Accessibility",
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
            request: { openSettingsFallback in
                let trusted = checkIsProcessTrusted(prompt: true)
                guard !trusted else { return }
                // If Klean is already listed in System Settings, macOS suppresses the
                // modal prompt and Klean remains active. Fall back to System Settings.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    if !checkIsProcessTrusted() && NSApp.isActive {
                        openSettingsFallback()
                    }
                }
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
            tccServiceName: "ScreenCapture",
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
            request: { openSettingsFallback in
                if #available(macOS 15.0, *) {
                    let startedAt = Date()
                    SCShareableContent.getWithCompletionHandler { _, error in
                        // When Klean is already in System Settings (denied or stale signature),
                        // macOS suppresses the native prompt and fails immediately (< 0.8s).
                        if error != nil && Date().timeIntervalSince(startedAt) < 0.8 {
                            openSettingsFallback()
                        }
                    }
                } else {
                    let granted = CGRequestScreenCaptureAccess()
                    if !granted {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                            if !ScreenCapture.checkPermissions() && NSApp.isActive {
                                openSettingsFallback()
                            }
                        }
                    }
                }
            }
        )
    }
}
