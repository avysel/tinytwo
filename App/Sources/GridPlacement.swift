import Foundation

enum GridPlacement {
    static let keyCodes: [UInt16] = [
        18, 19, 20, 21, 23, 22, 26, 28, 25, 29,
        12, 13, 14, 15, 17, 16, 32, 34, 31, 35,
        0, 1, 2, 3, 5, 4, 38, 40, 37, 41,
        6, 7, 8, 9, 11, 45, 46, 43, 47, 44
    ]

    static let digitLabels = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]

    static let symbols = [
        "¹", "²", "³", "⁴", "⁵", "⁶", "⁷", "⁸", "⁹", "⁰",
        "₂", "↑", "≈", "≠", "≤", "≥", "×", "÷", "±", "⁻",
        "←", "↓", "→", "¼", "½", "¾", "‰",
        "√", "∞", "Δ", "π", "µ", "Ø", "✓", "✗", "•"
    ]

    private static let fixed: [(UInt16, String)] = [
        (18, "¹"), (19, "²"), (20, "³"), (21, "⁴"), (23, "⁵"),
        (22, "⁶"), (26, "⁷"), (28, "⁸"), (25, "⁹"), (29, "⁰"),
        (12, "₂"), (13, "↑"), (14, "≈"), (15, "≠"), (17, "≤"),
        (16, "≥"), (32, "×"), (34, "÷"), (31, "±"), (35, "⁻"),
        (0, "←"), (1, "↓"), (2, "→"), (3, "¼"), (5, "½"),
        (4, "¾"), (38, "‰"),
        (6, "√"), (7, "∞"), (8, "Δ"), (9, "π"), (11, "µ"),
        (45, "Ø"), (46, "✓"), (43, "✗"), (47, "•")
    ]

    private static let legacyFixed: [(UInt16, String)] = [
        (18, "¹"), (19, "²"), (20, "³"), (21, "⁴"), (23, "⁵"),
        (22, "⁶"), (26, "⁷"), (28, "⁸"), (25, "⁹"), (29, "⁰"),
        (13, "↑"), (0, "←"), (1, "↓"), (2, "→"),
        (12, "≈"), (6, "≤"), (47, "÷"), (44, "±")
    ]

    private static let legacyLetterBound: [(letter: String, symbol: String, reference: UInt16)] = [
        ("e", "≠", 14), ("r", "√", 15), ("t", "Δ", 17), ("u", "⁻", 32),
        ("i", "∞", 34), ("o", "Ø", 31), ("p", "π", 35),
        ("f", "¼", 3), ("g", "≥", 5), ("h", "½", 4), ("j", "¾", 38),
        ("k", "‰", 40), ("m", "µ", 41),
        ("x", "×", 7), ("c", "₂", 8), ("v", "✓", 9), ("b", "•", 11),
        ("n", "✗", 45)
    ]

    static func place() -> [UInt16: String] {
        Dictionary(uniqueKeysWithValues: fixed)
    }

    static func cells(labelsByKeyCode: [UInt16: String]) -> [PaletteCell] {
        cells(placed: place(), labelsByKeyCode: labelsByKeyCode)
    }

    static func isLegacyDefault(
        _ cells: [PaletteCell],
        charactersByKeyCode: [UInt16: String]
    ) -> Bool {
        let legacy = legacyPlace(charactersByKeyCode: charactersByKeyCode)
        guard cells.count == keyCodes.count else { return false }
        let storedByID = Dictionary(uniqueKeysWithValues: cells.map { ($0.id, $0.symbol) })
        return keyCodes.indices.allSatisfy { storedByID[$0] == legacy[keyCodes[$0]] }
    }

    static func legacyPlace(charactersByKeyCode: [UInt16: String]) -> [UInt16: String] {
        var placed: [UInt16: String] = [:]
        var used = Set<UInt16>()

        for (key, symbol) in legacyFixed {
            placed[key] = symbol
            used.insert(key)
        }

        for item in legacyLetterBound {
            let key = letterKey(item.letter, in: charactersByKeyCode, used: used)
                ?? free(item.reference, used: used)
                ?? firstFree(used: used)
            guard let key else { continue }
            placed[key] = item.symbol
            used.insert(key)
        }

        return placed
    }

    private static func cells(
        placed: [UInt16: String],
        labelsByKeyCode: [UInt16: String]
    ) -> [PaletteCell] {
        keyCodes.enumerated().map { index, key in
            PaletteCell(
                id: index,
                keyCode: key,
                keyLabel: labelsByKeyCode[key] ?? "",
                symbol: placed[key]
            )
        }
    }

    private static func letterKey(
        _ letter: String,
        in characters: [UInt16: String],
        used: Set<UInt16>
    ) -> UInt16? {
        keyCodes.first { key in
            guard !used.contains(key), let value = characters[key] else { return false }
            return latinLetter(value) == letter
        }
    }

    private static func latinLetter(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count == 1, let scalar = trimmed.unicodeScalars.first else { return nil }
        let lower = String(scalar).lowercased()
        guard lower.count == 1, let first = lower.unicodeScalars.first else { return nil }
        guard first.value >= 97 && first.value <= 122 else { return nil }
        return lower
    }

    private static func free(_ key: UInt16, used: Set<UInt16>) -> UInt16? {
        keyCodes.contains(key) && !used.contains(key) ? key : nil
    }

    private static func firstFree(used: Set<UInt16>) -> UInt16? {
        keyCodes.first { !used.contains($0) }
    }
}
