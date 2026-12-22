# KeyMe — Private iOS Keyboard with On-Device AI

**KeyMe** is a 100% private, zero-network iOS custom keyboard built with Swift, UIKit, SwiftUI, and Apple Intelligence (`FoundationModels` on iOS 26/27+).

## Features

- **100% Private (`RequestsOpenAccess = false`)**: No internet access, no analytics, no keystroke logging, and no "Allow Full Access" prompt required.
- **Dedicated Number Row (`1–0`)**: Toggleable directly from the keyboard bar or in the KeyMe app.
- **Swipe / Glide Typing**: Smooth live swipe trail with geometry-based offline word decoding.
- **Smart Predictive Suggestions**: On-device frequency lexicon, bigram next-word prediction, local word learning, inline emoji hints, and `UITextChecker` corrections.
- **On-Device AI & Siri**:
  - One-tap AI toolbar inside the keyboard: **Fix**, **Polish**, **Casual**, **Formal**, **Shorten**, **Expand**, **Emoji**, plus **Undo**.
  - Uses Apple's **`FoundationModels`** (`SystemLanguageModel.default`) when available on iOS 26/27+ devices with Apple Intelligence.
  - Falls back instantaneously to a built-in zero-network **Local Private NLP** engine when Apple Intelligence isn't available.
  - Includes a **Siri / App Intent** shortcut (`Rewrite with KeyMe AI`).
- **Native Apple Emojis**: Categorized Apple Color Emoji picker with Recents, Smileys, Hands, Hearts, Food, Nature, Activities, Objects, and backspace.
- **Light & Dark Mode**: Automatically adapts to iOS appearance, with manual **System / Light / Dark** override inside the KeyMe app.
- **Haptics & Key Popups**: Optional tactile feedback and key preview popups.

## Build via GitHub Actions (No Mac Required)

1. Push to `main` (or trigger **Actions → Build KeyMe iOS IPA → Run workflow**).
2. The macOS runner automatically:
   - Selects the newest installed Xcode / iOS SDK (iOS 27 when available on the runner).
   - Generates `KeyMe.xcodeproj` using `XcodeGen` from [project.yml](project.yml).
   - Compiles both `KeyMe.app` and `PlugIns/KeyMeKeyboard.appex` for `iphoneos`.
   - Uploads **`KeyMe-iOS-Unsigned-IPA`** (`KeyMe.ipa`) as a downloadable build artifact.

## Sideload & Enable on iPhone

1. Download **`KeyMe-iOS-Unsigned-IPA`** from the latest GitHub Actions run and unzip `KeyMe.ipa`.
2. Install it using **SideStore**, **AltStore**, **Sideloadly**, or **Xcode**.
   > Note: Because KeyMe does not require paid App Group entitlements, free Apple ID sideloading works cleanly.
3. On iPhone: **Settings → General → Keyboard → Keyboards → Add New Keyboard… → KeyMe**.
4. Leave **Allow Full Access** **OFF** for maximum privacy.
5. Switch to **KeyMe** using the globe icon (🌐) on your keyboard.

## Local Customization

Open `project.yml` and adjust the bundle IDs (`com.keyme.app` / `com.keyme.app.keyboard`) if signing with your own Apple Developer team. To share settings across app and keyboard processes on a paid account, enable the App Group `group.com.keyme.app` in both targets (`KeyMeSettings.swift` automatically detects and uses it when present).
