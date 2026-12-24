import AppKit
import KeyboardShortcuts
import ServiceManagement

enum AppLinks {
    static let website = URL(string: "https://avysel.github.io/tinytwo/")!
}

final class ShortcutTester {
    static let shared = ShortcutTester()
    private var handler: ((String) -> Void)?

    func arm(_ handler: @escaping (String) -> Void) {
        self.handler = handler
    }

    func note(_ shortcut: String) {
        handler?(shortcut)
        handler = nil
    }

    var isArmed: Bool { handler != nil }
}

final class SettingsWindowController: NSWindowController, NSTextFieldDelegate {
    var onIconVisibilityChange: ((Bool) -> Void)?
    var onCellsChange: (([PaletteCell]) -> Void)?
    var onExtendedPaletteChange: (() -> Void)?

    private var cells = SettingsStore.shared.cells
    private var extendedPaletteSlots = SettingsStore.shared.extendedPaletteCells
    private let testLabel = NSTextField(labelWithString: "")
    private let iconToggle = NSButton(checkboxWithTitle: "Hide the menu bar icon", target: nil, action: nil)
    private let loginToggle = NSButton(checkboxWithTitle: "Launch at login", target: nil, action: nil)
    private var cellFields: [NSTextField] = []
    private var keyLabels: [NSTextField] = []
    private var extendedPaletteFields: [NSTextField] = []
    private let extraCellPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private var extraRecorder: KeyboardShortcuts.RecorderCocoa?
    private let titleLabel = NSTextField(labelWithString: "Settings")
    private let paletteOpenLabel = NSTextField(labelWithString: "Open palette")
    private let paletteChordLabel = NSTextField(labelWithString: ShortcutFamily.display)
    private let digitHint = NSTextField(wrappingLabelWithString: "")
    private let testButton = NSButton(title: "Test", target: nil, action: nil)
    private let paletteTitle = NSTextField(labelWithString: "Palette: change a symbol, or drag a cell onto another")
    private let extendedPaletteToggle = NSButton(title: "Extended palette", target: nil, action: nil)
    private let extendedPaletteHint = NSTextField(labelWithString: "One character per cell, or drag a cell onto another")
    private let resetButton = NSButton(title: "Restore defaults", target: nil, action: nil)
    private var extendedPaletteExpanded = ExtendedPaletteModel.hasFilled(SettingsStore.shared.extendedPaletteCells)
    private weak var rootView: NSView?

