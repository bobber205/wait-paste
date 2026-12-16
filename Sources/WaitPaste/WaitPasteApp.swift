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
    private var hotkeyManager: HotkeyManager?

    var currentVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1.0"
    }

    func checkForUpdates() async {
        updateStatus = "Checking…"
        do {
            let latest = try await UpdateChecker.fetchLatestRelease()
            if UpdateChecker.isNewer(latest.version, than: currentVersion) {
                availableUpdate = latest
                updateStatus = "Update \(latest.version) available"
            } else {
                availableUpdate = nil
                updateStatus = "Up to date (\(currentVersion))"
            }
        } catch {
            updateStatus = "No published updates yet"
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

        self.pasteStack.onPasteItem = { [weak self] item in
            guard let self else { return }
            self.pasteService.paste(
                item,
                plainTextOnly: false,
                into: NSWorkspace.shared.frontmostApplication,
                dismissShelf: {}
            )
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
        }
        self.monitor.onCapture = { [weak self] item in
            SoundPlayer.playConfiguredCopySound()
            if self?.shelfPanel.isVisible == true {
                self?.shelfViewModel.reload()
            }
            self?.pasteStack.enqueue(item)
        }

        self.monitor.start()
        self.hotkeyManager = HotkeyManager { [weak self] in
            self?.shelfPanel.toggle()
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
        img.isTemplate = true
        return img
    }

    var body: some Scene {
        MenuBarExtra {
            VStack(alignment: .leading, spacing: 8) {
                Text("WaitPaste").font(.headline)
                Button("Open Shelf (⇧⌘V)") {
                    controller.shelfPanel.toggle()
                }
                Button(controller.pasteStack.isActive ? "Close Paste Stack" : "Start Paste Stack") {
                    controller.pasteStack.toggleActive()
                }
                if let last = controller.monitor.lastCaptured {
                    Text("Last: \(last.kind.rawValue) (\(last.sourceAppName ?? "Unknown"))")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Divider()
                Button(controller.monitor.isPaused ? "Resume Monitoring" : "Pause Monitoring") {
                    controller.monitor.setPaused(!controller.monitor.isPaused)
                }
                Button("Preferences…") {
                    controller.preferences.show()
                }
                .keyboardShortcut(",", modifiers: .command)
                if let update = controller.availableUpdate {
                    Button("Download Update (\(update.version)) ↗") {
                        NSWorkspace.shared.open(update.dmgURL ?? update.htmlURL)
                    }
                } else {
                    Button("Check for Updates…") {
                        Task { await controller.checkForUpdates() }
                    }
                }
                if let status = controller.updateStatus {
                    Text(status).font(.caption2).foregroundStyle(.secondary)
                }
                Button("Quit") { NSApplication.shared.terminate(nil) }
                    .keyboardShortcut("q", modifiers: .command)
                Divider()
                Text(BuildInfo.displayString)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.tertiary)
            }
            .padding(12)
        } label: {
            if let img = menuBarNSImage {
                Image(nsImage: img)
            } else {
                Image(systemName: "doc.on.clipboard")
            }
        }
        .menuBarExtraStyle(.window)
    }
}
