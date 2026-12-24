import AppKit
import ApplicationServices
import Carbon.HIToolbox
import KeyboardShortcuts
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private let palette = PalettePanel()
    private var settingsController: SettingsWindowController?
    private var aboutController: AboutWindowController?
    private var onboardingController: OnboardingWindowController?
    private var previousApp: NSRunningApplication?
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var globalClickMonitor: Any?
    private var localClickMonitor: Any?
    private var localKeyMonitor: Any?
    private var globalKeyMonitor: Any?
    private var escapeHotKeyRef: EventHotKeyRef?
    private var escapeHandlerRef: EventHandlerRef?
    private var paletteOpenedAt: CFAbsoluteTime = 0
    private var lastOpenDurationMs: Double = 0
    private var paletteInsertLocked = false
    private var chordArmed = false
    private var chordConsumed = false
    private var familySessionActive = false
    private static let escapeHotKeySignature: OSType = 0x54545732 // TTW2

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupStatusItem()
        setupPalette()
        SettingsStore.shared.prepareDirectShortcuts()
        SettingsStore.shared.migratePaletteShortcutIfNeeded()
        registerHotkeys()
        startEventTap()
        observeLayoutChanges()
        applyIconVisibility()

        UserDefaults.standard.set(InsertionService.isTrusted, forKey: "tinytwo.accessibilityTrusted")
        if SettingsStore.shared.iconHidden {
            showSettings()
        } else if !SettingsStore.shared.didOnboard {
            showOnboarding()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showSettings()
        return false
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        startEventTap()
    }

    private func setupStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = Self.menuBarKeyIcon()
        item.button?.imagePosition = .imageOnly
        item.button?.title = ""
        item.button?.toolTip = "TinyTwo"
        item.button?.setAccessibilityTitle("TinyTwo")
        item.button?.target = self
        item.button?.action = #selector(statusItemClicked(_:))
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        statusItem = item
    }

    private static func menuBarKeyIcon() -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { rect in
            let keyRect = rect.insetBy(dx: 1.5, dy: 2)
            let key = NSBezierPath(roundedRect: keyRect, xRadius: 3.5, yRadius: 3.5)
            NSColor.black.setStroke()
            key.lineWidth = 1.35
            key.stroke()

            let label = "²" as NSString
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 9, weight: .semibold),
                .foregroundColor: NSColor.black
            ]
            let labelSize = label.size(withAttributes: attrs)
            label.draw(
                at: NSPoint(
                    x: keyRect.maxX - labelSize.width - 2.4,
                    y: keyRect.maxY - labelSize.height - 1.1
                ),
                withAttributes: attrs
            )
            return true
        }
        image.isTemplate = true
        return image
    }

    private func setupPalette() {
        palette.onPick = { [weak self] cell in
            self?.insertFromPalette(cell)
        }
        palette.onCancel = { [weak self] in
            self?.closePalette()
        }
        palette.reload(cells: SettingsStore.shared.cells, extendedPaletteSlots: SettingsStore.shared.extendedPaletteCells)
    }

    private func registerHotkeys() {
        for item in KeyboardShortcuts.Name.superscriptShortcuts {
            KeyboardShortcuts.onKeyUp(for: item.name) { [weak self] in
                guard KeyboardShortcuts.getShortcut(for: item.name) != nil else { return }
                self?.handleDirectInsert(item.symbol, label: item.symbol)
            }
        }
        KeyboardShortcuts.onKeyUp(for: .openPalette) { [weak self] in
            self?.handlePaletteShortcut()
        }
        for id in 0..<GridModel.cellCount {
            KeyboardShortcuts.onKeyUp(for: .cellShortcut(id)) { [weak self] in
                guard let self, !self.palette.isVisible else { return }
                guard let cell = SettingsStore.shared.cells.first(where: { $0.id == id }),
                      let symbol = cell.symbol, !symbol.isEmpty
                else { return }
                self.handleDirectInsert(symbol, label: cell.keyLabel)
            }
        }
    }

    private func handleDirectInsert(_ symbol: String, label: String) {
        if palette.isVisible { return }
        if ShortcutTester.shared.isArmed {
            ShortcutTester.shared.note(label)
            return
        }
        InsertionService.insert(symbol)
    }

    private func handlePaletteShortcut() {
        if ShortcutTester.shared.isArmed {
            ShortcutTester.shared.note("palette")
            return
        }
        togglePalette(fromMenuBar: false)
    }

    @objc private func statusItemClicked(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp {
            showStatusMenu()
        } else {
            togglePalette(fromMenuBar: true)
        }
    }

    private func showStatusMenu() {
        let menu = NSMenu()
        menu.addItem(withTitle: "Settings", action: #selector(openSettingsFromMenu), keyEquivalent: "")
        let login = NSMenuItem(
            title: "Launch at login",
            action: #selector(toggleLaunchAtLogin),
            keyEquivalent: ""
        )
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)
        menu.addItem(withTitle: "About TinyTwo", action: #selector(openAboutFromMenu), keyEquivalent: "")
        menu.addItem(withTitle: "Quit", action: #selector(quitApp), keyEquivalent: "")
        menu.items.forEach { $0.target = self }
        statusItem?.menu = menu
        statusItem?.button?.performClick(nil)
        statusItem?.menu = nil
    }

    @objc private func openSettingsFromMenu() {
        showSettings()
    }

    @objc private func openAboutFromMenu() {
        showAbout()
    }

    @objc private func toggleLaunchAtLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            NSSound.beep()
        }
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }

    private func togglePalette(fromMenuBar: Bool) {
        if palette.isVisible {
            closePalette()
            return
        }
        previousApp = NSWorkspace.shared.frontmostApplication
        palette.reload(cells: SettingsStore.shared.cells, extendedPaletteSlots: SettingsStore.shared.extendedPaletteCells)
        palette.onPinToggle = { [weak self] _ in
            self?.keepInsertionTargetFrontmost()
        }
        paletteOpenedAt = CFAbsoluteTimeGetCurrent()
        if fromMenuBar {
            palette.showUnderMenuBar(relativeTo: statusItem?.button)
        } else {
            let anchor = InsertionService.paletteAnchor()
            palette.show(near: anchor.point)
        }
        lastOpenDurationMs = (CFAbsoluteTimeGetCurrent() - paletteOpenedAt) * 1000
        UserDefaults.standard.set(lastOpenDurationMs, forKey: "tinytwo.lastOpenDurationMs")
        UserDefaults.standard.set(InsertionService.isTrusted, forKey: "tinytwo.accessibilityTrusted")
        startEventTap()
        startOutsideClickMonitors()
        startEscapeCancel()
    }

    private func insertFromPalette(_ cell: PaletteCell) {
        guard let symbol = cell.symbol, !symbol.isEmpty else { return }
        guard !paletteInsertLocked else { return }
        let pinned = SettingsStore.shared.palettePinned
        if !pinned {
            paletteInsertLocked = true
        }
        palette.playPress(for: cell, returnsToRest: pinned) { [weak self] in
            guard let self, !pinned else { return }
            self.closePalette()
        }
        let target = insertionTarget()
        previousApp = target
        if NSWorkspace.shared.frontmostApplication?.processIdentifier != target?.processIdentifier {
            target?.activate()
        }
        let targetPID = target?.processIdentifier
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.03) {
            InsertionService.insert(symbol, to: targetPID)
        }
    }

    private func insertionTarget() -> NSRunningApplication? {
        if let frontmost = NSWorkspace.shared.frontmostApplication,
           frontmost.processIdentifier != ProcessInfo.processInfo.processIdentifier {
            return frontmost
        }
        return previousApp
    }

    private func keepInsertionTargetFrontmost() {
        guard let target = insertionTarget() else { return }
        if NSWorkspace.shared.frontmostApplication?.processIdentifier != target.processIdentifier {
            target.activate()
        }
    }

    private func closePalette() {
        paletteInsertLocked = false
        palette.clearPress()
        stopEscapeCancel()
        stopOutsideClickMonitors()
        palette.orderOut(nil)
    }

    private func startOutsideClickMonitors() {
        stopOutsideClickMonitors()
        globalClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] _ in
            self?.closePaletteIfClickOutside()
        }
        localClickMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] event in
            if event.window === self?.palette {
                return event
            }
            self?.closePaletteIfClickOutside()
            return event
        }
        localKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53, self?.palette.isVisible == true {
                self?.closePalette()
                return nil
            }
            return event
        }
        globalKeyMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53, self?.palette.isVisible == true {
                self?.closePalette()
            }
        }
    }

    private func stopOutsideClickMonitors() {
        if let globalClickMonitor {
            NSEvent.removeMonitor(globalClickMonitor)
        }
        if let localClickMonitor {
            NSEvent.removeMonitor(localClickMonitor)
        }
        if let localKeyMonitor {
            NSEvent.removeMonitor(localKeyMonitor)
        }
        if let globalKeyMonitor {
            NSEvent.removeMonitor(globalKeyMonitor)
        }
        globalClickMonitor = nil
        localClickMonitor = nil
        localKeyMonitor = nil
        globalKeyMonitor = nil
    }

    private func startEscapeCancel() {
        stopEscapeCancel()
        installEscapeHandlerIfNeeded()
        var hotKeyRef: EventHotKeyRef?
        let hotKeyID = EventHotKeyID(signature: Self.escapeHotKeySignature, id: 1)
        RegisterEventHotKey(
            UInt32(kVK_Escape),
            0,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        escapeHotKeyRef = hotKeyRef
    }

    private func stopEscapeCancel() {
        if let escapeHotKeyRef {
            UnregisterEventHotKey(escapeHotKeyRef)
        }
        escapeHotKeyRef = nil
    }

    private func installEscapeHandlerIfNeeded() {
        guard escapeHandlerRef == nil else { return }
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        let userData = Unmanaged.passUnretained(self).toOpaque()
        InstallEventHandler(
            GetApplicationEventTarget(),
            { _, event, userData -> OSStatus in
                guard let event, let userData else { return noErr }
                var hotKeyID = EventHotKeyID()
                GetEventParameter(
                    event,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hotKeyID
                )
                guard hotKeyID.signature == AppDelegate.escapeHotKeySignature else {
                    return OSStatus(eventNotHandledErr)
                }
                let delegate = Unmanaged<AppDelegate>.fromOpaque(userData).takeUnretainedValue()
                DispatchQueue.main.async {
                    delegate.closePalette()
                }
                return noErr
            },
            1,
            &eventType,
            userData,
            &escapeHandlerRef
        )
    }

    private func closePaletteIfClickOutside() {
        guard palette.isVisible else { return }
        let point = NSEvent.mouseLocation
        if palette.frame.contains(point) {
            return
        }
        if let button = statusItem?.button, let window = button.window {
            let iconFrame = window.convertToScreen(button.convert(button.bounds, to: nil))
            if iconFrame.contains(point) {
                return
            }
        }
        closePalette()
    }

    private func startEventTap() {
        if eventTap != nil { return }
        let mask = (1 << CGEventType.keyDown.rawValue)
            | (1 << CGEventType.flagsChanged.rawValue)
        let callback: CGEventTapCallBack = { _, type, event, refcon in
            guard let refcon else { return Unmanaged.passUnretained(event) }
            let delegate = Unmanaged<AppDelegate>.fromOpaque(refcon).takeUnretainedValue()
            return delegate.handleSessionEvent(type: type, event: event)
        }
        let refcon = Unmanaged.passUnretained(self).toOpaque()
        eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(mask),
            callback: callback,
            userInfo: refcon
        )
        guard let eventTap else { return }
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        if let runLoopSource {
            CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }
        CGEvent.tapEnable(tap: eventTap, enable: true)
    }

    private func handleSessionEvent(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let eventTap {
                CGEvent.tapEnable(tap: eventTap, enable: true)
            }
            return Unmanaged.passUnretained(event)
        }
        if type == .flagsChanged {
            handleChordFlags(event.flags)
            return Unmanaged.passUnretained(event)
        }
        guard type == .keyDown else {
            return Unmanaged.passUnretained(event)
        }
        if event.getIntegerValueField(.eventSourceUserData) == InsertionService.syntheticEventMarker {
            return Unmanaged.passUnretained(event)
        }
        if chordArmed, ShortcutFamily.matches(event.flags) {
            chordConsumed = true
        }
        guard palette.isVisible else {
            return Unmanaged.passUnretained(event)
        }
        return handlePaletteEvent(event: event)
    }

    private func handleChordFlags(_ flags: CGEventFlags) {
        if ShortcutFamily.matches(flags) {
            if !chordArmed {
                chordArmed = true
                chordConsumed = false
            }
            familySessionActive = true
            return
        }
        if familySessionActive, !ShortcutFamily.containsFamilyModifier(flags) {
            familySessionActive = false
        }
        guard chordArmed else { return }
        chordArmed = false
        let consumed = chordConsumed
        chordConsumed = false
        guard !consumed else { return }
        DispatchQueue.main.async { [weak self] in
            self?.handlePaletteShortcut()
        }
    }

    private func handlePaletteEvent(event: CGEvent) -> Unmanaged<CGEvent>? {
        if ShortcutFamily.containsCommandOutsideFamily(event.flags), !familySessionActive {
            return Unmanaged.passUnretained(event)
        }
        let keyCode = UInt16(event.getIntegerValueField(.keyboardEventKeycode))
        if keyCode == 53 {
            DispatchQueue.main.async { [weak self] in self?.closePalette() }
            return nil
        }
        if keyCode == 123 || keyCode == 124 || keyCode == 125 || keyCode == 126 {
            let dx = keyCode == 123 ? -1 : (keyCode == 124 ? 1 : 0)
            let dy = keyCode == 126 ? -1 : (keyCode == 125 ? 1 : 0)
            DispatchQueue.main.async { [weak self] in self?.palette.moveSelection(dx: dx, dy: dy) }
            return nil
        }
        if keyCode == 36 || keyCode == 76 {
            DispatchQueue.main.async { [weak self] in
                guard let self, let cell = self.palette.selectedCell() else { return }
                self.insertFromPalette(cell)
            }
            return nil
        }
        if let cell = SettingsStore.shared.cells.first(where: { $0.keyCode == keyCode }) {
            if cell.isEmpty {
                return nil
            }
            DispatchQueue.main.async { [weak self] in self?.insertFromPalette(cell) }
            return nil
        }
        return Unmanaged.passUnretained(event)
    }

    private func showSettings() {
        if settingsController == nil {
            let controller = SettingsWindowController()
            controller.onIconVisibilityChange = { [weak self] _ in self?.applyIconVisibility() }
            controller.onCellsChange = { [weak self] cells in
                SettingsStore.shared.refreshCellShortcuts()
                self?.palette.reload(cells: cells, extendedPaletteSlots: SettingsStore.shared.extendedPaletteCells)
            }
            controller.onExtendedPaletteChange = { [weak self] in
                self?.palette.reload(
                    cells: SettingsStore.shared.cells,
                    extendedPaletteSlots: SettingsStore.shared.extendedPaletteCells
                )
            }
            settingsController = controller
        }
        settingsController?.prepareForShow()
        NSApp.activate(ignoringOtherApps: true)
        settingsController?.showWindow(nil)
        settingsController?.window?.makeKeyAndOrderFront(nil)
    }

    private func showAbout() {
        if aboutController == nil {
            aboutController = AboutWindowController()
        }
        NSApp.activate(ignoringOtherApps: true)
        aboutController?.showWindow(nil)
        aboutController?.window?.makeKeyAndOrderFront(nil)
    }

    private func showOnboarding() {
        let controller = OnboardingWindowController(
            onOpenSettings: {
                InsertionService.promptForTrust()
                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                    NSWorkspace.shared.open(url)
                }
            },
            onContinue: { [weak self] in
                SettingsStore.shared.didOnboard = true
                self?.onboardingController?.close()
            }
        )
        onboardingController = controller
        NSApp.activate(ignoringOtherApps: true)
        controller.showWindow(nil)
        controller.window?.makeKeyAndOrderFront(nil)
    }

    private func applyIconVisibility() {
        statusItem?.isVisible = !SettingsStore.shared.iconHidden
    }

    private func observeLayoutChanges() {
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(layoutChanged),
            name: NSNotification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String),
            object: nil
        )
    }

    @objc private func layoutChanged() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            SettingsStore.shared.refreshCellShortcuts()
            let cells = SettingsStore.shared.cells
            if self.palette.isVisible {
                self.palette.reload(cells: cells, extendedPaletteSlots: SettingsStore.shared.extendedPaletteCells)
            }
            self.settingsController?.reload()
        }
    }
}