    convenience init() {
        let filled = ExtendedPaletteModel.hasFilled(SettingsStore.shared.extendedPaletteCells)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 680, height: filled ? 824 : 664),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Settings"
        self.init(window: window)
        window.contentView = makeContent()
        window.center()
        reload()
    }

    func reload() {
        cells = SettingsStore.shared.cells
        extendedPaletteSlots = SettingsStore.shared.extendedPaletteCells
        if ExtendedPaletteModel.hasFilled(extendedPaletteSlots) {
            extendedPaletteExpanded = true
        }
        iconToggle.state = SettingsStore.shared.iconHidden ? .on : .off
        loginToggle.state = SMAppService.mainApp.status == .enabled ? .on : .off
        for (index, field) in cellFields.enumerated() where index < cells.count {
            field.stringValue = cells[index].symbol ?? ""
        }
        for (index, label) in keyLabels.enumerated() where index < cells.count {
            label.stringValue = cells[index].keyLabel
        }
        for (index, field) in extendedPaletteFields.enumerated() where index < extendedPaletteSlots.count {
            field.stringValue = extendedPaletteSlots[index] ?? ""
        }
        extraCellPopup.removeAllItems()
        for cell in cells where !cell.isEmpty {
            extraCellPopup.addItem(withTitle: "\(cell.symbol ?? "") (\(cell.keyLabel))")
            extraCellPopup.lastItem?.tag = cell.id
        }
        extraCellChanged()
        layoutSettings()
    }

    func prepareForShow() {
        extendedPaletteExpanded = ExtendedPaletteModel.hasFilled(SettingsStore.shared.extendedPaletteCells)
        reload()
    }

    @objc private func extraCellChanged() {
        extraRecorder?.shortcutName = .cellShortcut(extraCellPopup.selectedTag())
    }

    private func makeContent() -> NSView {
        let root = NSView(frame: NSRect(x: 0, y: 0, width: 680, height: 824))
        rootView = root

        titleLabel.font = .boldSystemFont(ofSize: 20)
        root.addSubview(titleLabel)

        root.addSubview(paletteOpenLabel)
        paletteChordLabel.font = .boldSystemFont(ofSize: 13)
        paletteChordLabel.setAccessibilityLabel("Open palette \(ShortcutFamily.display)")
        root.addSubview(paletteChordLabel)

        digitHint.attributedStringValue = Self.digitShortcutHint()
        root.addSubview(digitHint)

        extraCellPopup.target = self
        extraCellPopup.action = #selector(extraCellChanged)
        root.addSubview(extraCellPopup)
        let extraRecorder = KeyboardShortcuts.RecorderCocoa(for: .cellShortcut(1))
        root.addSubview(extraRecorder)
        self.extraRecorder = extraRecorder

        testButton.target = self
        testButton.action = #selector(armTest)
        root.addSubview(testButton)
        testLabel.textColor = .secondaryLabelColor
        root.addSubview(testLabel)

        iconToggle.target = self
        iconToggle.action = #selector(toggleIcon)
        root.addSubview(iconToggle)

        loginToggle.target = self
        loginToggle.action = #selector(toggleLogin)
        root.addSubview(loginToggle)

        root.addSubview(paletteTitle)

        cellFields = []
        keyLabels = []
        for cell in cells {
            let field = DraggableSymbolField(frame: .zero)
            field.alignment = .center
            field.delegate = self
            field.tag = cell.id
            field.stringValue = cell.symbol ?? ""
            field.onDropCell = { [weak self] from, to in
                self?.swapCells(from, to)
            }
            root.addSubview(field)

            let key = NSTextField(labelWithString: cell.keyLabel)
            key.alignment = .center
            key.font = .systemFont(ofSize: 10)
            key.textColor = .secondaryLabelColor
            root.addSubview(key)
            cellFields.append(field)
            keyLabels.append(key)
        }

        extendedPaletteToggle.setButtonType(.momentaryChange)
        extendedPaletteToggle.isBordered = false
        extendedPaletteToggle.imagePosition = .imageLeading
        extendedPaletteToggle.alignment = .left
        extendedPaletteToggle.contentTintColor = .labelColor
        extendedPaletteToggle.target = self
        extendedPaletteToggle.action = #selector(toggleExtendedPalette)
        extendedPaletteToggle.setAccessibilityLabel("Extended palette")
        root.addSubview(extendedPaletteToggle)

        extendedPaletteHint.textColor = .secondaryLabelColor
        root.addSubview(extendedPaletteHint)

        extendedPaletteFields = []
        for index in 0..<ExtendedPaletteModel.cellCount {
            let field = ExtendedPaletteSymbolField(frame: .zero)
            field.alignment = .center
            field.delegate = self
            field.tag = ExtendedPaletteModel.idOffset + index
            field.stringValue = extendedPaletteSlots[index] ?? ""
            field.formatter = ExtendedPaletteCharacterFormatter()
            field.onDropCell = { [weak self] from, to in
                self?.swapExtendedPaletteCells(from, to)
            }
            root.addSubview(field)
            extendedPaletteFields.append(field)
        }

        resetButton.target = self
        resetButton.action = #selector(confirmReset)
        root.addSubview(resetButton)
        layoutSettings()
        return root
    }

    @objc private func toggleExtendedPalette() {
        if ExtendedPaletteModel.hasFilled(extendedPaletteSlots) {
            extendedPaletteExpanded = true
        } else {
            extendedPaletteExpanded.toggle()
        }
        layoutSettings()
    }

    private func layoutSettings() {
        let height: CGFloat = extendedPaletteExpanded ? 824 : 664
        rootView?.frame = NSRect(x: 0, y: 0, width: 680, height: height)

        titleLabel.frame = NSRect(x: 20, y: yPinnedToTop(579, viewHeight: 28, windowHeight: height), width: 200, height: 28)
        paletteOpenLabel.frame = NSRect(x: 20, y: yPinnedToTop(543, viewHeight: 20, windowHeight: height), width: 240, height: 20)
        paletteChordLabel.frame = NSRect(x: 280, y: yPinnedToTop(543, viewHeight: 20, windowHeight: height), width: 180, height: 20)
        digitHint.frame = NSRect(x: 20, y: yPinnedToTop(504, viewHeight: 32, windowHeight: height), width: 640, height: 32)
        extraCellPopup.frame = NSRect(x: 20, y: yPinnedToTop(468, viewHeight: 26, windowHeight: height), width: 240, height: 26)
        extraRecorder?.frame = NSRect(x: 280, y: yPinnedToTop(468, viewHeight: 26, windowHeight: height), width: 180, height: 26)
        testButton.frame = NSRect(x: 20, y: yPinnedToTop(430, viewHeight: 28, windowHeight: height), width: 90, height: 28)
        testLabel.frame = NSRect(x: 120, y: yPinnedToTop(434, viewHeight: 20, windowHeight: height), width: 520, height: 20)
        iconToggle.frame = NSRect(x: 20, y: yPinnedToTop(398, viewHeight: 22, windowHeight: height), width: 360, height: 22)
        loginToggle.frame = NSRect(x: 20, y: yPinnedToTop(372, viewHeight: 22, windowHeight: height), width: 360, height: 22)
        paletteTitle.frame = NSRect(x: 20, y: yPinnedToTop(338, viewHeight: 20, windowHeight: height), width: 620, height: 20)

        for (index, field) in cellFields.enumerated() {
            let column = index % 10
            let row = index / 10
            let originalY = 288 - CGFloat(row) * 52
            field.frame = NSRect(
                x: 20 + CGFloat(column) * 64,
                y: yPinnedToTop(originalY, viewHeight: 24, windowHeight: height),
                width: 58,
                height: 24
            )
            if index < keyLabels.count {
                keyLabels[index].frame = NSRect(x: field.frame.minX, y: field.frame.minY - 16, width: 58, height: 14)
            }
        }

        let accordionY = height - 524 - 22
        extendedPaletteToggle.frame = NSRect(x: 16, y: accordionY, width: 240, height: 22)
        extendedPaletteToggle.attributedTitle = NSAttributedString(
            string: "Extended palette",
            attributes: [
                .font: NSFont.systemFont(ofSize: 13),
                .foregroundColor: NSColor.labelColor
            ]
        )
        let chevron = extendedPaletteExpanded ? "chevron.down" : "chevron.right"
        let image = NSImage(systemSymbolName: chevron, accessibilityDescription: nil)
        image?.isTemplate = true
        extendedPaletteToggle.image = image
        extendedPaletteToggle.contentTintColor = .labelColor

        let hintY = accordionY - 28
        extendedPaletteHint.frame = NSRect(x: 20, y: hintY, width: 620, height: 20)
        extendedPaletteHint.isHidden = !extendedPaletteExpanded

        for (index, field) in extendedPaletteFields.enumerated() {
            let column = index % 10
            let row = index / 10
            field.frame = NSRect(
                x: 20 + CGFloat(column) * 64,
                y: hintY - 32 - CGFloat(row) * 36,
                width: 58,
                height: 24
            )
            field.isHidden = !extendedPaletteExpanded
        }

        resetButton.frame = NSRect(x: 20, y: 20, width: 260, height: 28)
        resizeSettingsWindow(to: height)
    }

    private func yPinnedToTop(_ originalY: CGFloat, viewHeight: CGFloat, windowHeight: CGFloat) -> CGFloat {
        let topOffset = 624 - originalY - viewHeight
        return windowHeight - topOffset - viewHeight
    }

    private func resizeSettingsWindow(to height: CGFloat) {
        guard let window else { return }
        let content = window.contentRect(forFrameRect: window.frame)
        guard abs(content.height - height) > 0.5 else { return }
        var frame = window.frame
        let delta = height - content.height
        frame.size.height += delta
        frame.origin.y -= delta
        window.setFrame(frame, display: true)
    }

    private static func digitShortcutHint() -> NSAttributedString {
        ShortcutFamily.hint
    }

    func controlTextDidChange(_ notification: Notification) {
        guard let field = notification.object as? NSTextField, field.tag >= ExtendedPaletteModel.idOffset else { return }
        let clamped = ExtendedPaletteModel.clamp(field.stringValue) ?? ""
        if field.stringValue != clamped {
            field.stringValue = clamped
        }
        updateExtendedPaletteSymbol(id: field.tag, symbol: clamped)
    }

    func controlTextDidEndEditing(_ notification: Notification) {
        guard let field = notification.object as? NSTextField else { return }
        if field.tag >= ExtendedPaletteModel.idOffset {
            updateExtendedPaletteSymbol(id: field.tag, symbol: field.stringValue)
            field.stringValue = extendedPaletteSlots[field.tag - ExtendedPaletteModel.idOffset] ?? ""
            return
        }
        updateSymbol(id: field.tag, symbol: field.stringValue)
    }

    @objc private func armTest() {
        testLabel.stringValue = "Press the shortcut to test."
        ShortcutTester.shared.arm { [weak self] shortcut in
            self?.testLabel.stringValue = "The shortcut \(shortcut) reached TinyTwo."
        }
    }

    @objc private func toggleIcon() {
        let hidden = iconToggle.state == .on
        SettingsStore.shared.iconHidden = hidden
        onIconVisibilityChange?(hidden)
    }

    @objc private func toggleLogin() {
        do {
            if loginToggle.state == .on {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            loginToggle.state = SMAppService.mainApp.status == .enabled ? .on : .off
        }
    }

    @objc private func confirmReset() {
        let alert = NSAlert()
        alert.messageText = "Restore defaults?"
        alert.informativeText = "Shortcuts and the keyboard palette will return to their original state. The extended palette is kept."
        alert.addButton(withTitle: "Restore")
        alert.addButton(withTitle: "Cancel")
        if alert.runModal() == .alertFirstButtonReturn {
            SettingsStore.shared.restoreDefaults()
            cells = SettingsStore.shared.cells
            extendedPaletteSlots = SettingsStore.shared.extendedPaletteCells
            if !ExtendedPaletteModel.hasFilled(extendedPaletteSlots) {
                extendedPaletteExpanded = false
            }
            reload()
            onCellsChange?(cells)
            onExtendedPaletteChange?()
        }
    }

    private func swapCells(_ first: Int, _ second: Int) {
        guard first < ExtendedPaletteModel.idOffset, second < ExtendedPaletteModel.idOffset,
              first != second,
              let i = cells.firstIndex(where: { $0.id == first }),
              let j = cells.firstIndex(where: { $0.id == second })
        else { return }
        let symbol = cells[i].symbol
        cells[i].symbol = cells[j].symbol
        cells[j].symbol = symbol
        SettingsStore.shared.cells = cells
        reload()
        onCellsChange?(cells)
    }

    private func updateSymbol(id: Int, symbol: String) {
        guard let index = cells.firstIndex(where: { $0.id == id }) else { return }
        cells[index].symbol = symbol.isEmpty ? nil : symbol
        SettingsStore.shared.cells = cells
        onCellsChange?(cells)
    }

    private func swapExtendedPaletteCells(_ first: Int, _ second: Int) {
        let firstIndex = first - ExtendedPaletteModel.idOffset
        let secondIndex = second - ExtendedPaletteModel.idOffset
        guard first != second,
              extendedPaletteSlots.indices.contains(firstIndex),
              extendedPaletteSlots.indices.contains(secondIndex)
        else { return }
        extendedPaletteSlots.swapAt(firstIndex, secondIndex)
        SettingsStore.shared.extendedPaletteCells = extendedPaletteSlots
        reload()
        onExtendedPaletteChange?()
    }

    private func updateExtendedPaletteSymbol(id: Int, symbol: String) {
        let index = id - ExtendedPaletteModel.idOffset
        guard extendedPaletteSlots.indices.contains(index) else { return }
        extendedPaletteSlots[index] = ExtendedPaletteModel.clamp(symbol)
        SettingsStore.shared.extendedPaletteCells = extendedPaletteSlots
        if ExtendedPaletteModel.hasFilled(extendedPaletteSlots) {
            extendedPaletteExpanded = true
        } else {
            extendedPaletteExpanded = false
        }
        layoutSettings()
        onExtendedPaletteChange?()
    }
}

