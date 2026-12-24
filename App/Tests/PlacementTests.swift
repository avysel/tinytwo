import Carbon.HIToolbox
import Foundation

@main
enum PlacementTests {
    static func main() {
        var failures = 0
        failures += checkFrenchPRD()
        failures += checkLayouts()
        failures += checkBepo()
        failures += checkLayoutReading()
        failures += checkBonusSlots()
        failures += checkBonusClamp()
        failures += checkBonusSurvivesRestoreKeys()
        if failures > 0 {
            fputs("\(failures) check(s) failed\n", stderr)
            exit(1)
        }
        print("All placement checks passed")
    }

    static func checkFrenchPRD() -> Int {
        guard let characters = KeyboardLayout.characters(forLayoutID: "com.apple.keylayout.French"),
              let labels = KeyboardLayout.labels(forLayoutID: "com.apple.keylayout.French")
        else {
            print("FAIL French layout missing")
            return 1
        }
        let cells = GridPlacement.cells(labelsByKeyCode: labels)
        let expected: [UInt16: String] = [
            18: "¹", 19: "²", 20: "³", 21: "⁴", 23: "⁵", 22: "⁶", 26: "⁷", 28: "⁸", 25: "⁹", 29: "⁰",
            12: "₂", 13: "↑", 14: "≈", 15: "≠", 17: "≤", 16: "≥", 32: "×", 34: "÷", 31: "±", 35: "⁻",
            0: "←", 1: "↓", 2: "→", 3: "¼", 5: "½", 4: "¾", 38: "‰",
            6: "√", 7: "∞", 8: "Δ", 9: "π", 11: "µ", 45: "Ø", 46: "✓", 43: "✗", 47: "•"
        ]
        var failures = 0
        for cell in cells {
            let want = expected[cell.keyCode]
            if cell.symbol != want {
                print("FAIL French key \(cell.keyCode): got \(cell.symbol ?? "nil") want \(want ?? "nil")")
                failures += 1
            }
        }
        if failures == 0 {
            print("PASS French AZERTY matches the default grid")
        }
        failures += checkGroupedSymbols(cells)
        failures += checkLegacyFrenchDefault(characters: characters, labels: labels)
        return failures == 0 ? 0 : 1
    }

    static func checkGroupedSymbols(_ cells: [PaletteCell]) -> Int {
        let byKey = Dictionary(uniqueKeysWithValues: cells.map { ($0.keyCode, $0.symbol) })
        let groups: [(String, [UInt16], [String])] = [
            ("fractions", [3, 5, 4, 38], ["¼", "½", "¾", "‰"]),
            ("comparisons", [14, 15, 17, 16], ["≈", "≠", "≤", "≥"]),
            ("operators", [32, 34, 31, 35], ["×", "÷", "±", "⁻"]),
            ("arrows", [0, 1, 2], ["←", "↓", "→"]),
            ("marks", [46, 43, 47], ["✓", "✗", "•"])
        ]
        var failures = 0
        for (name, keys, symbols) in groups {
            let got = keys.map { byKey[$0] ?? nil }
            if got != symbols {
                print("FAIL grouped \(name): got \(got) want \(symbols)")
                failures += 1
            }
        }
        if byKey[13] != "↑" {
            print("FAIL grouped arrows: up is \(byKey[13].flatMap { $0 } ?? "nil")")
            failures += 1
        }
        if failures == 0 {
            print("PASS default symbols are grouped by style")
        }
        return failures == 0 ? 0 : 1
    }

    static func checkLegacyFrenchDefault(characters: [UInt16: String], labels: [UInt16: String]) -> Int {
        let legacy = GridPlacement.legacyPlace(charactersByKeyCode: characters)
        let legacyCells = GridPlacement.keyCodes.enumerated().map { index, key in
            PaletteCell(
                id: index,
                keyCode: key,
                keyLabel: labels[key] ?? "",
                symbol: legacy[key]
            )
        }
        if GridPlacement.isLegacyDefault(legacyCells, charactersByKeyCode: characters) {
            print("PASS previous French default is recognized for migration")
            return 0
        }
        print("FAIL previous French default is not recognized for migration")
        return 1
    }

    static func checkLayouts() -> Int {
        let layouts: [(String, String)] = [
            ("French", "com.apple.keylayout.French"),
            ("Belgian", "com.apple.keylayout.Belgian"),
            ("US", "com.apple.keylayout.US"),
            ("British", "com.apple.keylayout.British"),
            ("Spanish", "com.apple.keylayout.Spanish-ISO"),
            ("German", "com.apple.keylayout.German"),
            ("Swiss German", "com.apple.keylayout.SwissGerman"),
            ("Dvorak", "com.apple.keylayout.Dvorak"),
            ("Colemak", "com.apple.keylayout.Colemak"),
            ("Russian", "com.apple.keylayout.Russian"),
            ("Greek", "com.apple.keylayout.Greek"),
            ("Arabic", "com.apple.keylayout.Arabic")
        ]
        var failures = 0
        for (name, id) in layouts {
            failures += checkLayout(name: name, id: id)
        }
        return failures
    }

    static func checkBepo() -> Int {
        let candidates = [
            "com.apple.keylayout.French.BEPO",
            "com.apple.keylayout.BEPO",
            "fr.bepo.keylayout.mac"
        ]
        if let id = candidates.first(where: { KeyboardLayout.characters(forLayoutID: $0) != nil }) {
            return checkLayout(name: "BÉPO", id: id)
        }
        print("BÉPO not run: layout is not installed")
        return 0
    }

