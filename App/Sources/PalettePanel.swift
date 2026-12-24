import AppKit

final class PalettePanel: NSPanel {
    var onPick: ((PaletteCell) -> Void)?
    var onCancel: (() -> Void)?
    var onPinToggle: ((Bool) -> Void)?
    private let gridView = PaletteGridView()
    private let pinButton = PalettePinButton()
    private let titleLabel = NSTextField(labelWithString: "Tiny Two")
    private let footerLabel = NSTextField(labelWithAttributedString: ShortcutFamily.hint(fontSize: 11, color: .secondaryLabelColor))
    private let pinRowHeight: CGFloat = 24
    private let footerHeight: CGFloat = 20
    private let gridHeight: CGFloat = 180
    private(set) var isPinned = false

    init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 232),
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        hidesOnDeactivate = false
        becomesKeyOnlyIfNeeded = true
        worksWhenModal = true

        let container = NSVisualEffectView(frame: contentView?.bounds ?? .zero)
        container.autoresizingMask = [.width, .height]
        container.material = .popover
        container.state = .active
        container.maskImage = Self.roundedMask(radius: 10)
        contentView = container
        invalidateShadow()

        titleLabel.font = NSFont.systemFont(ofSize: 12, weight: .semibold)
        titleLabel.textColor = .labelColor
        titleLabel.alignment = .left
        titleLabel.isEditable = false
        titleLabel.isSelectable = false
        titleLabel.refusesFirstResponder = true
        container.addSubview(titleLabel)

        pinButton.target = self
        pinButton.action = #selector(togglePin)
        container.addSubview(pinButton)

        gridView.autoresizingMask = [.width]
        gridView.onPick = { [weak self] cell in self?.onPick?(cell) }
        container.addSubview(gridView)

        footerLabel.alignment = .center
        footerLabel.isEditable = false
        footerLabel.isSelectable = false
        footerLabel.refusesFirstResponder = true
        footerLabel.setAccessibilityRole(.staticText)
        footerLabel.setAccessibilityLabel(ShortcutFamily.hint.string)
        container.addSubview(footerLabel)

        layoutPalette()
        applyPinnedAppearance()
    }

    func reload(cells: [PaletteCell], extendedPaletteSlots: [String?] = SettingsStore.shared.extendedPaletteCells) {
        gridView.clearPress()
        let showExtendedPalette = ExtendedPaletteModel.hasFilled(extendedPaletteSlots)
        gridView.showsExtendedPalette = showExtendedPalette
        gridView.cells = showExtendedPalette ? cells + ExtendedPaletteModel.cells(from: extendedPaletteSlots) : cells
        gridView.selectFirstVisibleCell()
        gridView.needsDisplay = true
        resizeForExtendedPalette(showExtendedPalette)
        setPinned(SettingsStore.shared.palettePinned)
        updateContrast()
    }

    func moveSelection(dx: Int, dy: Int) {
        gridView.moveSelection(dx: dx, dy: dy)
    }

    func selectedCell() -> PaletteCell? {
        gridView.selectedCell()
    }

    func playPress(for cell: PaletteCell, returnsToRest: Bool, completion: (() -> Void)? = nil) {
        updateContrast()
        gridView.playPress(cellID: cell.id, returnsToRest: returnsToRest, completion: completion)
    }

    func clearPress() {
        gridView.clearPress()
    }

    func setPinned(_ pinned: Bool) {
        isPinned = pinned
        applyPinnedAppearance()
    }

    @objc private func togglePin() {
        isPinned.toggle()
        SettingsStore.shared.palettePinned = isPinned
        applyPinnedAppearance()
        onPinToggle?(isPinned)
    }

    private func layoutPalette() {
        guard let container = contentView else { return }
        let bounds = container.bounds
        pinButton.frame = NSRect(
            x: bounds.maxX - 28,
            y: bounds.maxY - pinRowHeight + 2,
            width: 20,
            height: 20
        )
        titleLabel.frame = NSRect(
            x: 12,
            y: bounds.maxY - pinRowHeight + 3,
            width: bounds.width - 48,
            height: 16
        )
        footerLabel.frame = NSRect(
            x: 8,
            y: 6,
            width: bounds.width - 16,
            height: 16
        )
        gridView.frame = NSRect(
            x: 8,
            y: footerHeight + 6,
            width: bounds.width - 16,
            height: gridView.showsExtendedPalette ? gridHeight * 2 : gridHeight
        )
    }

    private func resizeForExtendedPalette(_ showExtendedPalette: Bool) {
        let height: CGFloat = showExtendedPalette ? 412 : 232
        var next = frame
        let delta = height - next.height
        next.size.height = height
        next.origin.y -= delta
        setFrame(next, display: true)
        layoutPalette()
    }

    private func applyPinnedAppearance() {
        pinButton.setPinned(isPinned)
    }

    func show(near quartzPoint: CGPoint) {
        let cocoa = cocoaPoint(fromQuartz: quartzPoint)
        var origin = NSPoint(x: cocoa.x - frame.width / 2, y: cocoa.y - frame.height - 12)
        if let screen = NSScreen.screens.first(where: { NSMouseInRect(cocoa, $0.frame, false) }) ?? NSScreen.main {
            origin.x = min(max(origin.x, screen.visibleFrame.minX + 8), screen.visibleFrame.maxX - frame.width - 8)
            origin.y = min(max(origin.y, screen.visibleFrame.minY + 8), screen.visibleFrame.maxY - frame.height - 8)
        }
        setFrameOrigin(origin)
        orderFrontRegardless()
    }

    func showUnderMenuBar(relativeTo button: NSStatusBarButton?) {
        let screen = button?.window?.screen ?? NSScreen.main
        let visible = screen?.visibleFrame ?? .zero
        let x: CGFloat
        if let button, let window = button.window {
            x = window.convertToScreen(button.convert(button.bounds, to: nil)).midX - frame.width / 2
        } else {
            x = visible.midX - frame.width / 2
        }
        let origin = NSPoint(
            x: min(max(x, visible.minX + 8), visible.maxX - frame.width - 8),
            y: visible.maxY - frame.height - 6
        )
        setFrameOrigin(origin)
        orderFrontRegardless()
    }

    private func updateContrast() {
        let increase = NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast
        gridView.increasedContrast = increase
        gridView.reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        pinButton.increasedContrast = increase
        titleLabel.textColor = increase ? .labelColor : .secondaryLabelColor
        footerLabel.attributedStringValue = ShortcutFamily.hint(
            fontSize: 11,
            color: increase ? .labelColor : .secondaryLabelColor
        )
        appearance = NSApp.effectiveAppearance
        applyPinnedAppearance()
    }

    private func cocoaPoint(fromQuartz point: CGPoint) -> NSPoint {
        let height = NSScreen.screens.first?.frame.maxY ?? 0
        return NSPoint(x: point.x, y: height - point.y)
    }

    private static func roundedMask(radius: CGFloat) -> NSImage {
        let side = radius * 2 + 1
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }
}

