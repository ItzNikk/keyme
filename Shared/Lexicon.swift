import Foundation

/// Expanded offline, zero-network English frequency vocabulary (~1,200+ core words), bigrams, and emoji hints
/// for accurate QuickPath swipe decoding and instant predictive suggestions.
enum KeyMeLexicon {
    static let words: [String] = {
        let raw = """
        the be to of and a in that have i it for not on with he as you do at this but his by from they we say her she or an will my one all would there their what so up out if about who get which go me when make can like time no just him know take people into year your good some could them see other than then now look only come its over think also back after use two how our work first well way even new want because any these give day most us
        is are was were been being has had did does am very more still here where why much need should right great little really sure let going got made find tell ask seem feel try leave call keep help talk turn start show hear play run move live believe hold bring happen write provide sit stand lose pay meet include continue set learn change lead understand watch follow stop create speak read allow add spend grow open walk win offer remember love consider appear buy wait serve die send expect build stay fall cut reach kill remain suggest raise pass sell require report decide pull
        hello hey hi thanks thank please sorry yes yeah yep nope okay ok awesome cool nice perfect amazing happy glad excited ready done soon today tomorrow yesterday morning afternoon evening night tonight week weekend month year home house room phone message text email link app apple iphone ipad mac keyboard private privacy secure local device offline smart swipe emoji dark light mode number numbers fast clean simple easy best better free full safe data never always maybe probably actually literally already almost around before between both during each enough every everything everyone friend friends family food water coffee tea milk pizza burger pasta rice bread cake ice music movie film song game photo video picture camera world life place thing things idea plan meeting project update version issue problem question answer check looks look sounds sound works working sleep eat lunch dinner breakfast drive coming leaving waiting calling later minutes minute hour hours days weeks months years money price pay cost order store shop code github swift xcode ios siri intelligence assistant grammar formal casual shorten expand reply polish quick smooth typing word words sentence weather sunny rain snow wind cold hot warm beautiful fun funny cute tired busy late early miss wish hope enjoy welcome congrats birthday party travel trip flight hotel airport car bus train street city town country school college class study book paper team office review design system feature button screen color sound haptic
        able accept across act action activity actually add address admit adult affect afford agree ahead air allow alone along already although always amount analysis animal another answer anyone anything anyway appear apply approach area argue arm around arrive art article artist assume attack attention attorney author authority available avoid away baby back bad bag ball bank bar base beat beautiful bed before begin behavior behind believe benefit best better beyond big bill billion bit black blood blue board body book born both box boy break brother budget build building business buy call camera campaign cancer candidate capital car card care career carry case catch cause cell center central century certain certainly chair challenge chance change character charge check child choice choose church citizen city civil claim class clear clearly close coach cold collection college color come commercial common community company compare computer concern condition conference congress consider consumer contain continue control cost could country couple course court cover create crime cultural culture cup current customer cut dark data daughter day dead deal death debate decade decide decision deep defense degree democrat democratic describe design despite detail determine develop development die difference different difficult dinner direction director discover discuss discussion disease doctor dog door down draw dream drive drop drug each early east easy eat economic economy edge education effect effort eight either election else employee end energy enjoy enough enter entire environment environmental especially establish even evening event ever every everybody everyone everything evidence exactly example executive exist expect experience expert explain eye face fact factor fail fall family far fast father fear federal feel feeling few field fight figure fill film final finally financial find fine finger finish fire firm first fish five floor fly focus follow food foot force foreign forget form former forward four free friend front full fund future game garden gas general generation girl glass goal good government great green ground group grow growth guess gun guy hair half hand hang happen happy hard head health hear heart heat heavy help here herself high himself history hit hold home hope hospital hot hotel hour house how however huge human hundred husband idea identify if image imagine impact important improve include including increase indeed indicate individual industry information inside instead institution interest interesting international interview into investment involve issue item itself job join just keep key kid kill kind kitchen know knowledge land language large last late later laugh law lawyer lay lead leader learn least leave left leg legal less letter level lie life light likely line list listen little live local long look lose loss lot love low machine magazine main maintain major majority make man manage management manager many market marriage material matter may maybe mean measure media medical meet meeting member memory mention message method middle might military million mind minute miss mission model modern moment money month more morning most mother mouth move movement movie much music must myself name nation national natural nature near nearly necessary need network never new news newspaper next nice night none nor north note nothing notice now number occur off offer office officer official often oil old once one only onto open operation opportunity option order organization other others ought our out outside over own page pain painting paper parent part participant particular particularly partner party pass past patient pattern pay peace people per perform performance perhaps period person personal phone physical pick picture piece place plan plant play player point police policy political politics poor popular population position positive possible power practice prepare present president pressure pretty prevent price private probably problem process produce product production professional professor program project property protect prove provide public pull purpose push put quality question quickly quite race radio raise range rate rather reach read ready real reality realize really reason receive recent recently recognize record red reduce reflect region relate relationship religious remain remember remove report represent republican require research resource respond response responsibility rest result return reveal rich right rise risk road rock role room rule run safe same save say scene school science scientist score sea season seat second section security see seek seem sell send senior sense series serious serve service set seven several sex sexual shake share she shoot short shot should shoulder show side sign significant similar simple simply since sing single sister sit site situation six size skill skin small smile social society soldier some somebody someone something sometimes son song soon sort sound source south southern space speak special specific speech spend sport spring staff stage stand standard star start state statement station stay step still stock stop store story strategy street strong structure student study stuff style subject success successful such suddenly suffer suggest summer support sure surface system table take talk task tax teach teacher team technology television tell ten tend term test than thank thanks their them themselves then theory there these they thing think third this those though thought thousand threat three through throughout throw thus time today together tonight too top total tough toward town trade traditional training travel treat treatment tree trial trip trouble true truth try turn tv two type under understand unit until up upon us use usually value various very victim view violence visit voice vote wait walk wall want war watch water way weapon wear week weight well west western what whatever when where whether which while white whole whom whose wide wife will win wind window wish with within without woman wonder word work worker world worry would write writer wrong yard yeah year yes yet you young your yourself
        cannot don't can't won't it's i'm you're we're they're that's there's what's let's didn't doesn't isn't aren't wasn't weren't haven't hasn't wouldn't couldn't shouldn't i'll you'll we'll i've you've i'd
        monday tuesday wednesday thursday friday saturday sunday january february march april may june july august september october november december
        awesome brilliant definitely probably honestly seriously literally basically totally completely immediately suddenly especially actually
        instagram whatsapp youtube tiktok google reddit amazon netflix spotify twitter discord telegram snapchat
        """
        var result: [String] = []
        var seen = Set<String>()
        for token in raw.split(whereSeparator: { $0.isWhitespace || $0.isNewline }) {
            let word = String(token).lowercased()
            if !seen.contains(word) {
                seen.insert(word)
                result.append(word)
            }
        }
        return result
    }()

    static let wordRank: [String: Int] = {
        var dict: [String: Int] = [:]
        dict.reserveCapacity(words.count)
        for (idx, word) in words.enumerated() {
            dict[word] = idx
        }
        return dict
    }()

    static let bigrams: [String: [String]] = [
        "i": ["am", "will", "think"],
        "i'm": ["on", "going", "ready"],
        "how": ["are", "is", "about"],
        "what": ["is", "are", "time"],
        "thank": ["you", "so", "god"],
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
        "sorry": ["for", "about", "i"],
        "call": ["me", "you", "later"],
        "text": ["me", "you", "later"],
        "going": ["to", "home", "out"],
        "want": ["to", "a", "me"],
        "need": ["to", "a", "help"]
    ]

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
