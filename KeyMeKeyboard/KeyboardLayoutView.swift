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
    func keyboardLayout(_ layout: KeyboardLayoutView, didMoveCursorBy offset: Int)
}

final class KeyboardLayoutView: UIView {
    weak var delegate: KeyboardLayoutViewDelegate?

    private(set) var page: KeyboardPage = .letters
    private(set) var shiftState: ShiftState = .upper
    private var showNumberRow: Bool = true
    private var returnKeyTitle: String = "return"
    private var theme: KeyboardTheme = .light

    private let rowsStack = UIStackView()
    private var row2LeadingConstraint: NSLayoutConstraint?
    private var row2TrailingConstraint: NSLayoutConstraint?
    private var keyButtons: [Character: UIButton] = [:]
    private var allCharButtons: [UIButton] = []
    private var spaceButtonRef: UIButton?
    private var returnButtonRef: UIButton?
    private var deleteTimer: Timer?
    private var lastShiftTapTime: TimeInterval = 0

    // Conflict-free direct touch tracking for QuickPath Swipe & Spacebar Cursor Scrub
    private var activeTouch: UITouch?
    private var touchDownPoint: CGPoint = .zero
    private var touchDownButton: UIButton?
    private var swipePoints: [CGPoint] = []
    private var isSwiping = false
    private var isCursorScrubbing = false
    private var lastCursorX: CGFloat = 0
    private let swipeDecoder = SwipeDecoder()

    // Smooth Liquid Glass QuickPath ribbon
    private let swipeGlowLayer = CAShapeLayer()
    private let swipeCoreLayer = CAShapeLayer()

