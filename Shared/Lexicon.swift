import Foundation

/// Curated offline, zero-network English frequency vocabulary & bigrams for instant predictions and swipe decoding.
enum KeyMeLexicon {
    /// Ordered roughly from most frequent to less frequent so rank informs scoring.
    static let words: [String] = [
        "the", "be", "to", "of", "and", "a", "in", "that", "have", "i",
        "it", "for", "not", "on", "with", "he", "as", "you", "do", "at",
        "this", "but", "his", "by", "from", "they", "we", "say", "her", "she",
        "or", "an", "will", "my", "one", "all", "would", "there", "their", "what",
        "so", "up", "out", "if", "about", "who", "get", "which", "go", "me",
        "when", "make", "can", "like", "time", "no", "just", "him", "know", "take",
        "people", "into", "year", "your", "good", "some", "could", "them", "see", "other",
        "than", "then", "now", "look", "only", "come", "its", "over", "think", "also",
        "back", "after", "use", "two", "how", "our", "work", "first", "well", "way",
        "even", "new", "want", "because", "any", "these", "give", "day", "most", "us",
        "is", "are", "was", "were", "been", "being", "has", "had", "did", "does",
        "am", "very", "more", "still", "here", "where", "why", "much", "need", "should",
        "right", "great", "little", "really", "sure", "let", "going", "got", "made", "find",
        "tell", "ask", "seem", "feel", "try", "leave", "call", "keep", "help", "talk",
        "turn", "start", "show", "hear", "play", "run", "move", "live", "believe", "hold",
        "bring", "happen", "write", "provide", "sit", "stand", "lose", "pay", "meet", "include",
        "continue", "set", "learn", "change", "lead", "understand", "watch", "follow", "stop", "create",
        "speak", "read", "allow", "add", "spend", "grow", "open", "walk", "win", "offer",
        "remember", "love", "consider", "appear", "buy", "wait", "serve", "die", "send", "expect",
        "build", "stay", "fall", "cut", "reach", "kill", "remain", "suggest", "raise", "pass",
        "sell", "require", "report", "decide", "pull", "hello", "hey", "hi", "thanks", "thank",
        "please", "sorry", "yes", "yeah", "okay", "ok", "awesome", "cool", "nice", "perfect",
        "amazing", "happy", "glad", "excited", "ready", "done", "soon", "today", "tomorrow", "yesterday",
        "morning", "afternoon", "evening", "night", "tonight", "week", "month", "home", "house", "room",
        "phone", "message", "text", "email", "link", "app", "apple", "iphone", "ipad", "mac",
        "keyboard", "private", "privacy", "secure", "local", "device", "offline", "smart", "swipe", "emoji",
        "dark", "light", "mode", "theme", "number", "numbers", "fast", "clean", "simple", "easy",
        "best", "better", "free", "full", "safe", "data", "never", "always", "maybe", "probably",
        "actually", "literally", "already", "almost", "around", "before", "between", "both", "during", "each",
        "enough", "every", "everything", "everyone", "friend", "friends", "family", "food", "water", "coffee",
        "music", "movie", "game", "photo", "video", "world", "life", "place", "thing", "things",
        "idea", "plan", "meeting", "project", "update", "version", "issue", "problem", "question", "answer",
        "check", "looks", "look", "sounds", "sound", "works", "working", "sleep", "eat", "lunch",
        "dinner", "breakfast", "drive", "coming", "leaving", "waiting", "calling", "meeting", "later", "minutes",
        "hour", "hours", "days", "weeks", "money", "price", "order", "store", "shop", "code",
        "github", "swift", "xcode", "ios", "siri", "intelligence", "assistant", "grammar", "formal", "casual",
        "shorten", "expand", "reply", "polish", "quick", "smooth", "typing", "word", "words", "sentence",
        "weather", "sunny", "rain", "cold", "hot", "warm", "beautiful", "fun", "funny", "cute",
        "tired", "busy", "free", "late", "early", "miss", "wish", "hope", "enjoy", "welcome",
        "congrats", "birthday", "party", "weekend", "travel", "trip", "flight", "car", "bus", "train",
        "street", "city", "country", "school", "class", "study", "book", "paper", "team", "office",
        "meeting", "review", "design", "system", "feature", "button", "screen", "color", "sound", "haptic",
        "cannot", "don't", "can't", "won't", "it's", "i'm", "you're", "we're", "they're", "that's",
        "there's", "what's", "let's", "didn't", "doesn't", "isn't", "aren't", "wasn't", "weren't", "haven't",
        "hasn't", "wouldn't", "couldn't", "shouldn't", "i'll", "you'll", "we'll", "i've", "you've", "i'd"
    ]

