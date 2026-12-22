import UIKit

struct KeyboardTheme {
    let isDark: Bool

    let background: UIColor
    let keyBackground: UIColor
    let keyHighlight: UIColor
    let specialKeyBackground: UIColor
    let specialKeyHighlight: UIColor
    let primaryActionBackground: UIColor
    let keyText: UIColor
    let secondaryText: UIColor
    let keyShadow: UIColor
    let suggestionBackground: UIColor
    let divider: UIColor
    let accent: UIColor
    let swipeTrail: UIColor
    let popupBackground: UIColor

    static func resolve(for traits: UITraitCollection) -> KeyboardTheme {
        let mode = KeyMeSettings.shared.themeMode
        let isDark: Bool
        switch mode {
        case .system:
            isDark = traits.userInterfaceStyle == .dark
        case .light:
            isDark = false
        case .dark:
            isDark = true
        }
        return isDark ? .dark : .light
    }

    static let light = KeyboardTheme(
        isDark: false,
        background: UIColor(red: 0.82, green: 0.84, blue: 0.86, alpha: 1.0),
        keyBackground: .white,
        keyHighlight: UIColor(white: 0.90, alpha: 1.0),
        specialKeyBackground: UIColor(red: 0.67, green: 0.70, blue: 0.74, alpha: 1.0),
        specialKeyHighlight: UIColor(red: 0.60, green: 0.63, blue: 0.68, alpha: 1.0),
        primaryActionBackground: UIColor.systemBlue,
        keyText: .label,
        secondaryText: UIColor(white: 0.30, alpha: 1.0),
        keyShadow: UIColor(white: 0.0, alpha: 0.28),
        suggestionBackground: UIColor(red: 0.82, green: 0.84, blue: 0.86, alpha: 1.0),
        divider: UIColor(white: 0.0, alpha: 0.14),
        accent: UIColor.systemBlue,
        swipeTrail: UIColor.systemBlue.withAlphaComponent(0.75),
        popupBackground: .white
    )

    static let dark = KeyboardTheme(
        isDark: true,
        background: UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1.0),
        keyBackground: UIColor(red: 0.27, green: 0.27, blue: 0.29, alpha: 1.0),
        keyHighlight: UIColor(red: 0.38, green: 0.38, blue: 0.41, alpha: 1.0),
        specialKeyBackground: UIColor(red: 0.18, green: 0.18, blue: 0.20, alpha: 1.0),
        specialKeyHighlight: UIColor(red: 0.29, green: 0.29, blue: 0.32, alpha: 1.0),
        primaryActionBackground: UIColor.systemBlue,
        keyText: .white,
        secondaryText: UIColor(white: 0.80, alpha: 1.0),
        keyShadow: UIColor(white: 0.0, alpha: 0.55),
        suggestionBackground: UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1.0),
        divider: UIColor(white: 1.0, alpha: 0.15),
        accent: UIColor.systemCyan,
        swipeTrail: UIColor.systemCyan.withAlphaComponent(0.85),
        popupBackground: UIColor(red: 0.31, green: 0.31, blue: 0.33, alpha: 1.0)
    )
}
