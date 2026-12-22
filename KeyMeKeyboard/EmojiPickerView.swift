import UIKit

protocol EmojiPickerViewDelegate: AnyObject {
    func emojiPicker(_ picker: EmojiPickerView, didSelectEmoji emoji: String)
    func emojiPickerDidTapBackspace(_ picker: EmojiPickerView)
    func emojiPickerDidTapABC(_ picker: EmojiPickerView)
}

final class EmojiPickerView: UIView, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    weak var delegate: EmojiPickerViewDelegate?

    private let categoryTitleLabel = UILabel()
    private let collectionView: UICollectionView
    private let bottomBar = UIStackView()
    private let abcButton = UIButton(type: .system)
    private let backspaceButton = UIButton(type: .system)
    private var categoryButtons: [UIButton] = []

    private var activeCategoryIndex = 0 // 0 = Recents, 1... = EmojiCatalog.allCategories
    private var displayedEmojis: [String] = []
    private var currentTheme: KeyboardTheme = .light

    override init(frame: CGRect) {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 4
        layout.minimumLineSpacing = 4
        layout.sectionInset = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
        self.collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        super.init(frame: frame)
        setupUI()
        loadCategory(index: 0)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        categoryTitleLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        categoryTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(categoryTitleLabel)

        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(EmojiCell.self, forCellWithReuseIdentifier: EmojiCell.reuseID)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(collectionView)

        bottomBar.axis = .horizontal
        bottomBar.alignment = .center
        bottomBar.distribution = .equalSpacing
        bottomBar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(bottomBar)

        abcButton.setTitle("ABC", for: .normal)
        abcButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        abcButton.addTarget(self, action: #selector(abcTapped), for: .touchUpInside)
        abcButton.widthAnchor.constraint(equalToConstant: 46).isActive = true
        bottomBar.addArrangedSubview(abcButton)

        let recentBtn = makeCategoryButton(symbol: "🕒", tag: 0)
        categoryButtons.append(recentBtn)
        bottomBar.addArrangedSubview(recentBtn)

        for (i, cat) in EmojiCatalog.allCategories.enumerated() {
            let btn = makeCategoryButton(symbol: cat.symbol, tag: i + 1)
            categoryButtons.append(btn)
            bottomBar.addArrangedSubview(btn)
        }

        backspaceButton.setImage(UIImage(systemName: "delete.left"), for: .normal)
        backspaceButton.addTarget(self, action: #selector(backspaceTapped), for: .touchUpInside)
        backspaceButton.widthAnchor.constraint(equalToConstant: 40).isActive = true
        bottomBar.addArrangedSubview(backspaceButton)

        NSLayoutConstraint.activate([
            categoryTitleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            categoryTitleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            categoryTitleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            categoryTitleLabel.heightAnchor.constraint(equalToConstant: 16),

            collectionView.topAnchor.constraint(equalTo: categoryTitleLabel.bottomAnchor, constant: 2),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: bottomBar.topAnchor, constant: -2),

            bottomBar.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 6),
            bottomBar.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
            bottomBar.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),
            bottomBar.heightAnchor.constraint(equalToConstant: 36)
        ])
    }

    private func makeCategoryButton(symbol: String, tag: Int) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(symbol, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 18)
        btn.tag = tag
        btn.layer.cornerRadius = 8
        btn.widthAnchor.constraint(equalToConstant: 30).isActive = true
        btn.heightAnchor.constraint(equalToConstant: 30).isActive = true
        btn.addTarget(self, action: #selector(categoryTapped(_:)), for: .touchUpInside)
        return btn
    }

    func apply(theme: KeyboardTheme) {
        self.currentTheme = theme
        backgroundColor = theme.background
        categoryTitleLabel.textColor = theme.secondaryText
        abcButton.setTitleColor(theme.keyText, for: .normal)
        backspaceButton.tintColor = theme.keyText
        refreshCategoryHighlights()
    }

    func loadCategory(index: Int) {
        activeCategoryIndex = index
        if index == 0 {
            categoryTitleLabel.text = "RECENTS"
            displayedEmojis = KeyMeSettings.shared.recentEmojis
        } else {
            let cat = EmojiCatalog.allCategories[index - 1]
            categoryTitleLabel.text = cat.title.uppercased()
            displayedEmojis = cat.emojis.map { $0.glyph }
        }
        collectionView.reloadData()
        collectionView.setContentOffset(.zero, animated: false)
        refreshCategoryHighlights()
    }

    private func refreshCategoryHighlights() {
        for btn in categoryButtons {
            let selected = btn.tag == activeCategoryIndex
            btn.backgroundColor = selected ? currentTheme.keyBackground.withAlphaComponent(0.9) : .clear
        }
    }

    // MARK: - UICollectionViewDataSource & Delegate

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        displayedEmojis.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: EmojiCell.reuseID, for: indexPath) as! EmojiCell
        cell.label.text = displayedEmojis[indexPath.item]
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let emoji = displayedEmojis[indexPath.item]
        KeyMeSettings.shared.recordRecentEmoji(emoji)
        delegate?.emojiPicker(self, didSelectEmoji: emoji)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let side = max(36, floor((collectionView.bounds.height - 20) / 4))
        return CGSize(width: side, height: side)
    }

    @objc private func categoryTapped(_ sender: UIButton) {
        loadCategory(index: sender.tag)
    }

    @objc private func abcTapped() {
        delegate?.emojiPickerDidTapABC(self)
    }

    @objc private func backspaceTapped() {
        delegate?.emojiPickerDidTapBackspace(self)
    }
}

private final class EmojiCell: UICollectionViewCell {
    static let reuseID = "EmojiCell"
    let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        label.font = .systemFont(ofSize: 28)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: contentView.topAnchor),
            label.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
