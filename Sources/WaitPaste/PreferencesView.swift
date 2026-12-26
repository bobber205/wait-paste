import SwiftUI
import AppKit
import ServiceManagement

public enum ShelfEdge: String, CaseIterable, Identifiable, Sendable {
    case left = "Left"
    case top = "Top"
    case bottom = "Bottom"
    case right = "Right"

    public var id: String { rawValue }
}

private enum PrefsTab: String, CaseIterable, Identifiable {
    case general = "General"
    case appearance = "Appearance"
    case shortcuts = "Shortcuts"
    case privacy = "Privacy"
    case updates = "Updates"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .general: return "gearshape.fill"
        case .appearance: return "paintbrush.fill"
        case .shortcuts: return "command"
        case .privacy: return "hand.raised.fill"
        case .updates: return "arrow.triangle.2.circlepath"
        }
    }

    var subtitle: String {
        switch self {
        case .general: return "Startup, system permissions, and build info."
        case .appearance: return "Customize how PasteDeck looks, behaves, and sounds across your Mac."
        case .shortcuts: return "Keyboard shortcuts for opening, filtering, and pasting."
        case .privacy: return "Local-first storage, retention limits, and ignored apps."
        case .updates: return "Version details and update preferences."
        }
    }

    var keywords: [String] {
        switch self {
        case .general: return ["login", "startup", "accessibility", "version", "build"]
        case .appearance: return ["screen", "position", "edge", "bottom", "top", "left", "right", "icon", "menu bar", "compact", "sound", "mute", "audio"]
        case .shortcuts: return ["hotkey", "key", "keyboard", "command", "shift", "paste", "quick look", "pinboard"]
        case .privacy: return ["history", "retention", "days", "max", "items", "ignore", "password", "1password", "bitwarden", "local", "data"]
        case .updates: return ["update", "auto", "install", "version", "release"]
        }
    }
}

@MainActor
final class PreferencesState: ObservableObject {
    @Published var launchAtLogin = SMAppService.mainApp.status == .enabled
    @Published var loginError: String?

    func setLaunchAtLogin(_ enabled: Bool) {
        loginError = nil
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            launchAtLogin = SMAppService.mainApp.status == .enabled
        } catch {
            launchAtLogin = SMAppService.mainApp.status == .enabled
            loginError = "Move PasteDeck.app to /Applications to enable Launch at Login."
        }
    }
}

private struct PrefsCard<Content: View>: View {
    let title: String
    let subtitle: String?
    @ViewBuilder let content: Content

    init(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 11.5))
                        .foregroundStyle(.white.opacity(0.55))
                }
            }
            content
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
        )
    }
}

private struct PrefsVisualBackdrop: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .sidebar
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

struct PreferencesView: View {
    @State private var selectedTab: PrefsTab = .appearance
    @State private var sidebarSearch = ""

    @AppStorage("shelfEdge") private var shelfEdgeRaw = ShelfEdge.bottom.rawValue
    @AppStorage("compactMode") private var compactMode = false
    @AppStorage("movePastedToFront") private var movePastedToFront = false
    @AppStorage("copySound") private var copySound = "04-subtle-chime"
    @AppStorage("muteCopySound") private var muteCopySound = false
    @AppStorage("menuBarIcon") private var menuBarIcon = "menubar-glass-stack"
    @AppStorage("autoInstallUpdates") private var autoInstallUpdates = true
    @AppStorage("retentionDays") private var retentionDays = 30
    @AppStorage("maxItems") private var maxItems = 1000
    @AppStorage("ignoredApps") private var ignoredApps = ""
    @StateObject private var state = PreferencesState()

