import SwiftUI
import AppKit
import WaitPasteCore

@MainActor
final class AppController: ObservableObject {
    let store: ClipboardStore
    let monitor: ClipboardMonitor
    private var hotkeyManager: HotkeyManager?
    @Published var hotkeyTriggerCount = 0

    init() {
        let store = (try? ClipboardStore()) ?? (try! ClipboardStore(directory: FileManager.default.temporaryDirectory.appendingPathComponent("WaitPasteFallback")))
        self.store = store
        self.monitor = ClipboardMonitor(store: store)
        self.monitor.start()
        self.hotkeyManager = HotkeyManager { [weak self] in
            self?.hotkeyTriggerCount += 1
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
                Text("Monitoring clipboard · ⇧⌘V ready")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let last = controller.monitor.lastCaptured {
                    Text("Last: \(last.kind.rawValue) (\(last.sourceAppName ?? "Unknown"))")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Divider()
                Button(controller.monitor.isPaused ? "Resume Monitoring" : "Pause Monitoring") {
                    controller.monitor.setPaused(!controller.monitor.isPaused)
                }
                Button("Quit") { NSApplication.shared.terminate(nil) }
                    .keyboardShortcut("q", modifiers: .command)
            }
            .padding(12)
        }
        .menuBarExtraStyle(.window)
    }
}
