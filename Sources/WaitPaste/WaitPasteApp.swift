import SwiftUI
import AppKit
import WaitPasteCore

@MainActor
final class AppController: ObservableObject {
    let store: ClipboardStore
    let monitor: ClipboardMonitor
    let pasteService: PasteService
    let shelfViewModel: ShelfViewModel
    let shelfPanel: ShelfPanelController
    let pasteStack: PasteStackController
    let preferences = PreferencesWindowController()
    private var hotkeyManager: HotkeyManager?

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

    var body: some Scene {
        MenuBarExtra("WaitPaste", systemImage: "doc.on.clipboard") {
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
                Button("Quit") { NSApplication.shared.terminate(nil) }
                    .keyboardShortcut("q", modifiers: .command)
            }
            .padding(12)
        }
        .menuBarExtraStyle(.window)
    }
}
