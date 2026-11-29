import AppKit
import XCTest
@testable import FloatTabs

@MainActor
final class SettingsInformationArchitectureTests: XCTestCase {
    func testWindowPresetPickerUsesSharedListAndKeepsFixedSnapshot() throws {
        let suite = "FloatTabsTests.SettingsPresets.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = AppPreferencesStore(defaults: defaults)
        let settings = GlobalSettingsController(preferencesStore: store)
        let page = settings.makeSettingsPage(for: .general)
        page.loadViewIfNeeded()
        let picker = try XCTUnwrap(descendantViews(of: page.view).compactMap { $0 as? NSPopUpButton }.first {
            $0.itemArray.contains(where: { $0.representedObject as? String == WindowSizePreset.factory[0].id })
        })
        XCTAssertEqual(picker.itemTitles, WindowSizePreset.factory.map(\.displayName))
        let fraction = ViewportFraction(width: 0.65, height: 0.8)
        XCTAssertTrue(store.saveWindowPreset(name: "Coding", fraction: fraction))
        let coding = try XCTUnwrap(store.windowSizePresets.last)
        XCTAssertTrue(picker.itemTitles.contains("Coding"))
        store.windowSizeMode = .fixed
        let item = try XCTUnwrap(picker.itemArray.first(where: { $0.representedObject as? String == coding.id }))
        picker.select(item)
        XCTAssertTrue(NSApp.sendAction(try XCTUnwrap(picker.action), to: picker.target, from: picker))
        XCTAssertNil(store.fixedWindowPresetID, "Selecting a management target must not apply a size")
        XCTAssertNil(store.fixedViewportFraction)
        let apply = try XCTUnwrap(descendantViews(of: page.view).compactMap { $0 as? NSButton }.first {
            $0.title == "Apply"
        })
        XCTAssertTrue(NSApp.sendAction(try XCTUnwrap(apply.action), to: apply.target, from: apply))
        XCTAssertEqual(store.fixedWindowPresetID, coding.id)
        XCTAssertEqual(store.fixedViewportFraction, fraction)
        let portrait = try XCTUnwrap(picker.itemArray.first(where: { $0.representedObject as? String == WindowSizePreset.factory[0].id }))
        picker.select(portrait)
        XCTAssertTrue(NSApp.sendAction(try XCTUnwrap(picker.action), to: picker.target, from: picker))
        XCTAssertTrue(store.renameWindowPreset(id: WindowSizePreset.factory[0].id, name: "Reading"))
        XCTAssertEqual(picker.selectedItem?.representedObject as? String, WindowSizePreset.factory[0].id)
        XCTAssertTrue(store.deleteWindowPreset(id: WindowSizePreset.factory[0].id))
        XCTAssertEqual(store.fixedWindowPresetID, coding.id)
        XCTAssertEqual(store.fixedViewportFraction, fraction)
        XCTAssertTrue(store.deleteWindowPreset(id: coding.id))
        XCTAssertEqual(store.fixedViewportFraction, fraction)
        XCTAssertFalse(picker.itemTitles.contains("Coding"))
    }

