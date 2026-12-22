import UIKit

protocol SuggestionBarViewDelegate: AnyObject {
    func suggestionBar(_ bar: SuggestionBarView, didSelectSuggestion text: String)
    func suggestionBarDidToggleAI(_ bar: SuggestionBarView)
    func suggestionBarDidToggleEmoji(_ bar: SuggestionBarView)
    func suggestionBarDidToggleNumberRow(_ bar: SuggestionBarView)
}

final class SuggestionBarView: UIView {
    weak var delegate: SuggestionBarViewDelegate?

    private let stackView = UIStackView()
    private let aiButton = UIButton(type: .system)
    private let emojiButton = UIButton(type: .system)
    private let numberToggleButton = UIButton(type: .system)
    private var suggestionButtons: [UIButton] = []
    private var dividers: [UIView] = []
    private var currentTheme: KeyboardTheme = .light

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 2),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 6),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6)
        ])

        // AI quick-toggle button
        aiButton.setImage(UIImage(systemName: "sparkles"), for: .normal)
        aiButton.layer.cornerRadius = 8
        aiButton.widthAnchor.constraint(equalToConstant: 36).isActive = true
        aiButton.heightAnchor.constraint(equalToConstant: 32).isActive = true
        aiButton.addTarget(self, action: #selector(aiTapped), for: .touchUpInside)
        stackView.addArrangedSubview(aiButton)

        // 3 suggestion slots
        let suggestionContainer = UIStackView()
        suggestionContainer.axis = .horizontal
        suggestionContainer.distribution = .fillEqually
        suggestionContainer.alignment = .fill
        suggestionContainer.spacing = 0

        for idx in 0..<3 {
            let btn = UIButton(type: .system)
            btn.titleLabel?.font = .systemFont(ofSize: 15, weight: .regular)
            btn.titleLabel?.lineBreakMode = .byTruncatingTail
            btn.tag = idx
            btn.addTarget(self, action: #selector(suggestionTapped(_:)), for: .touchUpInside)
            suggestionButtons.append(btn)
            suggestionContainer.addArrangedSubview(btn)

            if idx < 2 {
                let divider = UIView()
                divider.translatesAutoresizingMaskIntoConstraints = false
                divider.widthAnchor.constraint(equalToConstant: 1 / UIScreen.main.scale).isActive = true
                dividers.append(divider)
                btn.addSubview(divider)
                NSLayoutConstraint.activate([
                    divider.trailingAnchor.constraint(equalTo: btn.trailingAnchor),
                    divider.topAnchor.constraint(equalTo: btn.topAnchor, constant: 7),
                    divider.bottomAnchor.constraint(equalTo: btn.bottomAnchor, constant: -7)
                ])
            }
        }
        stackView.addArrangedSubview(suggestionContainer)

        // Number row quick toggle
        numberToggleButton.setTitle("123", for: .normal)
        numberToggleButton.titleLabel?.font = .systemFont(ofSize: 11, weight: .semibold)
        numberToggleButton.layer.cornerRadius = 8
        numberToggleButton.widthAnchor.constraint(equalToConstant: 34).isActive = true
        numberToggleButton.heightAnchor.constraint(equalToConstant: 30).isActive = true
        numberToggleButton.addTarget(self, action: #selector(numberToggleTapped), for: .touchUpInside)
        stackView.addArrangedSubview(numberToggleButton)

        // Emoji toggle button
        emojiButton.setImage(UIImage(systemName: "face.smiling"), for: .normal)
        emojiButton.layer.cornerRadius = 8
        emojiButton.widthAnchor.constraint(equalToConstant: 36).isActive = true
        emojiButton.heightAnchor.constraint(equalToConstant: 32).isActive = true
        emojiButton.addTarget(self, action: #selector(emojiTapped), for: .touchUpInside)
        stackView.addArrangedSubview(emojiButton)
    }

    func apply(theme: KeyboardTheme, aiActive: Bool, emojiActive: Bool, numberRowShown: Bool) {
        self.currentTheme = theme
        backgroundColor = theme.suggestionBackground

        aiButton.tintColor = aiActive ? .white : theme.accent
        aiButton.backgroundColor = aiActive ? theme.accent : theme.keyBackground.withAlphaComponent(0.55)

        emojiButton.tintColor = emojiActive ? .white : theme.keyText
        emojiButton.backgroundColor = emojiActive ? theme.accent : .clear

        numberToggleButton.setTitleColor(numberRowShown ? .white : theme.secondaryText, for: .normal)
        numberToggleButton.backgroundColor = numberRowShown ? theme.accent.withAlphaComponent(0.85) : theme.keyBackground.withAlphaComponent(0.45)

        for btn in suggestionButtons {
            btn.setTitleColor(theme.keyText, for: .normal)
        }
        for divider in dividers {
            divider.backgroundColor = theme.divider
        }
    }

    func updateSuggestions(_ words: [String]) {
        for (idx, btn) in suggestionButtons.enumerated() {
            let title = idx < words.count ? words[idx] : ""
            btn.setTitle(title, for: .normal)
            btn.isEnabled = !title.isEmpty
            btn.titleLabel?.font = .systemFont(ofSize: title.count == 1 ? 20 : 15, weight: idx == 0 ? .medium : .regular)
        }
    }

    @objc private func suggestionTapped(_ sender: UIButton) {
        guard let text = sender.title(for: .normal), !text.isEmpty else { return }
        delegate?.suggestionBar(self, didSelectSuggestion: text)
    }

    @objc private func aiTapped() {
        delegate?.suggestionBarDidToggleAI(self)
    }

    @objc private func emojiTapped() {
        delegate?.suggestionBarDidToggleEmoji(self)
    }

    @objc private func numberToggleTapped() {
        delegate?.suggestionBarDidToggleNumberRow(self)
    }
}