final class OnboardingWindowController: NSWindowController {
    convenience init(onOpenSettings: @escaping () -> Void, onContinue: @escaping () -> Void) {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 240),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "TinyTwo"
        self.init(window: window)

        let root = NSView(frame: window.contentView?.bounds ?? .zero)
        let title = NSTextField(labelWithString: "TinyTwo")
        title.font = .boldSystemFont(ofSize: 22)
        title.frame = NSRect(x: 24, y: 190, width: 430, height: 28)
        root.addSubview(title)

        let body = NSTextField(wrappingLabelWithString: "TinyTwo inserts ² and other symbols into the current app. macOS asks for the Accessibility permission so TinyTwo can insert a symbol and read the caret position. No other permission is requested.")
        body.frame = NSRect(x: 24, y: 90, width: 430, height: 90)
        root.addSubview(body)

        let openButton = ClosureButton(title: "Open Accessibility settings", handler: onOpenSettings)
        openButton.frame = NSRect(x: 24, y: 24, width: 250, height: 28)
        root.addSubview(openButton)

        let continueButton = ClosureButton(title: "Continue", handler: onContinue)
        continueButton.frame = NSRect(x: 330, y: 24, width: 120, height: 28)
        root.addSubview(continueButton)

        window.contentView = root
        window.center()
    }
}

