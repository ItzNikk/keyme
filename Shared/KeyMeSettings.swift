import Foundation

enum KeyMeThemeMode: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
}

enum KeyMeAIProviderMode: String, CaseIterable, Identifiable {
    case auto
    case onDeviceLLM
    case localPrivate

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .auto: return "Auto (Apple Intelligence + Local)"
        case .onDeviceLLM: return "On-Device LLM Only"
        case .localPrivate: return "Instant Local NLP"
        }
    }
}

final class KeyMeSettings {
    static let shared = KeyMeSettings()

    /// Optional App Group identifier if you configure signing with a paid Apple Developer account.
    /// When unsigned / sideloaded without App Groups, KeyMe gracefully falls back to local `.standard`.
    static let appGroupID = "group.com.keyme.app"

    private let defaults: UserDefaults

    private enum Keys {
        static let showNumberRow = "keyme.showNumberRow"
        static let swipeTypingEnabled = "keyme.swipeTypingEnabled"
        static let suggestionsEnabled = "keyme.suggestionsEnabled"
        static let autoCapitalize = "keyme.autoCapitalize"
        static let doubleSpacePeriod = "keyme.doubleSpacePeriod"
        static let hapticsEnabled = "keyme.hapticsEnabled"
        static let keyPopupsEnabled = "keyme.keyPopupsEnabled"
        static let themeMode = "keyme.themeMode"
        static let aiProviderMode = "keyme.aiProviderMode"
        static let learnLocalWords = "keyme.learnLocalWords"
        static let recentEmojis = "keyme.recentEmojis"
        static let userLexicon = "keyme.userLexicon"
    }

    init() {
        if let groupDefaults = UserDefaults(suiteName: Self.appGroupID),
           FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Self.appGroupID) != nil {
            self.defaults = groupDefaults
        } else {
            self.defaults = .standard
        }
        registerDefaults()
    }

    private func registerDefaults() {
        defaults.register(defaults: [
            Keys.showNumberRow: true,
            Keys.swipeTypingEnabled: true,
            Keys.suggestionsEnabled: true,
            Keys.autoCapitalize: true,
            Keys.doubleSpacePeriod: true,
            Keys.hapticsEnabled: true,
            Keys.keyPopupsEnabled: true,
            Keys.themeMode: KeyMeThemeMode.system.rawValue,
            Keys.aiProviderMode: KeyMeAIProviderMode.auto.rawValue,
            Keys.learnLocalWords: true,
            Keys.recentEmojis: ["😀", "😂", "❤️", "👍", "🔥", "🙏", "😍", "🎉", "✨", "😎", "😊", "💯"]
        ])
    }

    var showNumberRow: Bool {
        get { defaults.bool(forKey: Keys.showNumberRow) }
        set { defaults.set(newValue, forKey: Keys.showNumberRow) }
    }

    var swipeTypingEnabled: Bool {
        get { defaults.bool(forKey: Keys.swipeTypingEnabled) }
        set { defaults.set(newValue, forKey: Keys.swipeTypingEnabled) }
    }

    var suggestionsEnabled: Bool {
        get { defaults.bool(forKey: Keys.suggestionsEnabled) }
        set { defaults.set(newValue, forKey: Keys.suggestionsEnabled) }
    }

    var autoCapitalize: Bool {
        get { defaults.bool(forKey: Keys.autoCapitalize) }
        set { defaults.set(newValue, forKey: Keys.autoCapitalize) }
    }

    var doubleSpacePeriod: Bool {
        get { defaults.bool(forKey: Keys.doubleSpacePeriod) }
        set { defaults.set(newValue, forKey: Keys.doubleSpacePeriod) }
    }

    var hapticsEnabled: Bool {
        get { defaults.bool(forKey: Keys.hapticsEnabled) }
        set { defaults.set(newValue, forKey: Keys.hapticsEnabled) }
    }

    var keyPopupsEnabled: Bool {
        get { defaults.bool(forKey: Keys.keyPopupsEnabled) }
        set { defaults.set(newValue, forKey: Keys.keyPopupsEnabled) }
    }

    var learnLocalWords: Bool {
        get { defaults.bool(forKey: Keys.learnLocalWords) }
        set { defaults.set(newValue, forKey: Keys.learnLocalWords) }
    }

    var themeMode: KeyMeThemeMode {
        get { KeyMeThemeMode(rawValue: defaults.string(forKey: Keys.themeMode) ?? "") ?? .system }
        set { defaults.set(newValue.rawValue, forKey: Keys.themeMode) }
    }

    var aiProviderMode: KeyMeAIProviderMode {
        get { KeyMeAIProviderMode(rawValue: defaults.string(forKey: Keys.aiProviderMode) ?? "") ?? .auto }
        set { defaults.set(newValue.rawValue, forKey: Keys.aiProviderMode) }
    }

    var recentEmojis: [String] {
        get { defaults.stringArray(forKey: Keys.recentEmojis) ?? [] }
        set { defaults.set(Array(newValue.prefix(24)), forKey: Keys.recentEmojis) }
    }

    func recordRecentEmoji(_ emoji: String) {
        var list = recentEmojis.filter { $0 != emoji }
        list.insert(emoji, at: 0)
        recentEmojis = list
    }

    var userLexicon: [String: Int] {
        get { defaults.dictionary(forKey: Keys.userLexicon) as? [String: Int] ?? [:] }
        set { defaults.set(newValue, forKey: Keys.userLexicon) }
    }

    func recordWordUsage(_ rawWord: String) {
        guard learnLocalWords else { return }
        let word = rawWord.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard word.count >= 2, word.count <= 28, word.allSatisfy({ $0.isLetter || $0 == "'" }) else { return }
        var dict = userLexicon
        dict[word, default: 0] += 1
        if dict.count > 1200 {
            let trimmed = dict.sorted { $0.value > $1.value }.prefix(1000)
            dict = Dictionary(uniqueKeysWithValues: trimmed.map { ($0.key, $0.value) })
        }
        userLexicon = dict
    }

    func resetLearnedData() {
        defaults.removeObject(forKey: Keys.userLexicon)
        defaults.set(["😀", "😂", "❤️", "👍", "🔥", "🙏"], forKey: Keys.recentEmojis)
    }
}
