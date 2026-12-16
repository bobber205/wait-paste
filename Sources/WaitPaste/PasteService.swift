import Foundation
import AppKit
import ApplicationServices
import WaitPasteCore

@MainActor
public final class PasteService {
    private let store: ClipboardStore
    private let monitor: ClipboardMonitor
    private let pasteboard: NSPasteboard

    public init(store: ClipboardStore, monitor: ClipboardMonitor, pasteboard: NSPasteboard = .general) {
        self.store = store
        self.monitor = monitor
        self.pasteboard = pasteboard
    }

    /// Writes `item` to the pasteboard, records the paste, reactivates `targetApp`, and simulates Cmd+V if Accessibility is granted.
    /// Returns `true` if simulated Cmd+V was sent, or `false` if left on the clipboard for manual Cmd+V.
    @discardableResult
    public func paste(
        _ item: ClipItem,
        plainTextOnly: Bool = false,
        into targetApp: NSRunningApplication?,
        dismissShelf: () -> Void
    ) -> Bool {
        monitor.suppressNextChange()
        pasteboard.clearContents()

        if plainTextOnly, let text = item.plainText {
            pasteboard.setString(text, forType: .string)
        } else if let blobHash = item.blobHash, let data = try? store.blobs.read(blobHash) {
            if let nsImage = NSImage(data: data) {
                pasteboard.writeObjects([nsImage])
            }
            if item.blobUTI == "public.png" {
                pasteboard.setData(data, forType: .png)
            } else {
                pasteboard.setData(data, forType: .tiff)
            }
            if let text = item.plainText {
                pasteboard.setString(text, forType: .string)
            }
        } else if item.kind == .file, let paths = item.plainText {
            let urls = paths.split(separator: "\n").map { URL(fileURLWithPath: String($0)) as NSURL }
            pasteboard.writeObjects(urls)
        } else if let text = item.plainText {
            if SlackRTFFormatter.isSlack(bundleID: targetApp?.bundleIdentifier) {
                let rtf = SlackRTFFormatter.makeRTF(from: text, kind: item.kind)
                pasteboard.setData(rtf, forType: .rtf)
            }
            pasteboard.setString(text, forType: .string)
        }

        try? store.recordPaste(id: item.id)
        dismissShelf()

        targetApp?.activate(options: [])

        guard AXIsProcessTrusted() else {
            let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
            AXIsProcessTrustedWithOptions(options)
            return false
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            Self.sendCommandV()
        }
        return true
    }

    private static func sendCommandV() {
        let source = CGEventSource(stateID: .combinedSessionState)
        let keyV: CGKeyCode = 9 // kVK_ANSI_V
        guard let down = CGEvent(keyboardEventSource: source, virtualKey: keyV, keyDown: true),
              let up = CGEvent(keyboardEventSource: source, virtualKey: keyV, keyDown: false) else {
            return
        }
        down.flags = .maskCommand
        up.flags = .maskCommand
        down.post(tap: .cghidEventTap)
        up.post(tap: .cghidEventTap)
    }
}
