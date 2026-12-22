import SwiftUI

struct ContentView: View {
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
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            List {
                // Hero & Privacy Pledge
                Section {
                    HStack(spacing: 14) {
                        Image(systemName: "keyboard.badge.eye")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 58, height: 58)
                            .background(Color.accentColor.gradient, in: RoundedRectangle(cornerRadius: 14))

                        VStack(alignment: .leading, spacing: 4) {
                            Text("KeyMe")
                                .font(.title2.bold())
                            Text("100% Private • On-Device AI")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Label("Full Access NOT Required", systemImage: "lock.shield.fill")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.green)
                        }
                    }
                    .padding(.vertical, 4)

                    Text("KeyMe runs with zero network access, zero trackers, and zero cloud uploads. Your keystrokes, learned words, emojis, and AI rewrites never leave your iPhone.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                // Setup Guide
                Section("Enable KeyMe Keyboard") {
                    Label("Open Settings → General → Keyboard → Keyboards", systemImage: "1.circle.fill")
                    Label("Tap Add New Keyboard… and pick KeyMe", systemImage: "2.circle.fill")
                    Label("Leave \"Allow Full Access\" OFF for total privacy", systemImage: "3.circle.fill")
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Open iOS Settings", systemImage: "arrow.up.forward.app")
                    }
                }

                // Live Playground
                Section("Try KeyMe & On-Device AI") {
                    TextField("Tap here to test KeyMe keyboard…", text: $testText, axis: .vertical)
                        .lineLimit(2...5)
                        .textFieldStyle(.roundedBorder)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(KeyMeAIAction.allCases) { action in
                                Button {
                                    runAITest(action)
                                } label: {
                                    Text(action.title)
                                        .font(.subheadline.weight(.medium))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                        .background(Color.accentColor.opacity(0.14), in: Capsule())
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
                            Text("Running on device…")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } else if !aiOutput.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("AI Result")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(aiEngineBadge)
                                    .font(.caption2.weight(.semibold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.green.opacity(0.15), in: Capsule())
                                    .foregroundStyle(.green)
                            }
                            Text(aiOutput)
                                .font(.body)
                                .textSelection(.enabled)
                        }
                        .padding(.vertical, 4)
                    }
                }

                // Preferences
                Section("Keyboard Preferences") {
                    Picker("Theme", selection: $themeMode) {
                        ForEach(KeyMeThemeMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                    .onChange(of: themeMode) { _, newValue in
                        KeyMeSettings.shared.themeMode = newValue
                    }

                    Toggle("Number Row (1–0)", isOn: $showNumberRow)
                        .onChange(of: showNumberRow) { _, newValue in
                            KeyMeSettings.shared.showNumberRow = newValue
                        }

                    Toggle("Swipe / Glide Typing", isOn: $swipeTypingEnabled)
                        .onChange(of: swipeTypingEnabled) { _, newValue in
                            KeyMeSettings.shared.swipeTypingEnabled = newValue
                        }

                    Toggle("Predictive Suggestions", isOn: $suggestionsEnabled)
                        .onChange(of: suggestionsEnabled) { _, newValue in
                            KeyMeSettings.shared.suggestionsEnabled = newValue
                        }

                    Toggle("Auto-Capitalize", isOn: $autoCapitalize)
                        .onChange(of: autoCapitalize) { _, newValue in
                            KeyMeSettings.shared.autoCapitalize = newValue
                        }

                    Toggle("Double-Space Period", isOn: $doubleSpacePeriod)
                        .onChange(of: doubleSpacePeriod) { _, newValue in
                            KeyMeSettings.shared.doubleSpacePeriod = newValue
                        }

                    Toggle("Key Preview Popups", isOn: $keyPopupsEnabled)
                        .onChange(of: keyPopupsEnabled) { _, newValue in
                            KeyMeSettings.shared.keyPopupsEnabled = newValue
                        }

                    Toggle("Haptic Feedback", isOn: $hapticsEnabled)
                        .onChange(of: hapticsEnabled) { _, newValue in
                            KeyMeSettings.shared.hapticsEnabled = newValue
                        }
                }

                // AI & Siri
                Section("AI & Siri") {
                    Picker("AI Engine", selection: $aiProviderMode) {
                        ForEach(KeyMeAIProviderMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                    .onChange(of: aiProviderMode) { _, newValue in
                        KeyMeSettings.shared.aiProviderMode = newValue
                        aiEngineBadge = KeyMeAIEngine.shared.statusSummary
                    }

                    HStack {
                        Text("Apple Intelligence (Foundation Models)")
                        Spacer()
                        Text(KeyMeAIEngine.shared.isAppleIntelligenceAvailable ? "Ready" : "Local Fallback")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(KeyMeAIEngine.shared.isAppleIntelligenceAvailable ? .green : .secondary)
                    }

                    Label("Siri Shortcut: \"Rewrite text with KeyMe\"", systemImage: "waveform")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                // Local Data
                Section("Privacy & Local Data") {
                    Toggle("Learn Frequent Words Locally", isOn: $learnLocalWords)
                        .onChange(of: learnLocalWords) { _, newValue in
                            KeyMeSettings.shared.learnLocalWords = newValue
                        }

                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        Label("Clear Learned Words & Recent Emojis", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("KeyMe")
            .alert("Clear Local Data?", isPresented: $showResetAlert) {
                Button("Clear", role: .destructive) {
                    KeyMeSettings.shared.resetLearnedData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This permanently deletes your locally learned words and recent emoji history on this device.")
            }
        }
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
