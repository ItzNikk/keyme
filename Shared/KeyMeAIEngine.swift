import Foundation
import NaturalLanguage

#if canImport(FoundationModels)
import FoundationModels
#endif

enum KeyMeAIAction: String, CaseIterable, Identifiable {
    case fixGrammar
    case polish
    case casual
    case formal
    case shorten
    case expand
    case emojiBoost

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fixGrammar: return "Fix"
        case .polish: return "Polish"
        case .casual: return "Casual"
        case .formal: return "Formal"
        case .shorten: return "Shorten"
        case .expand: return "Expand"
        case .emojiBoost: return "Emoji"
        }
    }

    var systemPrompt: String {
        switch self {
        case .fixGrammar:
            return "Fix spelling, grammar, and punctuation only. Keep the exact meaning and tone. Return only the corrected text."
        case .polish:
            return "Rewrite clearly, naturally, and professionally while preserving meaning. Return only the rewritten text."
        case .casual:
            return "Rewrite in a friendly, casual everyday texting tone. Return only the rewritten text."
        case .formal:
            return "Rewrite in a polite, formal, professional tone. Return only the rewritten text."
        case .shorten:
            return "Make this concise and direct while keeping the key message. Return only the shortened text."
        case .expand:
            return "Expand slightly with natural, helpful detail while staying concise. Return only the expanded text."
        case .emojiBoost:
            return "Add 1 to 3 fitting Apple emojis to enhance this message naturally. Return only the updated text."
        }
    }
}

struct KeyMeAIResult {
    let text: String
    let engineLabel: String
}

/// Hybrid 100% private on-device AI engine:
/// - Uses Apple's native `FoundationModels` (`SystemLanguageModel`) when compiled with iOS 26+/27+ SDK and available on device.
/// - Gracefully falls back to an instant, zero-network local NLP rewrite engine when unavailable (e.g. older iPhone or restricted extension).
final class KeyMeAIEngine {
    static let shared = KeyMeAIEngine()

