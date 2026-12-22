import Foundation
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let openPalette = Self("openPalette", default: .init(.s, modifiers: [.control, .option]))
    static let insertSquared = Self("insertSquared", default: .init(.two, modifiers: [.control, .option]))
    static let insertCubed = Self("insertCubed", default: .init(.three, modifiers: [.control, .option]))
}

final class SettingsStore {
    static let shared = SettingsStore()

    private let defaults = UserDefaults.standard
    private let legacyCellsKey = "tinytwo.cells"
    private let cellsByLayoutKey = "tinytwo.cellsByLayout"
    private let iconHiddenKey = "tinytwo.iconHidden"
    private let didOnboardKey = "tinytwo.didOnboard"
    private let extraShortcutsKey = "tinytwo.extraShortcuts"
    private let palettePinnedKey = "tinytwo.palettePinned"

    var cells: [PaletteCell] {
        get {
            migrateLegacyCellsIfNeeded()
            migrateLegacyDefaultGridIfNeeded()
            let layoutID = KeyboardLayout.currentLayoutID()
            if let stored = cellsByLayout()[layoutID], stored.count == GridModel.cellCount {
                return GridModel.refreshedLabels(stored)
            }
            return GridModel.defaultCells
        }
        set {
            migrateLegacyCellsIfNeeded()
            migrateLegacyDefaultGridIfNeeded()
            var all = cellsByLayout()
            all[KeyboardLayout.currentLayoutID()] = newValue
            save(all)
        }
    }

    var iconHidden: Bool {
        get { defaults.bool(forKey: iconHiddenKey) }
        set { defaults.set(newValue, forKey: iconHiddenKey) }
    }

    var didOnboard: Bool {
        get { defaults.bool(forKey: didOnboardKey) }
        set { defaults.set(newValue, forKey: didOnboardKey) }
    }

    var extraShortcuts: [String: Data] {
        get { defaults.dictionary(forKey: extraShortcutsKey) as? [String: Data] ?? [:] }
        set { defaults.set(newValue, forKey: extraShortcutsKey) }
    }

    var palettePinned: Bool {
        get { defaults.bool(forKey: palettePinnedKey) }
        set { defaults.set(newValue, forKey: palettePinnedKey) }
    }

    func migratePaletteShortcutIfNeeded() {
        guard let saved = KeyboardShortcuts.getShortcut(for: .openPalette),
              saved.carbonKeyCode == 10,
              saved.modifiers.contains(.control),
              saved.modifiers.contains(.option),
              saved.modifiers.subtracting([.control, .option, .capsLock, .numericPad, .function]).isEmpty
        else { return }
        KeyboardShortcuts.reset(.openPalette)
    }

    func restoreDefaults() {
        defaults.removeObject(forKey: legacyCellsKey)
        defaults.removeObject(forKey: cellsByLayoutKey)
        extraShortcuts = [:]
        KeyboardShortcuts.reset(.openPalette, .insertSquared, .insertCubed)
        for id in 0..<GridModel.cellCount {
            KeyboardShortcuts.setShortcut(nil, for: .cellShortcut(id))
        }
    }

    private func migrateLegacyDefaultGridIfNeeded() {
        var all = cellsByLayout()
        var changed = false
        for (layoutID, stored) in all {
            guard stored.count == GridModel.cellCount,
                  let characters = KeyboardLayout.characters(forLayoutID: layoutID),
                  GridPlacement.isLegacyDefault(stored, charactersByKeyCode: characters)
            else { continue }
            let labels = KeyboardLayout.labels(forLayoutID: layoutID) ?? [:]
            all[layoutID] = GridPlacement.cells(labelsByKeyCode: labels)
            changed = true
        }
        if changed {
            save(all)
        }
    }

    private func migrateLegacyCellsIfNeeded() {
        guard defaults.object(forKey: cellsByLayoutKey) == nil,
              let data = defaults.data(forKey: legacyCellsKey),
              let decoded = try? JSONDecoder().decode([PaletteCell].self, from: data),
              decoded.count == GridModel.cellCount
        else { return }
        save([KeyboardLayout.currentLayoutID(): decoded])
        defaults.removeObject(forKey: legacyCellsKey)
    }

    private func cellsByLayout() -> [String: [PaletteCell]] {
        guard let data = defaults.data(forKey: cellsByLayoutKey),
              let decoded = try? JSONDecoder().decode([String: [PaletteCell]].self, from: data)
        else { return [:] }
        return decoded
    }

    private func save(_ cells: [String: [PaletteCell]]) {
        if let data = try? JSONEncoder().encode(cells) {
            defaults.set(data, forKey: cellsByLayoutKey)
        }
    }
}

extension KeyboardShortcuts.Name {
    static func cellShortcut(_ id: Int) -> KeyboardShortcuts.Name {
        KeyboardShortcuts.Name("insertCell\(id)")
    }
}
