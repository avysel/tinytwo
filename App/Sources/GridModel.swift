import Foundation

struct PaletteCell: Codable, Equatable, Identifiable {
    var id: Int
    var keyCode: UInt16
    var keyLabel: String
    var symbol: String?

    var isEmpty: Bool { symbol == nil || symbol?.isEmpty == true }
}

enum ExtendedPaletteModel {
    static let cellCount = 40
    static let idOffset = GridModel.cellCount
    static let storeKey = "tinytwo.extendedPalette"
    static let legacyStoreKey = "tinytwo.bonusCells"

    static var emptySlots: [String?] {
        Array(repeating: nil, count: cellCount)
    }

    static func clamp(_ text: String) -> String? {
        guard let first = text.first else { return nil }
        return String(first)
    }

    static func normalized(_ stored: [String?]?) -> [String?] {
        var slots = emptySlots
        guard let stored else { return slots }
        for index in 0..<min(stored.count, cellCount) {
            slots[index] = stored[index].flatMap { clamp($0) }
        }
        return slots
    }

    static func hasFilled(_ slots: [String?]) -> Bool {
        normalized(slots).contains { $0 != nil }
    }

    static func cells(from slots: [String?]) -> [PaletteCell] {
        normalized(slots).enumerated().map { index, symbol in
            PaletteCell(
                id: idOffset + index,
                keyCode: 0,
                keyLabel: "",
                symbol: symbol
            )
        }
    }

    static func load(from defaults: UserDefaults) -> [String?] {
        if let data = defaults.data(forKey: storeKey),
           let decoded = try? JSONDecoder().decode([String?].self, from: data) {
            return normalized(decoded)
        }
        if let data = defaults.data(forKey: legacyStoreKey),
           let decoded = try? JSONDecoder().decode([String?].self, from: data) {
            let slots = normalized(decoded)
            save(slots, to: defaults)
            defaults.removeObject(forKey: legacyStoreKey)
            return slots
        }
        return emptySlots
    }

    static func save(_ slots: [String?], to defaults: UserDefaults) {
        if let data = try? JSONEncoder().encode(normalized(slots)) {
            defaults.set(data, forKey: storeKey)
        }
    }
}

enum GridModel {
    static let cellCount = 40

    static var defaultCells: [PaletteCell] {
        GridPlacement.cells(labelsByKeyCode: KeyboardLayout.currentLabels())
    }

    static func assignedCount(in cells: [PaletteCell]) -> Int {
        cells.filter { !$0.isEmpty }.count
    }

    static func refreshedLabels(_ cells: [PaletteCell]) -> [PaletteCell] {
        let labels = KeyboardLayout.currentLabels()
        return cells.map { cell in
            var next = cell
            next.keyLabel = labels[cell.keyCode] ?? cell.keyLabel
            return next
        }
    }
}
