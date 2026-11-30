import XCTest
@testable import FloatTabs

@MainActor
final class AppPreferencesStoreTests: XCTestCase, @unchecked Sendable {
    private var defaults: UserDefaults!
    private var suiteName: String!

    nonisolated override func setUp() {
        MainActor.assumeIsolated {
            super.setUp()
            suiteName = "FloatTabsTests.AppPreferencesStore.\(UUID().uuidString)"
            defaults = UserDefaults(suiteName: suiteName)!
            defaults.removePersistentDomain(forName: suiteName)
        }
    }

    nonisolated override func tearDown() {
        MainActor.assumeIsolated {
            defaults.removePersistentDomain(forName: suiteName)
            NSApp.appearance = nil
            defaults = nil
            suiteName = nil
            super.tearDown()
        }
    }

    func testAppearanceDefaultsToSystem() {
        let store = AppPreferencesStore(defaults: defaults)
        XCTAssertEqual(store.appearanceMode, .system)
    }

    func testRuntimeDiagnosticsDefaultsToStandardAndPersists() {
        let first = AppPreferencesStore(defaults: defaults)
        XCTAssertEqual(first.runtimeDiagnosticsMode, .standard)

        first.runtimeDiagnosticsMode = .verbose

        XCTAssertEqual(
            AppPreferencesStore(defaults: defaults).runtimeDiagnosticsMode,
            .verbose
        )
    }

    func testLongTermPerformanceObservationDefaultsOffAndPersistsWithoutChangingHistoryMode() {
        let first = AppPreferencesStore(defaults: defaults)
        XCTAssertEqual(first.runtimeDiagnosticsMode, .standard)
        XCTAssertFalse(first.longTermPerformanceObservationEnabled)

        first.longTermPerformanceObservationEnabled = true

        let second = AppPreferencesStore(defaults: defaults)
        XCTAssertTrue(second.longTermPerformanceObservationEnabled)
        XCTAssertEqual(second.runtimeDiagnosticsMode, .standard)
        XCTAssertTrue(defaults.bool(forKey: AppPreferencesStore.longTermPerformanceObservationEnabledKey))
    }

    func testUnknownRuntimeDiagnosticsModeFallsBackToStandard() {
        defaults.set("future-value", forKey: AppPreferencesStore.runtimeDiagnosticsModeKey)

        XCTAssertEqual(
            AppPreferencesStore(defaults: defaults).runtimeDiagnosticsMode,
            .standard
        )
    }

    func testMenuBarDisplayModeDefaultsToIconAndName() {
        XCTAssertEqual(
            AppPreferencesStore(defaults: defaults).menuBarDisplayMode,
            .iconAndName
        )
    }

    func testMenuBarDisplayModePersistsAcrossStoreInstances() {
        let first = AppPreferencesStore(defaults: defaults)
        first.menuBarDisplayMode = .iconOnly

        let second = AppPreferencesStore(defaults: defaults)
        XCTAssertEqual(second.menuBarDisplayMode, .iconOnly)

        second.menuBarDisplayMode = .iconAndName
        XCTAssertEqual(
            AppPreferencesStore(defaults: defaults).menuBarDisplayMode,
            .iconAndName
        )
    }

    func testUnknownMenuBarDisplayModeFallsBackToIconAndName() {
        defaults.set("future-value", forKey: AppPreferencesStore.menuBarDisplayModeKey)

        XCTAssertEqual(
            AppPreferencesStore(defaults: defaults).menuBarDisplayMode,
            .iconAndName
        )
    }

    func testMenuBarDisplayModeDoesNotAlterUnrelatedPreferences() {
        let store = AppPreferencesStore(defaults: defaults)
        store.appearanceMode = .dark
        store.isTabRailCollapsed = true

        store.menuBarDisplayMode = .iconOnly

        XCTAssertEqual(store.appearanceMode, .dark)
        XCTAssertTrue(store.isTabRailCollapsed)
    }

    func testTabRailCollapseDefaultsExpandedAndPersists() {
        let first = AppPreferencesStore(defaults: defaults)
        XCTAssertFalse(first.isTabRailCollapsed)

        first.isTabRailCollapsed = true

        let second = AppPreferencesStore(defaults: defaults)
        XCTAssertTrue(second.isTabRailCollapsed)
    }

