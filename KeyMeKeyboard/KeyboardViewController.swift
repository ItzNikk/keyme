import UIKit

final class KeyboardViewController: UIInputViewController,
                                    SuggestionBarViewDelegate,
                                    AIToolbarViewDelegate,
                                    EmojiPickerViewDelegate,
                                    KeyboardLayoutViewDelegate {

    private let glassBackdrop = KeyboardTheme.makeGlassView(isDark: false, cornerRadius: 26, interactive: false)
    private let rootStack = UIStackView()
    private let suggestionBar = SuggestionBarView()
    private let aiToolbar = AIToolbarView()
    private let layoutView = KeyboardLayoutView()
    private lazy var emojiPicker = EmojiPickerView()

    private var heightConstraint: NSLayoutConstraint?
    private var currentPage: KeyboardPage = .letters
    private var shiftState: ShiftState = .upper
    private var isAIMode = false
    private var isEmojiMode = false
    private var showNumberRow = KeyMeSettings.shared.showNumberRow
    private var lastSpaceTapTime: TimeInterval = 0
    private var lastTextBeforeAI: String?
    private let hapticGenerator = UIImpactFeedbackGenerator(style: .light)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        applyTheme()
        refreshAutoCapitalization()
        refreshSuggestions()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        showNumberRow = KeyMeSettings.shared.showNumberRow
        applyTheme()
        updateHeightConstraint()
        refreshAutoCapitalization()
        refreshSuggestions()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if previousTraitCollection?.userInterfaceStyle != traitCollection.userInterfaceStyle {
            applyTheme()
        }
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        applyTheme()
        refreshAutoCapitalization()
        refreshSuggestions()
    }

    private func setupViews() {
        view.backgroundColor = .clear

        glassBackdrop.translatesAutoresizingMaskIntoConstraints = false
        glassBackdrop.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        glassBackdrop.layer.borderWidth = 0.5
        view.addSubview(glassBackdrop)

        rootStack.axis = .vertical
        rootStack.spacing = 0
        rootStack.translatesAutoresizingMaskIntoConstraints = false
        glassBackdrop.contentView.addSubview(rootStack)

        suggestionBar.delegate = self
        suggestionBar.heightAnchor.constraint(equalToConstant: 42).isActive = true
        rootStack.addArrangedSubview(suggestionBar)

        aiToolbar.delegate = self
        aiToolbar.isHidden = true
        aiToolbar.heightAnchor.constraint(equalToConstant: 78).isActive = true
        rootStack.addArrangedSubview(aiToolbar)

        layoutView.delegate = self
        rootStack.addArrangedSubview(layoutView)

        NSLayoutConstraint.activate([
            glassBackdrop.topAnchor.constraint(equalTo: view.topAnchor, constant: 2),
            glassBackdrop.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 2),
            glassBackdrop.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -2),
            glassBackdrop.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            rootStack.topAnchor.constraint(equalTo: glassBackdrop.contentView.topAnchor, constant: 2),
            rootStack.leadingAnchor.constraint(equalTo: glassBackdrop.contentView.leadingAnchor, constant: 2),
            rootStack.trailingAnchor.constraint(equalTo: glassBackdrop.contentView.trailingAnchor, constant: -2),
            rootStack.bottomAnchor.constraint(equalTo: glassBackdrop.contentView.bottomAnchor, constant: -2)
        ])

        updateHeightConstraint()
    }

    private func returnKeyLabel() -> String {
        switch textDocumentProxy.returnKeyType {
        case .go: return "go"
        case .search: return "search"
        case .send: return "send"
        case .done: return "done"
        case .next: return "next"
        case .join: return "join"
        case .route: return "route"
        case .continue: return "continue"
        default: return "return"
        }
    }

    private func updateHeightConstraint() {
        // Matches exact row heights: 42*4 + 11*3 + 10 = 211 (without number row), + 35 + 11 = 257 (with number row)
        let keysHeight: CGFloat = showNumberRow ? 257 : 211
        let aiExtra: CGFloat = isAIMode ? 78 : 0
        let totalHeight = isEmojiMode ? 270 : (keysHeight + 46 + aiExtra)

        if let existing = heightConstraint {
            existing.constant = totalHeight
        } else {
            let hc = view.heightAnchor.constraint(equalToConstant: totalHeight)
            hc.priority = UILayoutPriority(999)
            hc.isActive = true
            heightConstraint = hc
        }
    }

    private func applyTheme() {
        let theme = KeyboardTheme.resolve(for: traitCollection)
        view.backgroundColor = .clear

        KeyboardTheme.updateGlassView(glassBackdrop, isDark: theme.isDark, cornerRadius: 26, interactive: false)
        glassBackdrop.contentView.backgroundColor = theme.trayTint
        glassBackdrop.layer.borderColor = theme.keyBorder.withAlphaComponent(0.55).cgColor

        suggestionBar.apply(
            theme: theme,
            aiActive: isAIMode,
            emojiActive: isEmojiMode,
            numberRowShown: showNumberRow
        )
        aiToolbar.apply(theme: theme)
        layoutView.configure(
            theme: theme,
            page: currentPage,
            shiftState: shiftState,
            showNumberRow: showNumberRow,
            returnKeyTitle: returnKeyLabel()
        )
        if isEmojiMode {
            emojiPicker.apply(theme: theme)
            emojiPicker.backgroundColor = .clear
        }
    }

    private func triggerHaptic() {
        guard KeyMeSettings.shared.hapticsEnabled else { return }
        hapticGenerator.impactOccurred()
    }

    // MARK: - Context Helpers

    private func currentWordAndPrevious() -> (current: String, previous: String?) {
        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        if before.isEmpty { return ("", nil) }

        if before.hasSuffix(" ") || before.hasSuffix("\n") {
            let tokens = before.split(whereSeparator: { $0.isWhitespace || $0.isNewline })
            let prev = tokens.last.map(String.init)
            return ("", prev)
        }

        let tokens = before.split(whereSeparator: { $0.isWhitespace || $0.isNewline })
        let current = tokens.last.map(String.init) ?? ""
        let previous = tokens.count >= 2 ? String(tokens[tokens.count - 2]) : nil
        return (current, previous)
    }

    private func refreshAutoCapitalization() {
        guard KeyMeSettings.shared.autoCapitalize, shiftState != .capsLock else { return }
        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        let trimmed = before.trimmingCharacters(in: .whitespaces)
        let shouldCap = trimmed.isEmpty
            || before.hasSuffix("\n")
            || trimmed.hasSuffix(".")
            || trimmed.hasSuffix("!")
            || trimmed.hasSuffix("?")
        shiftState = shouldCap ? .upper : .lower
        layoutView.configure(
            theme: KeyboardTheme.resolve(for: traitCollection),
            page: currentPage,
            shiftState: shiftState,
            showNumberRow: showNumberRow,
            returnKeyTitle: returnKeyLabel()
        )
    }

    private func refreshSuggestions() {
        guard KeyMeSettings.shared.suggestionsEnabled else {
            suggestionBar.updateSuggestions([])
            return
        }
        let ctx = currentWordAndPrevious()
        let suggestions = SuggestionEngine.shared.suggestions(for: ctx.current, previousWord: ctx.previous)
        suggestionBar.updateSuggestions(suggestions)
    }

    private func replaceCurrentWord(with replacement: String, addTrailingSpace: Bool) {
        let ctx = currentWordAndPrevious()
        for _ in 0..<ctx.current.count {
            textDocumentProxy.deleteBackward()
        }
        textDocumentProxy.insertText(addTrailingSpace ? "\(replacement) " : replacement)
        KeyMeSettings.shared.recordWordUsage(replacement)
        refreshAutoCapitalization()
        refreshSuggestions()
    }

    private func setEmojiMode(_ enabled: Bool) {
        isEmojiMode = enabled
        if enabled {
            isAIMode = false
            aiToolbar.isHidden = true
            layoutView.isHidden = true
            if emojiPicker.superview == nil {
                rootStack.addArrangedSubview(emojiPicker)
                emojiPicker.delegate = self
            }
            emojiPicker.isHidden = false
            emojiPicker.loadCategory(index: 0)
        } else {
            emojiPicker.isHidden = true
            layoutView.isHidden = false
        }
        updateHeightConstraint()
        applyTheme()
    }

    // MARK: - SuggestionBarViewDelegate

    func suggestionBar(_ bar: SuggestionBarView, didSelectSuggestion text: String) {
        triggerHaptic()
        replaceCurrentWord(with: text, addTrailingSpace: true)
    }

    func suggestionBarDidToggleAI(_ bar: SuggestionBarView) {
        triggerHaptic()
        if isEmojiMode { setEmojiMode(false) }
        isAIMode.toggle()
        aiToolbar.isHidden = !isAIMode
        updateHeightConstraint()
        applyTheme()
    }

    func suggestionBarDidToggleEmoji(_ bar: SuggestionBarView) {
        triggerHaptic()
        setEmojiMode(!isEmojiMode)
    }

    func suggestionBarDidToggleNumberRow(_ bar: SuggestionBarView) {
        triggerHaptic()
        showNumberRow.toggle()
        KeyMeSettings.shared.showNumberRow = showNumberRow
        updateHeightConstraint()
        applyTheme()
    }

    // MARK: - AIToolbarViewDelegate

    func aiToolbar(_ toolbar: AIToolbarView, didSelectAction action: KeyMeAIAction) {
        triggerHaptic()
        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        let trimmed = before.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            toolbar.setLoading(false, message: "Type text first to use AI")
            return
        }

        lastTextBeforeAI = before
        toolbar.setLoading(true, message: "Applying \(action.title)...")

        Task { [weak self] in
            let result = await KeyMeAIEngine.shared.transform(before, action: action)
            await MainActor.run {
                guard let self else { return }
                for _ in 0..<before.count {
                    self.textDocumentProxy.deleteBackward()
                }
                self.textDocumentProxy.insertText(result.text)
                self.aiToolbar.setUndoVisible(true)
                self.aiToolbar.setLoading(false, message: "Done • \(result.engineLabel)")
                self.refreshAutoCapitalization()
                self.refreshSuggestions()
            }
        }
    }

    func aiToolbarDidTapUndo(_ toolbar: AIToolbarView) {
        triggerHaptic()
        guard let previous = lastTextBeforeAI else { return }
        let current = textDocumentProxy.documentContextBeforeInput ?? ""
        for _ in 0..<current.count {
            textDocumentProxy.deleteBackward()
        }
        textDocumentProxy.insertText(previous)
        lastTextBeforeAI = nil
        toolbar.setUndoVisible(false)
        toolbar.setLoading(false, message: "Reverted • \(KeyMeAIEngine.shared.statusSummary)")
        refreshSuggestions()
    }

    func aiToolbarDidTapClose(_ toolbar: AIToolbarView) {
        isAIMode = false
        aiToolbar.isHidden = true
        updateHeightConstraint()
        applyTheme()
    }

    // MARK: - EmojiPickerViewDelegate

    func emojiPicker(_ picker: EmojiPickerView, didSelectEmoji emoji: String) {
        triggerHaptic()
        textDocumentProxy.insertText(emoji)
    }

    func emojiPickerDidTapBackspace(_ picker: EmojiPickerView) {
        triggerHaptic()
        textDocumentProxy.deleteBackward()
    }

    func emojiPickerDidTapABC(_ picker: EmojiPickerView) {
        triggerHaptic()
        setEmojiMode(false)
    }

    // MARK: - KeyboardLayoutViewDelegate

    func keyboardLayout(_ layout: KeyboardLayoutView, didInsertText text: String) {
        triggerHaptic()
        textDocumentProxy.insertText(text)
        if shiftState == .upper && text.first?.isLetter == true {
            shiftState = .lower
            applyTheme()
        }
        refreshSuggestions()
    }

    func keyboardLayoutDidTapBackspace(_ layout: KeyboardLayoutView) {
        triggerHaptic()
        textDocumentProxy.deleteBackward()
        refreshAutoCapitalization()
        refreshSuggestions()
    }

    func keyboardLayoutDidTapSpace(_ layout: KeyboardLayoutView) {
        triggerHaptic()
        let now = Date().timeIntervalSince1970
        let before = textDocumentProxy.documentContextBeforeInput ?? ""

        if KeyMeSettings.shared.doubleSpacePeriod,
           now - lastSpaceTapTime < 0.35,
           before.hasSuffix(" ") {
            textDocumentProxy.deleteBackward()
            textDocumentProxy.insertText(". ")
            refreshAutoCapitalization()
        } else {
            let ctx = currentWordAndPrevious()
            if !ctx.current.isEmpty {
                KeyMeSettings.shared.recordWordUsage(ctx.current)
            }
            textDocumentProxy.insertText(" ")
            refreshAutoCapitalization()
        }
        lastSpaceTapTime = now
        refreshSuggestions()
    }

    func keyboardLayoutDidTapReturn(_ layout: KeyboardLayoutView) {
        triggerHaptic()
        let ctx = currentWordAndPrevious()
        if !ctx.current.isEmpty {
            KeyMeSettings.shared.recordWordUsage(ctx.current)
        }
        textDocumentProxy.insertText("\n")
        refreshAutoCapitalization()
        refreshSuggestions()
    }

    func keyboardLayoutDidTapShift(_ layout: KeyboardLayoutView) {
        triggerHaptic()
        switch shiftState {
        case .lower: shiftState = .upper
        case .upper: shiftState = .lower
        case .capsLock: shiftState = .lower
        }
        applyTheme()
    }

    func keyboardLayoutDidSwitchPage(_ layout: KeyboardLayoutView, to page: KeyboardPage) {
        triggerHaptic()
        currentPage = page
        applyTheme()
    }

    func keyboardLayoutDidTapEmoji(_ layout: KeyboardLayoutView) {
        triggerHaptic()
        setEmojiMode(true)
    }

    func keyboardLayoutDidTapNextKeyboard(_ layout: KeyboardLayoutView, sender: UIButton) {
        advanceToNextInputMode()
    }

    func keyboardLayout(_ layout: KeyboardLayoutView, didSwipeCandidates candidates: [String]) {
        guard let top = candidates.first else { return }
        triggerHaptic()
        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        let needsLeadingSpace = !before.isEmpty && !before.hasSuffix(" ") && !before.hasSuffix("\n")
        var word = top
        if shiftState != .lower {
            word = word.prefix(1).uppercased() + word.dropFirst()
            if shiftState == .upper { shiftState = .lower }
        }
        textDocumentProxy.insertText((needsLeadingSpace ? " " : "") + word + " ")
        KeyMeSettings.shared.recordWordUsage(top)
        suggestionBar.updateSuggestions(candidates)
        refreshAutoCapitalization()
    }

    func keyboardLayout(_ layout: KeyboardLayoutView, didMoveCursorBy offset: Int) {
        textDocumentProxy.adjustTextPosition(byCharacterOffset: offset)
    }
}