    // Native Liquid Glass key preview popup
    private let popupLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        rebuild()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // Official Apple keyboard Row 2 half-key stagger (exact 5.0% width on every iPhone size)
        let stagger = max(14, round(bounds.width * 0.05))
        row2LeadingConstraint?.constant = stagger
        row2TrailingConstraint?.constant = -stagger
    }

    private func setupUI() {
        backgroundColor = .clear
        isMultipleTouchEnabled = false

        rowsStack.axis = .vertical
        rowsStack.distribution = .fill
        rowsStack.spacing = 11
        rowsStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(rowsStack)

        NSLayoutConstraint.activate([
            rowsStack.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            rowsStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 3),
            rowsStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -3),
            rowsStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4)
        ])

        // Two-layer silky QuickPath swipe ribbon (soft outer glow + crisp core)
        swipeGlowLayer.fillColor = UIColor.clear.cgColor
        swipeGlowLayer.lineWidth = 10.0
        swipeGlowLayer.lineCap = .round
        swipeGlowLayer.lineJoin = .round
        layer.addSublayer(swipeGlowLayer)

        swipeCoreLayer.fillColor = UIColor.clear.cgColor
        swipeCoreLayer.lineWidth = 4.0
        swipeCoreLayer.lineCap = .round
        swipeCoreLayer.lineJoin = .round
        layer.addSublayer(swipeCoreLayer)

        popupLabel.font = .systemFont(ofSize: 34, weight: .regular)
        popupLabel.textAlignment = .center
        popupLabel.layer.cornerRadius = 11
        popupLabel.layer.cornerCurve = .continuous
        popupLabel.layer.borderWidth = 0.5
        popupLabel.layer.masksToBounds = false
        popupLabel.layer.shadowOpacity = 0.24
        popupLabel.layer.shadowRadius = 7
        popupLabel.layer.shadowOffset = CGSize(width: 0, height: 3)
        popupLabel.isHidden = true
        addSubview(popupLabel)
    }

    func configure(theme: KeyboardTheme,
                   page: KeyboardPage,
                   shiftState: ShiftState,
                   showNumberRow: Bool,
                   returnKeyTitle: String) {
        let needsRebuild = self.page != page || self.showNumberRow != showNumberRow
        self.theme = theme
        self.page = page
        self.shiftState = shiftState
        self.showNumberRow = showNumberRow
        self.returnKeyTitle = returnKeyTitle
        backgroundColor = .clear

        swipeGlowLayer.strokeColor = theme.swipeTrail.withAlphaComponent(0.28).cgColor
        swipeCoreLayer.strokeColor = theme.swipeTrail.cgColor
        popupLabel.backgroundColor = theme.popupBackground
        popupLabel.textColor = theme.keyText
        popupLabel.layer.borderColor = theme.keyBorder.cgColor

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
        allCharButtons.removeAll()
        row2LeadingConstraint = nil
        row2TrailingConstraint = nil
        spaceButtonRef = nil
        returnButtonRef = nil

        let numberRow = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]

        switch page {
        case .letters:
            if showNumberRow {
                let row = makeKeyRow(numberRow, height: 35, isStaggeredRow2: false)
                rowsStack.addArrangedSubview(row)
            }
            rowsStack.addArrangedSubview(makeKeyRow(["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"], height: 42, isStaggeredRow2: false))
            rowsStack.addArrangedSubview(makeKeyRow(["a", "s", "d", "f", "g", "h", "j", "k", "l"], height: 42, isStaggeredRow2: true))
            rowsStack.addArrangedSubview(makeThirdLetterRow(height: 42))
            rowsStack.addArrangedSubview(makeBottomRow(switchTitle: "123", targetPage: .numbers, height: 42))

        case .numbers:
            rowsStack.addArrangedSubview(makeKeyRow(numberRow, height: 42, isStaggeredRow2: false))
            rowsStack.addArrangedSubview(makeKeyRow(["-", "/", ":", ";", "(", ")", "$", "&", "@", "\""], height: 42, isStaggeredRow2: false))
            rowsStack.addArrangedSubview(makeSymbolThirdRow(switchTitle: "#+=", targetPage: .symbols, keys: [".", ",", "?", "!", "'"], height: 42))
            rowsStack.addArrangedSubview(makeBottomRow(switchTitle: "ABC", targetPage: .letters, height: 42))

        case .symbols:
            rowsStack.addArrangedSubview(makeKeyRow(["[", "]", "{", "}", "#", "%", "^", "*", "+", "="], height: 42, isStaggeredRow2: false))
            rowsStack.addArrangedSubview(makeKeyRow(["_", "\\", "|", "~", "<", ">", "€", "£", "¥", "•"], height: 42, isStaggeredRow2: false))
            rowsStack.addArrangedSubview(makeSymbolThirdRow(switchTitle: "123", targetPage: .numbers, keys: [".", ",", "?", "!", "'"], height: 42))
            rowsStack.addArrangedSubview(makeBottomRow(switchTitle: "ABC", targetPage: .letters, height: 42))
        }

        setNeedsLayout()
        refreshLabelsAndColors()
    }

    private func makeKeyRow(_ keys: [String], height: CGFloat, isStaggeredRow2: Bool) -> UIView {
        let container = UIView()
        container.heightAnchor.constraint(equalToConstant: height).isActive = true

        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)

        let leading = stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: isStaggeredRow2 ? 19 : 0)
        let trailing = stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: isStaggeredRow2 ? -19 : 0)
        if isStaggeredRow2 {
            row2LeadingConstraint = leading
            row2TrailingConstraint = trailing
        }

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            leading,
            trailing
        ])

        for key in keys {
            stack.addArrangedSubview(makeCharButton(key))
        }
        return container
    }

    private func makeThirdLetterRow(height: CGFloat) -> UIView {
        let container = UIStackView()
        container.axis = .horizontal
        container.spacing = 12
        container.heightAnchor.constraint(equalToConstant: height).isActive = true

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

    private func makeSymbolThirdRow(switchTitle: String, targetPage: KeyboardPage, keys: [String], height: CGFloat) -> UIView {
        let container = UIStackView()
        container.axis = .horizontal
        container.spacing = 12
        container.heightAnchor.constraint(equalToConstant: height).isActive = true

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

    private func makeBottomRow(switchTitle: String, targetPage: KeyboardPage, height: CGFloat) -> UIView {
        let container = UIStackView()
        container.axis = .horizontal
        container.spacing = 6
        container.heightAnchor.constraint(equalToConstant: height).isActive = true

        let switchBtn = makeSpecialButton(title: switchTitle, tag: 200)
        switchBtn.widthAnchor.constraint(equalToConstant: 44).isActive = true
        switchBtn.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.delegate?.keyboardLayoutDidSwitchPage(self, to: targetPage)
        }, for: .touchUpInside)
        container.addArrangedSubview(switchBtn)

        let emojiBtn = makeSpecialButton(imageName: "face.smiling", tag: 204)
        emojiBtn.widthAnchor.constraint(equalToConstant: 42).isActive = true
        emojiBtn.addTarget(self, action: #selector(emojiTapped), for: .touchUpInside)
        container.addArrangedSubview(emojiBtn)

        let spaceBtn = UIButton(type: .system)
        spaceBtn.setTitle("space", for: .normal)
        spaceBtn.titleLabel?.font = .systemFont(ofSize: 16, weight: .regular)
        spaceBtn.isUserInteractionEnabled = false // handled directly in touchesBegan/Moved/Ended for cursor scrub!
        applyNativeKeyShape(spaceBtn)
        spaceBtn.tag = 300
        spaceButtonRef = spaceBtn
        container.addArrangedSubview(spaceBtn)

        let returnBtn = UIButton(type: .system)
        returnBtn.setTitle(returnKeyTitle, for: .normal)
        returnBtn.titleLabel?.font = .systemFont(ofSize: 16, weight: .regular)
        applyNativeKeyShape(returnBtn)
        returnBtn.tag = 301
        returnBtn.widthAnchor.constraint(equalToConstant: 88).isActive = true
        returnBtn.addTarget(self, action: #selector(returnTapped), for: .touchUpInside)
        returnButtonRef = returnBtn
        container.addArrangedSubview(returnBtn)

        return container
    }

    private func makeCharButton(_ raw: String) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(raw, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 23, weight: .regular)
        // Crucial: disable button's own gesture intercept so direct touch handler gets clean zero-latency tap vs swipe!
        btn.isUserInteractionEnabled = false
        applyNativeKeyShape(btn)

        allCharButtons.append(btn)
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
            btn.titleLabel?.font = .systemFont(ofSize: 15.5, weight: .regular)
        }
        if let imageName {
            let cfg = UIImage.SymbolConfiguration(pointSize: 19, weight: .regular)
            btn.setImage(UIImage(systemName: imageName, withConfiguration: cfg), for: .normal)
        }
        applyNativeKeyShape(btn)
        return btn
    }

    private func applyNativeKeyShape(_ btn: UIButton) {
        btn.layer.cornerRadius = 8.5
        btn.layer.cornerCurve = .continuous
        btn.layer.borderWidth = 0.5
        btn.layer.shadowOffset = CGSize(width: 0, height: 1)
        btn.layer.shadowOpacity = 1.0
        btn.layer.shadowRadius = 0.6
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
            let isLetter = (page == .letters && char.isLetter)
            let isNumber = char.isNumber
            let label = isLetter ? (upper ? String(char).uppercased() : String(char)) : String(char)
            btn.setTitle(label, for: .normal)
            btn.titleLabel?.font = .systemFont(
                ofSize: isNumber ? 19 : (isLetter ? (upper ? 22 : 24) : 21),
                weight: .regular
            )
            btn.backgroundColor = theme.keyBackground
            btn.setTitleColor(theme.keyText, for: .normal)
            btn.layer.borderColor = theme.keyBorder.cgColor
            btn.layer.shadowColor = theme.keyShadow.cgColor
        }

        returnButtonRef?.setTitle(returnKeyTitle, for: .normal)
        styleSpecialButtons(in: rowsStack)
    }

    private func styleSpecialButtons(in view: UIView) {
        let cfg = UIImage.SymbolConfiguration(pointSize: 19, weight: shiftState == .lower ? .regular : .medium)
        for sub in view.subviews {
            if let btn = sub as? UIButton {
                switch btn.tag {
                case 100: // Shift
                    btn.setImage(UIImage(systemName: shiftIconName(), withConfiguration: cfg), for: .normal)
                    let active = shiftState != .lower
                    btn.backgroundColor = active ? theme.keyBackground : theme.specialKeyBackground
                    btn.tintColor = active ? (theme.isDark ? .white : .black) : theme.keyText
                    btn.layer.borderColor = (active ? theme.keyBorder : theme.specialKeyBorder).cgColor
                    btn.layer.shadowColor = theme.keyShadow.cgColor
                case 101, 200, 201, 202, 203, 204:
                    btn.backgroundColor = theme.specialKeyBackground
                    btn.tintColor = theme.keyText
                    btn.setTitleColor(theme.keyText, for: .normal)
                    btn.layer.borderColor = theme.specialKeyBorder.cgColor
                    btn.layer.shadowColor = theme.keyShadow.cgColor
                case 300: // Space
                    btn.backgroundColor = theme.keyBackground
                    btn.setTitleColor(theme.secondaryText, for: .normal)
                    btn.layer.borderColor = theme.keyBorder.cgColor
                    btn.layer.shadowColor = theme.keyShadow.cgColor
                case 301: // Return
                    let isActionReturn = returnKeyTitle != "return"
                    btn.backgroundColor = isActionReturn ? theme.primaryActionBackground : theme.specialKeyBackground
                    btn.setTitleColor(isActionReturn ? .white : theme.keyText, for: .normal)
                    btn.layer.borderColor = (isActionReturn ? UIColor.white.withAlphaComponent(0.28) : theme.specialKeyBorder).cgColor
                    btn.layer.shadowColor = theme.keyShadow.cgColor
                default:
                    break
                }
            }
            styleSpecialButtons(in: sub)
        }
    }

    // MARK: - Conflict-Free Direct Touch Handling (Instant Tap + Silky QuickPath + Spacebar Cursor Scrub)

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, activeTouch == nil else { return }
        let pt = touch.location(in: self)
        activeTouch = touch
        touchDownPoint = pt
        isSwiping = false
        isCursorScrubbing = false
        swipePoints = [pt]

        // Spacebar hit test
        if let space = spaceButtonRef {
            let spaceFrame = space.convert(space.bounds, to: self).insetBy(dx: -2, dy: -4)
            if spaceFrame.contains(pt) {
                touchDownButton = space
                space.backgroundColor = theme.keyHighlight
                lastCursorX = pt.x
                return
            }
        }

        // Character key hit test (generous nearest-key forgiveness)
        if let btn = nearestCharButton(to: pt) {
            touchDownButton = btn
            btn.backgroundColor = theme.keyHighlight
            showPopup(for: btn)
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = activeTouch, touches.contains(touch) else { return }
        let pt = touch.location(in: self)

        // Spacebar cursor scrubbing
        if touchDownButton === spaceButtonRef {
            let dx = pt.x - lastCursorX
            let step: CGFloat = 11.0
            if abs(dx) >= step {
                let offset = Int(dx / step)
                if offset != 0 {
                    isCursorScrubbing = true
                    lastCursorX += CGFloat(offset) * step
                    delegate?.keyboardLayout(self, didMoveCursorBy: offset)
                }
            }
            return
        }

        // QuickPath swipe detection on letter page
        guard page == .letters, KeyMeSettings.shared.swipeTypingEnabled else { return }
        swipePoints.append(pt)

        let moved = hypot(pt.x - touchDownPoint.x, pt.y - touchDownPoint.y)
        if !isSwiping && moved > 20 {
            isSwiping = true
            // Clear initial key highlight/popup smoothly
            touchDownButton?.backgroundColor = theme.keyBackground
            touchDownButton = nil
            popupLabel.isHidden = true
        }

        if isSwiping {
            drawSmoothSwipeRibbon()
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = activeTouch, touches.contains(touch) else { return }
        defer { resetTouchState() }

        let pt = touch.location(in: self)

        if touchDownButton === spaceButtonRef {
            spaceButtonRef?.backgroundColor = theme.keyBackground
            if !isCursorScrubbing {
                delegate?.keyboardLayoutDidTapSpace(self)
            }
            return
        }

        if isSwiping {
            swipePoints.append(pt)
            let centers = computeLetterKeyCenters()
            let candidates = swipeDecoder.decode(points: swipePoints, keyCenters: centers)
            if !candidates.isEmpty {
                delegate?.keyboardLayout(self, didSwipeCandidates: candidates)
            }
            fadeOutSwipeRibbon()
            return
        }

        // Clean zero-latency tap
        if let btn = touchDownButton {
            btn.backgroundColor = theme.keyBackground
            popupLabel.isHidden = true
            if let title = btn.title(for: .normal), !title.isEmpty {
                delegate?.keyboardLayout(self, didInsertText: title)
            }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = activeTouch, touches.contains(touch) else { return }
        if isSwiping { fadeOutSwipeRibbon() }
        resetTouchState()
    }

    private func resetTouchState() {
        touchDownButton?.backgroundColor = theme.keyBackground
        touchDownButton = nil
        activeTouch = nil
        popupLabel.isHidden = true
        isSwiping = false
        isCursorScrubbing = false
        swipePoints.removeAll()
    }

    private func nearestCharButton(to point: CGPoint) -> UIButton? {
        var best: UIButton?
        var bestDist: CGFloat = .greatestFiniteMagnitude
        for btn in allCharButtons {
            let rect = btn.convert(btn.bounds, to: self)
            // Forgiving vertical & horizontal band around each row
            guard rect.insetBy(dx: -4, dy: -6).contains(point) else { continue }
            let d = hypot(point.x - rect.midX, point.y - rect.midY)
            if d < bestDist {
                bestDist = d
                best = btn
            }
        }
        return best
    }

    private func showPopup(for btn: UIButton) {
        guard KeyMeSettings.shared.keyPopupsEnabled,
              let title = btn.title(for: .normal),
              !title.isEmpty else { return }
        let frameInSelf = btn.convert(btn.bounds, to: self)
        popupLabel.text = title
        let popupW = max(48, frameInSelf.width + 16)
        let popupH: CGFloat = 56
        popupLabel.frame = CGRect(
            x: max(2, min(bounds.width - popupW - 2, frameInSelf.midX - popupW / 2)),
            y: frameInSelf.minY - popupH - 6,
            width: popupW,
            height: popupH
        )
        popupLabel.isHidden = false
    }

    private func computeLetterKeyCenters() -> [Character: CGPoint] {
        var centers: [Character: CGPoint] = [:]
        for (char, btn) in keyButtons where char.isLetter {
            let rect = btn.convert(btn.bounds, to: self)
            centers[char] = CGPoint(x: rect.midX, y: rect.midY)
        }
        return centers
    }

    private func drawSmoothSwipeRibbon() {
        guard swipePoints.count >= 2 else { return }
        let path = UIBezierPath()
        path.move(to: swipePoints[0])
        if swipePoints.count == 2 {
            path.addLine(to: swipePoints[1])
        } else {
            for i in 1..<(swipePoints.count - 1) {
                let mid = CGPoint(
                    x: (swipePoints[i].x + swipePoints[i + 1].x) * 0.5,
                    y: (swipePoints[i].y + swipePoints[i + 1].y) * 0.5
                )
                path.addQuadCurve(to: mid, controlPoint: swipePoints[i])
            }
            if let last = swipePoints.last {
                path.addLine(to: last)
            }
        }
        swipeGlowLayer.path = path.cgPath
        swipeCoreLayer.path = path.cgPath
        swipeGlowLayer.opacity = 1.0
        swipeCoreLayer.opacity = 1.0
    }

    private func fadeOutSwipeRibbon() {
        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = 1.0
        fade.toValue = 0.0
        fade.duration = 0.22
        fade.fillMode = .forwards
        fade.isRemovedOnCompletion = false
        swipeGlowLayer.add(fade, forKey: "fadeTrail")
        swipeCoreLayer.add(fade, forKey: "fadeTrail")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.23) { [weak self] in
            self?.swipeGlowLayer.path = nil
            self?.swipeCoreLayer.path = nil
            self?.swipeGlowLayer.removeAllAnimations()
            self?.swipeCoreLayer.removeAllAnimations()
        }
    }

    // MARK: - Special Key Events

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
        deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.40, repeats: false) { [weak self] _ in
            guard let self else { return }
            self.deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.075, repeats: true) { [weak self] _ in
                guard let self else { return }
                self.delegate?.keyboardLayoutDidTapBackspace(self)
            }
        }
    }

    @objc private func backspaceUp() {
        deleteTimer?.invalidate()
        deleteTimer = nil
    }

    @objc private func returnTapped() {
        delegate?.keyboardLayoutDidTapReturn(self)
    }

    @objc private func emojiTapped() {
        delegate?.keyboardLayoutDidTapEmoji(self)
    }
}