    func testAttentionSoundPreferencesUseShippedDefaults() {
        let store = AppPreferencesStore(defaults: defaults)

        XCTAssertTrue(store.attentionSoundEnabled)
        XCTAssertEqual(store.attentionSoundName, "Ping")
        XCTAssertEqual(store.attentionSoundVolume, 1, accuracy: 0.0001)
    }

    func testAttentionSoundPreferencesPersistAcrossStoreInstances() {
        let first = AppPreferencesStore(defaults: defaults)
        first.attentionSoundEnabled = false
        first.attentionSoundName = "Glass"
        first.attentionSoundVolume = 0.35

        let second = AppPreferencesStore(defaults: defaults)
        XCTAssertFalse(second.attentionSoundEnabled)
        XCTAssertEqual(second.attentionSoundName, "Glass")
        XCTAssertEqual(second.attentionSoundVolume, 0.35, accuracy: 0.0001)
    }

    func testUnreadTabAttentionStyleAndPaletteDefaultIndependentlyAndRoundTrip() {
        let first = AppPreferencesStore(defaults: defaults)
        XCTAssertEqual(first.attentionStyle, .dot)
        XCTAssertEqual(first.attentionPalette, .red)
        XCTAssertEqual(
            TabAttentionStyle.allCases.map(\.rawValue),
            ["dot", "beacon", "orbit", "pulse"]
        )
        XCTAssertEqual(
            TabAttentionPalette.allCases.map(\.rawValue),
            ["red", "amber", "blue", "violet", "mint", "spectrum"]
        )

        for style in TabAttentionStyle.allCases {
            first.attentionStyle = style
            XCTAssertEqual(defaults.string(forKey: AppPreferencesStore.attentionStyleKey), style.rawValue)
            XCTAssertEqual(AppPreferencesStore(defaults: defaults).attentionStyle, style)
        }
        for palette in TabAttentionPalette.allCases {
            first.attentionPalette = palette
            XCTAssertEqual(
                defaults.string(forKey: AppPreferencesStore.attentionPaletteKey),
                palette.rawValue
            )
            XCTAssertEqual(AppPreferencesStore(defaults: defaults).attentionPalette, palette)
        }

        let storedKeys = Set((defaults.persistentDomain(forName: suiteName) ?? [:]).keys)
        XCTAssertEqual(storedKeys, [
            AppPreferencesStore.attentionStyleKey,
            AppPreferencesStore.attentionPaletteKey,
        ])
    }

    func testUnknownUnreadTabAttentionStyleFallsBackToDotAndRed() {
        defaults.set("future-style", forKey: AppPreferencesStore.attentionStyleKey)
        defaults.set("future-palette", forKey: AppPreferencesStore.attentionPaletteKey)

        XCTAssertEqual(AppPreferencesStore(defaults: defaults).attentionStyle, .dot)
        XCTAssertEqual(AppPreferencesStore(defaults: defaults).attentionPalette, .red)
    }

    func testPreviousDraftAttentionValuesResolveWithoutRewritingStoredValues() {
        let expectedStyles: [(String, TabAttentionStyle)] = [
            ("signal", .dot),
            ("ember", .pulse),
            ("aurora", .pulse),
            ("spectrum", .pulse),
            ("halo", .pulse),
            ("sweep", .orbit),
        ]
        let expectedPalettes: [(String, TabAttentionPalette)] = [
            ("signal", .red),
            ("ember", .amber),
            ("aurora", .violet),
            ("spectrum", .spectrum),
        ]

        for (raw, style) in expectedStyles {
            defaults.set(raw, forKey: AppPreferencesStore.attentionStyleKey)
            XCTAssertEqual(AppPreferencesStore(defaults: defaults).attentionStyle, style)
            XCTAssertEqual(defaults.string(forKey: AppPreferencesStore.attentionStyleKey), raw)
        }
        for (raw, palette) in expectedPalettes {
            defaults.removeObject(forKey: AppPreferencesStore.attentionPaletteKey)
            defaults.set(raw, forKey: AppPreferencesStore.attentionStyleKey)
            XCTAssertEqual(AppPreferencesStore(defaults: defaults).attentionPalette, palette)
            XCTAssertNil(defaults.string(forKey: AppPreferencesStore.attentionPaletteKey))
        }
    }

