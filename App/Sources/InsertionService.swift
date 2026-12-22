import AppKit
import ApplicationServices
import Foundation

enum InsertionService {
    static let syntheticEventMarker: Int64 = 0x54543249 // TT2I

    static var isTrusted: Bool {
        AXIsProcessTrusted()
    }

    @discardableResult
    static func promptForTrust() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    static func insert(_ text: String, to pid: pid_t? = nil) {
        guard isTrusted else { return }
        let utf16 = Array(text.utf16)
        guard !utf16.isEmpty else { return }

        let source = CGEventSource(stateID: .hidSystemState)
        guard
            let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: true),
            let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: false)
        else { return }

        utf16.withUnsafeBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            keyDown.keyboardSetUnicodeString(stringLength: buffer.count, unicodeString: base)
            keyUp.keyboardSetUnicodeString(stringLength: buffer.count, unicodeString: base)
        }

        keyDown.flags = []
        keyUp.flags = []
        keyDown.setIntegerValueField(.eventSourceUserData, value: syntheticEventMarker)
        keyUp.setIntegerValueField(.eventSourceUserData, value: syntheticEventMarker)
        if let pid {
            keyDown.postToPid(pid)
            keyUp.postToPid(pid)
        } else {
            keyDown.post(tap: .cghidEventTap)
            keyUp.post(tap: .cghidEventTap)
        }
    }

    static func caretPosition() -> CGPoint? {
        guard isTrusted else { return nil }
        let systemWide = AXUIElementCreateSystemWide()
        var focusedObject: CFTypeRef?
        guard AXUIElementCopyAttributeValue(systemWide, kAXFocusedUIElementAttribute as CFString, &focusedObject) == .success,
              let focusedObject
        else { return nil }

        let focused = focusedObject as! AXUIElement
        var rangeObject: CFTypeRef?
        guard AXUIElementCopyAttributeValue(focused, kAXSelectedTextRangeAttribute as CFString, &rangeObject) == .success,
              let rangeObject
        else { return nil }

        var boundsObject: CFTypeRef?
        guard AXUIElementCopyParameterizedAttributeValue(
            focused,
            kAXBoundsForRangeParameterizedAttribute as CFString,
            rangeObject,
            &boundsObject
        ) == .success, let boundsObject else { return nil }

        var rect = CGRect.zero
        guard AXValueGetValue(boundsObject as! AXValue, .cgRect, &rect) else { return nil }
        if rect.origin.x == 0 && rect.origin.y == 0 && rect.size.width == 0 && rect.size.height == 0 {
            return nil
        }
        return CGPoint(x: rect.midX, y: rect.maxY)
    }

    static func mousePosition() -> CGPoint {
        CGEvent(source: nil)?.location ?? .zero
    }

    static func paletteAnchor(forceUnknownCaret: Bool = false) -> (point: CGPoint, source: String) {
        if !forceUnknownCaret, let caret = caretPosition() {
            return (caret, "caret")
        }
        return (mousePosition(), "mouse")
    }
}
