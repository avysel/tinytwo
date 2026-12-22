import Foundation

extension Bundle {
    static var module: Bundle {
        let bundleName = "KeyboardShortcuts.bundle"
        let candidates = [
            Bundle.main.resourceURL?.appendingPathComponent(bundleName),
            Bundle.main.bundleURL.appendingPathComponent(bundleName)
        ]
        for url in candidates {
            if let url, let bundle = Bundle(url: url) {
                return bundle
            }
        }
        return .main
    }
}
