import Foundation
import KeyboardShortcuts

struct SuperscriptShortcut {
    let name: KeyboardShortcuts.Name
    let symbol: String
    let digit: String
}

extension KeyboardShortcuts.Name {
    static let openPalette = Self("openPalette", default: .init(.s, modifiers: [.control, .option]))
    static let insertSuperscript1 = Self("insertSuperscript1", default: .init(.one, modifiers: [.control, .option]))
    static let insertSquared = Self("insertSquared", default: .init(.two, modifiers: [.control, .option]))
    static let insertCubed = Self("insertCubed", default: .init(.three, modifiers: [.control, .option]))
    static let insertSuperscript4 = Self("insertSuperscript4", default: .init(.four, modifiers: [.control, .option]))
    static let insertSuperscript5 = Self("insertSuperscript5", default: .init(.five, modifiers: [.control, .option]))
    static let insertSuperscript6 = Self("insertSuperscript6", default: .init(.six, modifiers: [.control, .option]))
    static let insertSuperscript7 = Self("insertSuperscript7", default: .init(.seven, modifiers: [.control, .option]))
    static let insertSuperscript8 = Self("insertSuperscript8", default: .init(.eight, modifiers: [.control, .option]))
    static let insertSuperscript9 = Self("insertSuperscript9", default: .init(.nine, modifiers: [.control, .option]))
    static let insertSuperscript0 = Self("insertSuperscript0", default: .init(.zero, modifiers: [.control, .option]))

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

    func prepareDirectShortcuts() {
        _ = KeyboardShortcuts.Name.openPalette
        _ = KeyboardShortcuts.Name.insertSquared
        _ = KeyboardShortcuts.Name.insertCubed

        let pendingRaw = Self.newSuperscriptRawNames.filter {
            defaults.object(forKey: "KeyboardShortcuts_\($0)") == nil
        }
        _ = KeyboardShortcuts.Name.superscriptShortcuts

        for item in KeyboardShortcuts.Name.superscriptShortcuts where pendingRaw.contains(item.name.rawValue) {
            guard let shortcut = KeyboardShortcuts.getShortcut(for: item.name) else { continue }
            if shortcutIsUsed(shortcut, excluding: item.name) {
                KeyboardShortcuts.setShortcut(nil, for: item.name)
            }
        }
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
        KeyboardShortcuts.reset([.openPalette] + KeyboardShortcuts.Name.superscriptShortcutNames)
        for id in 0..<GridModel.cellCount {
            KeyboardShortcuts.setShortcut(nil, for: .cellShortcut(id))
        }
    }

    private static let newSuperscriptRawNames = [
        "insertSuperscript1",
        "insertSuperscript4",
        "insertSuperscript5",
        "insertSuperscript6",
        "insertSuperscript7",
        "insertSuperscript8",
        "insertSuperscript9",
        "insertSuperscript0"
    ]

    private func shortcutIsUsed(
        _ shortcut: KeyboardShortcuts.Shortcut,
        excluding name: KeyboardShortcuts.Name
    ) -> Bool {
        var names: [KeyboardShortcuts.Name] = [.openPalette]
        names.append(contentsOf: KeyboardShortcuts.Name.superscriptShortcutNames)
        names.append(contentsOf: (0..<GridModel.cellCount).map { .cellShortcut($0) })
        return names.contains { other in
            other != name && KeyboardShortcuts.getShortcut(for: other) == shortcut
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
