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

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = .clear

        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8)
        ])

        let iconConfig = UIImage.SymbolConfiguration(pointSize: 15, weight: .medium)

        // Subtle Apple-style Writing Tools / AI sparkles trigger
        aiButton.setImage(UIImage(systemName: "sparkles", withConfiguration: iconConfig), for: .normal)
        aiButton.layer.cornerRadius = 15
        aiButton.layer.cornerCurve = .continuous
        aiButton.widthAnchor.constraint(equalToConstant: 30).isActive = true
        aiButton.heightAnchor.constraint(equalToConstant: 30).isActive = true
        aiButton.addTarget(self, action: #selector(aiTapped), for: .touchUpInside)
        stackView.addArrangedSubview(aiButton)

        // Native 3-column Apple predictive bar
        let suggestionContainer = UIStackView()
        suggestionContainer.axis = .horizontal
        suggestionContainer.distribution = .fillEqually
        suggestionContainer.alignment = .fill
        suggestionContainer.spacing = 0

        for idx in 0..<3 {
            let btn = UIButton(type: .system)
            btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .regular)
            btn.titleLabel?.lineBreakMode = .byTruncatingTail
            btn.tag = idx
            btn.addTarget(self, action: #selector(suggestionTapped(_:)), for: .touchUpInside)
            suggestionButtons.append(btn)
            suggestionContainer.addArrangedSubview(btn)

            if idx < 2 {
                let divider = UIView()
                divider.translatesAutoresizingMaskIntoConstraints = false
                divider.widthAnchor.constraint(equalToConstant: 0.5).isActive = true
                dividers.append(divider)
                btn.addSubview(divider)
                NSLayoutConstraint.activate([
                    divider.trailingAnchor.constraint(equalTo: btn.trailingAnchor),
                    divider.topAnchor.constraint(equalTo: btn.topAnchor, constant: 8),
                    divider.bottomAnchor.constraint(equalTo: btn.bottomAnchor, constant: -8)
                ])
            }
        }
        stackView.addArrangedSubview(suggestionContainer)

        // Compact minimal number row toggle (123 icon)
        numberToggleButton.setTitle("123", for: .normal)
        numberToggleButton.titleLabel?.font = .systemFont(ofSize: 11, weight: .semibold)
        numberToggleButton.layer.cornerRadius = 14
        numberToggleButton.layer.cornerCurve = .continuous
        numberToggleButton.widthAnchor.constraint(equalToConstant: 34).isActive = true
        numberToggleButton.heightAnchor.constraint(equalToConstant: 28).isActive = true
        numberToggleButton.addTarget(self, action: #selector(numberToggleTapped), for: .touchUpInside)
        stackView.addArrangedSubview(numberToggleButton)

        // Subtle emoji toggle
        emojiButton.setImage(UIImage(systemName: "face.smiling", withConfiguration: iconConfig), for: .normal)
        emojiButton.layer.cornerRadius = 15
        emojiButton.layer.cornerCurve = .continuous
        emojiButton.widthAnchor.constraint(equalToConstant: 30).isActive = true
        emojiButton.heightAnchor.constraint(equalToConstant: 30).isActive = true
        emojiButton.addTarget(self, action: #selector(emojiTapped), for: .touchUpInside)
        stackView.addArrangedSubview(emojiButton)
    }

    func apply(theme: KeyboardTheme, aiActive: Bool, emojiActive: Bool, numberRowShown: Bool) {
        backgroundColor = .clear

        aiButton.tintColor = aiActive ? .white : theme.secondaryText
        aiButton.backgroundColor = aiActive ? theme.accent : .clear

        emojiButton.tintColor = emojiActive ? .white : theme.secondaryText
        emojiButton.backgroundColor = emojiActive ? theme.accent : .clear

        numberToggleButton.setTitleColor(numberRowShown ? theme.keyText : theme.secondaryText, for: .normal)
        numberToggleButton.backgroundColor = numberRowShown
            ? theme.keyBackground.withAlphaComponent(theme.isDark ? 0.22 : 0.65)
            : .clear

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
            btn.titleLabel?.font = .systemFont(
                ofSize: title.count == 1 ? 21 : 16,
                weight: idx == 1 ? .regular : .regular
            )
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
