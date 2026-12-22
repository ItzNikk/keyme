import UIKit

enum KeyboardPage {
    case letters
    case numbers
    case symbols
}

enum ShiftState {
    case lower
    case upper
    case capsLock
}

protocol KeyboardLayoutViewDelegate: AnyObject {
    func keyboardLayout(_ layout: KeyboardLayoutView, didInsertText text: String)
    func keyboardLayoutDidTapBackspace(_ layout: KeyboardLayoutView)
    func keyboardLayoutDidTapSpace(_ layout: KeyboardLayoutView)
    func keyboardLayoutDidTapReturn(_ layout: KeyboardLayoutView)
    func keyboardLayoutDidTapShift(_ layout: KeyboardLayoutView)
    func keyboardLayoutDidSwitchPage(_ layout: KeyboardLayoutView, to page: KeyboardPage)
    func keyboardLayoutDidTapEmoji(_ layout: KeyboardLayoutView)
    func keyboardLayoutDidTapNextKeyboard(_ layout: KeyboardLayoutView, sender: UIButton)
    func keyboardLayout(_ layout: KeyboardLayoutView, didSwipeCandidates candidates: [String])
}

final class KeyboardLayoutView: UIView {
    weak var delegate: KeyboardLayoutViewDelegate?

    private(set) var page: KeyboardPage = .letters
    private(set) var shiftState: ShiftState = .upper
    private var showNumberRow: Bool = true
    private var theme: KeyboardTheme = .light

    private let rowsStack = UIStackView()
    private var keyButtons: [Character: UIButton] = [:]
    private var deleteTimer: Timer?
    private var lastShiftTapTime: TimeInterval = 0

    // Swipe / glide typing overlay
    private let swipeLayer = CAShapeLayer()
    private var swipePoints: [CGPoint] = []
    private var isSwiping = false
    private let swipeDecoder = SwipeDecoder()

    // Key preview popup
    private let popupLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        rebuild()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        rowsStack.axis = .vertical
        rowsStack.distribution = .fillEqually
        rowsStack.spacing = 9
        rowsStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(rowsStack)

