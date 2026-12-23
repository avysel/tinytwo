import AppKit
import KeyboardShortcuts

enum ShortcutFamily {
    static let modifiers: NSEvent.ModifierFlags = [.control, .option, .command]

    static var display: String {
        var text = ""
        if modifiers.contains(.control) { text += "⌃" }
        if modifiers.contains(.option) { text += "⌥" }
        if modifiers.contains(.shift) { text += "⇧" }
        if modifiers.contains(.command) { text += "⌘" }
        return text
    }

    static var hint: NSAttributedString {
        hint(fontSize: 12, color: .secondaryLabelColor)
    }

    static func hint(fontSize: CGFloat, color: NSColor) -> NSAttributedString {
        let regular: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: fontSize),
            .foregroundColor: color
        ]
        let bold: [NSAttributedString.Key: Any] = [
            .font: NSFont.boldSystemFont(ofSize: fontSize),
            .foregroundColor: color
        ]
        let text = NSMutableAttributedString(string: "\(display) + key", attributes: bold)
        text.append(NSAttributedString(string: " inserts the matching character.", attributes: regular))
        return text
    }

    static func shortcut(keyCode: UInt16) -> KeyboardShortcuts.Shortcut {
        shortcut(key: KeyboardShortcuts.Key(rawValue: Int(keyCode)))
    }

    static func shortcut(key: KeyboardShortcuts.Key) -> KeyboardShortcuts.Shortcut {
        KeyboardShortcuts.Shortcut(key, modifiers: modifiers)
    }

    static func matches(_ flags: NSEvent.ModifierFlags) -> Bool {
        let relevant = flags.intersection([.control, .option, .shift, .command])
        return relevant == modifiers
    }

    static func matches(_ flags: CGEventFlags) -> Bool {
        let control = flags.contains(.maskControl)
        let option = flags.contains(.maskAlternate)
        let command = flags.contains(.maskCommand)
        let shift = flags.contains(.maskShift)
        let wantsControl = modifiers.contains(.control)
        let wantsOption = modifiers.contains(.option)
        let wantsCommand = modifiers.contains(.command)
        let wantsShift = modifiers.contains(.shift)
        return control == wantsControl
            && option == wantsOption
            && command == wantsCommand
            && shift == wantsShift
    }

    static func isPreviousDefault(_ shortcut: KeyboardShortcuts.Shortcut, keyCode: Int) -> Bool {
        shortcut.carbonKeyCode == keyCode && isControlOptionOnly(shortcut.modifiers)
    }

    static func isFamilyDefault(_ shortcut: KeyboardShortcuts.Shortcut, keyCode: Int) -> Bool {
        shortcut.carbonKeyCode == keyCode && matches(shortcut.modifiers)
    }

    static func isControlOptionOnly(_ flags: NSEvent.ModifierFlags) -> Bool {
        let relevant = flags.intersection([.control, .option, .shift, .command])
        return relevant == [.control, .option]
    }

    static func containsFamilyModifier(_ flags: CGEventFlags) -> Bool {
        if modifiers.contains(.control), flags.contains(.maskControl) { return true }
        if modifiers.contains(.option), flags.contains(.maskAlternate) { return true }
        if modifiers.contains(.command), flags.contains(.maskCommand) { return true }
        if modifiers.contains(.shift), flags.contains(.maskShift) { return true }
        return false
    }

    static func containsCommandOutsideFamily(_ flags: CGEventFlags) -> Bool {
        flags.contains(.maskCommand) && !matches(flags)
    }
}
