import Foundation
import UIKit

/// 100% on-device suggestion engine combining local lexicon, user history, bigrams, emoji hints, and UITextChecker.
final class SuggestionEngine {
    static let shared = SuggestionEngine()
    private let textChecker = UITextChecker()

    func suggestions(for currentWord: String, previousWord: String?, language: String = "en_US") -> [String] {
        let trimmed = currentWord.trimmingCharacters(in: .whitespacesAndNewlines)
        var results: [String] = []
        var seen = Set<String>()

        func appendUnique(_ value: String) {
            let key = value.lowercased()
            guard !key.isEmpty, !seen.contains(key) else { return }
            seen.insert(key)
            results.append(value)
        }

        // Case 1: Between words -> predict next word from bigrams + common starters
        if trimmed.isEmpty {
            if let prev = previousWord?.lowercased(), let nexts = KeyMeLexicon.bigrams[prev] {
                for word in nexts { appendUnique(word) }
            }
            if results.count < 3, let prev = previousWord?.lowercased(), let emoji = KeyMeLexicon.emojiKeywords[prev] {
                appendUnique(emoji)
            }
            for fallback in ["I", "The", "Thanks"] where results.count < 3 {
                appendUnique(fallback)
            }
            return Array(results.prefix(3))
        }

        let lower = trimmed.lowercased()
        let isCapitalized = trimmed.first?.isUppercase == true && trimmed.count > 1
        let isAllCaps = trimmed.count > 1 && trimmed == trimmed.uppercased()

        func matchCase(_ word: String) -> String {
            if word.first?.isEmojiLike == true { return word }
            if isAllCaps { return word.uppercased() }
            if isCapitalized { return word.prefix(1).uppercased() + word.dropFirst() }
            return word
        }

        // 1. User-learned words prefix match
        let userWords = KeyMeSettings.shared.userLexicon
        let userMatches = userWords
            .filter { $0.key.hasPrefix(lower) }
            .sorted { $0.value > $1.value }
            .prefix(2)
            .map { matchCase($0.key) }
        for m in userMatches { appendUnique(m) }

        // 2. Built-in lexicon prefix match
        if results.count < 3 {
            let prefixMatches = KeyMeLexicon.words.filter { $0.hasPrefix(lower) && $0 != lower }.prefix(3)
            for m in prefixMatches {
                appendUnique(matchCase(m))
                if results.count >= 3 { break }
            }
        }

        // 3. Emoji shortcut hint if exact match
        if let emoji = KeyMeLexicon.emojiKeywords[lower], results.count < 3 {
            appendUnique(emoji)
        }

        // 4. UITextChecker completions & spellcheck guesses (strictly on-device)
        if results.count < 3 {
            let range = NSRange(location: 0, length: trimmed.utf16.count)
            if let guesses = textChecker.guesses(forWordRange: range, in: trimmed, language: language) {
                for guess in guesses.prefix(3) {
                    appendUnique(matchCase(guess))
                    if results.count >= 3 { break }
                }
            }
        }

        if results.count < 3 {
            let range = NSRange(location: 0, length: trimmed.utf16.count)
            if let completions = textChecker.completions(forPartialWordRange: range, in: trimmed, language: language) {
                for completion in completions.prefix(3) {
                    appendUnique(matchCase(completion))
                    if results.count >= 3 { break }
                }
            }
        }

        // Always keep user's literal token available as the first fallback if needed
        if results.isEmpty {
            appendUnique(trimmed)
        }

        return Array(results.prefix(3))
    }
}

private extension Character {
    var isEmojiLike: Bool {
        unicodeScalars.contains { $0.properties.isEmojiPresentation || ($0.properties.isEmoji && $0.value > 0x238C) }
    }
}
