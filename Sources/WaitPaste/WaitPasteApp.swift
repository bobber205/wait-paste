import SwiftUI
import AppKit
import WaitPasteCore

enum BuildInfo {
    static var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1.0"
    }
    static var gitSHA: String {
        Bundle.main.infoDictionary?["WaitPasteGitSHA"] as? String ?? "dev"
    }
    static var buildDate: String {
        Bundle.main.infoDictionary?["WaitPasteBuildDate"] as? String ?? ""
    }
    static var displayString: String {
        buildDate.isEmpty ? "v\(version) · \(gitSHA)" : "v\(version) · \(gitSHA) · \(buildDate)"
    }
}

@MainActor
final class AppController: ObservableObject {
    let store: ClipboardStore
    let monitor: ClipboardMonitor
    let pasteService: PasteService
    let shelfViewModel: ShelfViewModel
    let shelfPanel: ShelfPanelController
    let pasteStack: PasteStackController
    let preferences = PreferencesWindowController()
    @Published var availableUpdate: ReleaseInfo?
    @Published var updateStatus: String?
    @Published var isCheckingForUpdates = false
    @Published var clipCount: Int = 0
    @Published var lastActivityAt: Date?
    @Published var lastActivityVerb: String = "copied"
    private var hotkeyManager: HotkeyManager?
    private var updateTimer: Timer?

    var menuStatusLine: String {
        let noun = clipCount == 1 ? "clip" : "clips"
        guard let lastActivityAt else {
            return "\(clipCount) \(noun) · Empty"
        }
        let secs = max(0, Int(Date().timeIntervalSince(lastActivityAt)))
        let rel: String
        if secs < 60 { rel = "just now" }
        else if secs < 3600 { rel = "\(secs / 60)m ago" }
        else if secs < 86400 { rel = "\(secs / 3600)h ago" }
        else { rel = "\(secs / 86400)d ago" }
        return "\(clipCount) \(noun) · Last \(lastActivityVerb) \(rel)"
    }

    func refreshStats() {
        clipCount = (try? store.itemCount()) ?? 0
        if lastActivityAt == nil {
            lastActivityAt = try? store.lastUpdatedAt()
        }
    }

    var currentVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1.0"
    }

    func checkForUpdates(allowAutoInstall: Bool = false) async {
        isCheckingForUpdates = true
        updateStatus = "Checking for updates…"
        defer { isCheckingForUpdates = false }
        do {
            let latest = try await UpdateChecker.fetchLatestRelease()
            if UpdateChecker.isNewer(latest.version, than: currentVersion) {
                availableUpdate = latest
                updateStatus = "Update \(latest.version) available"
                let autoEnabled = UserDefaults.standard.object(forKey: "autoInstallUpdates") as? Bool ?? true
                if allowAutoInstall && autoEnabled && Bundle.main.bundlePath.hasSuffix(".app"), let dmgURL = latest.dmgURL {
                    updateStatus = "Installing \(latest.version)…"
                    try? await AutoUpdater.downloadAndInstall(from: dmgURL)
                }
            } else {
                availableUpdate = nil
                updateStatus = "Up to date (\(currentVersion))"
            }
        } catch {
            updateStatus = "Update check failed"
        }
    }

    func installAvailableUpdate() async {
        guard let update = availableUpdate else { return }
        if let dmgURL = update.dmgURL {
            updateStatus = "Installing \(update.version)…"
            do {
                try await AutoUpdater.downloadAndInstall(from: dmgURL)
            } catch {
                NSWorkspace.shared.open(update.htmlURL)
            }
        } else {
            NSWorkspace.shared.open(update.htmlURL)
        }
    }

    init() {
        let store = (try? ClipboardStore()) ?? (try! ClipboardStore(directory: FileManager.default.temporaryDirectory.appendingPathComponent("WaitPasteFallback")))
        self.store = store
        self.monitor = ClipboardMonitor(store: store)
        self.pasteService = PasteService(store: store, monitor: monitor)
        self.shelfViewModel = ShelfViewModel(store: store)
        self.shelfPanel = ShelfPanelController(viewModel: shelfViewModel)
        self.pasteStack = PasteStackController()
        self.clipCount = (try? store.itemCount()) ?? 0
        self.lastActivityAt = try? store.lastUpdatedAt()

        self.pasteStack.onPasteItem = { [weak self] item in
            guard let self else { return }
            self.pasteService.paste(
                item,
                plainTextOnly: false,
                into: NSWorkspace.shared.frontmostApplication,
                dismissShelf: {}
            )
            self.lastActivityAt = Date()
            self.lastActivityVerb = "pasted"
        }

        self.shelfViewModel.onDismiss = { [weak self] in
            self?.shelfPanel.hide()
        }
        self.shelfViewModel.onTogglePasteStack = { [weak self] in
            guard let self else { return }
            self.pasteStack.toggleActive()
            self.shelfViewModel.isPasteStackActive = self.pasteStack.isActive
        }
        self.shelfViewModel.onOpenPreferences = { [weak self] in
            self?.shelfPanel.hide()
            self?.preferences.show()
        }
        self.shelfViewModel.onPaste = { [weak self] item, plainTextOnly in
            guard let self else { return }
            self.pasteService.paste(
                item,
                plainTextOnly: plainTextOnly,
                into: self.shelfPanel.previousApp,
                dismissShelf: { self.shelfPanel.hide() }
            )
            self.lastActivityAt = Date()
            self.lastActivityVerb = "pasted"
        }
        self.monitor.onCapture = { [weak self] item in
            SoundPlayer.playConfiguredCopySound()
            self?.lastActivityAt = Date()
            self?.lastActivityVerb = "copied"
            self?.refreshStats()
            if self?.shelfPanel.isVisible == true {
                self?.shelfViewModel.reload()
            }
            self?.pasteStack.enqueue(item)
        }

        self.monitor.start()
        self.hotkeyManager = HotkeyManager { [weak self] in
            self?.shelfPanel.toggle()
        }

        // Prune expired/overflow unpinned items on launch according to Preferences
        let retentionDays = UserDefaults.standard.object(forKey: "retentionDays") as? Int ?? 30
        let maxItems = UserDefaults.standard.object(forKey: "maxItems") as? Int ?? 1000
        try? store.prune(maxItems: maxItems, maxAgeDays: retentionDays)
        self.clipCount = (try? store.itemCount()) ?? 0

        // Check for updates shortly after launch, then once every hour
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(5))
            await self?.checkForUpdates(allowAutoInstall: true)
        }
        self.updateTimer = Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                await self?.checkForUpdates(allowAutoInstall: true)
            }
        }
    }
}

