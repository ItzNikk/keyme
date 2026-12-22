import SwiftUI

struct ContentView: View {
    @Environment(\.colorScheme) private var systemColorScheme

    @State private var showNumberRow = KeyMeSettings.shared.showNumberRow
    @State private var swipeTypingEnabled = KeyMeSettings.shared.swipeTypingEnabled
    @State private var suggestionsEnabled = KeyMeSettings.shared.suggestionsEnabled
    @State private var autoCapitalize = KeyMeSettings.shared.autoCapitalize
    @State private var doubleSpacePeriod = KeyMeSettings.shared.doubleSpacePeriod
    @State private var hapticsEnabled = KeyMeSettings.shared.hapticsEnabled
    @State private var keyPopupsEnabled = KeyMeSettings.shared.keyPopupsEnabled
    @State private var learnLocalWords = KeyMeSettings.shared.learnLocalWords
    @State private var themeMode = KeyMeSettings.shared.themeMode
    @State private var aiProviderMode = KeyMeSettings.shared.aiProviderMode

    @State private var testText = "hey im gonna be late tmrw plz dont wait for me"
    @State private var aiOutput = ""
    @State private var aiEngineBadge = KeyMeAIEngine.shared.statusSummary
    @State private var isRunningAI = false
    @State private var copiedToast = false
    @State private var showResetAlert = false

    private var previewIsDark: Bool {
        switch themeMode {
        case .system: return systemColorScheme == .dark
        case .light: return false
        case .dark: return true
        }
    }

    var body: some View {
        NavigationStack {
            List {
                // Hero + Live Mini Liquid Glass Keyboard Preview
                Section {
                    VStack(spacing: 14) {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.blue, Color.cyan.opacity(0.85)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 56, height: 56)
                                    .shadow(color: .blue.opacity(0.28), radius: 8, y: 4)
                                Image(systemName: "keyboard.fill")
                                    .font(.system(size: 26, weight: .semibold))
                                    .foregroundStyle(.white)
                            }

                            VStack(alignment: .leading, spacing: 3) {
                                Text("KeyMe")
                                    .font(.title2.weight(.bold))
                                Text("Liquid Glass • On-Device AI")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                HStack(spacing: 4) {
                                    Image(systemName: "lock.shield.fill")
                                    Text("100% Private • Zero Full Access")
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.green)
                            }
                            Spacer()
                        }

                        MiniKeyboardPreview(isDark: previewIsDark, showNumberRow: showNumberRow)
                    }
                    .padding(.vertical, 6)
                }

