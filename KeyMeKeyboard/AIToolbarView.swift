import UIKit

protocol AIToolbarViewDelegate: AnyObject {
    func aiToolbar(_ toolbar: AIToolbarView, didSelectAction action: KeyMeAIAction)
    func aiToolbarDidTapUndo(_ toolbar: AIToolbarView)
    func aiToolbarDidTapClose(_ toolbar: AIToolbarView)
}

final class AIToolbarView: UIView {
    weak var delegate: AIToolbarViewDelegate?

    private let headerStack = UIStackView()
    private let statusLabel = UILabel()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let undoButton = UIButton(type: .system)
    private let closeButton = UIButton(type: .system)
    private let scrollView = UIScrollView()
    private let chipsStack = UIStackView()
    private var chipButtons: [UIButton] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = .clear

        headerStack.axis = .horizontal
        headerStack.alignment = .center
        headerStack.spacing = 8
        headerStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(headerStack)

        statusLabel.font = .systemFont(ofSize: 12, weight: .medium)
        statusLabel.text = "Private • \(KeyMeAIEngine.shared.statusSummary)"
        headerStack.addArrangedSubview(statusLabel)

        spinner.hidesWhenStopped = true
        spinner.transform = CGAffineTransform(scaleX: 0.72, y: 0.72)
        headerStack.addArrangedSubview(spinner)

        let spacer = UIView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        headerStack.addArrangedSubview(spacer)

        undoButton.setTitle("Undo", for: .normal)
        undoButton.titleLabel?.font = .systemFont(ofSize: 12, weight: .semibold)
        undoButton.isHidden = true
        undoButton.addTarget(self, action: #selector(undoTapped), for: .touchUpInside)
        headerStack.addArrangedSubview(undoButton)

        closeButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        headerStack.addArrangedSubview(closeButton)

        scrollView.showsHorizontalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scrollView)

        chipsStack.axis = .horizontal
        chipsStack.spacing = 7
        chipsStack.alignment = .center
        chipsStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(chipsStack)

        for action in KeyMeAIAction.allCases {
            let btn = UIButton(type: .system)
            btn.setTitle(action.title, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
            btn.layer.cornerRadius = 16
            btn.layer.cornerCurve = .continuous
            btn.layer.borderWidth = 0.5
            btn.contentEdgeInsets = UIEdgeInsets(top: 7, left: 14, bottom: 7, right: 14)
            btn.tag = KeyMeAIAction.allCases.firstIndex(of: action) ?? 0
            btn.addTarget(self, action: #selector(chipTapped(_:)), for: .touchUpInside)
            chipButtons.append(btn)
            chipsStack.addArrangedSubview(btn)
        }

        NSLayoutConstraint.activate([
            headerStack.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            headerStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            headerStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            headerStack.heightAnchor.constraint(equalToConstant: 22),

            scrollView.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 5),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),

            chipsStack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            chipsStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            chipsStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 10),
            chipsStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -10),
            chipsStack.heightAnchor.constraint(equalTo: scrollView.heightAnchor)
        ])
    }

    func apply(theme: KeyboardTheme) {
        backgroundColor = .clear
        statusLabel.textColor = theme.secondaryText
        closeButton.tintColor = theme.secondaryText
        undoButton.setTitleColor(theme.accent, for: .normal)
        spinner.color = theme.accent

        for btn in chipButtons {
            btn.backgroundColor = theme.keyBackground
            btn.setTitleColor(theme.keyText, for: .normal)
            btn.layer.borderColor = theme.keyBorder.cgColor
            btn.layer.shadowColor = theme.keyShadow.cgColor
            btn.layer.shadowOffset = CGSize(width: 0, height: 1)
            btn.layer.shadowOpacity = 1.0
            btn.layer.shadowRadius = 1.0
        }
    }

    func setLoading(_ loading: Bool, message: String? = nil) {
        if loading {
            spinner.startAnimating()
            statusLabel.text = message ?? "Rewriting on device..."
        } else {
            spinner.stopAnimating()
            statusLabel.text = message ?? "Private • \(KeyMeAIEngine.shared.statusSummary)"
        }
        for btn in chipButtons {
            btn.isEnabled = !loading
            btn.alpha = loading ? 0.55 : 1.0
        }
    }

    func setUndoVisible(_ visible: Bool) {
        undoButton.isHidden = !visible
    }

    @objc private func chipTapped(_ sender: UIButton) {
        let actions = KeyMeAIAction.allCases
        guard sender.tag < actions.count else { return }
        delegate?.aiToolbar(self, didSelectAction: actions[sender.tag])
    }

    @objc private func undoTapped() {
        delegate?.aiToolbarDidTapUndo(self)
    }

    @objc private func closeTapped() {
        delegate?.aiToolbarDidTapClose(self)
    }
}