    func testUnreadTabAttentionStyleChangePublishesLiveUpdateOnlyWhenChanged() {
        let store = AppPreferencesStore(defaults: defaults)
        let change = expectation(description: "attention style change is published")
        change.assertForOverFulfill = true
        let observer = NotificationCenter.default.addObserver(
            forName: .floatTabsAttentionStyleDidChange,
            object: store,
            queue: .main
        ) { _ in
            change.fulfill()
        }
        defer { NotificationCenter.default.removeObserver(observer) }

        store.attentionStyle = .pulse
        store.attentionStyle = .pulse

        wait(for: [change], timeout: 0.2)
    }

    func testAttentionPalettePublishesLiveUpdateOnlyWhenChanged() {
        let store = AppPreferencesStore(defaults: defaults)
        let change = expectation(description: "attention palette change is published")
        change.assertForOverFulfill = true
        let observer = NotificationCenter.default.addObserver(
            forName: .floatTabsAttentionPaletteDidChange,
            object: store,
            queue: .main
        ) { _ in
            change.fulfill()
        }
        defer { NotificationCenter.default.removeObserver(observer) }

        store.attentionPalette = .mint
        store.attentionPalette = .mint

        wait(for: [change], timeout: 0.2)
    }

    func testAttentionSoundVolumeNormalizesInvalidValuesOnWriteAndRead() {
        let store = AppPreferencesStore(defaults: defaults)

        store.attentionSoundVolume = -0.2
        XCTAssertEqual(store.attentionSoundVolume, 0, accuracy: 0.0001)

        store.attentionSoundVolume = 1.4
        XCTAssertEqual(store.attentionSoundVolume, 1, accuracy: 0.0001)

        store.attentionSoundVolume = .nan
        XCTAssertEqual(store.attentionSoundVolume, 1, accuracy: 0.0001)

        store.attentionSoundVolume = .infinity
        XCTAssertEqual(store.attentionSoundVolume, 1, accuracy: 0.0001)

        defaults.set(-4.0, forKey: AppPreferencesStore.attentionSoundVolumeKey)
        XCTAssertEqual(store.attentionSoundVolume, 0, accuracy: 0.0001)

        defaults.set(Double.nan, forKey: AppPreferencesStore.attentionSoundVolumeKey)
        XCTAssertEqual(store.attentionSoundVolume, 1, accuracy: 0.0001)
    }

    func testAppearancePersistsAcrossStoreInstances() {
        let first = AppPreferencesStore(defaults: defaults)
        first.appearanceMode = .dark

        let second = AppPreferencesStore(defaults: defaults)
        XCTAssertEqual(second.appearanceMode, .dark)

        second.appearanceMode = .light
        XCTAssertEqual(AppPreferencesStore(defaults: defaults).appearanceMode, .light)
    }

    func testUnknownAppearanceFallsBackToSystem() {
        defaults.set("future-value", forKey: AppPreferencesStore.appearanceKey)
        XCTAssertEqual(AppPreferencesStore(defaults: defaults).appearanceMode, .system)
    }

    func testAppearanceModesUseSystemInheritanceOrExplicitOverrides() {
        XCTAssertNil(AppAppearanceMode.system.appKitAppearance)
        XCTAssertEqual(
            AppAppearanceMode.light.appKitAppearance?.bestMatch(from: [.aqua, .darkAqua]),
            .aqua
        )
        XCTAssertEqual(
            AppAppearanceMode.dark.appKitAppearance?.bestMatch(from: [.aqua, .darkAqua]),
            .darkAqua
        )
    }

    func testSelectingSystemClearsAnExplicitApplicationAppearance() {
        let store = AppPreferencesStore(defaults: defaults)
        store.appearanceMode = .dark
        XCTAssertEqual(NSApp.appearance?.bestMatch(from: [.aqua, .darkAqua]), .darkAqua)

        store.appearanceMode = .system

        XCTAssertNil(NSApp.appearance)
    }

    func testFollowPreferredSizeDefaultsTrueAndPersists() {
        let first = AppPreferencesStore(defaults: defaults)
        XCTAssertTrue(first.followPreferredSize)
        XCTAssertEqual(first.windowSizeMode, .perWebApp)

        first.windowSizeMode = .fixed
        XCTAssertFalse(AppPreferencesStore(defaults: defaults).followPreferredSize)
        XCTAssertEqual(AppPreferencesStore(defaults: defaults).windowSizeMode, .fixed)

        first.windowSizeMode = .perWebApp
        XCTAssertTrue(AppPreferencesStore(defaults: defaults).followPreferredSize)
        XCTAssertEqual(AppPreferencesStore(defaults: defaults).windowSizeMode, .perWebApp)
    }