@main
struct WaitPasteApp: App {
    @StateObject private var controller = AppController()
    @AppStorage("menuBarIcon") private var menuBarIcon = "menubar-clipboard-spark"

    private var menuBarNSImage: NSImage? {
        guard menuBarIcon != "sf-clipboard",
              let url = Bundle.main.url(forResource: menuBarIcon, withExtension: "png", subdirectory: "MenuBarIcons")
                ?? Bundle.main.url(forResource: menuBarIcon, withExtension: "png"),
              let img = NSImage(contentsOf: url) else {
            return nil
        }
        img.size = NSSize(width: 18, height: 18)
        if controller.isCheckingForUpdates {
            let tinted = NSImage(size: img.size, flipped: false) { rect in
                img.draw(in: rect)
                NSColor(red: 0.30, green: 0.68, blue: 1.0, alpha: 1.0).set()
                rect.fill(using: .sourceAtop)
                return true
            }
            tinted.isTemplate = false
            return tinted
        }
        if controller.availableUpdate != nil {
            let tinted = NSImage(size: img.size, flipped: false) { rect in
                img.draw(in: rect)
                NSColor(red: 0.22, green: 0.92, blue: 0.68, alpha: 1.0).set()
                rect.fill(using: .sourceAtop)
                return true
            }
            tinted.isTemplate = false
            return tinted
        }
        img.isTemplate = true
        return img
    }

    var body: some Scene {
        MenuBarExtra {
            Text(controller.menuStatusLine)

            Divider()

            Button("Open Shelf") {
                controller.shelfPanel.toggle()
            }
            .keyboardShortcut("v", modifiers: [.command, .shift])

            Button(controller.pasteStack.isActive ? "Close Paste Stack" : "Start Paste Stack") {
                controller.pasteStack.toggleActive()
            }

            Divider()

            Button(controller.monitor.isPaused ? "Resume Monitoring" : "Pause Monitoring") {
                controller.monitor.setPaused(!controller.monitor.isPaused)
            }

            Button("Preferences…") {
                controller.preferences.show()
            }
            .keyboardShortcut(",", modifiers: .command)

            if controller.isCheckingForUpdates {
                Text(controller.updateStatus ?? "Checking for updates…")
            } else if let update = controller.availableUpdate {
                Button("Install Update (\(update.version)) & Relaunch") {
                    Task { await controller.installAvailableUpdate() }
                }
            } else {
                Button("Check for Updates…") {
                    Task { await controller.checkForUpdates(allowAutoInstall: true) }
                }
            }

            Divider()

            Text(BuildInfo.displayString)

            Button("Quit WaitPaste") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: .command)
        } label: {
            if let img = menuBarNSImage {
                Image(nsImage: img)
            } else {
                Image(systemName: "doc.on.clipboard")
            }
        }
        .menuBarExtraStyle(.menu)
    }
}