    private var filteredTabs: [PrefsTab] {
        let q = sidebarSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return PrefsTab.allCases }
        return PrefsTab.allCases.filter { tab in
            tab.rawValue.lowercased().contains(q) || tab.keywords.contains(where: { $0.contains(q) })
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
                .frame(width: 204)
            Rectangle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 1)
            detailPane
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: 720, height: 520)
        .background(
            ZStack {
                PrefsVisualBackdrop()
                Color(red: 0.11, green: 0.13, blue: 0.16).opacity(0.90)
            }
        )
        .preferredColorScheme(.dark)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 30, height: 30)
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                VStack(alignment: .leading, spacing: 0) {
                    Text("PasteDeck")
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Settings")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.5))
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 16)

            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.45))
                TextField("Search", text: $sidebarSearch)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Color.white.opacity(0.08), lineWidth: 1))
            .padding(.horizontal, 12)

            VStack(spacing: 3) {
                ForEach(filteredTabs) { tab in
                    let isSelected = tab == selectedTab
                    Button {
                        selectedTab = tab
                    } label: {
                        HStack(spacing: 9) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 12.5, weight: .semibold))
                                .frame(width: 22, height: 22)
                                .background(
                                    isSelected ? Color.white.opacity(0.20) : Color.white.opacity(0.08),
                                    in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                                )
                                .foregroundStyle(.white)
                            Text(tab.rawValue)
                                .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                                .foregroundStyle(isSelected ? .white : .white.opacity(0.82))
                            Spacer()
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(
                            isSelected ? Color(red: 0.23, green: 0.51, blue: 0.96) : Color.clear,
                            in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 4)

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "info.circle")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.45))
                Text("v\(BuildInfo.version)")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.5))
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 14)
        }
        .background(Color.black.opacity(0.16))
    }

    private var detailPane: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(selectedTab.rawValue)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                    Text(selectedTab.subtitle)
                        .font(.system(size: 12.5))
                        .foregroundStyle(.white.opacity(0.58))
                }
                .padding(.bottom, 2)

                tabContent
            }
            .padding(22)
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case .appearance:
            appearanceTab
        case .general:
            generalTab
        case .shortcuts:
            shortcutsTab
        case .privacy:
            privacyTab
        case .updates:
            updatesTab
        }
    }

    private var appearanceTab: some View {
        VStack(spacing: 12) {
            PrefsCard("Screen Position", subtitle: "Choose where the PasteDeck shelf appears on your screen") {
                HStack(spacing: 10) {
                    ForEach(ShelfEdge.allCases) { edge in
                        ScreenEdgeCard(edge: edge, isSelected: shelfEdgeRaw == edge.rawValue) {
                            shelfEdgeRaw = edge.rawValue
                        }
                    }
                }
            }

            PrefsCard("Menu Bar Icon", subtitle: "Select your preferred icon for the macOS menu bar") {
                HStack(spacing: 10) {
                    ForEach(menuBarIconOptions, id: \.id) { opt in
                        MenuBarIconCard(
                            id: opt.id,
                            label: opt.label,
                            isSelected: menuBarIcon == opt.id
                        ) {
                            menuBarIcon = opt.id
                        }
                    }
                }
            }

            PrefsCard("Display & Layout") {
                Toggle(isOn: $compactMode) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Compact List Mode")
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(.white)
                        Text("Show more clipboard items with reduced padding and smaller typography")
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
                .toggleStyle(.switch)

                Divider().opacity(0.35)

                Toggle(isOn: $movePastedToFront) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Move pasted item to front")
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(.white)
                        Text("When off, pasted cards stay in their original copied position")
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
                .toggleStyle(.switch)
            }

            PrefsCard("Sounds & Feedback") {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Copy Sound")
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(.white)
                        Text("Play a subtle audio tone when content is copied")
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    Spacer()
                    Picker("", selection: $copySound) {
                        ForEach(soundOptions, id: \.id) { opt in
                            Text(opt.label).tag(opt.id)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 140)
                    .disabled(muteCopySound)

                    Button {
                        SoundPlayer.play(named: copySound)
                    } label: {
                        Image(systemName: "play.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 26, height: 26)
                            .background(Color(red: 0.23, green: 0.51, blue: 0.96), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(muteCopySound || copySound == "none")
                    .opacity(muteCopySound || copySound == "none" ? 0.45 : 1)

                    Divider().frame(height: 22)

                    Toggle("Mute", isOn: $muteCopySound)
                        .toggleStyle(.switch)
                        .font(.system(size: 12, weight: .medium))
                }
            }
        }
    }

    private var generalTab: some View {
        VStack(spacing: 12) {
            PrefsCard("Startup", subtitle: "Launch PasteDeck automatically when you log in") {
                Toggle("Launch at Login", isOn: Binding(
                    get: { state.launchAtLogin },
                    set: { state.setLaunchAtLogin($0) }
                ))
                .toggleStyle(.switch)
                if let err = state.loginError {
                    Text(err).font(.caption).foregroundStyle(.orange)
                }
            }

            PrefsCard("Direct Paste (Optional)", subtitle: "Allow PasteDeck to press ⌘V automatically after picking a card. Without this permission, PasteDeck copies to your clipboard and closes.") {
                Button("Open Accessibility Settings…") {
                    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                        NSWorkspace.shared.open(url)
                    }
                }
            }

            PrefsCard("Build Info") {
                HStack {
                    Text(BuildInfo.displayString)
                        .font(.system(size: 11.5, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.75))
                    Spacer()
                    Button("Copy") {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(BuildInfo.displayString, forType: .string)
                    }
                    .controlSize(.small)
                }
            }
        }
    }

    private var shortcutsTab: some View {
        PrefsCard("Keyboard Shortcuts", subtitle: "Use PasteDeck without lifting your hands from the keyboard") {
            VStack(spacing: 8) {
                shortcutRow("⇧ ⌘ V", "Open / close PasteDeck shelf")
                shortcutRow("←  /  →", "Navigate cards")
                shortcutRow("Return", "Paste selected card")
                shortcutRow("⇧ Return / ⇧ 2×Click", "Paste as plain text")
                shortcutRow("⌥ Return", "Transform & paste")
                shortcutRow("⌘ 1 – ⌘ 9", "Instant-paste visible card #1–#9")
                shortcutRow("Space", "Quick Look preview (when search is empty)")
                shortcutRow("⌘ E", "Inline edit text")
                shortcutRow("⌘ P", "Pin / unpin to Pinboard")
                shortcutRow("⌃ 1 – ⌃ 4", "Filter: All / Code / Text / Screenshots")
                shortcutRow("⌘ J", "Jump to chronological context")
                shortcutRow("Esc", "Clear search, then close shelf")
            }
        }
    }

    private func shortcutRow(_ keys: String, _ desc: String) -> some View {
        HStack {
            Text(desc)
                .font(.system(size: 12.5))
                .foregroundStyle(.white.opacity(0.85))
            Spacer()
            Text(keys)
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Color.white.opacity(0.12), lineWidth: 1))
        }
    }

    private var privacyTab: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(Color(red: 0.06, green: 0.73, blue: 0.51))
                VStack(alignment: .leading, spacing: 1) {
                    Text("Data Not Collected · 100% Local")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(Color(red: 0.43, green: 0.91, blue: 0.72))
                    Text("Stored locally in SQLite + FTS5. Password managers and concealed items are ignored automatically.")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.6))
                }
                Spacer()
            }
            .padding(12)
            .background(Color(red: 0.06, green: 0.73, blue: 0.51).opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color(red: 0.06, green: 0.73, blue: 0.51).opacity(0.32), lineWidth: 1))

            PrefsCard("History Retention", subtitle: "Pinned items are never pruned") {
                Stepper("Keep history: \(retentionDays) days", value: $retentionDays, in: 1...365)
                Stepper("Max unpinned items: \(maxItems)", value: $maxItems, in: 100...5000, step: 100)
            }

            PrefsCard("Ignored Applications", subtitle: "Extra bundle IDs (comma-separated) excluded from capture") {
                TextField("e.g. com.example.vault, com.foo.bar", text: $ignoredApps)
                    .textFieldStyle(.roundedBorder)
            }
        }
    }

    private var updatesTab: some View {
        VStack(spacing: 12) {
            PrefsCard("Software Updates", subtitle: "Current version: \(BuildInfo.displayString)") {
                Toggle("Automatically check and install updates", isOn: $autoInstallUpdates)
                    .toggleStyle(.switch)
            }
        }
    }

    private let menuBarIconOptions: [(id: String, label: String)] = [
        ("menubar-glass-stack", "Glass Stack"),
        ("menubar-stacked-cards", "Stacked"),
        ("menubar-clipboard-spark", "Spark"),
        ("sf-clipboard", "System")
    ]

    private let soundOptions: [(id: String, label: String)] = [
        ("none", "None (Muted)"),
        ("01-soft-pop", "Soft Pop"),
        ("02-glass-tick", "Glass Tick"),
        ("03-water-drop", "Water Drop"),
        ("04-subtle-chime", "Subtle Chime"),
        ("05-mech-click", "Mech Click"),
        ("06-air-whoosh", "Air Whoosh")
    ]
}