final class AboutWindowController: NSWindowController {
    convenience init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 360, height: 176),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "About TinyTwo"
        self.init(window: window)

        let root = NSView(frame: window.contentView?.bounds ?? .zero)
        let title = NSTextField(labelWithString: "TinyTwo")
        title.font = .boldSystemFont(ofSize: 22)
        title.frame = NSRect(x: 24, y: 124, width: 312, height: 28)
        root.addSubview(title)

        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let versionLabel = NSTextField(labelWithString: "Version \(version)")
        versionLabel.frame = NSRect(x: 24, y: 92, width: 312, height: 20)
        root.addSubview(versionLabel)

        let website = ClosureButton(title: AppLinks.website.absoluteString) {
            NSWorkspace.shared.open(AppLinks.website)
        }
        website.frame = NSRect(x: 24, y: 24, width: 312, height: 28)
        website.setAccessibilityTitle("TinyTwo website")
        root.addSubview(website)

        window.contentView = root
        window.center()
    }
}

final class ExtendedPaletteCharacterFormatter: Formatter {
    override func string(for obj: Any?) -> String? {
        obj as? String
    }

    override func getObjectValue(
        _ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?,
        for string: String,
        errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?
    ) -> Bool {
        obj?.pointee = (ExtendedPaletteModel.clamp(string) ?? "") as NSString
        return true
    }

