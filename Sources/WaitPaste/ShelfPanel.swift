import Foundation
import AppKit
import SwiftUI

@MainActor
public final class ShelfPanelController {
    private let viewModel: ShelfViewModel
    private var panel: KeyablePanel?
    private var globalClickMonitor: Any?
    private var globalMouseUpMonitor: Any?
    private var localMouseUpMonitor: Any?
    private var localKeyMonitor: Any?
    private var localScrollMonitor: Any?
    private weak var cachedHorizontalScrollView: NSScrollView?
    public private(set) var previousApp: NSRunningApplication?

    private var currentShelfEdge: ShelfEdge {
        let raw = UserDefaults.standard.string(forKey: "shelfEdge") ?? ShelfEdge.bottom.rawValue
        return ShelfEdge(rawValue: raw) ?? .bottom
    }

    public var isVisible: Bool {
        panel?.isVisible ?? false
    }

    public init(viewModel: ShelfViewModel) {
        self.viewModel = viewModel
        self.viewModel.onBeginDrag = { [weak self] in
            self?.panel?.ignoresMouseEvents = true
            self?.installDragEndMonitors()
        }
        self.viewModel.onEndDrag = { [weak self] in
            self?.panel?.ignoresMouseEvents = false
            self?.removeDragEndMonitors()
        }
    }

