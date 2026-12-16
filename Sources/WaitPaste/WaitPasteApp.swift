import SwiftUI
import WaitPasteCore

@main
struct WaitPasteApp: App {
    var body: some Scene {
        MenuBarExtra("WaitPaste", systemImage: "doc.on.clipboard") {
            VStack(alignment: .leading, spacing: 8) {
                Text("WaitPaste").font(.headline)
                Text("Core engine ready.").font(.caption).foregroundStyle(.secondary)
                Divider()
                Button("Quit") { NSApplication.shared.terminate(nil) }
                    .keyboardShortcut("q", modifiers: .command)
            }
            .padding(12)
        }
        .menuBarExtraStyle(.window)
    }
}
