import Carbon.HIToolbox
import Foundation

enum KeyboardLayout {
    static let digitKeys: [UInt16] = [18, 19, 20, 21, 23, 22, 26, 28, 25, 29]

    static func currentLayoutID() -> String {
        sourceID(TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue())
            ?? "unknown"
    }

    static func currentCharacters() -> [UInt16: String] {
        characters(from: TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue())
    }

    static func currentLabels() -> [UInt16: String] {
        let layout = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue()
        let fallback = TISCopyCurrentASCIICapableKeyboardLayoutInputSource()?.takeRetainedValue()
        var labels: [UInt16: String] = [:]
        for (index, key) in GridPlacement.keyCodes.enumerated() {
            if index < 10 {
                labels[key] = GridPlacement.digitLabels[index]
                continue
            }
            let primary = translate(key: key, source: layout)
            let chosen = isReadable(primary) ? primary : translate(key: key, source: fallback)
            labels[key] = displayLabel(chosen)
        }
        return labels
    }

    static func characters(forLayoutID id: String) -> [UInt16: String]? {
        guard let source = layoutSource(id: id) else { return nil }
        return characters(from: source)
    }

    static func labels(forLayoutID id: String) -> [UInt16: String]? {
        guard let source = layoutSource(id: id) else { return nil }
        let fallback = TISCopyCurrentASCIICapableKeyboardLayoutInputSource()?.takeRetainedValue()
        var labels: [UInt16: String] = [:]
        for (index, key) in GridPlacement.keyCodes.enumerated() {
            if index < 10 {
                labels[key] = GridPlacement.digitLabels[index]
                continue
            }
            let primary = translate(key: key, source: source)
            let chosen = isReadable(primary) ? primary : translate(key: key, source: fallback)
            labels[key] = displayLabel(chosen)
        }
        return labels
    }

    static func label(for key: UInt16, raw: String, fallback: String) -> String {
        if let index = digitKeys.firstIndex(of: key) {
            return GridPlacement.digitLabels[index]
        }
        let chosen = isReadable(raw) ? raw : fallback
        return displayLabel(chosen)
    }

    static func isReadable(_ value: String) -> Bool {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        return trimmed.unicodeScalars.allSatisfy { scalar in
            !CharacterSet.controlCharacters.contains(scalar) && scalar.value != 0xFFFD
        }
    }

    static func displayLabel(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count == 1, trimmed.rangeOfCharacter(from: .letters) != nil else {
            return trimmed
        }
        return trimmed.uppercased()
    }

    private static func characters(from source: TISInputSource?) -> [UInt16: String] {
        var result: [UInt16: String] = [:]
        for key in GridPlacement.keyCodes {
            result[key] = translate(key: key, source: source)
        }
        return result
    }

    private static func layoutSource(id: String) -> TISInputSource? {
        let filter = [kTISPropertyInputSourceID: id] as CFDictionary
        let list = TISCreateInputSourceList(filter, true)?.takeRetainedValue() as? [TISInputSource]
        return list?.first
    }

    private static func sourceID(_ source: TISInputSource?) -> String? {
        guard let source,
              let pointer = TISGetInputSourceProperty(source, kTISPropertyInputSourceID)
        else { return nil }
        return Unmanaged<CFString>.fromOpaque(pointer).takeUnretainedValue() as String
    }

    private static func translate(key: UInt16, source: TISInputSource?) -> String {
        guard let source,
              let pointer = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData)
        else { return "" }
        let data = Unmanaged<CFData>.fromOpaque(pointer).takeUnretainedValue() as Data
        var deadKeyState: UInt32 = 0
        var length = 0
        var chars = [UniChar](repeating: 0, count: 4)
        let status = data.withUnsafeBytes { raw -> OSStatus in
            guard let layout = raw.bindMemory(to: UCKeyboardLayout.self).baseAddress else {
                return OSStatus(paramErr)
            }
            return UCKeyTranslate(
                layout,
                key,
                UInt16(kUCKeyActionDisplay),
                0,
                UInt32(LMGetKbdType()),
                OptionBits(kUCKeyTranslateNoDeadKeysBit),
                &deadKeyState,
                4,
                &length,
                &chars
            )
        }
        guard status == noErr, length > 0 else { return "" }
        return String(utf16CodeUnits: chars, count: length)
    }
}
