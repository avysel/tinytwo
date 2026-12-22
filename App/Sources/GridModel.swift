import Foundation

struct PaletteCell: Codable, Equatable, Identifiable {
    var id: Int
    var keyCode: UInt16
    var keyLabel: String
    var symbol: String?

    var isEmpty: Bool { symbol == nil || symbol?.isEmpty == true }
}

enum GridModel {
    static let cellCount = 40

    static var defaultCells: [PaletteCell] {
        GridPlacement.cells(
            charactersByKeyCode: KeyboardLayout.currentCharacters(),
            labelsByKeyCode: KeyboardLayout.currentLabels()
        )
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