    var isAppleIntelligenceAvailable: Bool {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            return SystemLanguageModel.default.isAvailable
        }
        #endif
        return false
    }

    var statusSummary: String {
        if KeyMeSettings.shared.aiProviderMode == .localPrivate {
            return "Local NLP"
        }
        if isAppleIntelligenceAvailable {
            return "On-Device AI"
        }
        return "Local NLP"
    }

    func transform(_ input: String, action: KeyMeAIAction) async -> KeyMeAIResult {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return KeyMeAIResult(text: input, engineLabel: "Empty")
        }

        let mode = KeyMeSettings.shared.aiProviderMode
        if mode != .localPrivate {
            #if canImport(FoundationModels)
            if #available(iOS 26.0, *), SystemLanguageModel.default.isAvailable {
                do {
                    let session = LanguageModelSession(instructions: action.systemPrompt)
                    let response = try await session.respond(to: trimmed)
                    let output = response.content.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !output.isEmpty {
                        return KeyMeAIResult(text: output, engineLabel: "Apple Intelligence")
                    }
                } catch {
                    // Fall through to local offline NLP engine so the keyboard always responds cleanly.
                }
            }
            #endif
        }

        let fallback = localTransform(trimmed, action: action)
        return KeyMeAIResult(text: fallback, engineLabel: "Local Private NLP")
    }

    // MARK: - Instant Zero-Network Local NLP Engine

    private func localTransform(_ text: String, action: KeyMeAIAction) -> String {
        switch action {
        case .fixGrammar:
            return applyGrammarCleanup(text)
        case .polish:
            let cleaned = applyGrammarCleanup(text)
            return polishedPhrasing(cleaned)
        case .casual:
            return casualize(text)
        case .formal:
            return formalize(text)
        case .shorten:
            return shortenText(text)
        case .expand:
            return expandText(text)
        case .emojiBoost:
            return addSmartEmojis(text)
        }
    }

    private func applyGrammarCleanup(_ text: String) -> String {
        var result = text.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let fixes: [(String, String)] = [
            ("\\bi\\b", "I"),
            ("\\bim\\b", "I'm"),
            ("\\bdont\\b", "don't"),
            ("\\bcant\\b", "can't"),
            ("\\bwont\\b", "won't"),
            ("\\bdidnt\\b", "didn't"),
            ("\\bdoesnt\\b", "doesn't"),
            ("\\bisnt\\b", "isn't"),
            ("\\barent\\b", "aren't"),
            ("\\bive\\b", "I've"),
            ("\\byoure\\b", "you're"),
            ("\\btheyre\\b", "they're"),
            ("\\bthats\\b", "that's"),
            ("\\bplz\\b", "please"),
            ("\\bpls\\b", "please"),
            ("\\bthx\\b", "thanks"),
            ("\\bu\\b", "you"),
            ("\\bur\\b", "your"),
            ("\\brn\\b", "right now"),
            ("\\btmrw\\b", "tomorrow"),
            ("\\bmsg\\b", "message"),
            ("\\bbtw\\b", "by the way"),
            ("\\bidk\\b", "I don't know")
        ]

        for (pattern, replacement) in fixes {
            result = result.replacingOccurrences(
                of: pattern,
                with: replacement,
                options: [.regularExpression, .caseInsensitive]
            )
        }

        if let first = result.first {
            result = first.uppercased() + result.dropFirst()
        }
        if let last = result.last, !".!?".contains(last) {
            result.append(".")
        }
        return result
    }

    private func polishedPhrasing(_ text: String) -> String {
        var r = text
        let upgrades: [(String, String)] = [
            ("(?i)^hey ", "Hi "),
            ("(?i)\\bkind of\\b", "somewhat"),
            ("(?i)\\breally good\\b", "excellent"),
            ("(?i)\\bvery bad\\b", "poor"),
            ("(?i)\\bget back to you\\b", "follow up with you"),
            ("(?i)\\blet me know\\b", "please let me know")
        ]
        for (pattern, rep) in upgrades {
            r = r.replacingOccurrences(of: pattern, with: rep, options: .regularExpression)
        }
        return r
    }

    private func casualize(_ text: String) -> String {
        var r = text
        let swaps: [(String, String)] = [
            ("(?i)\\bHello\\b", "Hey"),
            ("(?i)\\bThank you very much\\b", "Thanks so much"),
            ("(?i)\\bI am\\b", "I'm"),
            ("(?i)\\bdo not\\b", "don't"),
            ("(?i)\\bcannot\\b", "can't"),
            ("(?i)\\bwill not\\b", "won't"),
            ("(?i)\\bHowever,\\b", "But")
        ]
        for (pattern, rep) in swaps {
            r = r.replacingOccurrences(of: pattern, with: rep, options: .regularExpression)
        }
        if r.hasSuffix(".") {
            r.removeLast()
        }
        return r
    }

    private func formalize(_ text: String) -> String {
        var r = applyGrammarCleanup(text)
        let swaps: [(String, String)] = [
            ("(?i)^hey\\b", "Hello"),
            ("(?i)^hi\\b", "Hello"),
            ("(?i)\\bthanks\\b", "thank you"),
            ("(?i)\\bI'm\\b", "I am"),
            ("(?i)\\bdon't\\b", "do not"),
            ("(?i)\\bcan't\\b", "cannot"),
            ("(?i)\\bwon't\\b", "will not"),
            ("(?i)\\bgonna\\b", "going to"),
            ("(?i)\\bwanna\\b", "would like to"),
            ("(?i)\\byeah\\b", "yes"),
            ("(?i)\\bokay\\b", "understood"),
            ("(?i)\\bawesome\\b", "excellent"),
            ("(?i)\\bcool\\b", "great")
        ]
        for (pattern, rep) in swaps {
            r = r.replacingOccurrences(of: pattern, with: rep, options: .regularExpression)
        }
        if let first = r.first {
            r = first.uppercased() + r.dropFirst()
        }
        return r
    }

    private func shortenText(_ text: String) -> String {
        let fillers = [
            "just ", "really ", "actually ", "basically ", "literally ",
            "very ", "quite ", "simply ", "definitely ", "probably ",
            "I think that ", "I just wanted to say that ", "In my opinion, "
        ]
        var r = text
        for filler in fillers {
            r = r.replacingOccurrences(of: filler, with: "", options: [.caseInsensitive])
        }
        r = r.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let first = r.first {
            r = first.uppercased() + r.dropFirst()
        }
        return r
    }

    private func expandText(_ text: String) -> String {
        var r = applyGrammarCleanup(text)
        if r.hasSuffix(".") {
            r.removeLast()
        }
        return "\(r) — please let me know if you need anything else."
    }

    private func addSmartEmojis(_ text: String) -> String {
        let tokenizer = NLTokenizer(unit: .word)
        tokenizer.string = text.lowercased()
        var found: [String] = []
        tokenizer.enumerateTokens(in: text.lowercased().startIndex..<text.lowercased().endIndex) { range, _ in
            let token = String(text.lowercased()[range])
            if let emoji = KeyMeLexicon.emojiKeywords[token], !found.contains(emoji) {
                found.append(emoji)
            }
            return found.count < 3
        }
        if found.isEmpty {
            return "\(text) ✨"
        }
        return "\(text) \(found.joined(separator: " "))"
    }
}
