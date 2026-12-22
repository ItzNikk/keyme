import UIKit

struct KeyboardTheme {
    let isDark: Bool

    let trayTint: UIColor
    let keyBackground: UIColor
    let keyHighlight: UIColor
    let keyBorder: UIColor
    let specialKeyBackground: UIColor
    let specialKeyHighlight: UIColor
    let specialKeyBorder: UIColor
    let primaryActionBackground: UIColor
    let keyText: UIColor
    let secondaryText: UIColor
    let keyShadow: UIColor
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

    /// Creates a real iOS 26+ Liquid Glass surface when available, with a matching translucent blur fallback.
    static func makeGlassView(isDark: Bool, cornerRadius: CGFloat, interactive: Bool = false) -> UIVisualEffectView {
        let view = UIVisualEffectView()
        updateGlassView(view, isDark: isDark, cornerRadius: cornerRadius, interactive: interactive)
        return view
    }

    static func updateGlassView(_ view: UIVisualEffectView, isDark: Bool, cornerRadius: CGFloat, interactive: Bool = false) {
        if #available(iOS 26.0, *) {
            let glass = UIGlassEffect(style: .regular)
            glass.isInteractive = interactive
            glass.tintColor = isDark
                ? UIColor(white: 0.14, alpha: 0.36)
                : UIColor(white: 0.94, alpha: 0.38)
            view.effect = glass
        } else {
            let style: UIBlurEffect.Style = isDark ? .systemChromeMaterialDark : .systemChromeMaterialLight
            view.effect = UIBlurEffect(style: style)
        }
        view.layer.cornerRadius = cornerRadius
        view.layer.cornerCurve = .continuous
        view.clipsToBounds = true
    }

    // Native iOS 26/27 Liquid Glass Light palette
    static let light = KeyboardTheme(
        isDark: false,
        trayTint: UIColor(red: 0.85, green: 0.87, blue: 0.90, alpha: 0.32),
        keyBackground: UIColor(white: 1.0, alpha: 0.93),
        keyHighlight: UIColor(white: 0.86, alpha: 0.95),
        keyBorder: UIColor(white: 1.0, alpha: 0.72),
        specialKeyBackground: UIColor(red: 0.68, green: 0.71, blue: 0.76, alpha: 0.56),
        specialKeyHighlight: UIColor(red: 0.58, green: 0.62, blue: 0.68, alpha: 0.72),
        specialKeyBorder: UIColor(white: 1.0, alpha: 0.42),
        primaryActionBackground: UIColor.systemBlue,
        keyText: UIColor(white: 0.06, alpha: 1.0),
        secondaryText: UIColor(white: 0.34, alpha: 0.92),
        keyShadow: UIColor(white: 0.0, alpha: 0.16),
        divider: UIColor(white: 0.0, alpha: 0.11),
        accent: UIColor.systemBlue,
        swipeTrail: UIColor.systemBlue.withAlphaComponent(0.55),
        popupBackground: UIColor(white: 1.0, alpha: 0.97)
    )

    // Native iOS 26/27 Liquid Glass Dark palette
    static let dark = KeyboardTheme(
        isDark: true,
        trayTint: UIColor(red: 0.10, green: 0.10, blue: 0.12, alpha: 0.38),
        keyBackground: UIColor(white: 1.0, alpha: 0.24),
        keyHighlight: UIColor(white: 1.0, alpha: 0.38),
        keyBorder: UIColor(white: 1.0, alpha: 0.20),
        specialKeyBackground: UIColor(white: 1.0, alpha: 0.12),
        specialKeyHighlight: UIColor(white: 1.0, alpha: 0.26),
        specialKeyBorder: UIColor(white: 1.0, alpha: 0.14),
        primaryActionBackground: UIColor.systemBlue,
        keyText: UIColor(white: 1.0, alpha: 0.98),
        secondaryText: UIColor(white: 1.0, alpha: 0.68),
        keyShadow: UIColor(white: 0.0, alpha: 0.38),
        divider: UIColor(white: 1.0, alpha: 0.14),
        accent: UIColor.systemBlue,
        swipeTrail: UIColor(white: 1.0, alpha: 0.65),
        popupBackground: UIColor(red: 0.26, green: 0.26, blue: 0.29, alpha: 0.96)
    )
}