    override func isPartialStringValid(
        _ partialStringPtr: AutoreleasingUnsafeMutablePointer<NSString>,
        proposedSelectedRange proposedSelRangePtr: NSRangePointer?,
        originalString origString: String,
        originalSelectedRange origSelRange: NSRange,
        errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?
    ) -> Bool {
        let partial = partialStringPtr.pointee as String
        guard partial.count > 1 else { return true }
        let clamped = ExtendedPaletteModel.clamp(partial) ?? ""
        partialStringPtr.pointee = clamped as NSString
        proposedSelRangePtr?.pointee = NSRange(location: clamped.count, length: 0)
        return false
    }
}

final class ExtendedPaletteSymbolField: DraggableSymbolField {
    override var stringValue: String {
        get { super.stringValue }
        set { super.stringValue = ExtendedPaletteModel.clamp(newValue) ?? "" }
    }

    override func setAccessibilityValue(_ accessibilityValue: Any?) {
        if let text = accessibilityValue as? String {
            super.setAccessibilityValue(ExtendedPaletteModel.clamp(text) ?? "")
            return
        }
        super.setAccessibilityValue(accessibilityValue)
    }
}

class DraggableSymbolField: NSTextField, NSDraggingSource {
    var onDropCell: ((Int, Int) -> Void)?
    private var dragStart: NSPoint?
    private var didDrag = false

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        registerForDraggedTypes([.string])
        isEditable = false
        isSelectable = false
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func becomeFirstResponder() -> Bool {
        isEditable = true
        isSelectable = true
        return super.becomeFirstResponder()
    }

