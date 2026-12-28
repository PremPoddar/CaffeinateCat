import Foundation

enum L10n {
    private static let bundle: Bundle = {
        let main = Bundle.main
        // The app bundle lets macOS honor both system and per-app language preferences.
        guard main.bundleURL.pathExtension != "app", let executable = main.executableURL else { return main }

        // The README's plain swiftc build looks for Resources next to the executable.
        let resources = executable.deletingLastPathComponent().appendingPathComponent("Resources")
        let folders = (try? FileManager.default.contentsOfDirectory(atPath: resources.path)) ?? []
        let translations = folders.sorted().compactMap { folder -> String? in
            let url = resources.appendingPathComponent(folder)
            guard url.pathExtension == "lproj", url.deletingPathExtension().lastPathComponent != "en" else {
                return nil
            }
            return url.deletingPathExtension().lastPathComponent
        }
        let preferences = UserDefaults.standard.stringArray(forKey: "AppleLanguages") ?? Locale.preferredLanguages
        let preferred = Bundle.preferredLocalizations(from: ["en"] + translations, forPreferences: preferences)
        guard let language = preferred.first else { return main }
        return Bundle(url: resources.appendingPathComponent(language + ".lproj")) ?? main
    }()

    // English source strings also serve as fallbacks for a standalone binary without resources.
    static func text(_ key: String) -> String {
        bundle.localizedString(forKey: key, value: key, table: nil)
    }

    static func format(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: text(key), locale: Locale.current, arguments: arguments)
    }
}
