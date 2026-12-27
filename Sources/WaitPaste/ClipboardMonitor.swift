import Foundation
import AppKit
import Combine
import WaitPasteCore

@MainActor
public final class ClipboardMonitor: ObservableObject {
    @Published public private(set) var isPaused = false
    @Published public private(set) var lastCaptured: ClipItem?

    private let store: ClipboardStore
    private let privacyFilter: PrivacyFilter
    private let pasteboard: NSPasteboard
    private var lastChangeCount: Int
    private var suppressCount = 0
    private var timer: Timer?
    private var cachedIgnoredAppsRaw: String?
    private var cachedIgnoredApps: Set<String> = []
    public var onCapture: ((ClipItem) -> Void)?

    public init(
        store: ClipboardStore,
        privacyFilter: PrivacyFilter = PrivacyFilter(),
        pasteboard: NSPasteboard = .general
    ) {
        self.store = store
        self.privacyFilter = privacyFilter
        self.pasteboard = pasteboard
        self.lastChangeCount = pasteboard.changeCount
    }

    public func start(interval: TimeInterval = 0.25) {
        stop()
        lastChangeCount = pasteboard.changeCount
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.poll()
            }
        }
    }

    public func stop() {
        timer?.invalidate()
        timer = nil
    }

    public func setPaused(_ paused: Bool) {
        isPaused = paused
        if !paused {
            lastChangeCount = pasteboard.changeCount
        }
    }

    /// Call before PasteDeck writes to the pasteboard itself so it skips recording its own paste.
    public func suppressNextChange() {
        suppressCount += 1
    }

    public func poll() {
        let current = pasteboard.changeCount
        guard current != lastChangeCount else { return }
        lastChangeCount = current

        if suppressCount > 0 {
            suppressCount -= 1
            return
        }
        guard !isPaused else { return }

        captureCurrentPasteboard()
    }

    private func captureCurrentPasteboard() {
        let types = Set((pasteboard.types ?? []).map(\.rawValue))
        guard !types.isEmpty else { return }

        let frontApp = NSWorkspace.shared.frontmostApplication
        let bundleID = frontApp?.bundleIdentifier
        let appName = frontApp?.localizedName

        let rawIgnored = UserDefaults.standard.string(forKey: "ignoredApps") ?? ""
        if rawIgnored != cachedIgnoredAppsRaw {
            cachedIgnoredAppsRaw = rawIgnored
            cachedIgnoredApps = Set(
                rawIgnored
                    .split(separator: ",")
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
            )
        }
        if let bundleID, cachedIgnoredApps.contains(bundleID) {
            return
        }
        if privacyFilter.shouldIgnore(pasteboardTypes: types, sourceAppBundleID: bundleID) {
            return
        }

        let fileURLs: [URL] = (pasteboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL]) ?? []

        var blobData: Data?
        var blobUTI: String?
        var pixelWidth: Int?
        var pixelHeight: Int?
        var hasImage = false

        if let png = pasteboard.data(forType: .png) {
            hasImage = true
            blobData = png
            blobUTI = "public.png"
        } else if let tiff = pasteboard.data(forType: .tiff),
                  let rep = NSBitmapImageRep(data: tiff),
                  let png = rep.representation(using: .png, properties: [:]) {
            hasImage = true
            blobData = png
            blobUTI = "public.png"
            pixelWidth = rep.pixelsWide
            pixelHeight = rep.pixelsHigh
        }

        if hasImage, pixelWidth == nil, let data = blobData, let rep = NSBitmapImageRep(data: data) {
            pixelWidth = rep.pixelsWide
            pixelHeight = rep.pixelsHigh
        }

        if !hasImage {
            if let html = pasteboard.data(forType: .html), !html.isEmpty {
                blobData = html
                blobUTI = "public.html"
            } else if let rtf = pasteboard.data(forType: .rtf), !rtf.isEmpty {
                blobData = rtf
                blobUTI = "public.rtf"
            }
        }

        let plainText: String? = {
            if !fileURLs.isEmpty {
                return fileURLs.map(\.path).joined(separator: "\n")
            }
            return pasteboard.string(forType: .string)
        }()

        // Skip completely empty captures
        guard blobData != nil || !(plainText?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true) else {
            return
        }

        let snapshot = PasteboardSnapshot(
            plainText: plainText,
            fileURLs: fileURLs,
            hasImage: hasImage,
            imageUTI: hasImage ? blobUTI : nil,
            imagePixelWidth: pixelWidth,
            imagePixelHeight: pixelHeight,
            pasteboardTypes: types,
            sourceAppBundleID: bundleID,
            sourceAppName: appName
        )

        let kind = ContentClassifier.classify(snapshot)
        let title: String? = {
            if let firstFile = fileURLs.first {
                return fileURLs.count == 1 ? firstFile.lastPathComponent : "\(firstFile.lastPathComponent) +\(fileURLs.count - 1)"
            }
            return nil
        }()

        let draft = ClipDraft(
            kind: kind,
            title: title,
            plainText: plainText,
            blobData: blobData,
            blobUTI: blobUTI,
            sourceAppBundleID: bundleID,
            sourceAppName: appName
        )

        if let item = try? store.insert(draft) {
            lastCaptured = item
            onCapture?(item)

            if let imageData = blobData, (kind == .screenshot || kind == .image) {
                let itemID = item.id
                let storeRef = self.store
                Task {
                    if let text = await OCRService.recognizeText(from: imageData) {
                        try? storeRef.updateOCRText(id: itemID, ocrText: text)
                    }
                }
            }
        }
    }
}
