import Foundation

struct EmojiCategory: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let emojis: [EmojiItem]
}

struct EmojiItem: Hashable {
    let glyph: String
    let keywords: String
}

/// Curated Apple Color Emoji catalog rendered natively with the system font on iOS.
enum EmojiCatalog {
    static let allCategories: [EmojiCategory] = [
        EmojiCategory(
            id: "smileys",
            title: "Smileys",
            symbol: "😀",
            emojis: [
                EmojiItem(glyph: "😀", keywords: "grin smile happy"),
                EmojiItem(glyph: "😃", keywords: "smile happy joy"),
                EmojiItem(glyph: "😄", keywords: "laugh happy grin"),
                EmojiItem(glyph: "😁", keywords: "grin beam teeth"),
                EmojiItem(glyph: "😆", keywords: "laugh xd happy"),
                EmojiItem(glyph: "😅", keywords: "sweat smile relief"),
                EmojiItem(glyph: "🤣", keywords: "rofl laugh cry"),
                EmojiItem(glyph: "😂", keywords: "joy tears laugh lol"),
                EmojiItem(glyph: "🙂", keywords: "slight smile"),
                EmojiItem(glyph: "🙃", keywords: "upside down silly"),
                EmojiItem(glyph: "😉", keywords: "wink flirt"),
                EmojiItem(glyph: "😊", keywords: "blush warm happy"),
                EmojiItem(glyph: "😇", keywords: "angel halo innocent"),
                EmojiItem(glyph: "🥰", keywords: "love hearts adore"),
                EmojiItem(glyph: "😍", keywords: "heart eyes love"),
                EmojiItem(glyph: "🤩", keywords: "star eyes wow excited"),
                EmojiItem(glyph: "😘", keywords: "kiss heart love"),
                EmojiItem(glyph: "😋", keywords: "yum tasty delicious"),
                EmojiItem(glyph: "😜", keywords: "wink tongue playful"),
                EmojiItem(glyph: "🤪", keywords: "crazy goofy"),
                EmojiItem(glyph: "😎", keywords: "cool sunglasses"),
                EmojiItem(glyph: "🤓", keywords: "nerd glasses smart"),
                EmojiItem(glyph: "🧐", keywords: "monocle inspect"),
                EmojiItem(glyph: "🥳", keywords: "party celebrate"),
                EmojiItem(glyph: "😏", keywords: "smirk"),
                EmojiItem(glyph: "😒", keywords: "unamused annoyed"),
                EmojiItem(glyph: "😔", keywords: "sad sorry pensive"),
                EmojiItem(glyph: "😟", keywords: "worried"),
                EmojiItem(glyph: "😕", keywords: "confused"),
                EmojiItem(glyph: "🥺", keywords: "pleading puppy eyes"),
                EmojiItem(glyph: "😢", keywords: "cry tear sad"),
                EmojiItem(glyph: "😭", keywords: "sob loud cry"),
                EmojiItem(glyph: "😤", keywords: "steam nose frustrated"),
                EmojiItem(glyph: "😠", keywords: "angry mad"),
                EmojiItem(glyph: "😡", keywords: "rage furious"),
                EmojiItem(glyph: "🤯", keywords: "mind blown shock"),
                EmojiItem(glyph: "😳", keywords: "flushed blush"),
                EmojiItem(glyph: "😱", keywords: "scream scared omg"),
                EmojiItem(glyph: "🤔", keywords: "think hmm wonder"),
                EmojiItem(glyph: "🤫", keywords: "shh quiet secret"),
                EmojiItem(glyph: "🫣", keywords: "peek shy"),
                EmojiItem(glyph: "🫡", keywords: "salute respect"),
                EmojiItem(glyph: "🤗", keywords: "hug warm"),
                EmojiItem(glyph: "😴", keywords: "sleep zzz tired"),
                EmojiItem(glyph: "🥱", keywords: "yawn tired sleepy"),
                EmojiItem(glyph: "🤒", keywords: "sick thermometer"),
                EmojiItem(glyph: "🤮", keywords: "vomit sick"),
                EmojiItem(glyph: "🥴", keywords: "woozy dizzy")
            ]
        ),
        EmojiCategory(
            id: "gestures",
            title: "Hands",
            symbol: "👋",
            emojis: [
                EmojiItem(glyph: "👍", keywords: "thumbs up good yes ok"),
                EmojiItem(glyph: "👎", keywords: "thumbs down bad no"),
                EmojiItem(glyph: "👋", keywords: "wave hello bye hi"),
                EmojiItem(glyph: "🤚", keywords: "raised back hand"),
                EmojiItem(glyph: "🖐️", keywords: "five hand stop"),
                EmojiItem(glyph: "✌️", keywords: "peace victory two"),
                EmojiItem(glyph: "🤞", keywords: "fingers crossed luck"),
                EmojiItem(glyph: "🫰", keywords: "finger heart"),
                EmojiItem(glyph: "🤟", keywords: "love you rock"),
                EmojiItem(glyph: "🤘", keywords: "rock metal"),
                EmojiItem(glyph: "👌", keywords: "ok perfect"),
                EmojiItem(glyph: "🤌", keywords: "pinched chef kiss"),
                EmojiItem(glyph: "👏", keywords: "clap applause bravo"),
                EmojiItem(glyph: "🙌", keywords: "hooray praise hands"),
                EmojiItem(glyph: "🫶", keywords: "heart hands love"),
                EmojiItem(glyph: "🤝", keywords: "handshake deal agree"),
                EmojiItem(glyph: "🙏", keywords: "pray thanks please namaste"),
                EmojiItem(glyph: "💪", keywords: "strong muscle flex"),
                EmojiItem(glyph: "✍️", keywords: "write pen"),
                EmojiItem(glyph: "👀", keywords: "eyes look watch"),
                EmojiItem(glyph: "🧠", keywords: "brain smart ai think")
            ]
        ),
        EmojiCategory(
            id: "hearts",
            title: "Hearts",
            symbol: "❤️",
            emojis: [
                EmojiItem(glyph: "❤️", keywords: "red heart love"),
                EmojiItem(glyph: "🩷", keywords: "pink heart love"),
                EmojiItem(glyph: "🧡", keywords: "orange heart"),
                EmojiItem(glyph: "💛", keywords: "yellow heart"),
                EmojiItem(glyph: "💚", keywords: "green heart"),
                EmojiItem(glyph: "💙", keywords: "blue heart"),
                EmojiItem(glyph: "💜", keywords: "purple heart"),
                EmojiItem(glyph: "🖤", keywords: "black heart"),
                EmojiItem(glyph: "🤍", keywords: "white heart"),
                EmojiItem(glyph: "🤎", keywords: "brown heart"),
                EmojiItem(glyph: "💔", keywords: "broken heart sad"),
                EmojiItem(glyph: "❤️‍🔥", keywords: "heart fire passion"),
                EmojiItem(glyph: "💕", keywords: "two hearts"),
                EmojiItem(glyph: "💖", keywords: "sparkling heart"),
                EmojiItem(glyph: "💘", keywords: "cupid heart"),
                EmojiItem(glyph: "💯", keywords: "hundred perfect 100"),
                EmojiItem(glyph: "🔥", keywords: "fire lit hot"),
                EmojiItem(glyph: "✨", keywords: "sparkles magic ai shine"),
                EmojiItem(glyph: "⭐️", keywords: "star favorite"),
                EmojiItem(glyph: "🌟", keywords: "glowing star"),
                EmojiItem(glyph: "⚡️", keywords: "lightning fast zap"),
                EmojiItem(glyph: "💥", keywords: "boom explosion")
            ]
        ),
        EmojiCategory(
            id: "food",
            title: "Food",
            symbol: "🍕",
            emojis: [
                EmojiItem(glyph: "☕️", keywords: "coffee tea hot"),
                EmojiItem(glyph: "🍵", keywords: "tea matcha green"),
                EmojiItem(glyph: "🧋", keywords: "boba bubble tea"),
                EmojiItem(glyph: "🍕", keywords: "pizza slice"),
                EmojiItem(glyph: "🍔", keywords: "burger food"),
                EmojiItem(glyph: "🍟", keywords: "fries"),
                EmojiItem(glyph: "🌮", keywords: "taco"),
                EmojiItem(glyph: "🍣", keywords: "sushi"),
                EmojiItem(glyph: "🍜", keywords: "ramen noodles"),
                EmojiItem(glyph: "🍝", keywords: "pasta"),
                EmojiItem(glyph: "🥗", keywords: "salad healthy"),
                EmojiItem(glyph: "🍎", keywords: "apple fruit"),
                EmojiItem(glyph: "🍓", keywords: "strawberry"),
                EmojiItem(glyph: "🥑", keywords: "avocado"),
                EmojiItem(glyph: "🍰", keywords: "cake dessert"),
                EmojiItem(glyph: "🎂", keywords: "birthday cake"),
                EmojiItem(glyph: "🍪", keywords: "cookie"),
                EmojiItem(glyph: "🍫", keywords: "chocolate"),
                EmojiItem(glyph: "🍦", keywords: "ice cream"),
                EmojiItem(glyph: "🍻", keywords: "cheers beer drinks"),
                EmojiItem(glyph: "🥂", keywords: "champagne toast celebrate")
            ]
        ),
        EmojiCategory(
            id: "nature",
            title: "Nature",
            symbol: "🐶",
            emojis: [
                EmojiItem(glyph: "🐶", keywords: "dog puppy pet"),
                EmojiItem(glyph: "🐱", keywords: "cat kitty pet"),
                EmojiItem(glyph: "🐼", keywords: "panda bear"),
                EmojiItem(glyph: "🦊", keywords: "fox"),
                EmojiItem(glyph: "🦁", keywords: "lion"),
                EmojiItem(glyph: "🦋", keywords: "butterfly"),
                EmojiItem(glyph: "🌸", keywords: "cherry blossom flower"),
                EmojiItem(glyph: "🌹", keywords: "rose flower love"),
                EmojiItem(glyph: "🌿", keywords: "leaf plant nature"),
                EmojiItem(glyph: "☀️", keywords: "sun sunny morning"),
                EmojiItem(glyph: "🌙", keywords: "moon night sleep"),
                EmojiItem(glyph: "🌈", keywords: "rainbow"),
                EmojiItem(glyph: "🌧️", keywords: "rain weather"),
                EmojiItem(glyph: "❄️", keywords: "snow cold winter"),
                EmojiItem(glyph: "🌊", keywords: "wave ocean water")
            ]
        ),
        EmojiCategory(
            id: "activities",
            title: "Activities",
            symbol: "🎉",
            emojis: [
                EmojiItem(glyph: "🎉", keywords: "party confetti celebrate"),
                EmojiItem(glyph: "🎊", keywords: "confetti ball"),
                EmojiItem(glyph: "🎁", keywords: "gift present"),
                EmojiItem(glyph: "🎵", keywords: "music note"),
                EmojiItem(glyph: "🎶", keywords: "music notes song"),
                EmojiItem(glyph: "🎬", keywords: "movie film"),
                EmojiItem(glyph: "🎮", keywords: "game controller gaming"),
                EmojiItem(glyph: "⚽️", keywords: "soccer football"),
                EmojiItem(glyph: "🏀", keywords: "basketball"),
                EmojiItem(glyph: "🏏", keywords: "cricket"),
                EmojiItem(glyph: "🎾", keywords: "tennis"),
                EmojiItem(glyph: "🏆", keywords: "trophy win"),
                EmojiItem(glyph: "✈️", keywords: "airplane travel flight"),
                EmojiItem(glyph: "🚗", keywords: "car drive"),
                EmojiItem(glyph: "🚀", keywords: "rocket launch fast")
            ]
        ),
        EmojiCategory(
            id: "objects",
            title: "Objects",
            symbol: "📱",
            emojis: [
                EmojiItem(glyph: "📱", keywords: "phone iphone mobile"),
                EmojiItem(glyph: "💻", keywords: "laptop mac code"),
                EmojiItem(glyph: "⌨️", keywords: "keyboard type"),
                EmojiItem(glyph: "🔒", keywords: "lock private secure"),
                EmojiItem(glyph: "🛡️", keywords: "shield privacy safe"),
                EmojiItem(glyph: "🔑", keywords: "key password"),
                EmojiItem(glyph: "💡", keywords: "bulb idea"),
                EmojiItem(glyph: "📷", keywords: "camera photo"),
                EmojiItem(glyph: "💼", keywords: "briefcase work"),
                EmojiItem(glyph: "📚", keywords: "books study"),
                EmojiItem(glyph: "💰", keywords: "money cash"),
                EmojiItem(glyph: "⏰", keywords: "alarm clock time"),
                EmojiItem(glyph: "✅", keywords: "check yes done"),
                EmojiItem(glyph: "❌", keywords: "cross no cancel"),
                EmojiItem(glyph: "❗️", keywords: "exclamation important"),
                EmojiItem(glyph: "❓", keywords: "question"),
                EmojiItem(glyph: "🏠", keywords: "home house"),
                EmojiItem(glyph: "📍", keywords: "pin location"),
                EmojiItem(glyph: "🔗", keywords: "link url")
            ]
        )
    ]

    static func search(_ query: String) -> [String] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return [] }
        var results: [String] = []
        var seen = Set<String>()
        for category in allCategories {
            for item in category.emojis where item.keywords.contains(q) && !seen.contains(item.glyph) {
                seen.insert(item.glyph)
                results.append(item.glyph)
            }
        }
        return results
    }
}