    func testBorderThemeDefaultsRainbowAndPersists() {
        let first = AppPreferencesStore(defaults: defaults)
        XCTAssertEqual(first.borderTheme, .rainbow)

        first.borderTheme = .orange
        XCTAssertEqual(AppPreferencesStore(defaults: defaults).borderTheme, .orange)

        first.borderTheme = .custom
        first.customBorderColorHex = "#12AB34"
        let restored = AppPreferencesStore(defaults: defaults)
        XCTAssertEqual(restored.borderTheme, .custom)
        XCTAssertEqual(restored.customBorderColorHex, "#12AB34FF")
    }

    func testCustomBorderColorRoundTripsThroughSRGBHex() {
        let store = AppPreferencesStore(defaults: defaults)
        store.customBorderColor = NSColor(srgbRed: 1, green: 0.25, blue: 0, alpha: 1)
        XCTAssertEqual(store.customBorderColorHex, "#FF4000FF")
        XCTAssertEqual(store.customBorderColor.usingColorSpace(.sRGB)?.redComponent ?? 0, 1, accuracy: 0.01)
    }

    func testFixedViewportDefaultsToMediumAndPersistsSeparately() {
        let first = AppPreferencesStore(defaults: defaults)
        XCTAssertFalse(first.hasStoredFixedViewportSize)
        XCTAssertEqual(first.fixedViewportSize.width, 600, accuracy: 0.001)
        XCTAssertEqual(first.fixedViewportSize.height, 820, accuracy: 0.001)

        first.fixedViewportSize = CGSize(width: 777, height: 666)
        XCTAssertTrue(first.hasStoredFixedViewportSize)

        let second = AppPreferencesStore(defaults: defaults)
        XCTAssertEqual(second.fixedViewportSize.width, 777, accuracy: 0.001)
        XCTAssertEqual(second.fixedViewportSize.height, 666, accuracy: 0.001)
        XCTAssertNil(SimpleViewportPreset.matching(second.fixedViewportSize))
    }

    func testNamedPresetLifecycleMigrationAndEmptyPersistence() throws {
        let store = AppPreferencesStore(defaults: defaults)
        XCTAssertEqual(store.windowSizePresets, WindowSizePreset.factory)
        let legacy = ViewportFraction(width: 0.4, height: 0.7)
        store.savedCustomViewportFraction = legacy
        XCTAssertEqual(store.windowSizePresets.last?.id, WindowSizePreset.legacyCustomID)
        XCTAssertEqual(store.windowSizePresets.last?.fraction, legacy)
        let portrait = try XCTUnwrap(store.windowSizePresets.first)
        XCTAssertTrue(store.saveWindowPreset(name: "Reading", fraction: legacy, replacingID: portrait.id))
        XCTAssertTrue(store.saveWindowPreset(name: "Coding", fraction: .init(width: 0.8, height: 0.9)))
        XCTAssertTrue(store.saveWindowPreset(name: "Gemini", fraction: .init(width: 0.6, height: 0.8)))
        XCTAssertFalse(store.saveWindowPreset(name: " coding ", fraction: legacy))
        XCTAssertFalse(store.saveWindowPreset(name: "Portrait", fraction: legacy))
        XCTAssertEqual(AppPreferencesStore(defaults: defaults).windowSizePresets, store.windowSizePresets)
        XCTAssertEqual(store.windowSizePresets.first?.id, portrait.id)
        XCTAssertNil(store.windowSizePresets.first?.standard)
        XCTAssertTrue(store.renameWindowPreset(id: portrait.id, name: "Tall"))
        XCTAssertTrue(store.deleteWindowPreset(id: portrait.id))
        XCTAssertFalse(AppPreferencesStore(defaults: defaults).windowSizePresets.contains { $0.id == portrait.id })
        XCTAssertTrue(store.saveWindowPreset(name: "Portrait", fraction: legacy))
        XCTAssertEqual(store.windowSizePresets.last?.id, portrait.id)
        XCTAssertTrue(store.resetFactoryWindowPresets())
        XCTAssertEqual(Array(store.windowSizePresets.prefix(3)), WindowSizePreset.factory)
        XCTAssertEqual(store.windowSizePresets.count, 6)
        for item in store.windowSizePresets { XCTAssertTrue(store.deleteWindowPreset(id: item.id)) }
        XCTAssertTrue(AppPreferencesStore(defaults: defaults).windowSizePresets.isEmpty)
        XCTAssertTrue(store.resetFactoryWindowPresets())
        XCTAssertEqual(store.windowSizePresets, WindowSizePreset.factory)
    }

