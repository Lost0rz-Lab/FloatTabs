import AppKit

enum MenuBarDisplayMode: String, CaseIterable, Equatable, Codable {
    case iconAndName
    case iconOnly

    var displayName: String {
        switch self {
        case .iconAndName: return L10n.tr("Icon + Name", "图标与名称")
        case .iconOnly: return L10n.tr("Icon Only", "仅图标")
        }
    }
}

enum AppAppearanceMode: String, CaseIterable, Equatable, Codable {
    case system
    case light
    case dark

    var displayName: String {
        switch self {
        case .system: return L10n.tr("System", "跟随系统")
        case .light: return L10n.tr("Light", "浅色")
        case .dark: return L10n.tr("Dark", "深色")
        }
    }

    var appKitAppearance: NSAppearance? {
        switch self {
        case .system:
            return nil
        case .light:
            return NSAppearance(named: .aqua)
        case .dark:
            return NSAppearance(named: .darkAqua)
        }
    }
}

enum PanelBorderTheme: String, CaseIterable, Equatable, Codable {
    case rainbow
    case blue
    case purple
    case pink
    case red
    case orange
    case yellow
    case green
    case graphite
    case custom

    var displayName: String {
        switch self {
        case .rainbow: return L10n.tr("Rainbow", "彩虹")
        case .blue: return L10n.tr("Blue", "蓝色")
        case .purple: return L10n.tr("Purple", "紫色")
        case .pink: return L10n.tr("Pink", "粉色")
        case .red: return L10n.tr("Red", "红色")
        case .orange: return L10n.tr("Orange", "橙色")
        case .yellow: return L10n.tr("Yellow", "黄色")
        case .green: return L10n.tr("Green", "绿色")
        case .graphite: return L10n.tr("Graphite", "石墨灰")
        case .custom: return L10n.tr("Custom…", "自定义…")
        }
    }

    var solidColor: NSColor? {
        switch self {
        case .rainbow, .custom: return nil
        case .blue: return .systemBlue
        case .purple: return .systemPurple
        case .pink: return .systemPink
        case .red: return .systemRed
        case .orange: return .systemOrange
        case .yellow: return .systemYellow
        case .green: return .systemGreen
        case .graphite: return .systemGray
        }
    }
}

enum PanelWindowSizeMode: String, CaseIterable, Equatable, Codable {
    case perWebApp
    case fixed

    var displayName: String {
        switch self {
        case .perWebApp: return L10n.tr("Per Web App", "按网页应用")
        case .fixed: return L10n.tr("Fixed", "固定尺寸")
        }
    }
}

extension Notification.Name {
    static let floatTabsAttentionStyleDidChange = Notification.Name(
        "FloatTabs.attentionStyleDidChange"
    )
    static let floatTabsAppearanceDidChange = Notification.Name(
        "FloatTabs.appearanceDidChange"
    )
    static let floatTabsBorderPreferenceDidChange = Notification.Name(
        "FloatTabs.borderPreferenceDidChange"
    )
    static let floatTabsWindowSizeModeDidChange = Notification.Name(
        "FloatTabs.windowSizeModeDidChange"
    )
    static let floatTabsWindowPresetsDidChange = Notification.Name("FloatTabs.windowPresetsDidChange")
    static let floatTabsFixedWindowSizeDidChange = Notification.Name(
        "FloatTabs.fixedWindowSizeDidChange"
    )
    static let floatTabsMenuBarDisplayModeDidChange = Notification.Name(
        "FloatTabs.menuBarDisplayModeDidChange"
    )
    static let floatTabsExternalCommandsEnabledDidChange = Notification.Name(
        "FloatTabs.externalCommandsEnabledDidChange"
    )
    static let floatTabsRuntimeDiagnosticsModeDidChange = Notification.Name(
        "FloatTabs.runtimeDiagnosticsModeDidChange"
    )
    static let floatTabsLongTermPerformanceObservationEnabledDidChange = Notification.Name(
        "FloatTabs.longTermPerformanceObservationEnabledDidChange"
    )
    static let floatTabsAttentionPaletteDidChange = Notification.Name(
        "FloatTabs.attentionPaletteDidChange"
    )
}