    func testSaveWindowPresetSheetCreatesReplacesAndCancels() throws {
        let suite = "FloatTabsTests.PresetSheet.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = AppPreferencesStore(defaults: defaults)
        let first = ViewportFraction(width: 0.51, height: 0.72)
        let second = ViewportFraction(width: 0.65, height: 0.81)
        let host = NSWindow(contentRect: NSRect(x: 100, y: 100, width: 480, height: 320),
                            styleMask: [.titled], backing: .buffered, defer: false)
        host.isReleasedWhenClosed = false
        host.orderFrontRegardless()
        defer {
            if let sheet = host.attachedSheet { host.endSheet(sheet, returnCode: .alertSecondButtonReturn) }
            host.orderOut(nil)
            host.close()
        }

        func submit(_ name: String, fraction: ViewportFraction, response: NSApplication.ModalResponse) throws {
            let finished = expectation(description: "Preset sheet completion")
            WindowPresetSaveDialog.present(attachedTo: host, store: store, fraction: fraction) {
                finished.fulfill()
            }
            let sheet = try XCTUnwrap(host.attachedSheet)
            let content = try XCTUnwrap(sheet.contentView)
            let combo = try XCTUnwrap(descendantViews(of: content).compactMap { $0 as? NSComboBox }.first)
            if let index = combo.objectValues.firstIndex(where: { ($0 as? String) == name }) {
                combo.selectItem(at: index)
            }
            combo.stringValue = name
            combo.currentEditor()?.string = name
            host.endSheet(sheet, returnCode: response)
            wait(for: [finished], timeout: 5)
            XCTAssertNil(host.attachedSheet)
        }

        try submit("Coding", fraction: first, response: .alertFirstButtonReturn)
        let saved = try XCTUnwrap(store.windowSizePresets.last)
        XCTAssertEqual(saved.name, "Coding")
        XCTAssertEqual(saved.fraction, first)
        try submit("Coding", fraction: second, response: .alertFirstButtonReturn)
        XCTAssertEqual(store.windowSizePresets.last?.id, saved.id)
        XCTAssertEqual(store.windowSizePresets.last?.fraction, second)
        XCTAssertEqual(store.windowSizePresets.count, 4)
        try submit("Discard", fraction: first, response: .alertSecondButtonReturn)
        XCTAssertEqual(store.windowSizePresets.count, 4)
        XCTAssertEqual(store.windowSizePresets.last?.fraction, second)
    }

    func testWebAppEditorUsesNamedDefinitionWithoutRoundingAndPreservesUnmatchedSize() throws {
        let preset = WindowSizePreset(id: "named-coding", name: "Coding", standard: nil,
                                     fraction: .init(width: 0.613, height: 0.827))
        let rendering = WebRenderingProfile.canonicalDefault
        let form = RenderingForm(initial: rendering, windowPresets: [preset])
        let picker = try XCTUnwrap(descendantViews(of: form.view).compactMap { $0 as? NSPopUpButton }.first {
            $0.itemArray.contains(where: { $0.representedObject as? String == preset.id })
        })
        XCTAssertEqual(form.value(), rendering.normalized())
        let item = try XCTUnwrap(picker.itemArray.first(where: { $0.representedObject as? String == preset.id }))
        picker.select(item)
        XCTAssertTrue(NSApp.sendAction(try XCTUnwrap(picker.action), to: picker.target, from: picker))
        let applied = try XCTUnwrap(form.value())
        XCTAssertEqual(applied.customViewportFraction, preset.fraction)
        XCTAssertEqual(applied.windowPresetID, preset.id)
        let changed = WindowSizePreset(id: preset.id, name: preset.name, standard: nil,
                                      fraction: .init(width: 0.8, height: 0.8))
        let reopened = RenderingForm(initial: applied, windowPresets: [changed])
        XCTAssertEqual(reopened.value(), applied)
    }

    func testSettingsUsesFiveConsolidatedTopLevelPages() {
        XCTAssertEqual(
            GlobalSettingsPage.allCases.map(\.title),
            ["General", "Bookmarks", "Profiles & Storage", "Alerts", "Shortcuts", "Advanced"]
        )
        XCTAssertFalse(
            GlobalSettingsPage.allCases.map(\.title).contains {
                [
                    "Appearance", "Browser", "Performance", "Audio",
                    "Notifications", "Diagnostics", "Account & Language",
                ].contains($0)
            }
        )
    }

    func testSettingsPagesRetainAllExistingFeatureSections() {
        XCTAssertEqual(
            GlobalSettingsPage.general.sections,
            [.interfaceAppearance]
        )
        XCTAssertEqual(
            GlobalSettingsPage.bookmarks.sections,
            [.bookmarks]
        )
        XCTAssertEqual(
            GlobalSettingsPage.profilesStorage.sections,
            [.browserProfiles, .performance]
        )
        XCTAssertEqual(
            GlobalSettingsPage.alerts.sections,
            [.unreadTabAttention, .readyAlerts]
        )
        XCTAssertEqual(GlobalSettingsPage.shortcuts.sections, [.shortcuts])
        XCTAssertEqual(
            GlobalSettingsPage.advanced.sections,
            [.runtimeDiagnostics, .backupRestore, .about]
        )
    }

