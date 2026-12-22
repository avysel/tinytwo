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
        let cells = GridPlacement.cells(charactersByKeyCode: characters, labelsByKeyCode: labels)
        let expected: [UInt16: String] = [
            18: "¹", 19: "²", 20: "³", 21: "⁴", 23: "⁵", 22: "⁶", 26: "⁷", 28: "⁸", 25: "⁹", 29: "⁰",
            12: "≈", 13: "↑", 14: "≠", 15: "√", 17: "Δ", 32: "⁻", 34: "∞", 31: "Ø", 35: "π",
            0: "←", 1: "↓", 2: "→", 3: "¼", 5: "≥", 4: "½", 38: "¾", 40: "‰", 41: "µ",
            6: "≤", 7: "×", 8: "₂", 9: "✓", 11: "•", 45: "✗", 47: "÷", 44: "±"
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
            print("PASS French AZERTY matches the PRD grid")
        }
        return failures == 0 ? 0 : 1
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
        guard let characters = KeyboardLayout.characters(forLayoutID: id),
              let labels = KeyboardLayout.labels(forLayoutID: id)
        else {
            print("FAIL \(name): layout missing")
            return 1
        }
        let first = GridPlacement.place(charactersByKeyCode: characters)
        let second = GridPlacement.place(charactersByKeyCode: characters)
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
}