@MainActor
final class AppPreferencesStore {
    static let appearanceKey = "FloatTabs.appearanceMode"
    static let appLanguageKey = "FloatTabs.appLanguage"
    static let followPreferredSizeKey = "FloatTabs.followTabPreferredSize"
    static let borderThemeKey = "FloatTabs.borderTheme"
    static let customBorderColorKey = "FloatTabs.customBorderColor"
    static let railCollapsedKey = "FloatTabs.railCollapsed"
    static let fixedViewportWidthKey = "FloatTabs.fixedViewportWidth"
    static let fixedViewportHeightKey = "FloatTabs.fixedViewportHeight"
    static let fixedViewportFractionKey = "FloatTabs.fixedViewportFraction"
    static let fixedViewportPresetKey = "FloatTabs.fixedViewportPreset"
    static let windowSizePresetsKey = "FloatTabs.windowSizePresets.v1"
    static let unreadableWindowPresetsRecoveryKey = "FloatTabs.windowSizePresets.recovery"
    static let fixedWindowPresetIDKey = "FloatTabs.fixedWindowPresetID"
    static let savedCustomViewportFractionKey = "FloatTabs.savedCustomViewportFraction"
    static let menuBarDisplayModeKey = "FloatTabs.menuBarDisplayMode"
    static let attentionSoundEnabledKey = "FloatTabs.attentionSoundEnabled"
    static let attentionSoundNameKey = "FloatTabs.attentionSoundName"
    static let attentionSoundVolumeKey = "FloatTabs.attentionSoundVolume"
    static let attentionSoundSourceKindKey = "FloatTabs.attentionSoundSourceKind"
    static let customAttentionSoundLibraryKey =
        "FloatTabs.customAttentionSoundLibrary"
    static let selectedCustomAttentionSoundIDKey =
        "FloatTabs.selectedCustomAttentionSoundID"
    static let attentionStyleKey = "FloatTabs.unreadTabAttentionStyle"
    static let attentionPaletteKey = "FloatTabs.unreadTabAttentionPalette"
    static let websiteCacheAutomaticCleanupEnabledKey =
        "FloatTabs.websiteCache.automaticCleanupEnabled"
    static let websiteCacheRetentionDaysKey = "FloatTabs.websiteCache.retentionDays"
    static let websiteCacheMaximumEstimatedBytesKey =
        "FloatTabs.websiteCache.maximumEstimatedBytes"
    static let websiteCacheTargetEstimatedBytesKey =
        "FloatTabs.websiteCache.targetEstimatedBytes"
    static let websiteCacheMinimumCleanupIntervalKey =
        "FloatTabs.websiteCache.minimumCleanupInterval"
    static let websiteCacheRecentUseProtectionKey =
        "FloatTabs.websiteCache.recentUseProtection"
    static let externalCommandsEnabledKey =
        "FloatTabs.externalCommandsEnabled"
    static let runtimeDiagnosticsModeKey = "FloatTabs.runtimeDiagnostics.mode"
    static let longTermPerformanceObservationEnabledKey =
        "FloatTabs.longTermPerformanceObservation.enabled"
    static let defaultCustomBorderColorHex = "#0A84FFFF"
    static let defaultFixedViewportSize = CGSize(width: 600, height: 820)
    static let minimumFixedViewportSize = CGSize(width: 320, height: 400)

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        // Upgrade the actual legacy slot once. Leave a fresh installation
        // lazy and never treat an existing empty library as uninitialized.
        if defaults.object(forKey: Self.windowSizePresetsKey) == nil,
           let data = defaults.data(forKey: Self.savedCustomViewportFractionKey),
           let legacy = try? JSONDecoder().decode(ViewportFraction.self, from: data),
           let migrated = try? JSONEncoder().encode(WindowSizePreset.migrated(legacy: legacy)) {
            defaults.set(migrated, forKey: Self.windowSizePresetsKey)
        }
    }

    var appearanceMode: AppAppearanceMode {
        get {
            guard let raw = defaults.string(forKey: Self.appearanceKey),
                  let mode = AppAppearanceMode(rawValue: raw) else {
                return .system
            }
            return mode
        }
        set {
            defaults.set(newValue.rawValue, forKey: Self.appearanceKey)
            applyAppearance(newValue)
        }
    }

    var appLanguage: AppLanguage {
        get {
            guard let raw = defaults.string(forKey: Self.appLanguageKey),
                  let language = AppLanguage(rawValue: raw) else {
                return .system
            }
            return language
        }
        set {
            let previous = appLanguage
            defaults.set(newValue.rawValue, forKey: Self.appLanguageKey)
            guard newValue != previous else { return }
            NotificationCenter.default.post(
                name: .floatTabsAppLanguageDidChange,
                object: self
            )
        }
    }

    var runtimeDiagnosticsMode: RuntimeDiagnosticMode {
        get {
            guard let raw = defaults.string(forKey: Self.runtimeDiagnosticsModeKey),
                  let mode = RuntimeDiagnosticMode(rawValue: raw) else {
                return .standard
            }
            return mode
        }
        set {
            guard newValue != runtimeDiagnosticsMode else { return }
            defaults.set(newValue.rawValue, forKey: Self.runtimeDiagnosticsModeKey)
            NotificationCenter.default.post(
                name: .floatTabsRuntimeDiagnosticsModeDidChange,
                object: self
            )
        }
    }

    var longTermPerformanceObservationEnabled: Bool {
        get { defaults.bool(forKey: Self.longTermPerformanceObservationEnabledKey) }
        set {
            guard newValue != longTermPerformanceObservationEnabled else { return }
            defaults.set(newValue, forKey: Self.longTermPerformanceObservationEnabledKey)
            NotificationCenter.default.post(
                name: .floatTabsLongTermPerformanceObservationEnabledDidChange,
                object: self
            )
        }
    }

    var isLongTermPerformanceObservationEffective: Bool {
        longTermPerformanceObservationEnabled && runtimeDiagnosticsMode != .off
    }

    var menuBarDisplayMode: MenuBarDisplayMode {
        get {
            guard let raw = defaults.string(forKey: Self.menuBarDisplayModeKey),
                  let mode = MenuBarDisplayMode(rawValue: raw) else {
                return .iconAndName
            }
            return mode
        }
        set {
            guard newValue != menuBarDisplayMode else { return }
            defaults.set(newValue.rawValue, forKey: Self.menuBarDisplayModeKey)
            NotificationCenter.default.post(
                name: .floatTabsMenuBarDisplayModeDidChange,
                object: self
            )
        }
    }

    /// Compatibility property retained for RC1 backup documents and callers.
    /// true == each Web App owns a preferred viewport; false == one fixed panel.
    var followPreferredSize: Bool {
        get {
            guard defaults.object(forKey: Self.followPreferredSizeKey) != nil else {
                return true
            }
            return defaults.bool(forKey: Self.followPreferredSizeKey)
        }
        set {
            guard newValue != followPreferredSize else { return }
            defaults.set(newValue, forKey: Self.followPreferredSizeKey)
            NotificationCenter.default.post(
                name: .floatTabsWindowSizeModeDidChange,
                object: self
            )
        }
    }

    var windowSizeMode: PanelWindowSizeMode {
        get { followPreferredSize ? .perWebApp : .fixed }
        set { followPreferredSize = newValue == .perWebApp }
    }

    /// Nil means unreadable persisted data. Empty is a valid user-owned library.
    private var decodedWindowPresets: [WindowSizePreset]? {
        guard defaults.object(forKey: Self.windowSizePresetsKey) != nil else {
            return WindowSizePreset.migrated(legacy: savedCustomViewportFraction)
        }
        guard let data = defaults.data(forKey: Self.windowSizePresetsKey),
              let presets = try? JSONDecoder().decode([WindowSizePreset].self, from: data),
              WindowSizePreset.valid(presets) else { return nil }
        return presets
    }

    var windowSizePresets: [WindowSizePreset] { decodedWindowPresets ?? [] }
    var canEditWindowPresets: Bool { decodedWindowPresets != nil }

    @discardableResult
    private func storeWindowPresets(_ presets: [WindowSizePreset]) -> Bool {
        guard WindowSizePreset.valid(presets),
              let data = try? JSONEncoder().encode(presets) else { return false }
        defaults.set(data, forKey: Self.windowSizePresetsKey)
        NotificationCenter.default.post(name: .floatTabsWindowPresetsDidChange, object: self)
        return true
    }

    @discardableResult
    func saveWindowPreset(name: String, fraction: ViewportFraction, replacingID: String? = nil) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, var presets = decodedWindowPresets else { return false }
        let key = WindowSizePreset.nameKey(trimmed)
        if let replacingID {
            guard let index = presets.firstIndex(where: { $0.id == replacingID }),
                  !presets.contains(where: { $0.id != replacingID && WindowSizePreset.nameKey($0.displayName) == key }) else { return false }
            if trimmed != presets[index].displayName { presets[index].name = trimmed }
            presets[index].standard = nil
            presets[index].fraction = fraction
        } else {
            guard !presets.contains(where: { WindowSizePreset.nameKey($0.displayName) == key }) else { return false }
            let id = WindowSizePreset.factoryID(forName: trimmed) ?? UUID().uuidString
            guard !presets.contains(where: { $0.id == id }) else { return false }
            presets.append(.init(id: id, name: trimmed, standard: nil, fraction: fraction))
        }
        return storeWindowPresets(presets)
    }

    @discardableResult
    func renameWindowPreset(id: String, name: String) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, var presets = decodedWindowPresets,
              let index = presets.firstIndex(where: { $0.id == id }),
              !presets.contains(where: { $0.id != id && WindowSizePreset.nameKey($0.displayName) == WindowSizePreset.nameKey(trimmed) }) else { return false }
        presets[index].name = trimmed
        return storeWindowPresets(presets)
    }

    @discardableResult
    func deleteWindowPreset(id: String) -> Bool {
        guard var presets = decodedWindowPresets,
              let index = presets.firstIndex(where: { $0.id == id }) else { return false }
        presets.remove(at: index)
        return storeWindowPresets(presets)
    }

    @discardableResult
    func resetFactoryWindowPresets() -> Bool {
        guard let presets = decodedWindowPresets else { return false }
        let factory = WindowSizePreset.factory
        let custom = presets.filter { item in !factory.contains(where: { $0.id == item.id }) }
        return storeWindowPresets(factory + custom)
    }

    /// Only called after explicit user confirmation. Preserve the unreadable
    /// payload separately; neither applied window snapshots nor other preferences change.
    @discardableResult
    func recoverUnreadableWindowPresets() -> Bool {
        guard !canEditWindowPresets,
              let raw = defaults.object(forKey: Self.windowSizePresetsKey) else { return false }
        var archive = defaults.array(forKey: Self.unreadableWindowPresetsRecoveryKey) ?? []
        archive.append(raw)
        defaults.set(archive, forKey: Self.unreadableWindowPresetsRecoveryKey)
        return storeWindowPresets(WindowSizePreset.factory)
    }

    var fixedWindowPresetID: String? { defaults.string(forKey: Self.fixedWindowPresetIDKey) }

    func applyFixedWindowPreset(_ preset: WindowSizePreset, visibleFrame: CGRect) {
        let size = ScreenPositioning.responsiveViewport(preset: preset.standard ?? .custom,
            custom: preset.fraction, legacySize: fixedViewportSize, visibleFrame: visibleFrame)
        if let standard = preset.standard, let nominal = standard.size {
            setFixedViewport(size: nominal, fraction: nil, standard: standard, presetID: preset.id)
        } else {
            setFixedViewport(size: size, fraction: preset.fraction, presetID: preset.id)
        }
    }

    /// Legacy shared Custom slot, read only for upgrade/older backup compatibility.
    var savedCustomViewportFraction: ViewportFraction? {
        get {
            guard let data = defaults.data(forKey: Self.savedCustomViewportFractionKey) else { return nil }
            return try? JSONDecoder().decode(ViewportFraction.self, from: data)
        }
        set {
            if let newValue, let data = try? JSONEncoder().encode(newValue) {
                defaults.set(data, forKey: Self.savedCustomViewportFractionKey)
            } else {
                defaults.removeObject(forKey: Self.savedCustomViewportFractionKey)
            }
        }
    }

    /// The shared viewport used only while Fixed mode is active. It never
    /// replaces or normalizes any Web App's own renderingProfile viewport.
    var fixedViewportFraction: ViewportFraction? {
        get {
            guard let data = defaults.data(forKey: Self.fixedViewportFractionKey) else { return nil }
            return try? JSONDecoder().decode(ViewportFraction.self, from: data)
        }
        set {
            defaults.removeObject(forKey: Self.fixedWindowPresetIDKey)
            if let newValue, let data = try? JSONEncoder().encode(newValue) {
                defaults.set(data, forKey: Self.fixedViewportFractionKey)
                defaults.set(SimpleViewportPreset.custom.rawValue, forKey: Self.fixedViewportPresetKey)
            } else {
                defaults.removeObject(forKey: Self.fixedViewportFractionKey)
                defaults.removeObject(forKey: Self.fixedViewportPresetKey)
            }
            NotificationCenter.default.post(name: .floatTabsFixedWindowSizeDidChange, object: self)
        }
    }

    var fixedViewportPreset: SimpleViewportPreset {
        if fixedViewportFraction != nil { return .custom }
        if let raw = defaults.string(forKey: Self.fixedViewportPresetKey),
           let preset = SimpleViewportPreset(rawValue: raw) {
            return preset.presentationPreset
        }
        return (SimpleViewportPreset.matching(fixedViewportSize) ?? .custom).presentationPreset
    }

    var fixedViewportSize: CGSize {
        get {
            guard defaults.object(forKey: Self.fixedViewportWidthKey) != nil,
                  defaults.object(forKey: Self.fixedViewportHeightKey) != nil else {
                return Self.defaultFixedViewportSize
            }
            let value = CGSize(
                width: defaults.double(forKey: Self.fixedViewportWidthKey),
                height: defaults.double(forKey: Self.fixedViewportHeightKey)
            )
            return Self.normalizedFixedViewportSize(value)
        }
        set {
            let normalized = Self.normalizedFixedViewportSize(newValue)
            let current = fixedViewportSize
            let hadFraction = fixedViewportFraction != nil
            let preset = (SimpleViewportPreset.matching(normalized) ?? .custom).presentationPreset
            let changedPreset = fixedViewportPreset != preset
            defaults.removeObject(forKey: Self.fixedViewportFractionKey)
            defaults.removeObject(forKey: Self.fixedWindowPresetIDKey)
            defaults.set(preset.rawValue, forKey: Self.fixedViewportPresetKey)
            guard hadFraction || changedPreset || !hasStoredFixedViewportSize
                    || abs(current.width - normalized.width) > 0.001
                    || abs(current.height - normalized.height) > 0.001 else {
                return
            }
            defaults.set(Double(normalized.width), forKey: Self.fixedViewportWidthKey)
            defaults.set(Double(normalized.height), forKey: Self.fixedViewportHeightKey)
            NotificationCenter.default.post(
                name: .floatTabsFixedWindowSizeDidChange,
                object: self
            )
        }
    }

    /// Commit the fixed size pair together; observers never see half a resize.
    func setFixedViewport(size: CGSize, fraction: ViewportFraction?,
                          standard: SimpleViewportPreset = .custom, presetID: String? = nil) {
        let normalized = Self.normalizedFixedViewportSize(size)
        defaults.set((fraction == nil ? standard : .custom).rawValue, forKey: Self.fixedViewportPresetKey)
        if let presetID { defaults.set(presetID, forKey: Self.fixedWindowPresetIDKey) }
        else { defaults.removeObject(forKey: Self.fixedWindowPresetIDKey) }
        defaults.set(Double(normalized.width), forKey: Self.fixedViewportWidthKey)
        defaults.set(Double(normalized.height), forKey: Self.fixedViewportHeightKey)
        if let fraction, let data = try? JSONEncoder().encode(fraction) {
            defaults.set(data, forKey: Self.fixedViewportFractionKey)
        } else {
            defaults.removeObject(forKey: Self.fixedViewportFractionKey)
        }
        NotificationCenter.default.post(name: .floatTabsFixedWindowSizeDidChange, object: self)
    }

    /// Restore the complete sizing configuration before notifying the controller.
    func restoreWindowSizing(followPreferredSize: Bool, fixedSize: CGSize?,
                             fixedFraction: ViewportFraction?, savedCustom: ViewportFraction?,
                             fixedPreset: SimpleViewportPreset? = nil,
                             presets: [WindowSizePreset]? = nil, fixedPresetID: String? = nil) {
        let restoredPresets = presets ?? WindowSizePreset.migrated(legacy: savedCustom)
        guard WindowSizePreset.valid(restoredPresets) else { return }
        defaults.set(followPreferredSize, forKey: Self.followPreferredSizeKey)
        if let fixedSize {
            let normalized = Self.normalizedFixedViewportSize(fixedSize)
            defaults.set(Double(normalized.width), forKey: Self.fixedViewportWidthKey)
            defaults.set(Double(normalized.height), forKey: Self.fixedViewportHeightKey)
        } else {
            defaults.removeObject(forKey: Self.fixedViewportWidthKey)
            defaults.removeObject(forKey: Self.fixedViewportHeightKey)
        }
        if let fixedFraction, let data = try? JSONEncoder().encode(fixedFraction) {
            defaults.set(data, forKey: Self.fixedViewportFractionKey)
        } else {
            defaults.removeObject(forKey: Self.fixedViewportFractionKey)
        }
        if let fixedPreset, fixedSize != nil || fixedFraction != nil {
            defaults.set((fixedFraction != nil ? SimpleViewportPreset.custom : fixedPreset.presentationPreset).rawValue,
                         forKey: Self.fixedViewportPresetKey)
        } else {
            defaults.removeObject(forKey: Self.fixedViewportPresetKey)
        }
        savedCustomViewportFraction = savedCustom
        if let fixedPresetID { defaults.set(fixedPresetID, forKey: Self.fixedWindowPresetIDKey) }
        else { defaults.removeObject(forKey: Self.fixedWindowPresetIDKey) }
        // Backup decode validates the list before any profile mutation.
        _ = storeWindowPresets(restoredPresets)
        NotificationCenter.default.post(name: .floatTabsWindowSizeModeDidChange, object: self)
    }

    var hasStoredFixedViewportSize: Bool {
        fixedViewportFraction != nil || (defaults.object(forKey: Self.fixedViewportWidthKey) != nil
            && defaults.object(forKey: Self.fixedViewportHeightKey) != nil)
    }

    var borderTheme: PanelBorderTheme {
        get {
            guard let raw = defaults.string(forKey: Self.borderThemeKey),
                  let value = PanelBorderTheme(rawValue: raw) else {
                return .rainbow
            }
            return value
        }
        set {
            guard newValue != borderTheme else { return }
            defaults.set(newValue.rawValue, forKey: Self.borderThemeKey)
            notifyBorderChange()
        }
    }

    var isTabRailCollapsed: Bool {
        get { defaults.bool(forKey: Self.railCollapsedKey) }
        set { defaults.set(newValue, forKey: Self.railCollapsedKey) }
    }

    /// The shipped default for `attentionSoundName`. Nonisolated so backup
    /// resolution can share the exact same constant as the live store.
    nonisolated static var defaultAttentionSoundName: String { "Ping" }

    var attentionSoundEnabled: Bool {
        get {
            guard defaults.object(forKey: Self.attentionSoundEnabledKey) != nil else {
                return true
            }
            return defaults.bool(forKey: Self.attentionSoundEnabledKey)
        }
        set { defaults.set(newValue, forKey: Self.attentionSoundEnabledKey) }
    }

    var attentionStyle: TabAttentionStyle {
        get { TabAttentionStyle.compatibleStoredValue(defaults.string(forKey: Self.attentionStyleKey)) }
        set {
            let oldRaw = defaults.string(forKey: Self.attentionStyleKey)
            let previousStyle = attentionStyle
            // Preserve the visual color family of old Draft presets as their
            // old single value becomes two independent preferences.
            if defaults.object(forKey: Self.attentionPaletteKey) == nil,
               let oldPalette = TabAttentionPalette.compatibilityPalette(for: oldRaw) {
                defaults.set(oldPalette.rawValue, forKey: Self.attentionPaletteKey)
            }
            guard newValue != previousStyle
                    || defaults.string(forKey: Self.attentionStyleKey) != newValue.rawValue else {
                return
            }
            defaults.set(newValue.rawValue, forKey: Self.attentionStyleKey)
            guard newValue != previousStyle else { return }
            NotificationCenter.default.post(
                name: .floatTabsAttentionStyleDidChange,
                object: self
            )
        }
    }

    var attentionPalette: TabAttentionPalette {
        get {
            if defaults.object(forKey: Self.attentionPaletteKey) != nil {
                guard let raw = defaults.string(forKey: Self.attentionPaletteKey),
                      let palette = TabAttentionPalette(rawValue: raw) else {
                    return .red
                }
                return palette
            }
            return TabAttentionPalette.compatibilityPalette(
                for: defaults.string(forKey: Self.attentionStyleKey)
            ) ?? .red
        }
        set {
            let previousPalette = attentionPalette
            guard newValue != previousPalette
                    || defaults.string(forKey: Self.attentionPaletteKey) != newValue.rawValue else {
                return
            }
            defaults.set(newValue.rawValue, forKey: Self.attentionPaletteKey)
            guard newValue != previousPalette else { return }
            NotificationCenter.default.post(
                name: .floatTabsAttentionPaletteDidChange,
                object: self
            )
        }
    }

    var attentionSoundName: String {
        get {
            let raw = defaults.string(forKey: Self.attentionSoundNameKey)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard let raw, !raw.isEmpty else {
                return Self.defaultAttentionSoundName
            }
            return raw
        }
        set {
            let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return }
            defaults.set(trimmed, forKey: Self.attentionSoundNameKey)
        }
    }

    /// Stored and exposed as 0...1; the Settings slider maps to 0...100.
    var attentionSoundVolume: Double {
        get {
            guard defaults.object(forKey: Self.attentionSoundVolumeKey) != nil else {
                return 1
            }
            return Self.normalizedAttentionSoundVolume(
                defaults.double(forKey: Self.attentionSoundVolumeKey)
            )
        }
        set {
            defaults.set(
                Self.normalizedAttentionSoundVolume(newValue),
                forKey: Self.attentionSoundVolumeKey
            )
        }
    }

    /// The system sound name remains independent from the active source so it
    /// can continue to serve as the configured system choice and custom-sound
    /// fallback input without being overloaded with a file path.
    var attentionSoundSourceKind: AttentionSoundSourceKind {
        get {
            guard let raw = defaults.string(forKey: Self.attentionSoundSourceKindKey),
                  let kind = AttentionSoundSourceKind(rawValue: raw) else {
                return .system
            }
            return kind
        }
        set {
            defaults.set(newValue.rawValue, forKey: Self.attentionSoundSourceKindKey)
        }
    }

    var customAttentionSoundLibrary: [CustomAttentionSoundAsset] {
        get {
            guard let data = defaults.data(forKey: Self.customAttentionSoundLibraryKey),
                  let assets = try? JSONDecoder().decode(
                    [CustomAttentionSoundAsset].self,
                    from: data
                  ) else {
                return []
            }
            return assets
        }
        set {
            guard let data = try? JSONEncoder().encode(newValue) else { return }
            defaults.set(data, forKey: Self.customAttentionSoundLibraryKey)
        }
    }

    var selectedCustomAttentionSoundID: UUID? {
        get {
            guard let raw = defaults.string(forKey: Self.selectedCustomAttentionSoundIDKey) else {
                return nil
            }
            return UUID(uuidString: raw)
        }
        set {
            if let newValue {
                defaults.set(newValue.uuidString, forKey: Self.selectedCustomAttentionSoundIDKey)
            } else {
                defaults.removeObject(forKey: Self.selectedCustomAttentionSoundIDKey)
            }
        }
    }

    func customAttentionSoundAsset(id: UUID) -> CustomAttentionSoundAsset? {
        customAttentionSoundLibrary.first { $0.id == id }
    }

    func appendCustomAttentionSoundAssets(_ assets: [CustomAttentionSoundAsset]) {
        guard !assets.isEmpty else { return }
        customAttentionSoundLibrary += assets
    }

    @discardableResult
    func removeCustomAttentionSoundAsset(id: UUID) -> CustomAttentionSoundAsset? {
        var library = customAttentionSoundLibrary
        guard let index = library.firstIndex(where: { $0.id == id }) else { return nil }
        let removed = library.remove(at: index)
        customAttentionSoundLibrary = library
        return removed
    }

    /// Cache policy is persisted as operational app preferences, separate from
    /// FloatTabsBackupPreferences so website-data metadata never enters a user
    /// backup. Every value is normalized on read and write.
    var websiteCachePolicy: WebsiteCachePolicy {
        get {
            let enabled: Bool
            if defaults.object(forKey: Self.websiteCacheAutomaticCleanupEnabledKey) == nil {
                enabled = WebsiteCachePolicy.default.automaticCleanupEnabled
            } else {
                enabled = defaults.bool(forKey: Self.websiteCacheAutomaticCleanupEnabledKey)
            }

            let retention: Int?
            if defaults.object(forKey: Self.websiteCacheRetentionDaysKey) == nil {
                retention = WebsiteCachePolicy.default.retentionDays
            } else {
                let raw = defaults.integer(forKey: Self.websiteCacheRetentionDaysKey)
                retention = raw == -1 ? nil : raw
            }

            let maximum: Int64?
            if defaults.object(forKey: Self.websiteCacheMaximumEstimatedBytesKey) == nil {
                maximum = WebsiteCachePolicy.default.maximumEstimatedBytes
            } else {
                let raw = defaults.integer(forKey: Self.websiteCacheMaximumEstimatedBytesKey)
                maximum = raw == -1
                    ? nil
                    : (raw > 0 ? Int64(raw) : WebsiteCachePolicy.defaultMaximumEstimatedBytes)
            }

            let target = normalizedPositiveInteger(
                forKey: Self.websiteCacheTargetEstimatedBytesKey,
                fallback: WebsiteCachePolicy.defaultTargetEstimatedBytes
            )
            let interval = normalizedNonNegativeDouble(
                forKey: Self.websiteCacheMinimumCleanupIntervalKey,
                fallback: WebsiteCachePolicy.defaultMinimumCleanupInterval
            )
            let recentProtection = normalizedNonNegativeDouble(
                forKey: Self.websiteCacheRecentUseProtectionKey,
                fallback: WebsiteCachePolicy.defaultRecentUseProtection
            )

            return WebsiteCachePolicy(
                automaticCleanupEnabled: enabled,
                retentionDays: retention,
                maximumEstimatedBytes: maximum,
                targetEstimatedBytes: target,
                minimumCleanupInterval: interval,
                recentUseProtection: recentProtection
            ).normalized()
        }
        set {
            let policy = newValue.normalized()
            defaults.set(
                policy.automaticCleanupEnabled,
                forKey: Self.websiteCacheAutomaticCleanupEnabledKey
            )
            defaults.set(
                policy.retentionDays ?? -1,
                forKey: Self.websiteCacheRetentionDaysKey
            )
            defaults.set(
                policy.maximumEstimatedBytes ?? -1,
                forKey: Self.websiteCacheMaximumEstimatedBytesKey
            )
            defaults.set(
                policy.targetEstimatedBytes,
                forKey: Self.websiteCacheTargetEstimatedBytesKey
            )
            defaults.set(
                policy.minimumCleanupInterval,
                forKey: Self.websiteCacheMinimumCleanupIntervalKey
            )
            defaults.set(
                policy.recentUseProtection,
                forKey: Self.websiteCacheRecentUseProtectionKey
            )
        }
    }

    var externalCommandsEnabled: Bool {
        get {
            guard defaults.object(forKey: Self.externalCommandsEnabledKey) != nil else {
                return true
            }
            return defaults.bool(forKey: Self.externalCommandsEnabledKey)
        }
        set {
            guard newValue != externalCommandsEnabled else { return }
            defaults.set(newValue, forKey: Self.externalCommandsEnabledKey)
            NotificationCenter.default.post(
                name: .floatTabsExternalCommandsEnabledDidChange,
                object: self
            )
        }
    }

    /// The canonical clamp every attention-sound volume passes through —
    /// store access, backup restore, and playback. Out-of-range values
    /// clamp to the nearest bound; non-finite values resolve to full
    /// volume so a corrupt value can never poison `NSSound` with NaN.
    nonisolated static func normalizedAttentionSoundVolume(_ raw: Double) -> Double {
        guard raw.isFinite else { return 1 }
        return min(max(raw, 0), 1)
    }

    private func normalizedPositiveInteger(forKey key: String, fallback: Int64) -> Int64 {
        guard defaults.object(forKey: key) != nil else { return fallback }
        let value = defaults.integer(forKey: key)
        return value > 0 ? Int64(value) : fallback
    }

    private func normalizedNonNegativeDouble(forKey key: String, fallback: Double) -> Double {
        guard let value = defaults.object(forKey: key) as? NSNumber else { return fallback }
        let doubleValue = value.doubleValue
        guard doubleValue.isFinite, doubleValue >= 0 else { return fallback }
        return doubleValue
    }

    var customBorderColorHex: String {
        get {
            let raw = defaults.string(forKey: Self.customBorderColorKey)
                ?? Self.defaultCustomBorderColorHex
            return Self.normalizedColorHex(raw) ?? Self.defaultCustomBorderColorHex
        }
        set {
            guard let normalized = Self.normalizedColorHex(newValue),
                  normalized != customBorderColorHex else { return }
            defaults.set(normalized, forKey: Self.customBorderColorKey)
            notifyBorderChange()
        }
    }

    var customBorderColor: NSColor {
        get { Self.color(fromHex: customBorderColorHex) ?? .systemBlue }
        set {
            guard let hex = Self.hex(from: newValue) else { return }
            customBorderColorHex = hex
        }
    }

    func applyStoredAppearance() {
        applyAppearance(appearanceMode)
    }

    func applyStoredLanguage(postNotification: Bool = false) {
        AppLocalization.apply(appLanguage, postNotification: postNotification)
    }

    private func applyAppearance(_ mode: AppAppearanceMode) {
        NSApp.appearance = mode.appKitAppearance
        // AppKit updates effectiveAppearance on the following run-loop turn.
        // Notify layer-backed controls after that propagation so their cached
        // CGColors are resolved in the new Light/Dark appearance immediately.
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            NotificationCenter.default.post(
                name: .floatTabsAppearanceDidChange,
                object: self
            )
        }
    }

    private func notifyBorderChange() {
        NotificationCenter.default.post(
            name: .floatTabsBorderPreferenceDidChange,
            object: self
        )
    }

    static func normalizedFixedViewportSize(_ proposed: CGSize) -> CGSize {
        guard proposed.width.isFinite,
              proposed.height.isFinite,
              proposed.width > 0,
              proposed.height > 0 else {
            return defaultFixedViewportSize
        }
        return CGSize(
            width: max(proposed.width, minimumFixedViewportSize.width),
            height: max(proposed.height, minimumFixedViewportSize.height)
        )
    }

    static func normalizedColorHex(_ raw: String) -> String? {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let body = value.hasPrefix("#") ? String(value.dropFirst()) : value
        let validHex = CharacterSet(charactersIn: "0123456789ABCDEF")
        guard body.count == 6 || body.count == 8,
              body.unicodeScalars.allSatisfy({ validHex.contains($0) }) else {
            return nil
        }
        return "#" + body + (body.count == 6 ? "FF" : "")
    }

    static func color(fromHex raw: String) -> NSColor? {
        guard let normalized = normalizedColorHex(raw) else { return nil }
        let body = String(normalized.dropFirst())
        guard let value = UInt64(body, radix: 16) else { return nil }
        let red = CGFloat((value >> 24) & 0xFF) / 255
        let green = CGFloat((value >> 16) & 0xFF) / 255
        let blue = CGFloat((value >> 8) & 0xFF) / 255
        let alpha = CGFloat(value & 0xFF) / 255
        return NSColor(srgbRed: red, green: green, blue: blue, alpha: alpha)
    }

    static func hex(from color: NSColor) -> String? {
        guard let srgb = color.usingColorSpace(.sRGB) else { return nil }
        let red = Int(round(srgb.redComponent * 255))
        let green = Int(round(srgb.greenComponent * 255))
        let blue = Int(round(srgb.blueComponent * 255))
        let alpha = Int(round(srgb.alphaComponent * 255))
        return String(format: "#%02X%02X%02X%02X", red, green, blue, alpha)
    }
}