    func testNotificationsControllerExposesReadyAudioControlsOnly() {
        let controller = NotificationsSettingsViewController(
            preferencesStore: AppPreferencesStore(),
            attentionSoundPlayer: SilentAttentionSoundPlayer(),
            availableSoundNames: ["Ping"]
        )
        controller.loadViewIfNeeded()

        let strings = allControlStrings(in: controller.view)
        XCTAssertTrue(strings.contains("Ready Alerts"))
        XCTAssertTrue(strings.contains("Play sound when ChatGPT is ready"))
        XCTAssertTrue(strings.contains("Ready Sound"))
        XCTAssertTrue(strings.contains("Volume"))
        XCTAssertTrue(strings.contains("Play Preview"))
        XCTAssertFalse(strings.contains("Unread Tab Attention"))
        XCTAssertFalse(strings.contains("Palette"))
        XCTAssertFalse(strings.contains("Dot"))
    }

    func testGeneralAndAlertsComposeDedicatedControllers() throws {
        let settings = GlobalSettingsController(preferencesStore: AppPreferencesStore())
        let general = try XCTUnwrap(
            settings.makeSettingsPage(for: .general) as? SettingsPageViewController
        )
        let alerts = try XCTUnwrap(
            settings.makeSettingsPage(for: .alerts) as? SettingsPageViewController
        )

        XCTAssertEqual(
            general.embeddedControllers.map { String(describing: type(of: $0)) },
            ["AppearanceSettingsViewController"]
        )
        XCTAssertEqual(
            alerts.embeddedControllers.map { String(describing: type(of: $0)) },
            ["UnreadTabAttentionSettingsViewController", "NotificationsSettingsViewController"]
        )
        XCTAssertEqual(
            alerts.embeddedControllers.filter { $0 is UnreadTabAttentionSettingsViewController }.count,
            1
        )
        XCTAssertFalse(general.embeddedControllers.contains { $0 is UnreadTabAttentionSettingsViewController })
    }

    func testUnreadAttentionStyleGridIsResponsiveTwoColumnLayoutAndKeepsPaletteLayout() throws {
        let suiteName = "FloatTabsTests.AttentionStyleGridLayout.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let preferences = AppPreferencesStore(defaults: defaults)
        preferences.attentionStyle = .dot
        let controller = UnreadTabAttentionSettingsViewController(
            preferencesStore: preferences
        )
        controller.loadViewIfNeeded()

        let wide = try styleGridRows(controller, contentWidth: 640)
        let narrow = try styleGridRows(controller, contentWidth: 500)

        for layout in [wide, narrow] {
            XCTAssertEqual(layout.rows.map { $0.map(\.style.displayName) }, [
                ["Dot", "Beacon"],
                ["Orbit", "Pulse"],
            ])
            XCTAssertEqual(layout.rows.flatMap { $0 }.count, 4)
            let choices = layout.rows.flatMap { $0 }
            XCTAssertTrue(choices.allSatisfy { (82...84).contains(Int($0.frame.height.rounded())) })
            for row in layout.rows {
                let widths = row.map(\.frame.width)
                XCTAssertLessThanOrEqual((widths.max() ?? 0) - (widths.min() ?? 0), 1.01)
            }
            let cardWidths = choices.map(\.frame.width)
            XCTAssertLessThanOrEqual((cardWidths.max() ?? 0) - (cardWidths.min() ?? 0), 1.01)

            for row in layout.rows {
                for pair in zip(row, row.dropFirst()) {
                    XCTAssertEqual(pair.1.frame.minX - pair.0.frame.maxX, 10, accuracy: 0.5)
                }
                for choice in row {
                    XCTAssertGreaterThan(choice.previewSurfaceView.frame.width, 90)
                    XCTAssertEqual(choice.previewSurfaceView.frame.height, 38, accuracy: 0.01)
                    let selectedCheck = try XCTUnwrap(
                        allDescendants(of: choice).compactMap { $0 as? NSImageView }.first {
                            $0.image?.accessibilityDescription == "Selected"
                        }
                    )
                    if choice.style == .dot {
                        XCTAssertTrue(choice.isSelectedStyle)
                        XCTAssertFalse(selectedCheck.isHidden)
                    }
                }
            }
        }

        XCTAssertEqual(wide.rowWidth, 640 - 56, accuracy: 1)
        XCTAssertEqual(narrow.rowWidth, 500 - 56, accuracy: 1)
        XCTAssertGreaterThan(wide.cardWidth, narrow.cardWidth)

        let paletteRows = groupedRows(controller.attentionPaletteChoices)
        XCTAssertEqual(paletteRows.map(\.count), [3, 3])
        XCTAssertEqual(
            Set(controller.attentionPaletteChoices.map { $0.frame.width }),
            [104]
        )
        for row in paletteRows {
            for pair in zip(row, row.dropFirst()) {
                XCTAssertEqual(pair.1.frame.minX - pair.0.frame.maxX, 8, accuracy: 0.5)
            }
        }
    }

