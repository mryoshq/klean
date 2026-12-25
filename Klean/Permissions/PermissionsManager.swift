//
//  PermissionsManager.swift
//  Klean
//

import Combine
import Foundation

/// Manages the macOS privacy permissions required by Klean.
@MainActor
final class PermissionsManager: ObservableObject {
    enum PermissionsState: Equatable {
        case missingPermissions
        case hasAllPermissions
        case hasRequiredPermissions
    }

    @Published private(set) var permissionsState: PermissionsState = .missingPermissions

    let accessibilityPermission: AccessibilityPermission
    let screenRecordingPermission: ScreenRecordingPermission
    let allPermissions: [Permission]

    private(set) weak var appState: AppState?
    private var cancellables = Set<AnyCancellable>()

    var requiredPermissions: [Permission] {
        allPermissions.filter { $0.isRequired }
    }

    init(appState: AppState) {
        self.appState = appState
        self.accessibilityPermission = AccessibilityPermission()
        self.screenRecordingPermission = ScreenRecordingPermission()
        self.allPermissions = [
            accessibilityPermission,
            screenRecordingPermission,
        ]
        recomputeState()
        configureCancellables()
    }

    private func configureCancellables() {
        var c = Set<AnyCancellable>()

        Publishers.Merge(
            accessibilityPermission.$hasPermission.mapToVoid(),
            screenRecordingPermission.$hasPermission.mapToVoid()
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] in
            self?.recomputeState()
        }
        .store(in: &c)

        cancellables = c
    }

    func recomputeState() {
        let next: PermissionsState
        if allPermissions.allSatisfy({ $0.hasPermission }) {
            next = .hasAllPermissions
        } else if requiredPermissions.allSatisfy({ $0.hasPermission }) {
            next = .hasRequiredPermissions
        } else {
            next = .missingPermissions
        }
        if permissionsState != next {
            permissionsState = next
        }
    }

    func refreshAll() {
        for permission in allPermissions {
            permission.refreshNow()
        }
        recomputeState()
    }

    func startAllChecks() {
        for permission in allPermissions {
            permission.startCheckingIfNeeded()
        }
        recomputeState()
    }

    func stopAllChecks() {
        for permission in allPermissions {
            permission.stopCheck()
        }
    }
}