    override func textDidEndEditing(_ notification: Notification) {
        super.textDidEndEditing(notification)
        isEditable = false
        isSelectable = false
    }

    override func mouseDown(with event: NSEvent) {
        dragStart = event.locationInWindow
        didDrag = false
    }

    override func mouseDragged(with event: NSEvent) {
        guard let dragStart, !didDrag else { return }
        let dx = event.locationInWindow.x - dragStart.x
        let dy = event.locationInWindow.y - dragStart.y
        guard hypot(dx, dy) >= 4 else { return }
        didDrag = true
        let padding: CGFloat = 12
        let item = NSDraggingItem(pasteboardWriter: "\(tag)" as NSString)
        item.setDraggingFrame(bounds.insetBy(dx: -padding, dy: -padding), contents: emptyCellDragImage(padding: padding))
        beginDraggingSession(with: [item], event: event, source: self)
    }

    private func emptyCellDragImage(padding: CGFloat) -> NSImage {
        let size = NSSize(width: bounds.width + padding * 2, height: bounds.height + padding * 2)
        return NSImage(size: size, flipped: false) { _ in
            let shadow = NSShadow()
            shadow.shadowColor = NSColor.black.withAlphaComponent(0.35)
            shadow.shadowBlurRadius = 8
            shadow.shadowOffset = NSSize(width: 0, height: -3)
            shadow.set()
            let cell = NSRect(x: padding, y: padding, width: self.bounds.width, height: self.bounds.height)
            let path = NSBezierPath(roundedRect: cell.insetBy(dx: 0.5, dy: 0.5), xRadius: 5, yRadius: 5)
            NSColor.controlBackgroundColor.setFill()
            path.fill()
            NSColor.separatorColor.setStroke()
            path.lineWidth = 1
            path.stroke()
            return true
        }
    }

    override func mouseUp(with event: NSEvent) {
        let shouldEdit = !didDrag
        dragStart = nil
        didDrag = false
        guard shouldEdit else { return }
        window?.makeFirstResponder(self)
        currentEditor()?.selectAll(nil)
    }

    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        .move
    }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation { .move }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        guard let value = sender.draggingPasteboard.string(forType: .string),
              let from = Int(value)
        else { return false }
        onDropCell?(from, tag)
        return true
    }
}

final class ClosureButton: NSButton {
    private let handler: () -> Void

    init(title: String, handler: @escaping () -> Void) {
        self.handler = handler
        super.init(frame: .zero)
        self.title = title
        self.bezelStyle = .rounded
        self.target = self
        self.action = #selector(run)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc private func run() {
        handler()
    }
}
