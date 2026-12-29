import SwiftUI
import AppKit

enum RelativeTimeFormatter {
    static func short(from date: Date, now: Date = Date()) -> String {
        let secs = max(0, Int(now.timeIntervalSince(date)))
        if secs < 60 { return "just now" }
        let mins = secs / 60
        if mins < 60 { return "\(mins)m ago" }
        let hours = mins / 60
        if hours < 24 { return "\(hours)h ago" }
        return "\(hours / 24)d ago"
    }
}

struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .hudWindow

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        if nsView.material != material {
            nsView.material = material
        }
    }
}

@MainActor
enum MenuBarIconLoader {
    private static var cache: [String: NSImage] = [:]

    static func load(named id: String) -> NSImage? {
        guard id != "sf-clipboard" else { return nil }
        if let cached = cache[id] {
            return cached
        }
        guard let url = Bundle.main.url(forResource: id, withExtension: "png", subdirectory: "MenuBarIcons")
                ?? Bundle.main.url(forResource: id, withExtension: "png"),
              let img = NSImage(contentsOf: url) else {
            return nil
        }
        cache[id] = img
        return img
    }
}

extension NSScreen {
    static func underMouse() -> NSScreen? {
        screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? main ?? screens.first
    }
}