    func testLanguagePlaceholderIsNotASettingsSection() {
        let sectionNames = GlobalSettingsPage.allCases
            .flatMap(\.sections)
            .map(\.rawValue)
        XCTAssertFalse(sectionNames.contains("language"))
    }

    func testMergedPageUsesOneOuterScrollViewForScrollableSections() {
        let profileController = BrowserProfilesSettingsViewController(
            browserProfileManager: .unavailable,
            embedsInSettingsPage: true
        )
        let performanceController = PerformanceSettingsViewController(
            preferencesStore: AppPreferencesStore(),
            embedsInSettingsPage: true
        )
        let shortcutsController = ShortcutsSettingsViewController(embedsInSettingsPage: true)

        for controller in [profileController, performanceController, shortcutsController] {
            controller.loadView()
            XCTAssertFalse(controller.view.subviews.contains(where: { $0 is NSScrollView }))
        }
    }

    func testSettingsPageLoadsEmbeddedViewsWithValidConstraintHierarchy() {
        let page = SettingsPageViewController(childViewControllers: [
            StubSettingsChildViewController(),
            StubSettingsChildViewController(),
        ])

        page.loadView()

        XCTAssertTrue(page.view.subviews.contains(where: { $0 is NSScrollView }))
    }

    func testSplitSettingsControllersKeepTheirExistingPresentationSeams() {
        let profile = BrowserProfile(
            id: UUID(),
            name: "Company",
            createdAt: Date(timeIntervalSince1970: 1)
        )
        let profileController = BrowserProfilesSettingsViewController(
            browserProfileManager: BrowserProfileManagementClient(
                snapshot: {
                    BrowserProfileManagementSnapshot(
                        customProfiles: [profile],
                        referencedProfileIDs: []
                    )
                },
                create: { _ in profile },
                rename: { _, _ in },
                delete: { _ in }
            )
        )
        profileController.loadView()
        XCTAssertEqual(profileController.displayedBrowserProfileNames, ["Default", "Company"])

        let backupController = BackupRestoreSettingsViewController(
            onExportBackup: { _ in },
            onRestoreBackup: { _ in URL(fileURLWithPath: "/tmp/rollback.json") }
        )
        backupController.loadView()
        XCTAssertTrue(backupController.exportButton.target === backupController)
        XCTAssertTrue(backupController.restoreButton.target === backupController)

        let aboutController = AboutSettingsViewController()
        aboutController.loadView()
        XCTAssertEqual(aboutController.displayedVersion, AppReleaseInfo.currentVersionDisplay)
        XCTAssertEqual(aboutController.displayedLatestFixes, "")
    }