    static let wordRank: [String: Int] = {
        var dict: [String: Int] = [:]
        dict.reserveCapacity(words.count)
        for (idx, word) in words.enumerated() {
            if dict[word] == nil {
                dict[word] = idx
            }
        }
        return dict
    }()

    static let bigrams: [String: [String]] = [
        "i": ["am", "will", "think"],
        "i'm": ["on", "going", "ready"],
        "how": ["are", "is", "about"],
        "what": ["is", "are", "time"],
        "thank": ["you", "god", "heavens"],
        "thanks": ["for", "a", "so"],
        "see": ["you", "what", "if"],
        "good": ["morning", "night", "idea"],
        "let": ["me", "us", "know"],
        "let's": ["go", "do", "meet"],
        "on": ["my", "the", "it"],
        "my": ["way", "phone", "name"],
        "in": ["the", "a", "my"],
        "for": ["the", "you", "me"],
        "to": ["be", "the", "get"],
        "of": ["the", "course", "all"],
        "at": ["the", "home", "work"],
        "are": ["you", "we", "they"],
        "do": ["you", "not", "it"],
        "can": ["you", "we", "i"],
        "could": ["you", "be", "we"],
        "would": ["you", "be", "love"],
        "will": ["be", "do", "send"],
        "have": ["a", "to", "you"],
        "it's": ["a", "not", "fine"],
        "sounds": ["good", "great", "like"],
        "looks": ["good", "great", "like"],
        "no": ["problem", "worries", "way"],
        "happy": ["to", "birthday", "for"],
        "don't": ["know", "worry", "think"],
        "please": ["let", "send", "check"],
        "sorry": ["for", "about", "i"]
    ]

    /// Quick keyword -> Apple Emoji inline suggestions for the predictive bar.
    static let emojiKeywords: [String: String] = [
        "happy": "😊", "smile": "😀", "laugh": "😂", "lol": "😂", "haha": "😂",
        "love": "❤️", "heart": "❤️", "thanks": "🙏", "thank": "🙏", "please": "🙏",
        "fire": "🔥", "lit": "🔥", "cool": "😎", "awesome": "🤩", "great": "👍",
        "good": "👍", "yes": "✅", "ok": "👌", "okay": "👌", "perfect": "💯",
        "party": "🎉", "congrats": "🎉", "birthday": "🎂", "coffee": "☕️", "food": "🍔",
        "pizza": "🍕", "water": "💧", "sleep": "😴", "tired": "🥱", "night": "🌙",
        "morning": "☀️", "sun": "☀️", "rain": "🌧️", "cold": "🥶", "hot": "🥵",
        "sad": "😢", "sorry": "😔", "angry": "😠", "wow": "😮", "omg": "😱",
        "rocket": "🚀", "star": "⭐️", "sparkles": "✨", "money": "💰", "time": "⏰",
        "phone": "📱", "music": "🎵", "car": "🚗", "flight": "✈️", "home": "🏠",
        "work": "💼", "dog": "🐶", "cat": "🐱", "idea": "💡", "lock": "🔒",
        "private": "🔒", "privacy": "🛡️", "ai": "✨", "check": "✔️"
    ]
}