    static func checkLayout(name: String, id: String) -> Int {
        guard KeyboardLayout.characters(forLayoutID: id) != nil,
              let labels = KeyboardLayout.labels(forLayoutID: id)
        else {
            print("FAIL \(name): layout missing")
            return 1
        }
        let first = GridPlacement.place()
        let second = GridPlacement.place()
        let symbols = first.values.sorted()
        let unique = Set(symbols)
        var failures = 0
        if first.count != 36 || unique.count != 36 || Set(symbols) != Set(GridPlacement.symbols) {
            print("FAIL \(name): expected 36 unique symbols, got \(first.count) placed, \(unique.count) unique")
            failures += 1
        }
        if first != second {
            print("FAIL \(name): placement is not stable")
            failures += 1
        }
        if labels.count != 40 {
            print("FAIL \(name): expected 40 labels")
            failures += 1
        }
        if failures == 0 {
            print("PASS \(name): 36 symbols, no duplicate, stable")
        }
        return failures
    }

    static func checkLayoutReading() -> Int {
        var failures = 0
        guard let french = KeyboardLayout.characters(forLayoutID: "com.apple.keylayout.French"),
              let labels = KeyboardLayout.labels(forLayoutID: "com.apple.keylayout.French")
        else {
            print("FAIL layout reading: French missing")
            return 1
        }
        let keys = Set(french.keys)
        if keys != Set(GridPlacement.keyCodes) || keys.contains(10) || keys.contains(50) {
            print("FAIL grid keys")
            failures += 1
        } else {
            print("PASS grid keys exclude 10 and 50")
        }
        if french[12]?.lowercased() == "a", french[0]?.lowercased() == "q",
           french[13]?.lowercased() == "z", french[6]?.lowercased() == "w" {
            print("PASS French letter keys")
        } else {
            print("FAIL French letter keys: 12=\(french[12] ?? "") 0=\(french[0] ?? "") 13=\(french[13] ?? "") 6=\(french[6] ?? "")")
            failures += 1
        }
        let digitLabels = GridPlacement.keyCodes.prefix(10).compactMap { labels[$0] }
        if digitLabels == GridPlacement.digitLabels {
            print("PASS French digit-row labels are 1 to 0")
        } else {
            print("FAIL digit labels \(digitLabels)")
            failures += 1
        }
        if labels[12] == "A" {
            print("PASS French letter label is uppercase")
        } else {
            print("FAIL letter label \(labels[12] ?? "")")
            failures += 1
        }
        let fallback = KeyboardLayout.label(for: 12, raw: "", fallback: "q")
        if fallback == "Q" {
            print("PASS unreadable character uses Latin fallback")
        } else {
            print("FAIL fallback label \(fallback)")
            failures += 1
        }
        return failures
    }

    static func checkBonusSlots() -> Int {
        let suite = "tinytwo.bonus.tests.empty"
        guard let defaults = UserDefaults(suiteName: suite) else {
            print("FAIL bonus suite missing")
            return 1
        }
        defaults.removePersistentDomain(forName: suite)
        let slots = ExtendedPaletteModel.load(from: defaults)
        if slots.count == ExtendedPaletteModel.cellCount, slots.allSatisfy({ $0 == nil }) {
            print("PASS fresh extended palette read returns 40 empty slots")
            return 0
        }
        print("FAIL fresh bonus read \(slots.count) slots")
        return 1
    }

    static func checkBonusClamp() -> Int {
        var failures = 0
        if ExtendedPaletteModel.clamp(":-)") == ":" {
            print("PASS :-) clamps to :")
        } else {
            print("FAIL :-) clamp \(ExtendedPaletteModel.clamp(":-)") ?? "nil")")
            failures += 1
        }
        let emoji = "😀"
        if emoji.count == 1, ExtendedPaletteModel.clamp(emoji) == emoji {
            print("PASS one emoji character is kept")
        } else {
            print("FAIL emoji clamp \(ExtendedPaletteModel.clamp(emoji) ?? "nil") count \(emoji.count)")
            failures += 1
        }
        if ExtendedPaletteModel.clamp("") == nil {
            print("PASS empty extended palette text clears the slot")
        } else {
            print("FAIL empty bonus text")
            failures += 1
        }
        return failures
    }

    static func checkBonusSurvivesRestoreKeys() -> Int {
        let suite = "tinytwo.bonus.tests.restore"
        guard let defaults = UserDefaults(suiteName: suite) else {
            print("FAIL bonus restore suite missing")
            return 1
        }
        defaults.removePersistentDomain(forName: suite)
        var slots = ExtendedPaletteModel.emptySlots
        slots[0] = "€"
        ExtendedPaletteModel.save(slots, to: defaults)
        defaults.removeObject(forKey: "tinytwo.cells")
        defaults.removeObject(forKey: "tinytwo.cellsByLayout")
        let loaded = ExtendedPaletteModel.load(from: defaults)
        defaults.removePersistentDomain(forName: suite)
        if loaded.first == "€" {
            print("PASS filled extended palette slot survives keyboard restore keys")
            return 0
        }
        print("FAIL bonus slot after restore keys \(String(describing: loaded.first))")
        return 1
    }
}