final class PalettePinButton: NSButton {
    var increasedContrast = false

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        isBordered = false
        imagePosition = .imageOnly
        setButtonType(.momentaryChange)
        focusRingType = .none
        refusesFirstResponder = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setPinned(_ pinned: Bool) {
        let name = pinned ? "pin.fill" : "pin"
        let label = pinned ? "Pin, on" : "Pin, off"
        image = NSImage(systemSymbolName: name, accessibilityDescription: label)
        contentTintColor = pinned
            ? NSColor.controlAccentColor
            : (increasedContrast ? NSColor.labelColor : NSColor.secondaryLabelColor)
        toolTip = label
        setAccessibilityRole(.button)
        setAccessibilityLabel(label)
        setAccessibilityValue(pinned ? "on" : "off")
    }
}

final class PaletteGridView: NSView {
    var cells: [PaletteCell] = []
    var showsExtendedPalette = false
    var increasedContrast = false
    var reduceMotion = false
    var onPick: ((PaletteCell) -> Void)?
    static let pressDuration: TimeInterval = 0.1
    private let columns = 10
    private var rows: Int { showsExtendedPalette ? 8 : 4 }
    private var selectedID: Int?
    private var pressedID: Int?
    private var pressAmount: CGFloat = 0
    private var pressTimer: Timer?
    private var pressStartedAt: CFAbsoluteTime = 0
    private var pressReturnsToRest = true
    private var pressCompletion: (() -> Void)?

    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { false }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let size = cellSize
        for cell in cells {
            let rect = rectForCell(cell, size: size)
            if cell.isEmpty { continue }
            let pressed = cell.id == pressedID ? pressAmount : 0
            let inset = 2 + pressed * 1.5
            let keyRect = rect.insetBy(dx: inset, dy: inset)
            let path = NSBezierPath(roundedRect: keyRect, xRadius: 6, yRadius: 6)
            fillColor(pressed: pressed).setFill()
            path.fill()
            let selected = cell.id == selectedID
            (selected ? NSColor.controlAccentColor : (increasedContrast ? NSColor.labelColor : NSColor.separatorColor)).setStroke()
            path.lineWidth = selected || increasedContrast ? 2 : 1
            path.stroke()

            let symbol = cell.symbol ?? ""
            let symbolAttrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 16, weight: .semibold),
                .foregroundColor: NSColor.labelColor
            ]
            let keyAttrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 9, weight: .medium),
                .foregroundColor: NSColor.secondaryLabelColor
            ]
            let symbolSize = symbol.size(withAttributes: symbolAttrs)
            let showsKey = cell.id < GridModel.cellCount
            symbol.draw(
                at: NSPoint(
                    x: keyRect.midX - symbolSize.width / 2,
                    y: showsKey ? keyRect.minY + 6 : keyRect.midY - symbolSize.height / 2
                ),
                withAttributes: symbolAttrs
            )
            if showsKey {
                let keySize = cell.keyLabel.size(withAttributes: keyAttrs)
                cell.keyLabel.draw(
                    at: NSPoint(x: keyRect.midX - keySize.width / 2, y: keyRect.maxY - keySize.height - 5),
                    withAttributes: keyAttrs
                )
            }
        }
    }

    func playPress(cellID: Int, returnsToRest: Bool, completion: (() -> Void)? = nil) {
        pressTimer?.invalidate()
        pressedID = cellID
        pressReturnsToRest = returnsToRest
        pressCompletion = completion
        pressStartedAt = CFAbsoluteTimeGetCurrent()
        pressAmount = reduceMotion ? 1 : 0
        needsDisplay = true
        let timer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] timer in
            self?.tickPress(timer)
        }
        pressTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    func clearPress() {
        pressTimer?.invalidate()
        pressTimer = nil
        pressedID = nil
        pressAmount = 0
        pressCompletion = nil
        needsDisplay = true
    }

    private func tickPress(_ timer: Timer) {
        let elapsed = CFAbsoluteTimeGetCurrent() - pressStartedAt
        if reduceMotion {
            pressAmount = 1
        } else {
            pressAmount = min(1, CGFloat(elapsed / 0.04))
        }
        needsDisplay = true
        guard elapsed >= Self.pressDuration else { return }
        timer.invalidate()
        pressTimer = nil
        if pressReturnsToRest {
            pressedID = nil
            pressAmount = 0
            needsDisplay = true
        }
        let done = pressCompletion
        pressCompletion = nil
        done?()
    }

    private func fillColor(pressed: CGFloat) -> NSColor {
        let base = increasedContrast ? NSColor.windowBackgroundColor : NSColor.controlBackgroundColor
        guard pressed > 0 else { return base }
        let mix: CGFloat = increasedContrast ? 0.28 : 0.18
        return base.blended(withFraction: mix * pressed, of: .labelColor) ?? base
    }

    override func accessibilityChildren() -> [Any]? {
        cells.filter { !$0.isEmpty }.map { cell in
            let element = NSAccessibilityElement()
            element.setAccessibilityRole(.button)
            if cell.id < GridModel.cellCount {
                element.setAccessibilityLabel("\(cell.symbol ?? ""), key \(cell.keyLabel)")
            } else {
                element.setAccessibilityLabel(cell.symbol ?? "")
            }
            element.setAccessibilityParent(self)
            let rect = rectForCell(cell, size: cellSize)
            element.setAccessibilityFrame(window?.convertToScreen(convert(rect, to: nil)) ?? rect)
            return element
        }
    }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        let size = cellSize
        if let cell = cells.first(where: { !$0.isEmpty && rectForCell($0, size: size).contains(point) }) {
            onPick?(cell)
        }
    }

    func selectFirstVisibleCell() {
        selectedID = cells.first(where: { !$0.isEmpty })?.id
    }

    func selectedCell() -> PaletteCell? {
        cells.first { $0.id == selectedID && !$0.isEmpty }
    }

    func moveSelection(dx: Int, dy: Int) {
        guard let current = selectedCell() ?? cells.first(where: { !$0.isEmpty }) else { return }
        var column = current.id % columns
        var row = current.id / columns
        while true {
            column += dx
            row += dy
            if column < 0 || column >= columns || row < 0 || row >= rows {
                selectedID = current.id
                needsDisplay = true
                return
            }
            let id = row * columns + column
            if let cell = cells.first(where: { $0.id == id }), !cell.isEmpty {
                selectedID = id
                needsDisplay = true
                return
            }
        }
    }

    private var cellSize: NSSize {
        NSSize(width: bounds.width / CGFloat(columns), height: bounds.height / CGFloat(rows))
    }

    private func rectForCell(_ cell: PaletteCell, size: NSSize) -> NSRect {
        let column = cell.id % columns
        let row = cell.id / columns
        return NSRect(x: CGFloat(column) * size.width, y: CGFloat(row) * size.height, width: size.width, height: size.height)
    }
}