    func testRuntimeDiagnosticsSettingsProjectsHistoryModeAndPersistsObservationOptIn() throws {
        let suiteName = "FloatTabsTests.RuntimeDiagnosticsSettings.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let preferences = AppPreferencesStore(defaults: defaults)
        preferences.runtimeDiagnosticsMode = .verbose
        let controller = RuntimeDiagnosticsSettingsViewController(
            preferencesStore: preferences,
            exportHandler: { _, completion in completion(.failure(.writerDisabled)) },
            openLogsHandler: {}
        )
        controller.loadView()
        let descendants = descendantViews(of: controller.view)

        let history = try XCTUnwrap(
            descendants.compactMap { $0 as? NSButton }.first {
                $0.title == "Keep local diagnostic history"
            }
        )
        let detailLevel = try XCTUnwrap(
            descendants.compactMap { $0 as? NSPopUpButton }.first {
                $0.itemTitles.contains("Standard") && $0.itemTitles.contains("Verbose")
            }
        )
        let observation = try XCTUnwrap(
            descendants.compactMap { $0 as? NSButton }.first {
                $0.title == "Long-term performance observation"
            }
        )

        XCTAssertEqual(history.state, .on)
        XCTAssertEqual(detailLevel.titleOfSelectedItem, "Verbose")
        XCTAssertEqual(observation.state, .off)

        history.state = .off
        _ = NSApp.sendAction(try XCTUnwrap(history.action), to: history.target, from: history)
        XCTAssertEqual(preferences.runtimeDiagnosticsMode, .off)

        history.state = .on
        _ = NSApp.sendAction(try XCTUnwrap(history.action), to: history.target, from: history)
        XCTAssertEqual(preferences.runtimeDiagnosticsMode, .standard)

        detailLevel.selectItem(withTitle: "Verbose")
        _ = NSApp.sendAction(try XCTUnwrap(detailLevel.action), to: detailLevel.target, from: detailLevel)
        XCTAssertEqual(preferences.runtimeDiagnosticsMode, .verbose)

        observation.state = .on
        _ = NSApp.sendAction(try XCTUnwrap(observation.action), to: observation.target, from: observation)
        XCTAssertTrue(defaults.bool(forKey: "FloatTabs.longTermPerformanceObservation.enabled"))
        XCTAssertNil(defaults.object(forKey: "FloatTabs.runtimeDiagnostics.retainHistory"))

        let labels = descendants.compactMap { ($0 as? NSTextField)?.stringValue }
        XCTAssertTrue(labels.contains { $0.localizedCaseInsensitiveContains("this Mac")
            && $0.localizedCaseInsensitiveContains("sanitized")
            && $0.localizedCaseInsensitiveContains("7 days") })
        XCTAssertTrue(labels.contains { $0.localizedCaseInsensitiveContains("low-frequency")
            && $0.localizedCaseInsensitiveContains("content-free") })
    }

    func testObservationControlPausesWhenLocalHistoryIsOffWithoutClearingOptIn() throws {
        let suiteName = "FloatTabsTests.RuntimeDiagnosticsSettings.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        defaults.set(true, forKey: "FloatTabs.longTermPerformanceObservation.enabled")
        let preferences = AppPreferencesStore(defaults: defaults)
        preferences.runtimeDiagnosticsMode = .off
        let controller = RuntimeDiagnosticsSettingsViewController(preferencesStore: preferences)
        controller.loadView()
        let descendants = descendantViews(of: controller.view)

        let observation = try XCTUnwrap(
            descendants.compactMap { $0 as? NSButton }.first {
                $0.title == "Long-term performance observation"
            }
        )
        let detailLevel = try XCTUnwrap(
            descendants.compactMap { $0 as? NSPopUpButton }.first {
                $0.itemTitles.contains("Standard") && $0.itemTitles.contains("Verbose")
            }
        )

        XCTAssertFalse(observation.isEnabled)
        XCTAssertEqual(observation.state, .on)
        XCTAssertFalse(detailLevel.isEnabled)
        XCTAssertTrue(controller.exportButton.isEnabled)
        XCTAssertTrue(controller.openLogsButton.isEnabled)
        XCTAssertTrue(defaults.bool(forKey: "FloatTabs.longTermPerformanceObservation.enabled"))
    }