private struct ScreenEdgeCard: View {
    let edge: ShelfEdge
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.16, green: 0.18, blue: 0.22), Color(red: 0.09, green: 0.10, blue: 0.13)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: 54)
                        .overlay(edgeHighlight)
                        .overlay(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
                        )

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(.white, Color(red: 0.23, green: 0.51, blue: 0.96))
                            .offset(x: 4, y: -4)
                    }
                }
                Text(edge.rawValue)
                    .font(.system(size: 11.5, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? .white : .white.opacity(0.7))
            }
            .padding(8)
            .frame(maxWidth: .infinity)
            .background(
                isSelected ? Color(red: 0.23, green: 0.51, blue: 0.96).opacity(0.24) : Color.white.opacity(0.03),
                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(isSelected ? Color(red: 0.38, green: 0.65, blue: 0.98) : Color.white.opacity(0.08), lineWidth: isSelected ? 1.5 : 1)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var edgeHighlight: some View {
        let bar = RoundedRectangle(cornerRadius: 2).fill(isSelected ? Color(red: 0.38, green: 0.65, blue: 0.98) : Color.white.opacity(0.35))
        switch edge {
        case .bottom:
            VStack { Spacer(); bar.frame(height: 7).padding(4) }
        case .top:
            VStack { bar.frame(height: 7).padding(4); Spacer() }
        case .left:
            HStack { bar.frame(width: 10).padding(4); Spacer() }
        case .right:
            HStack { Spacer(); bar.frame(width: 10).padding(4) }
        }
    }
}