    func testRestoringPresetLibraryUsesExplicitEmptyAndMigratesOldBackup() throws {
        let store = AppPreferencesStore(defaults: defaults)
        let legacy = ViewportFraction(width: 0.5, height: 0.8)
        store.savedCustomViewportFraction = legacy
        let upgraded = AppPreferencesStore(defaults: defaults)
        XCTAssertNotNil(defaults.data(forKey: AppPreferencesStore.windowSizePresetsKey))
        XCTAssertEqual(upgraded.windowSizePresets.last?.fraction, legacy)
        upgraded.restoreWindowSizing(followPreferredSize: true, fixedSize: nil, fixedFraction: nil,
                                     savedCustom: legacy, presets: [])
        XCTAssertTrue(AppPreferencesStore(defaults: defaults).windowSizePresets.isEmpty)
        upgraded.restoreWindowSizing(followPreferredSize: true, fixedSize: nil, fixedFraction: nil,
                                     savedCustom: legacy)
        XCTAssertEqual(upgraded.windowSizePresets, WindowSizePreset.migrated(legacy: legacy))
    }

    func testNamedPresetSnapshotAndFixedSelectionRemainIndependent() throws {
        let store = AppPreferencesStore(defaults: defaults)
        let frame = CGRect(x: 0, y: 0, width: 1920, height: 1080)
        let preset = WindowSizePreset.factory[1]
        let original = preset.applying(to: .canonicalDefault, visibleFrame: frame)
        XCTAssertEqual(original.sizePreset, .wide)
        XCTAssertEqual(original.windowPresetID, preset.id)
        store.applyFixedWindowPreset(preset, visibleFrame: frame)
        XCTAssertEqual(store.fixedViewportPreset, .wide)
        XCTAssertEqual(store.fixedWindowPresetID, preset.id)
        let fraction = ViewportFraction(width: 0.6, height: 0.8)
        XCTAssertTrue(store.saveWindowPreset(name: preset.displayName, fraction: fraction, replacingID: preset.id))
        let updatedPreset = try XCTUnwrap(store.windowSizePresets.first { $0.id == preset.id })
        XCTAssertFalse(updatedPreset.matches(original))
        XCTAssertEqual(store.fixedViewportPreset, .wide)
        let applied = updatedPreset.applying(to: original, visibleFrame: frame)
        XCTAssertEqual(applied.customViewportFraction, fraction)
        XCTAssertEqual(applied.windowPresetID, preset.id)
        XCTAssertFalse(applied.requiresWebViewRebuild(comparedTo: original))
        XCTAssertEqual(try JSONDecoder().decode(WebRenderingProfile.self, from: JSONEncoder().encode(applied)), applied)
        XCTAssertNil(applied.settingViewport(CGSize(width: 700, height: 800)).windowPresetID)
        XCTAssertTrue(store.deleteWindowPreset(id: preset.id))
        XCTAssertEqual(applied.customViewportFraction, fraction)
        XCTAssertEqual(store.fixedViewportPreset, .wide)
    }

    func testUnreadablePresetLibraryIsNotSilentlyOverwritten() {
        let store = AppPreferencesStore(defaults: defaults)
        let invalid = Data("invalid".utf8)
        defaults.set(invalid, forKey: AppPreferencesStore.windowSizePresetsKey)
        XCTAssertFalse(store.canEditWindowPresets)
        XCTAssertFalse(store.saveWindowPreset(name: "New", fraction: .init(width: 0.5, height: 0.5)))
        XCTAssertFalse(store.resetFactoryWindowPresets())
        XCTAssertEqual(defaults.data(forKey: AppPreferencesStore.windowSizePresetsKey), invalid)
        let frame = CGRect(x: 0, y: 0, width: 1920, height: 1080)
        store.applyFixedWindowPreset(WindowSizePreset.factory[1], visibleFrame: frame)
        let fixedSize = store.fixedViewportSize
        let fixedID = store.fixedWindowPresetID
        XCTAssertTrue(store.recoverUnreadableWindowPresets())
        XCTAssertEqual(store.windowSizePresets, WindowSizePreset.factory)
        XCTAssertEqual(store.fixedViewportSize, fixedSize)
        XCTAssertEqual(store.fixedWindowPresetID, fixedID)
        XCTAssertEqual(defaults.array(forKey: AppPreferencesStore.unreadableWindowPresetsRecoveryKey) as? [Data], [invalid])
        XCTAssertFalse(store.recoverUnreadableWindowPresets(), "Recovery must not replace a readable library")
        XCTAssertEqual(AppPreferencesStore(defaults: defaults).windowSizePresets, WindowSizePreset.factory)
    }

