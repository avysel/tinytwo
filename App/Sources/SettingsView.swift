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

    private var cells = SettingsStore.shared.cells
    private let testLabel = NSTextField(labelWithString: "")
    private let iconToggle = NSButton(checkboxWithTitle: "Hide the menu bar icon", target: nil, action: nil)
    private let loginToggle = NSButton(checkboxWithTitle: "Launch at login", target: nil, action: nil)
    private var cellFields: [NSTextField] = []
    private var keyLabels: [NSTextField] = []
    private let extraCellPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private var extraRecorder: KeyboardShortcuts.RecorderCocoa?

    convenience init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 680, height: 624),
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
        iconToggle.state = SettingsStore.shared.iconHidden ? .on : .off
        loginToggle.state = SMAppService.mainApp.status == .enabled ? .on : .off
        for (index, field) in cellFields.enumerated() where index < cells.count {
            field.stringValue = cells[index].symbol ?? ""
        }
        for (index, label) in keyLabels.enumerated() where index < cells.count {
            label.stringValue = cells[index].keyLabel
        }
        extraCellPopup.removeAllItems()
        for cell in cells where !cell.isEmpty {
            extraCellPopup.addItem(withTitle: "\(cell.symbol ?? "") (\(cell.keyLabel))")
            extraCellPopup.lastItem?.tag = cell.id
        }
        extraCellChanged()
    }

    @objc private func extraCellChanged() {
        extraRecorder?.shortcutName = .cellShortcut(extraCellPopup.selectedTag())
    }

    private func makeContent() -> NSView {
        let root = NSView(frame: NSRect(x: 0, y: 0, width: 680, height: 624))

        let title = NSTextField(labelWithString: "Settings")
        title.font = .boldSystemFont(ofSize: 20)
        title.frame = NSRect(x: 20, y: 579, width: 200, height: 28)
        root.addSubview(title)

        let paletteLabel = NSTextField(labelWithString: "Open palette")
        paletteLabel.frame = NSRect(x: 20, y: 543, width: 240, height: 20)
        root.addSubview(paletteLabel)
        let paletteChord = NSTextField(labelWithString: ShortcutFamily.display)
        paletteChord.font = .boldSystemFont(ofSize: 13)
        paletteChord.frame = NSRect(x: 280, y: 543, width: 180, height: 20)
        paletteChord.setAccessibilityLabel("Open palette \(ShortcutFamily.display)")
        root.addSubview(paletteChord)

        let digitHint = NSTextField(wrappingLabelWithString: "")
        digitHint.attributedStringValue = Self.digitShortcutHint()
        digitHint.frame = NSRect(x: 20, y: 504, width: 640, height: 32)
        root.addSubview(digitHint)

        extraCellPopup.frame = NSRect(x: 20, y: 468, width: 240, height: 26)
        extraCellPopup.target = self
        extraCellPopup.action = #selector(extraCellChanged)
        root.addSubview(extraCellPopup)
        let extraRecorder = KeyboardShortcuts.RecorderCocoa(for: .cellShortcut(1))
        extraRecorder.frame = NSRect(x: 280, y: 468, width: 180, height: 26)
        root.addSubview(extraRecorder)
        self.extraRecorder = extraRecorder

        let testButton = NSButton(title: "Test", target: self, action: #selector(armTest))
        testButton.frame = NSRect(x: 20, y: 430, width: 90, height: 28)
        root.addSubview(testButton)
        testLabel.frame = NSRect(x: 120, y: 434, width: 520, height: 20)
        testLabel.textColor = .secondaryLabelColor
        root.addSubview(testLabel)

        iconToggle.target = self
        iconToggle.action = #selector(toggleIcon)
        iconToggle.frame = NSRect(x: 20, y: 398, width: 360, height: 22)
        root.addSubview(iconToggle)

        loginToggle.target = self
        loginToggle.action = #selector(toggleLogin)
        loginToggle.frame = NSRect(x: 20, y: 372, width: 360, height: 22)
        root.addSubview(loginToggle)

        let paletteTitle = NSTextField(labelWithString: "Palette: change a symbol, or drag a cell onto another")
        paletteTitle.frame = NSRect(x: 20, y: 338, width: 620, height: 20)
        root.addSubview(paletteTitle)

        cellFields = []
        keyLabels = []
        for cell in cells {
            let column = cell.id % 10
            let row = cell.id / 10
            let field = DraggableSymbolField(frame: NSRect(
                x: 20 + CGFloat(column) * 64,
                y: 288 - CGFloat(row) * 52,
                width: 58,
                height: 24
            ))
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
            key.frame = NSRect(x: field.frame.minX, y: field.frame.minY - 16, width: 58, height: 14)
            root.addSubview(key)
            cellFields.append(field)
            keyLabels.append(key)
        }

        let reset = NSButton(title: "Restore defaults", target: self, action: #selector(confirmReset))
        reset.frame = NSRect(x: 20, y: 20, width: 260, height: 28)
        root.addSubview(reset)
        return root
    }

    private static func digitShortcutHint() -> NSAttributedString {
        ShortcutFamily.hint
    }

    func controlTextDidEndEditing(_ notification: Notification) {
        guard let field = notification.object as? NSTextField else { return }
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
        alert.informativeText = "Shortcuts and cells will return to their original state."
        alert.addButton(withTitle: "Restore")
        alert.addButton(withTitle: "Cancel")
        if alert.runModal() == .alertFirstButtonReturn {
            SettingsStore.shared.restoreDefaults()
            cells = SettingsStore.shared.cells
            reload()
            onCellsChange?(cells)
        }
    }

    private func swapCells(_ first: Int, _ second: Int) {
        guard first != second,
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

final class DraggableSymbolField: NSTextField, NSDraggingSource {
    var onDropCell: ((Int, Int) -> Void)?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        registerForDraggedTypes([.string])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func mouseDragged(with event: NSEvent) {
        let item = NSDraggingItem(pasteboardWriter: "\(tag)" as NSString)
        item.setDraggingFrame(bounds, contents: stringValue)
        beginDraggingSession(with: [item], event: event, source: self)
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