private struct MenuBarIconCard: View {
    let id: String
    let label: String
    let isSelected: Bool
    let action: () -> Void

    private var previewImage: NSImage? {
        guard id != "sf-clipboard",
              let url = Bundle.main.url(forResource: id, withExtension: "png", subdirectory: "MenuBarIcons")
                ?? Bundle.main.url(forResource: id, withExtension: "png"),
              let img = NSImage(contentsOf: url) else {
            return nil
        }
        img.isTemplate = true
        return img
    }

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 5) {
                    if let img = previewImage {
                        Image(nsImage: img)
                            .resizable()
                            .renderingMode(.template)
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 22, height: 22)
                            .foregroundStyle(.white)
                    } else {
                        Image(systemName: "doc.on.clipboard")
                            .font(.system(size: 18))
                            .foregroundStyle(.white)
                    }
                    Text(label)
                        .font(.system(size: 10.5, weight: isSelected ? .semibold : .medium))
                        .foregroundStyle(isSelected ? .white : .white.opacity(0.62))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    isSelected ? Color(red: 0.23, green: 0.51, blue: 0.96).opacity(0.24) : Color.white.opacity(0.03),
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(isSelected ? Color(red: 0.38, green: 0.65, blue: 0.98) : Color.white.opacity(0.08), lineWidth: isSelected ? 1.5 : 1)
                )

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(.white, Color(red: 0.23, green: 0.51, blue: 0.96))
                        .padding(6)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

@MainActor
public final class PreferencesWindowController {
    private var panel: NSPanel?

    public func show() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            if self.panel == nil {
                let p = NSPanel(
                    contentRect: NSRect(x: 0, y: 0, width: 720, height: 520),
                    styleMask: [.titled, .closable, .fullSizeContentView],
                    backing: .buffered,
                    defer: false
                )
                p.title = "PasteDeck Settings"
                p.titleVisibility = .hidden
                p.titlebarAppearsTransparent = true
                p.isReleasedWhenClosed = false
                p.isFloatingPanel = true
                p.level = .floating
                p.hidesOnDeactivate = false
                p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
                p.contentView = NSHostingView(rootView: PreferencesView())
                self.panel = p
            }

            if let p = self.panel {
                let screen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main ?? NSScreen.screens.first
                if let vf = screen?.visibleFrame {
                    let origin = NSPoint(
                        x: vf.midX - p.frame.width / 2,
                        y: vf.midY - p.frame.height / 2
                    )
                    p.setFrameOrigin(origin)
                }
                NSApp.activate(ignoringOtherApps: true)
                p.makeKeyAndOrderFront(nil)
                p.orderFrontRegardless()
            }
        }
    }
}
