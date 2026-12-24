import Foundation
import KeyboardShortcuts

struct SuperscriptShortcut {
    let name: KeyboardShortcuts.Name
    let symbol: String
    let digit: String
}

extension KeyboardShortcuts.Name {
    static let openPalette = Self("openPalette")
    static let insertSuperscript1 = Self("insertSuperscript1")
    static let insertSquared = Self("insertSquared")
    static let insertCubed = Self("insertCubed")
    static let insertSuperscript4 = Self("insertSuperscript4")
    static let insertSuperscript5 = Self("insertSuperscript5")
    static let insertSuperscript6 = Self("insertSuperscript6")
    static let insertSuperscript7 = Self("insertSuperscript7")
    static let insertSuperscript8 = Self("insertSuperscript8")
    static let insertSuperscript9 = Self("insertSuperscript9")
    static let insertSuperscript0 = Self("insertSuperscript0")

    static let superscriptShortcuts: [SuperscriptShortcut] = [
        SuperscriptShortcut(name: .insertSuperscript1, symbol: "¹", digit: "1"),
        SuperscriptShortcut(name: .insertSquared, symbol: "²", digit: "2"),
        SuperscriptShortcut(name: .insertCubed, symbol: "³", digit: "3"),
        SuperscriptShortcut(name: .insertSuperscript4, symbol: "⁴", digit: "4"),
        SuperscriptShortcut(name: .insertSuperscript5, symbol: "⁵", digit: "5"),
        SuperscriptShortcut(name: .insertSuperscript6, symbol: "⁶", digit: "6"),
        SuperscriptShortcut(name: .insertSuperscript7, symbol: "⁷", digit: "7"),
        SuperscriptShortcut(name: .insertSuperscript8, symbol: "⁸", digit: "8"),
        SuperscriptShortcut(name: .insertSuperscript9, symbol: "⁹", digit: "9"),
        SuperscriptShortcut(name: .insertSuperscript0, symbol: "⁰", digit: "0")
    ]

    static let superscriptShortcutNames: [KeyboardShortcuts.Name] = superscriptShortcuts.map(\.name)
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

    var extendedPaletteCells: [String?] {
        get { ExtendedPaletteModel.load(from: defaults) }
        set { ExtendedPaletteModel.save(newValue, to: defaults) }
    }

    func prepareDirectShortcuts() {
        _ = KeyboardShortcuts.Name.openPalette
        _ = KeyboardShortcuts.Name.superscriptShortcuts
        migrateFamilyShortcuts()
        refreshCellShortcuts()
    }

    func migratePaletteShortcutIfNeeded() {
        migrateFamilyShortcuts()
    }

    func migrateFamilyShortcuts() {
        migratePaletteShortcut()
        migrateSuperscriptShortcuts()
        migrateCellShortcuts()
    }

    func refreshCellShortcuts() {
        for cell in cells {
            let name = KeyboardShortcuts.Name.cellShortcut(cell.id)
            guard !cell.isEmpty else {
                KeyboardShortcuts.setShortcut(nil, for: name)
                continue
            }
            if let saved = KeyboardShortcuts.getShortcut(for: name),
               isCustomCellShortcut(saved, keyCode: Int(cell.keyCode)) {
                continue
            }
            KeyboardShortcuts.setShortcut(ShortcutFamily.shortcut(keyCode: cell.keyCode), for: name)
        }
    }

    func restoreDefaults() {
        defaults.removeObject(forKey: legacyCellsKey)
        defaults.removeObject(forKey: cellsByLayoutKey)
        // Extended palette cells stay in tinytwo.extendedPalette.
        extraShortcuts = [:]
        KeyboardShortcuts.setShortcut(nil, for: .openPalette)
        for name in KeyboardShortcuts.Name.superscriptShortcutNames {
            KeyboardShortcuts.setShortcut(nil, for: name)
        }
        for id in 0..<GridModel.cellCount {
            KeyboardShortcuts.setShortcut(nil, for: .cellShortcut(id))
        }
        refreshCellShortcuts()
    }

    private func migratePaletteShortcut() {
        guard let saved = KeyboardShortcuts.getShortcut(for: .openPalette) else { return }
        let previousS = ShortcutFamily.isPreviousDefault(
            saved,
            keyCode: KeyboardShortcuts.Key.s.rawValue
        )
        let previousISO = saved.carbonKeyCode == 10 && ShortcutFamily.isControlOptionOnly(saved.modifiers)
        if previousS || previousISO {
            KeyboardShortcuts.setShortcut(nil, for: .openPalette)
        }
    }

    private func migrateSuperscriptShortcuts() {
        for (index, item) in KeyboardShortcuts.Name.superscriptShortcuts.enumerated() {
            let keyCode = Int(GridPlacement.keyCodes[index])
            guard let saved = KeyboardShortcuts.getShortcut(for: item.name) else { continue }
            if ShortcutFamily.isPreviousDefault(saved, keyCode: keyCode)
                || ShortcutFamily.isFamilyDefault(saved, keyCode: keyCode) {
                KeyboardShortcuts.setShortcut(nil, for: item.name)
            }
        }
    }

    private func migrateCellShortcuts() {
        for cell in cells {
            let name = KeyboardShortcuts.Name.cellShortcut(cell.id)
            guard let saved = KeyboardShortcuts.getShortcut(for: name),
                  ShortcutFamily.isPreviousDefault(saved, keyCode: Int(cell.keyCode))
            else { continue }
            KeyboardShortcuts.setShortcut(ShortcutFamily.shortcut(keyCode: cell.keyCode), for: name)
        }
    }

    private func isCustomCellShortcut(_ shortcut: KeyboardShortcuts.Shortcut, keyCode: Int) -> Bool {
        !ShortcutFamily.isPreviousDefault(shortcut, keyCode: keyCode)
            && !ShortcutFamily.isFamilyDefault(shortcut, keyCode: keyCode)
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