    func testSavedLogsFolderActionKeepsHandlerAndExplainsDailyOfflineHandoff() throws {
        var handlerInvocationCount = 0
        let controller = RuntimeDiagnosticsSettingsViewController(
            preferencesStore: AppPreferencesStore(),
            openLogsHandler: { handlerInvocationCount += 1 }
        )
        controller.loadView()

        XCTAssertEqual(controller.openLogsButton.title, "Open Saved Logs Folder")
        XCTAssertEqual(controller.exportButton.title, "Export Recent Diagnostics…")
        let labels = descendantViews(of: controller.view)
            .compactMap { ($0 as? NSTextField)?.stringValue }
        XCTAssertTrue(labels.contains(
            "Sanitized diagnostics are saved on this Mac and retained for up to 7 days. Logs are normally grouped into one JSONL file per UTC day; large daily logs may be split automatically. Open the saved logs folder and choose one or more daily files to provide later for offline AI analysis."
        ))

        _ = NSApp.sendAction(
            try XCTUnwrap(controller.openLogsButton.action),
            to: controller.openLogsButton.target,
            from: controller.openLogsButton
        )
        XCTAssertEqual(handlerInvocationCount, 1)
    }

    func testOpeningSavedLogsFolderCreatesMissingDirectoryBeforeOpening() throws {
        let fileManager = FileManager.default
        let root = fileManager.temporaryDirectory
            .appendingPathComponent("FloatTabsDiagnosticsFolderTest-\(UUID().uuidString)", isDirectory: true)
        let directory = root.appendingPathComponent("Logs", isDirectory: true)
        defer { try? fileManager.removeItem(at: root) }
        XCTAssertFalse(fileManager.fileExists(atPath: directory.path))

        var openedURL: URL?
        AppCoordinator.openDiagnosticsLogsFolder(
            at: directory,
            fileManager: fileManager
        ) { url in
            openedURL = url
            XCTAssertTrue(fileManager.fileExists(atPath: directory.path))
        }

        XCTAssertEqual(openedURL, directory)
        XCTAssertTrue(fileManager.fileExists(atPath: directory.path))
    }

    func testVersionDisplayOmitsBuildNumber() {
        XCTAssertEqual(
            AppReleaseInfo.displayVersion(shortVersion: "0.4.0", build: "17"),
            "Version 0.4.0"
        )
    }

    func testShortcutsUsesTabsHeadingAndPerformanceDescribesThirtyMinuteLifecycle() {
        let shortcuts = ShortcutsSettingsViewController()
        shortcuts.loadViewIfNeeded()
        let shortcutStrings = allControlStrings(in: shortcuts.view)
        XCTAssertTrue(shortcutStrings.contains("Tabs"))
        XCTAssertFalse(shortcutStrings.contains("Slots"))

        let performance = PerformanceSettingsViewController(
            preferencesStore: AppPreferencesStore()
        )
        performance.loadViewIfNeeded()
        let performanceStrings = allControlStrings(in: performance.view)
        XCTAssertTrue(performanceStrings.contains("Runtime Lifecycle"))
        XCTAssertEqual(
            performanceStrings.contains {
                $0.contains("30 minutes") && $0.contains("Keep Loaded")
            },
            true
        )
    }