    func testSaveDialogRejectsEmptyAndStaleNamesAndUsesStableIdentity() throws {
        let store = AppPreferencesStore(defaults: defaults)
        let original = store.windowSizePresets
        let fraction = ViewportFraction(width: 0.6, height: 0.8)
        XCTAssertFalse(WindowPresetSaveDialog.commit(name: " ", originalPresets: original, store: store, fraction: fraction))
        XCTAssertTrue(WindowPresetSaveDialog.commit(name: original[1].displayName, originalPresets: original, store: store, fraction: fraction))
        XCTAssertEqual(store.windowSizePresets[1].id, original[1].id)
        XCTAssertNil(store.windowSizePresets[1].name, "Replacing a localized factory name must not turn it into an explicit rename")
        XCTAssertFalse(WindowPresetSaveDialog.commit(name: original[1].displayName, originalPresets: original, store: store, fraction: fraction))
        XCTAssertTrue(WindowPresetSaveDialog.commit(name: "New", originalPresets: store.windowSizePresets, store: store, fraction: fraction))
        XCTAssertEqual(store.windowSizePresets.count, 4)
        XCTAssertFalse(WindowPresetSaveDialog.commit(name: "New", originalPresets: original, store: store, fraction: fraction))
    }

    func testSavedCustomViewportPersistsIndependentlyOfFixedSize() {
        let store = AppPreferencesStore(defaults: defaults)
        let shared = ViewportFraction(width: 0.43, height: 0.77)
        XCTAssertNil(store.savedCustomViewportFraction)
        store.savedCustomViewportFraction = shared
        store.fixedViewportFraction = ViewportFraction(width: 0.6, height: 0.8)
        store.fixedViewportSize = SimpleViewportPreset.wide.size!
        let restored = AppPreferencesStore(defaults: defaults)
        XCTAssertEqual(restored.savedCustomViewportFraction, shared)
        XCTAssertEqual(restored.fixedViewportPreset, .wide)
        restored.savedCustomViewportFraction = nil
        XCTAssertNil(AppPreferencesStore(defaults: defaults).savedCustomViewportFraction)
    }

    func testRestoreWindowSizingPublishesOneCompleteState() {
        let store = AppPreferencesStore(defaults: defaults)
        final class Counter: @unchecked Sendable {
            var mode = 0
            var fixed = 0
        }
        let count = Counter()
        let modeObserver = NotificationCenter.default.addObserver(
            forName: .floatTabsWindowSizeModeDidChange, object: store, queue: nil
        ) { _ in count.mode += 1 }
        let fixedObserver = NotificationCenter.default.addObserver(
            forName: .floatTabsFixedWindowSizeDidChange, object: store, queue: nil
        ) { _ in count.fixed += 1 }
        defer {
            NotificationCenter.default.removeObserver(modeObserver)
            NotificationCenter.default.removeObserver(fixedObserver)
        }
        let custom = ViewportFraction(width: 0.4, height: 0.8)
        let fixed = ViewportFraction(width: 0.6, height: 0.7)
        store.restoreWindowSizing(followPreferredSize: false, fixedSize: CGSize(width: 777, height: 666),
                                  fixedFraction: fixed, savedCustom: custom, fixedPreset: .custom)
        XCTAssertEqual(count.mode, 1)
        XCTAssertEqual(count.fixed, 0)
        XCTAssertEqual(store.windowSizeMode, .fixed)
        XCTAssertEqual(store.fixedViewportFraction, fixed)
        XCTAssertEqual(store.savedCustomViewportFraction, custom)
        store.setFixedViewport(size: SimpleViewportPreset.wide.size!, fraction: nil)
        XCTAssertEqual(store.fixedViewportPreset, .custom, "Manual dimensions are not a named preset")
        XCTAssertEqual(count.fixed, 1)
        XCTAssertEqual(AppPreferencesStore(defaults: defaults).fixedViewportPreset, .custom)
        store.fixedViewportSize = SimpleViewportPreset.wide.size!
        XCTAssertEqual(store.fixedViewportPreset, .wide)
        XCTAssertEqual(count.fixed, 2)
        XCTAssertEqual(store.savedCustomViewportFraction, custom)
    }