        NSLayoutConstraint.activate([
            rowsStack.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            rowsStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            rowsStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
            rowsStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6)
        ])

        swipeLayer.fillColor = UIColor.clear.cgColor
        swipeLayer.lineWidth = 4.5
        swipeLayer.lineCap = .round
        swipeLayer.lineJoin = .round
        layer.addSublayer(swipeLayer)

        popupLabel.font = .systemFont(ofSize: 30, weight: .regular)
        popupLabel.textAlignment = .center
        popupLabel.layer.cornerRadius = 8
        popupLabel.layer.masksToBounds = false
        popupLabel.layer.shadowOpacity = 0.25
        popupLabel.layer.shadowRadius = 4
        popupLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
        popupLabel.isHidden = true
        addSubview(popupLabel)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        pan.cancelsTouchesInView = false
        pan.maximumNumberOfTouches = 1
        addGestureRecognizer(pan)
    }

    func configure(theme: KeyboardTheme, page: KeyboardPage, shiftState: ShiftState, showNumberRow: Bool) {
        let needsRebuild = self.page != page || self.showNumberRow != showNumberRow
        self.theme = theme
        self.page = page
        self.shiftState = shiftState
        self.showNumberRow = showNumberRow
        backgroundColor = theme.background
        swipeLayer.strokeColor = theme.swipeTrail.cgColor
        popupLabel.backgroundColor = theme.popupBackground
        popupLabel.textColor = theme.keyText

        if needsRebuild {
            rebuild()
        } else {
            refreshLabelsAndColors()
        }
    }

    func rebuild() {
        rowsStack.arrangedSubviews.forEach {
            rowsStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        keyButtons.removeAll()

        let numberRow = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]

        switch page {
        case .letters:
            if showNumberRow {
                rowsStack.addArrangedSubview(makeKeyRow(numberRow, sideInset: 0))
            }
            rowsStack.addArrangedSubview(makeKeyRow(["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"], sideInset: 0))
            rowsStack.addArrangedSubview(makeKeyRow(["a", "s", "d", "f", "g", "h", "j", "k", "l"], sideInset: 16))
            rowsStack.addArrangedSubview(makeThirdLetterRow())
            rowsStack.addArrangedSubview(makeBottomRow(switchTitle: "123", targetPage: .numbers))

        case .numbers:
            rowsStack.addArrangedSubview(makeKeyRow(numberRow, sideInset: 0))
            rowsStack.addArrangedSubview(makeKeyRow(["-", "/", ":", ";", "(", ")", "$", "&", "@", "\""], sideInset: 0))
            rowsStack.addArrangedSubview(makeSymbolThirdRow(switchTitle: "#+=", targetPage: .symbols, keys: [".", ",", "?", "!", "'"]))
            rowsStack.addArrangedSubview(makeBottomRow(switchTitle: "ABC", targetPage: .letters))

        case .symbols:
            rowsStack.addArrangedSubview(makeKeyRow(["[", "]", "{", "}", "#", "%", "^", "*", "+", "="], sideInset: 0))
            rowsStack.addArrangedSubview(makeKeyRow(["_", "\\", "|", "~", "<", ">", "€", "£", "¥", "•"], sideInset: 0))
            rowsStack.addArrangedSubview(makeSymbolThirdRow(switchTitle: "123", targetPage: .numbers, keys: [".", ",", "?", "!", "'"]))
            rowsStack.addArrangedSubview(makeBottomRow(switchTitle: "ABC", targetPage: .letters))
        }

        refreshLabelsAndColors()
    }

    private func makeKeyRow(_ keys: [String], sideInset: CGFloat) -> UIView {
        let container = UIView()
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: sideInset),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -sideInset)
        ])

        for key in keys {
            let btn = makeCharButton(key)
            stack.addArrangedSubview(btn)
        }
        return container
    }

    private func makeThirdLetterRow() -> UIView {
        let container = UIStackView()
        container.axis = .horizontal
        container.spacing = 6

        let shiftBtn = makeSpecialButton(imageName: shiftIconName(), tag: 100)
        shiftBtn.widthAnchor.constraint(equalToConstant: 44).isActive = true
        shiftBtn.addTarget(self, action: #selector(shiftTapped), for: .touchUpInside)
        container.addArrangedSubview(shiftBtn)

        let lettersStack = UIStackView()
        lettersStack.axis = .horizontal
        lettersStack.distribution = .fillEqually
        lettersStack.spacing = 6
        for key in ["z", "x", "c", "v", "b", "n", "m"] {
            lettersStack.addArrangedSubview(makeCharButton(key))
        }
        container.addArrangedSubview(lettersStack)

        let deleteBtn = makeSpecialButton(imageName: "delete.left", tag: 101)
        deleteBtn.widthAnchor.constraint(equalToConstant: 44).isActive = true
        deleteBtn.addTarget(self, action: #selector(backspaceDown), for: .touchDown)
        deleteBtn.addTarget(self, action: #selector(backspaceUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        container.addArrangedSubview(deleteBtn)

        return container
    }

    private func makeSymbolThirdRow(switchTitle: String, targetPage: KeyboardPage, keys: [String]) -> UIView {
        let container = UIStackView()
        container.axis = .horizontal
        container.spacing = 6

        let switchBtn = makeSpecialButton(title: switchTitle, tag: targetPage == .symbols ? 201 : 202)
        switchBtn.widthAnchor.constraint(equalToConstant: 44).isActive = true
        switchBtn.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.delegate?.keyboardLayoutDidSwitchPage(self, to: targetPage)
        }, for: .touchUpInside)
        container.addArrangedSubview(switchBtn)

        let keysStack = UIStackView()
        keysStack.axis = .horizontal
        keysStack.distribution = .fillEqually
        keysStack.spacing = 6
        for key in keys {
            keysStack.addArrangedSubview(makeCharButton(key))
        }
        container.addArrangedSubview(keysStack)

        let deleteBtn = makeSpecialButton(imageName: "delete.left", tag: 101)
        deleteBtn.widthAnchor.constraint(equalToConstant: 44).isActive = true
        deleteBtn.addTarget(self, action: #selector(backspaceDown), for: .touchDown)
        deleteBtn.addTarget(self, action: #selector(backspaceUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        container.addArrangedSubview(deleteBtn)

        return container
    }

    private func makeBottomRow(switchTitle: String, targetPage: KeyboardPage) -> UIView {
        let container = UIStackView()
        container.axis = .horizontal
        container.spacing = 6

        let switchBtn = makeSpecialButton(title: switchTitle, tag: 200)
        switchBtn.widthAnchor.constraint(equalToConstant: 44).isActive = true
        switchBtn.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.delegate?.keyboardLayoutDidSwitchPage(self, to: targetPage)
        }, for: .touchUpInside)
        container.addArrangedSubview(switchBtn)

        let globeBtn = makeSpecialButton(imageName: "globe", tag: 203)
        globeBtn.widthAnchor.constraint(equalToConstant: 40).isActive = true
        globeBtn.addTarget(self, action: #selector(globeTapped(_:)), for: .touchUpInside)
        container.addArrangedSubview(globeBtn)

        let emojiBtn = makeSpecialButton(imageName: "face.smiling", tag: 204)
        emojiBtn.widthAnchor.constraint(equalToConstant: 40).isActive = true
        emojiBtn.addTarget(self, action: #selector(emojiTapped), for: .touchUpInside)
        container.addArrangedSubview(emojiBtn)

        let spaceBtn = UIButton(type: .system)
        spaceBtn.setTitle("KeyMe", for: .normal)
        spaceBtn.titleLabel?.font = .systemFont(ofSize: 15, weight: .regular)
        spaceBtn.layer.cornerRadius = 5
        spaceBtn.tag = 300
        styleKeyShadow(spaceBtn)
        spaceBtn.addTarget(self, action: #selector(spaceTapped), for: .touchUpInside)
        container.addArrangedSubview(spaceBtn)

        let returnBtn = UIButton(type: .system)
        returnBtn.setTitle("return", for: .normal)
        returnBtn.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        returnBtn.layer.cornerRadius = 5
        returnBtn.tag = 301
        returnBtn.widthAnchor.constraint(equalToConstant: 82).isActive = true
        styleKeyShadow(returnBtn)
        returnBtn.addTarget(self, action: #selector(returnTapped), for: .touchUpInside)
        container.addArrangedSubview(returnBtn)

        return container
    }

    private func makeCharButton(_ raw: String) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(raw, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 22, weight: .regular)
        btn.layer.cornerRadius = 5
        styleKeyShadow(btn)
        btn.addTarget(self, action: #selector(charDown(_:)), for: .touchDown)
        btn.addTarget(self, action: #selector(charUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        btn.addTarget(self, action: #selector(charTapped(_:)), for: .touchUpInside)

        if raw.count == 1, let c = raw.lowercased().first {
            keyButtons[c] = btn
        }
        return btn
    }

    private func makeSpecialButton(title: String? = nil, imageName: String? = nil, tag: Int) -> UIButton {
        let btn = UIButton(type: .system)
        btn.tag = tag
        if let title {
            btn.setTitle(title, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        }
        if let imageName {
            btn.setImage(UIImage(systemName: imageName), for: .normal)
        }
        btn.layer.cornerRadius = 5
        styleKeyShadow(btn)
        return btn
    }

    private func styleKeyShadow(_ btn: UIButton) {
        btn.layer.shadowOffset = CGSize(width: 0, height: 1)
        btn.layer.shadowOpacity = 1.0
        btn.layer.shadowRadius = 0
    }

    private func shiftIconName() -> String {
        switch shiftState {
        case .lower: return "shift"
        case .upper: return "shift.fill"
        case .capsLock: return "capslock.fill"
        }
    }

    private func refreshLabelsAndColors() {
        let upper = (shiftState != .lower)

        for (char, btn) in keyButtons {
            let label = (page == .letters && char.isLetter) ? (upper ? String(char).uppercased() : String(char)) : String(char)
            btn.setTitle(label, for: .normal)
            btn.backgroundColor = theme.keyBackground
            btn.setTitleColor(theme.keyText, for: .normal)
            btn.layer.shadowColor = theme.keyShadow.cgColor
        }

        // Style special/space/return keys recursively
        styleSpecialButtons(in: rowsStack)
    }

    private func styleSpecialButtons(in view: UIView) {
        for sub in view.subviews {
            if let btn = sub as? UIButton {
                switch btn.tag {
                case 100: // Shift
                    btn.setImage(UIImage(systemName: shiftIconName()), for: .normal)
                    let active = shiftState != .lower
                    btn.backgroundColor = active ? theme.keyBackground : theme.specialKeyBackground
                    btn.tintColor = theme.keyText
                    btn.layer.shadowColor = theme.keyShadow.cgColor
                case 101, 200, 201, 202, 203, 204:
                    btn.backgroundColor = theme.specialKeyBackground
                    btn.tintColor = theme.keyText
                    btn.setTitleColor(theme.keyText, for: .normal)
                    btn.layer.shadowColor = theme.keyShadow.cgColor
                case 300: // Space
                    btn.backgroundColor = theme.keyBackground
                    btn.setTitleColor(theme.secondaryText, for: .normal)
                    btn.layer.shadowColor = theme.keyShadow.cgColor
                case 301: // Return
                    btn.backgroundColor = theme.primaryActionBackground
                    btn.setTitleColor(.white, for: .normal)
                    btn.layer.shadowColor = theme.keyShadow.cgColor
                default:
                    break
                }
            }
            styleSpecialButtons(in: sub)
        }
    }

    // MARK: - Key Events

    @objc private func charDown(_ sender: UIButton) {
        sender.backgroundColor = theme.keyHighlight
        guard KeyMeSettings.shared.keyPopupsEnabled,
              let title = sender.title(for: .normal),
              !title.isEmpty else { return }
        let frameInSelf = sender.convert(sender.bounds, to: self)
        popupLabel.text = title
        let popupW = max(42, frameInSelf.width + 12)
        let popupH: CGFloat = 52
        popupLabel.frame = CGRect(
            x: frameInSelf.midX - popupW / 2,
            y: max(0, frameInSelf.minY - popupH - 4),
            width: popupW,
            height: popupH
        )
        popupLabel.isHidden = false
    }

    @objc private func charUp(_ sender: UIButton) {
        sender.backgroundColor = theme.keyBackground
        popupLabel.isHidden = true
    }

    @objc private func charTapped(_ sender: UIButton) {
        guard !isSwiping, let title = sender.title(for: .normal), !title.isEmpty else { return }
        delegate?.keyboardLayout(self, didInsertText: title)
    }

    @objc private func shiftTapped() {
        let now = Date().timeIntervalSince1970
        if now - lastShiftTapTime < 0.35 && shiftState == .upper {
            shiftState = .capsLock
        } else {
            delegate?.keyboardLayoutDidTapShift(self)
        }
        lastShiftTapTime = now
        refreshLabelsAndColors()
    }

    @objc private func backspaceDown() {
        delegate?.keyboardLayoutDidTapBackspace(self)
        deleteTimer?.invalidate()
        deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.42, repeats: false) { [weak self] _ in
            guard let self else { return }
            self.deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
                guard let self else { return }
                self.delegate?.keyboardLayoutDidTapBackspace(self)
            }
        }
    }

    @objc private func backspaceUp() {
        deleteTimer?.invalidate()
        deleteTimer = nil
    }

    @objc private func spaceTapped() {
        delegate?.keyboardLayoutDidTapSpace(self)
    }

    @objc private func returnTapped() {
        delegate?.keyboardLayoutDidTapReturn(self)
    }

    @objc private func globeTapped(_ sender: UIButton) {
        delegate?.keyboardLayoutDidTapNextKeyboard(self, sender: sender)
    }

    @objc private func emojiTapped() {
        delegate?.keyboardLayoutDidTapEmoji(self)
    }

    // MARK: - Swipe / Glide Typing

    @objc private func handleSwipe(_ gesture: UIPanGestureRecognizer) {
        guard page == .letters, KeyMeSettings.shared.swipeTypingEnabled else { return }
        let pt = gesture.location(in: self)

        switch gesture.state {
        case .began:
            swipePoints = [pt]
            isSwiping = false
        case .changed:
            swipePoints.append(pt)
            if swipePoints.count > 4 {
                isSwiping = true
                popupLabel.isHidden = true
                drawSwipeTrail()
            }
        case .ended:
            if isSwiping, swipePoints.count > 4 {
                let centers = computeLetterKeyCenters()
                let candidates = swipeDecoder.decode(points: swipePoints, keyCenters: centers)
                if !candidates.isEmpty {
                    delegate?.keyboardLayout(self, didSwipeCandidates: candidates)
                }
            }
            fadeOutSwipeTrail()
            isSwiping = false
            swipePoints.removeAll()
        default:
            fadeOutSwipeTrail()
            isSwiping = false
            swipePoints.removeAll()
        }
    }

    private func computeLetterKeyCenters() -> [Character: CGPoint] {
        var centers: [Character: CGPoint] = [:]
        for (char, btn) in keyButtons where char.isLetter {
            let rect = btn.convert(btn.bounds, to: self)
            centers[char] = CGPoint(x: rect.midX, y: rect.midY)
        }
        return centers
    }

    private func drawSwipeTrail() {
        guard let first = swipePoints.first else { return }
        let path = UIBezierPath()
        path.move(to: first)
        for pt in swipePoints.dropFirst() {
            path.addLine(to: pt)
        }
        swipeLayer.path = path.cgPath
        swipeLayer.opacity = 1.0
    }

    private func fadeOutSwipeTrail() {
        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = 1.0
        fade.toValue = 0.0
        fade.duration = 0.18
        fade.fillMode = .forwards
        fade.isRemovedOnCompletion = false
        swipeLayer.add(fade, forKey: "fadeTrail")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.19) { [weak self] in
            self?.swipeLayer.path = nil
            self?.swipeLayer.removeAllAnimations()
        }
    }
}