                // Enable Steps
                Section("Quick Setup") {
                    setupRow(step: "1", color: .blue, title: "Settings → General → Keyboard", subtitle: "Open Keyboards list")
                    setupRow(step: "2", color: .indigo, title: "Add New Keyboard… → KeyMe", subtitle: "Enable KeyMe keyboard")
                    setupRow(step: "3", color: .green, title: "Keep Full Access OFF", subtitle: "No network or keystroke access")

                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        HStack {
                            Spacer()
                            Label("Open iOS Settings", systemImage: "arrow.up.right.square.fill")
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                        }
                        .padding(.vertical, 4)
                    }
                }

                // Interactive Playground
                Section("Live Keyboard & AI Playground") {
                    HStack(spacing: 8) {
                        sampleButton("Typo Fix", text: "hey im gonna be late tmrw plz dont wait")
                        sampleButton("Casual", text: "Hello, thank you very much for your help today.")
                        sampleButton("Email", text: "hey can u send the file rn thx")
                    }
                    .padding(.vertical, 2)

                    TextField("Tap here to type with KeyMe…", text: $testText, axis: .vertical)
                        .lineLimit(2...5)
                        .textFieldStyle(.plain)
                        .padding(10)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(KeyMeAIAction.allCases) { action in
                                Button {
                                    runAITest(action)
                                } label: {
                                    Text(action.title)
                                        .font(.subheadline.weight(.semibold))
                                        .padding(.horizontal, 13)
                                        .padding(.vertical, 7)
                                        .background(Color.accentColor.opacity(0.14), in: Capsule())
                                        .foregroundStyle(Color.accentColor)
                                }
                                .buttonStyle(.plain)
                                .disabled(isRunningAI)
                            }
                        }
                        .padding(.vertical, 2)
                    }

                    if isRunningAI {
                        HStack(spacing: 8) {
                            ProgressView()
                            Text("Rewriting on device…")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } else if !aiOutput.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(aiEngineBadge)
                                    .font(.caption2.weight(.semibold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.green.opacity(0.16), in: Capsule())
                                    .foregroundStyle(.green)
                                Spacer()
                                Button {
                                    UIPasteboard.general.string = aiOutput
                                    copiedToast = true
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        copiedToast = false
                                    }
                                } label: {
                                    Label(copiedToast ? "Copied" : "Copy", systemImage: copiedToast ? "checkmark" : "doc.on.doc")
                                        .font(.caption.weight(.semibold))
                                }
                                .buttonStyle(.borderless)
                            }
                            Text(aiOutput)
                                .font(.body)
                                .textSelection(.enabled)
                        }
                        .padding(10)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }

                // Preferences (Native iOS Settings style)
                Section("Appearance & Layout") {
                    settingPickerRow(icon: "circle.lefthalf.filled", color: .purple, title: "Theme") {
                        Picker("", selection: $themeMode) {
                            ForEach(KeyMeThemeMode.allCases) { mode in
                                Text(mode.displayName).tag(mode)
                            }
                        }
                        .labelsHidden()
                        .onChange(of: themeMode) { _, newValue in
                            KeyMeSettings.shared.themeMode = newValue
                        }
                    }

                    settingToggleRow(icon: "number", color: .blue, title: "Number Row (1–0)", isOn: $showNumberRow) {
                        KeyMeSettings.shared.showNumberRow = $0
                    }
                    settingToggleRow(icon: "hand.draw.fill", color: .cyan, title: "Slide to Type (QuickPath)", isOn: $swipeTypingEnabled) {
                        KeyMeSettings.shared.swipeTypingEnabled = $0
                    }
                    settingToggleRow(icon: "text.bubble.fill", color: .indigo, title: "Predictive Suggestions", isOn: $suggestionsEnabled) {
                        KeyMeSettings.shared.suggestionsEnabled = $0
                    }
                    settingToggleRow(icon: "textformat.abc", color: .orange, title: "Auto-Capitalize", isOn: $autoCapitalize) {
                        KeyMeSettings.shared.autoCapitalize = $0
                    }
                    settingToggleRow(icon: "space", color: .teal, title: "Double-Space Period", isOn: $doubleSpacePeriod) {
                        KeyMeSettings.shared.doubleSpacePeriod = $0
                    }
                    settingToggleRow(icon: "rectangle.and.hand.point.up.left.fill", color: .pink, title: "Key Preview Popups", isOn: $keyPopupsEnabled) {
                        KeyMeSettings.shared.keyPopupsEnabled = $0
                    }
                    settingToggleRow(icon: "waveform", color: .green, title: "Haptic Feedback", isOn: $hapticsEnabled) {
                        KeyMeSettings.shared.hapticsEnabled = $0
                    }
                }

                // AI & Siri
                Section("AI & Siri") {
                    settingPickerRow(icon: "sparkles", color: .pink, title: "AI Engine") {
                        Picker("", selection: $aiProviderMode) {
                            ForEach(KeyMeAIProviderMode.allCases) { mode in
                                Text(mode.displayName).tag(mode)
                            }
                        }
                        .labelsHidden()
                        .onChange(of: aiProviderMode) { _, newValue in
                            KeyMeSettings.shared.aiProviderMode = newValue
                            aiEngineBadge = KeyMeAIEngine.shared.statusSummary
                        }
                    }

                    HStack {
                        iconBadge("apple.intelligence", color: .purple)
                        Text("Apple Intelligence")
                        Spacer()
                        Text(KeyMeAIEngine.shared.isAppleIntelligenceAvailable ? "Ready" : "Local Fallback")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(KeyMeAIEngine.shared.isAppleIntelligenceAvailable ? .green : .secondary)
                    }

                    HStack {
                        iconBadge("mic.fill", color: .blue)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Siri Shortcut")
                            Text("\"Rewrite text with KeyMe\"")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // Gestures & Tips
                Section("Gestures & Tips") {
                    tipRow("hand.draw", color: .cyan, title: "Slide to Type", detail: "Glide smoothly across letters — suggestions update with top 3 matches.")
                    tipRow("arrow.left.and.right", color: .blue, title: "Spacebar Trackpad", detail: "Slide left or right on the spacebar to move the text cursor.")
                    tipRow("capslock.fill", color: .orange, title: "Caps Lock", detail: "Double-tap the Shift key to lock uppercase letters.")
                    tipRow("globe", color: .green, title: "Apple Emoji Keyboard", detail: "Tap KeyMe's emoji button or the system 🌐 key below the keyboard.")
                }

                // Privacy & Local Data
                Section("Privacy & Local Data") {
                    settingToggleRow(icon: "brain.head.profile", color: .mint, title: "Learn Words Locally", isOn: $learnLocalWords) {
                        KeyMeSettings.shared.learnLocalWords = $0
                    }

                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        HStack {
                            iconBadge("trash.fill", color: .red)
                            Text("Clear Learned Words & Emojis")
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("KeyMe")
            .alert("Clear Local Data?", isPresented: $showResetAlert) {
                Button("Clear", role: .destructive) {
                    KeyMeSettings.shared.resetLearnedData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This permanently removes locally learned words and recent emoji history on this device.")
            }
        }
    }

    // MARK: - Subviews

    private func iconBadge(_ systemName: String, color: Color) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(color.gradient)
                .frame(width: 28, height: 28)
            Image(systemName: systemName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
        }
    }

    private func setupRow(step: String, color: Color, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.16))
                    .frame(width: 28, height: 28)
                Text(step)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func sampleButton(_ label: String, text: String) -> some View {
        Button {
            testText = text
        } label: {
            Text(label)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color(.tertiarySystemFill), in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func settingToggleRow(icon: String, color: Color, title: String, isOn: Binding<Bool>, onChange: @escaping (Bool) -> Void) -> some View {
        HStack {
            iconBadge(icon, color: color)
            Toggle(title, isOn: isOn)
                .onChange(of: isOn.wrappedValue) { _, newValue in
                    onChange(newValue)
                }
        }
    }

    private func settingPickerRow<Content: View>(icon: String, color: Color, title: String, @ViewBuilder content: () -> Content) -> some View {
        HStack {
            iconBadge(icon, color: color)
            Text(title)
            Spacer()
            content()
        }
    }

    private func tipRow(_ icon: String, color: Color, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            iconBadge(icon, color: color)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private func runAITest(_ action: KeyMeAIAction) {
        isRunningAI = true
        Task {
            let result = await KeyMeAIEngine.shared.transform(testText, action: action)
            await MainActor.run {
                aiOutput = result.text
                aiEngineBadge = result.engineLabel
                isRunningAI = false
            }
        }
    }
}

/// Live visual preview of KeyMe's Liquid Glass keyboard inside the companion app.
private struct MiniKeyboardPreview: View {
    let isDark: Bool
    let showNumberRow: Bool

    private var trayColor: Color { isDark ? Color(white: 0.14) : Color(red: 0.87, green: 0.89, blue: 0.92) }
    private var keyColor: Color { isDark ? Color(white: 1.0).opacity(0.24) : .white }
    private var specialColor: Color { isDark ? Color(white: 1.0).opacity(0.12) : Color(white: 0.72).opacity(0.55) }
    private var textColor: Color { isDark ? .white : Color(white: 0.08) }

    var body: some View {
        VStack(spacing: 5) {
            if showNumberRow {
                row(["1","2","3","4","5","6","7","8","9","0"], h: 17)
            }
            row(["q","w","e","r","t","y","u","i","o","p"], h: 21)
            row(["a","s","d","f","g","h","j","k","l"], h: 21)
                .padding(.horizontal, 12)
            HStack(spacing: 4) {
                specialPill("shift", w: 26, h: 21)
                row(["z","x","c","v","b","n","m"], h: 21)
                specialPill("delete.left", w: 26, h: 21)
            }
            HStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(specialColor)
                    .frame(width: 28, height: 21)
                    .overlay(Text("123").font(.system(size: 8, weight: .medium)).foregroundStyle(textColor))
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(keyColor)
                    .frame(height: 21)
                    .overlay(Text("space").font(.system(size: 8)).foregroundStyle(textColor.opacity(0.55)))
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(Color.blue)
                    .frame(width: 48, height: 21)
                    .overlay(Text("return").font(.system(size: 8, weight: .medium)).foregroundStyle(.white))
            }
        }
        .padding(8)
        .background(trayColor, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(isDark ? 0.16 : 0.65), lineWidth: 0.75)
        )
    }

    private func row(_ keys: [String], h: CGFloat) -> some View {
        HStack(spacing: 3.5) {
            ForEach(keys, id: \.self) { k in
                RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                    .fill(keyColor)
                    .frame(height: h)
                    .overlay(Text(k).font(.system(size: 10, weight: .regular)).foregroundStyle(textColor))
                    .shadow(color: .black.opacity(isDark ? 0.35 : 0.12), radius: 0.5, y: 0.8)
            }
        }
    }

    private func specialPill(_ symbol: String, w: CGFloat, h: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 4.5, style: .continuous)
            .fill(specialColor)
            .frame(width: w, height: h)
            .overlay(Image(systemName: symbol).font(.system(size: 9, weight: .medium)).foregroundStyle(textColor))
    }
}