    func testFixedCustomFractionPersistsAndPresetSelectionClearsIt() {
        let store = AppPreferencesStore(defaults: defaults)
        store.fixedViewportFraction = ViewportFraction(width: 0.4, height: 0.8)
        let restored = AppPreferencesStore(defaults: defaults)
        XCTAssertEqual(restored.fixedViewportPreset, .custom)
        XCTAssertEqual(restored.fixedViewportFraction, ViewportFraction(width: 0.4, height: 0.8))
        restored.fixedViewportSize = SimpleViewportPreset.wide.size!
        XCTAssertNil(restored.fixedViewportFraction)
        XCTAssertEqual(restored.fixedViewportPreset, .wide)
    }

    func testFixedViewportUsesStandardPresetAndClampsUnsafeSmallValues() {
        let store = AppPreferencesStore(defaults: defaults)
        let wide = try! XCTUnwrap(SimpleViewportPreset.wide.size)
        store.fixedViewportSize = wide
        XCTAssertEqual(SimpleViewportPreset.matching(store.fixedViewportSize), .wide)

        store.fixedViewportSize = CGSize(width: 100, height: 200)
        XCTAssertEqual(store.fixedViewportSize.width, 320, accuracy: 0.001)
        XCTAssertEqual(store.fixedViewportSize.height, 400, accuracy: 0.001)
    }

    func testFloatingWindowSizingUsesVisibleViewportInsteadOfDesktopLogicalFrame() {
        _ = NSApplication.shared
        let container = WebPanelContainerView(
            frame: NSRect(x: 0, y: 0, width: 600, height: 820)
        )
        let window = NSWindow(
            contentRect: container.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.contentView = container

        let webView = WebViewFactory.makeWebView(renderingProfile: .canonicalDefault)
        container.show(webView: webView)
        container.layoutSubtreeIfNeeded()
        webView.layoutSubtreeIfNeeded()

        XCTAssertEqual(webView.frame.width, 800, accuracy: 0.001)
        XCTAssertGreaterThan(webView.frame.height, 820)

        let visibleSize = PopupCoordinator.visibleSourceSize(for: webView)
        XCTAssertEqual(visibleSize.width, 600, accuracy: 0.001)
        XCTAssertEqual(visibleSize.height, 820, accuracy: 0.001)
    }

    func testFloatingWindowSizingFallsBackToStandaloneWebViewFrame() {
        let webView = WebViewFactory.makeWebView(renderingProfile: .canonicalDefault)
        webView.frame = NSRect(x: 0, y: 0, width: 640, height: 720)

        let visibleSize = PopupCoordinator.visibleSourceSize(for: webView)
        XCTAssertEqual(visibleSize.width, 640, accuracy: 0.001)
        XCTAssertEqual(visibleSize.height, 720, accuracy: 0.001)
    }

    func testExternalCommandsEnabledDefaultsTruePersistsAndPostsNotification() {
        let first = AppPreferencesStore(defaults: defaults)
        XCTAssertTrue(first.externalCommandsEnabled)

        final class Counter: @unchecked Sendable {
            var count = 0
        }
        let notificationCounter = Counter()
        let token = NotificationCenter.default.addObserver(
            forName: .floatTabsExternalCommandsEnabledDidChange,
            object: first,
            queue: nil
        ) { _ in
            notificationCounter.count += 1
        }
        defer { NotificationCenter.default.removeObserver(token) }

        first.externalCommandsEnabled = false
        XCTAssertEqual(notificationCounter.count, 1)
        first.externalCommandsEnabled = false
        XCTAssertEqual(notificationCounter.count, 1)

        let second = AppPreferencesStore(defaults: defaults)
        XCTAssertFalse(second.externalCommandsEnabled)

        second.externalCommandsEnabled = true
        XCTAssertTrue(AppPreferencesStore(defaults: defaults).externalCommandsEnabled)
    }
}
