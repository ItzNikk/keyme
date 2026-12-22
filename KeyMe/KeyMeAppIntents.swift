import AppIntents
import Foundation

@available(iOS 16.0, *)
enum KeyMeIntentAction: String, AppEnum {
    case fixGrammar
    case polish
    case casual
    case formal
    case shorten
    case expand
    case emojiBoost

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "KeyMe AI Action"

    static var caseDisplayRepresentations: [KeyMeIntentAction: DisplayRepresentation] = [
        .fixGrammar: "Fix Grammar",
        .polish: "Polish",
        .casual: "Make Casual",
        .formal: "Make Formal",
        .shorten: "Shorten",
        .expand: "Expand",
        .emojiBoost: "Add Emojis"
    ]

    var mapped: KeyMeAIAction {
        switch self {
        case .fixGrammar: return .fixGrammar
        case .polish: return .polish
        case .casual: return .casual
        case .formal: return .formal
        case .shorten: return .shorten
        case .expand: return .expand
        case .emojiBoost: return .emojiBoost
        }
    }
}

/// Exposes KeyMe's private on-device AI rewrites directly to Siri and the Shortcuts app.
@available(iOS 16.0, *)
struct RewriteWithKeyMeIntent: AppIntent {
    static var title: LocalizedStringResource = "Rewrite with KeyMe AI"
    static var description = IntentDescription("Rewrites text privately on-device using Apple Intelligence (Foundation Models) or KeyMe's local NLP engine.")

    @Parameter(title: "Text")
    var text: String

    @Parameter(title: "Action", default: .polish)
    var action: KeyMeIntentAction

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let result = await KeyMeAIEngine.shared.transform(text, action: action.mapped)
        return .result(value: result.text)
    }
}

@available(iOS 16.0, *)
struct KeyMeShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: RewriteWithKeyMeIntent(),
            phrases: [
                "Rewrite text with \(.applicationName)",
                "Fix grammar with \(.applicationName)"
            ],
            shortTitle: "KeyMe AI Rewrite",
            systemImageName: "sparkles"
        )
    }
}