    func testRuntimeDiagnosticsSettingsExposesViewerAndReleaseSnapshotWithLiveStatus() throws {
        var snapshotCalls = 0
        let controller = RuntimeDiagnosticsSettingsViewController(
            preferencesStore: AppPreferencesStore(),
            captureIncidentHandler: {
                snapshotCalls += 1
                return "Snapshot captured cleanly."
            },
            liveStatusProvider: {
                RuntimeDiagnosticsLiveStatusSnapshot(
                    diagnosticsSummary: RuntimeDiagnosticsSessionSummary(
                        mode: .standard,
                        sessionID: UUID(),
                        sessionEventCount: 12,
                        sessionWarningCount: 1,
                        sessionErrorCount: 0,
                        sessionIncidentEventCount: 1
                    ),
                    residentSlotCount: 2,
                    totalSlotCount: 4,
                    activeSlotName: "ChatGPT",
                    hostResidentSizeBytes: 64 * 1024 * 1024
                )
            },
            recentEventsLoader: { _, completion in
                completion([])
            }
        )
        controller.loadView()

        XCTAssertEqual(controller.viewDiagnosticsButton.title, "View Recent Diagnostics…")
        XCTAssertTrue(controller.viewDiagnosticsButton.isEnabled)
        XCTAssertEqual(controller.captureStuckTabButton.title, "Capture Current Tab Snapshot")

        _ = NSApp.sendAction(
            try XCTUnwrap(controller.captureStuckTabButton.action),
            to: controller.captureStuckTabButton.target,
            from: controller.captureStuckTabButton
        )
        XCTAssertEqual(snapshotCalls, 1)

        let strings = allControlStrings(in: controller.view)
        XCTAssertTrue(strings.contains("Snapshot captured cleanly."))
        XCTAssertTrue(strings.contains {
            $0.contains("Resident Tabs: 2/4") && $0.contains("excludes WebKit processes")
        })
    }

    private func descendantViews(of view: NSView) -> [NSView] {
        [view] + view.subviews.flatMap(descendantViews(of:))
    }
}

@MainActor
private struct AttentionStyleGridLayout {
    let rows: [[AttentionStyleChoiceButton]]
    let rowWidth: CGFloat
    let cardWidth: CGFloat
}

@MainActor
private func styleGridRows(
    _ controller: UnreadTabAttentionSettingsViewController,
    contentWidth: CGFloat
) throws -> AttentionStyleGridLayout {
    controller.view.setFrameSize(NSSize(width: contentWidth, height: 700))
    layoutRecursively(controller.view)
    let rows = groupedRows(controller.attentionStyleChoices)
    let firstChoice = try XCTUnwrap(controller.attentionStyleChoices.first)
    let row = try XCTUnwrap(firstChoice.superview)
    return AttentionStyleGridLayout(
        rows: rows,
        rowWidth: row.frame.width,
        cardWidth: firstChoice.frame.width
    )
}

@MainActor
private func groupedRows<T: NSView>(_ views: [T]) -> [[T]] {
    var rows: [[T]] = []
    for view in views {
        if rows.last?.first?.superview === view.superview {
            rows[rows.count - 1].append(view)
        } else {
            rows.append([view])
        }
    }
    return rows
}

@MainActor
private func layoutRecursively(_ view: NSView) {
    view.needsLayout = true
    view.layoutSubtreeIfNeeded()
    view.subviews.forEach(layoutRecursively)
}

@MainActor
private func allDescendants(of view: NSView) -> [NSView] {
    view.subviews + view.subviews.flatMap(allDescendants)
}

@MainActor
private struct SilentAttentionSoundPlayer: AttentionSoundPlaying {
    func play(source: AttentionSoundPlaybackSource, volume: Double) {}
}

@MainActor
private func allControlStrings(in view: NSView) -> [String] {
    let current: [String] = switch view {
    case let field as NSTextField:
        [field.stringValue]
    case let button as NSButton:
        [button.title]
    case let popup as NSPopUpButton:
        [popup.titleOfSelectedItem ?? ""]
    default:
        []
    }
    return current + view.subviews.flatMap(allControlStrings)
}

@MainActor
private final class StubSettingsChildViewController: NSViewController {
    override func loadView() {
        view = NSView()
    }
}
