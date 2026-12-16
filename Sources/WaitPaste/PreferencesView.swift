import SwiftUI
import AppKit
import ServiceManagement

public enum ShelfEdge: String, CaseIterable, Identifiable, Sendable {
    case bottom = "Bottom"
    case top = "Top"
    case left = "Left"
    case right = "Right"

    public var id: String { rawValue }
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
            loginError = "Move WaitPaste.app to /Applications to enable Launch at Login."
        }
    }
}

struct PreferencesView: View {
    @AppStorage("shelfEdge") private var shelfEdgeRaw = ShelfEdge.bottom.rawValue
    @AppStorage("compactMode") private var compactMode = false
    @AppStorage("copySound") private var copySound = "04-subtle-chime"
    @AppStorage("muteCopySound") private var muteCopySound = false
    @AppStorage("menuBarIcon") private var menuBarIcon = "menubar-clipboard-spark"
    @AppStorage("autoInstallUpdates") private var autoInstallUpdates = true
    @AppStorage("retentionDays") private var retentionDays = 30
    @AppStorage("maxItems") private var maxItems = 1000
    @AppStorage("ignoredApps") private var ignoredApps = ""
    @StateObject private var state = PreferencesState()

    private let menuBarIconOptions: [(id: String, label: String)] = [
        ("menubar-stacked-cards", "Stacked Cards"),
        ("menubar-clipboard-spark", "Clipboard Spark"),
        ("menubar-paste-layers", "Paste Layers"),
        ("sf-clipboard", "System Clipboard")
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

    var body: some View {
        Form {
            Section("Shelf Layout") {
                Picker("Dock edge", selection: $shelfEdgeRaw) {
                    ForEach(ShelfEdge.allCases) { edge in
                        Text(edge.rawValue).tag(edge.rawValue)
                    }
                }
                Toggle("Compact list mode", isOn: $compactMode)
                Picker("Menu bar icon", selection: $menuBarIcon) {
                    ForEach(menuBarIconOptions, id: \.id) { opt in
                        Text(opt.label).tag(opt.id)
                    }
                }
                Toggle("Mute copy sound", isOn: $muteCopySound)
                HStack {
                    Picker("Copy sound", selection: $copySound) {
                        ForEach(soundOptions, id: \.id) { opt in
                            Text(opt.label).tag(opt.id)
                        }
                    }
                    .disabled(muteCopySound)
                    Button("Preview") {
                        SoundPlayer.play(named: copySound)
                    }
                    .disabled(muteCopySound || copySound == "none")
                }
            }

            Section("History & Privacy") {
                Stepper("Keep history: \(retentionDays) days", value: $retentionDays, in: 1...365)
                Stepper("Max unpinned items: \(maxItems)", value: $maxItems, in: 100...5000, step: 100)
                TextField("Extra ignored bundle IDs (comma-separated)", text: $ignoredApps)
                    .textFieldStyle(.roundedBorder)
            }

            Section("General") {
                Toggle("Launch at login", isOn: Binding(
                    get: { state.launchAtLogin },
                    set: { state.setLaunchAtLogin($0) }
                ))
                Toggle("Automatically install updates", isOn: $autoInstallUpdates)
                Button("Open Accessibility Settings…") {
                    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                        NSWorkspace.shared.open(url)
                    }
                }
                if let err = state.loginError {
                    Text(err).font(.caption).foregroundStyle(.orange)
                }
                Text("Global Hotkey: ⇧⌘V")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack {
                    Text(BuildInfo.displayString)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Copy") {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(BuildInfo.displayString, forType: .string)
                    }
                    .controlSize(.small)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 440, height: 340)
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
                    contentRect: NSRect(x: 0, y: 0, width: 460, height: 400),
                    styleMask: [.titled, .closable, .utilityWindow],
                    backing: .buffered,
                    defer: false
                )
                p.title = "WaitPaste Preferences"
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