    private func installDragEndMonitors() {
        removeDragEndMonitors()
        let finish: () -> Void = { [weak self] in
            Task { @MainActor [weak self] in
                self?.removeDragEndMonitors()
                self?.viewModel.endDrag()
            }
        }
        globalMouseUpMonitor = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseUp) { _ in
            finish()
        }
        localMouseUpMonitor = NSEvent.addLocalMonitorForEvents(matching: .leftMouseUp) { event in
            finish()
            return event
        }
    }

    private func removeDragEndMonitors() {
        if let globalMouseUpMonitor {
            NSEvent.removeMonitor(globalMouseUpMonitor)
            self.globalMouseUpMonitor = nil
        }
        if let localMouseUpMonitor {
            NSEvent.removeMonitor(localMouseUpMonitor)
            self.localMouseUpMonitor = nil
        }
    }

    public func toggle() {
        if isVisible {
            hide()
        } else {
            show()
        }
    }

    private func computeFrame() -> NSRect {
        let screen = NSScreen.underMouse()
        let visibleFrame = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1200, height: 800)
        let edge = currentShelfEdge
        let margin: CGFloat = 14
        let shelfThickness: CGFloat = 326
        let sideWidth: CGFloat = 350
        switch edge {
        case .bottom:
            return NSRect(x: visibleFrame.minX + margin, y: visibleFrame.minY + margin, width: visibleFrame.width - margin * 2, height: shelfThickness)
        case .top:
            return NSRect(x: visibleFrame.minX + margin, y: visibleFrame.maxY - shelfThickness - margin, width: visibleFrame.width - margin * 2, height: shelfThickness)
        case .left:
            return NSRect(x: visibleFrame.minX + margin, y: visibleFrame.minY + margin, width: sideWidth, height: visibleFrame.height - margin * 2)
        case .right:
            return NSRect(x: visibleFrame.maxX - sideWidth - margin, y: visibleFrame.minY + margin, width: sideWidth, height: visibleFrame.height - margin * 2)
        }
    }

    private func ensurePanel(frame: NSRect) -> KeyablePanel {
        if let panel { return panel }
        let p = KeyablePanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        p.isFloatingPanel = true
        p.level = .floating
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = true
        let hosting = NSHostingView(rootView: ShelfView(viewModel: viewModel))
        hosting.sizingOptions = []
        hosting.frame = NSRect(origin: .zero, size: frame.size)
        hosting.autoresizingMask = [.width, .height]
        p.contentView = hosting
        self.panel = p
        return p
    }

    /// Pre-creates the panel and SwiftUI hosting hierarchy offscreen so the first ⇧⌘V is instant.
    public func prewarm() {
        _ = ensurePanel(frame: computeFrame())
    }

    public func show() {
        previousApp = NSWorkspace.shared.frontmostApplication
        viewModel.prepareForShow()

        let frame = computeFrame()
        let p = ensurePanel(frame: frame)
        p.ignoresMouseEvents = false

        if p.frame != frame {
            p.setFrame(frame, display: true)
            cachedHorizontalScrollView = nil
        }
        p.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        installMonitors()
    }

    public func hide() {
        removeMonitors()
        removeDragEndMonitors()
        panel?.ignoresMouseEvents = false
        viewModel.endDrag()
        viewModel.recordHide()
        panel?.orderOut(nil)
    }

    private func installMonitors() {
        removeMonitors()
        globalClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.hide()
            }
        }
        localKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, self.isVisible else { return event }
            return self.handleKeyDown(event) ? nil : event
        }
        localScrollMonitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
            guard let self, self.isVisible else { return event }
            return self.handleScrollWheel(event) ? nil : event
        }
    }

    private func removeMonitors() {
        if let globalClickMonitor {
            NSEvent.removeMonitor(globalClickMonitor)
            self.globalClickMonitor = nil
        }
        if let localKeyMonitor {
            NSEvent.removeMonitor(localKeyMonitor)
            self.localKeyMonitor = nil
        }
        if let localScrollMonitor {
            NSEvent.removeMonitor(localScrollMonitor)
            self.localScrollMonitor = nil
        }
    }

    private func handleScrollWheel(_ event: NSEvent) -> Bool {
        let edge = currentShelfEdge
        guard edge == .bottom || edge == .top else { return false }

        let dy = event.scrollingDeltaY
        let dx = event.scrollingDeltaX
        guard abs(dy) > abs(dx), dy != 0 else { return false }

        let scrollView: NSScrollView
        if let cached = cachedHorizontalScrollView,
           cached.window != nil,
           let doc = cached.documentView,
           doc.bounds.width > cached.contentView.bounds.width {
            scrollView = cached
        } else if let root = panel?.contentView,
                  let found = Self.findHorizontalScrollView(in: root) {
            cachedHorizontalScrollView = found
            scrollView = found
        } else {
            return false
        }
        guard let docView = scrollView.documentView else { return false }

        let clipView = scrollView.contentView
        let step: CGFloat = event.hasPreciseScrollingDeltas ? dy * 1.4 : dy * 28.0
        let maxX = max(0, docView.bounds.width - clipView.bounds.width)
        let targetX = max(0, min(maxX, clipView.bounds.origin.x - step))
        clipView.scroll(to: NSPoint(x: targetX, y: clipView.bounds.origin.y))
        scrollView.reflectScrolledClipView(clipView)
        return true
    }

    private static func findHorizontalScrollView(in view: NSView) -> NSScrollView? {
        if let sv = view as? NSScrollView, let doc = sv.documentView, doc.bounds.width > sv.contentView.bounds.width {
            return sv
        }
        for sub in view.subviews {
            if let found = findHorizontalScrollView(in: sub) {
                return found
            }
        }
        return nil
    }

    private func handleKeyDown(_ event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        switch event.keyCode {
        case 53: // Esc
            viewModel.handleEscape()
            return true
        case 123, 126: // Left / Up arrow
            viewModel.moveSelection(by: -1)
            return true
        case 124, 125: // Right / Down arrow
            viewModel.moveSelection(by: 1)
            return true
        case 36, 76: // Return / Enter
            if flags.contains(.option) {
                viewModel.pasteSelected(transform: .trimWhitespace)
            } else {
                viewModel.pasteSelected(plainTextOnly: flags.contains(.shift))
            }
            return true
        case 38 where flags.contains(.command): // Cmd + J -> Jump to Context
            viewModel.jumpToContext()
            return true
        case 48: // Tab / Shift+Tab -> cycle All / Code / Text / Screenshots
            viewModel.cyclePrimaryKind(reverse: flags.contains(.shift))
            return true
        case 14 where flags.contains(.command): // Cmd + E -> inline edit
            viewModel.openQuickLook(editing: true)
            return true
        case 49 where flags.isEmpty && !(panel?.firstResponder is NSTextView) && viewModel.searchQuery.isEmpty: // Spacebar -> Quick Look
            viewModel.openQuickLook(editing: false)
            return true
        case 35 where flags.contains(.command): // Cmd + P -> toggle pin
            viewModel.togglePinSelected()
            return true
        case 33 where flags.contains(.command): // Cmd + [ -> previous pinboard
            viewModel.switchPinboard(delta: -1)
            return true
        case 30 where flags.contains(.command): // Cmd + ] -> next pinboard
            viewModel.switchPinboard(delta: 1)
            return true
        case 51 where flags.contains(.command): // Cmd + Delete
            viewModel.deleteSelected()
            return true
        default:
            break
        }

        // Ctrl+1 .. Ctrl+4 -> jump to All, Code, Text, Screenshots
        if flags.contains(.control), let chars = event.charactersIgnoringModifiers, let digit = Int(chars), (1...4).contains(digit) {
            viewModel.selectPrimaryKind(at: digit - 1)
            return true
        }

        // Cmd+1 .. Cmd+9 instant paste
        if flags.contains(.command), let chars = event.charactersIgnoringModifiers, let digit = Int(chars), (1...9).contains(digit) {
            viewModel.pasteAt(digit - 1, plainTextOnly: flags.contains(.shift))
            return true
        }

        // Auto type-to-search when the search TextField isn't already focused
        if !(panel?.firstResponder is NSTextView),
           flags.intersection([.command, .control, .option]).isEmpty {
            if event.keyCode == 51 { // Backspace
                if !viewModel.searchQuery.isEmpty {
                    viewModel.searchQuery.removeLast()
                    return true
                }
            } else if let chars = event.characters, !chars.isEmpty,
                      chars.unicodeScalars.allSatisfy({ $0.value >= 0x20 && $0.value != 0x7F && !($0.value >= 0xF700 && $0.value <= 0xF8FF) }) {
                viewModel.searchQuery.append(chars)
                return true
            }
        }

        return false
    }
}

private final class KeyablePanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}
