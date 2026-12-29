import Foundation
import AppKit
import Combine
import ImageIO
import WaitPasteCore

@MainActor
public final class ShelfViewModel: ObservableObject {
    @Published public var items: [ClipItem] = []
    @Published public var pinboards: [Pinboard] = []
    private var isBatchUpdating = false

    @Published public var activePinboardID: String? = nil {
        didSet { if !isBatchUpdating { reload() } }
    }
    @Published public var selectedIndex: Int = 0
    @Published public var scrollToSelectionToken: Int = 0
    @Published public var searchQuery: String = "" {
        didSet { if !isBatchUpdating { reload() } }
    }
    @Published public var activeKind: ClipKind? = nil {
        didSet { if !isBatchUpdating { reload() } }
    }
    @Published public var sortMode: ClipSortMode = .recent {
        didSet { if !isBatchUpdating { reload() } }
    }

    public func selectTab(pinboardID: String?, kind: ClipKind?) {
        guard activePinboardID != pinboardID || activeKind != kind else { return }
        isBatchUpdating = true
        activePinboardID = pinboardID
        activeKind = kind
        isBatchUpdating = false
        reload()
    }

    public let store: ClipboardStore
    public let quickLook = QuickLookPanelController()
    private var idlePolicy = ShelfIdlePolicy(timeout: 300)
    public var onPaste: ((ClipItem, Bool) -> Void)?
    public var onDismiss: (() -> Void)?
    public var onTogglePasteStack: (() -> Void)?
    public var onOpenPreferences: (() -> Void)?
    @Published public var isPasteStackActive = false
    @Published public var isDragging = false
    public var onBeginDrag: (() -> Void)?
    public var onEndDrag: (() -> Void)?

    public func beginDrag() {
        guard !isDragging else { return }
        isDragging = true
        onBeginDrag?()
    }

    public func endDrag() {
        guard isDragging else { return }
        isDragging = false
        onEndDrag?()
    }

    public init(store: ClipboardStore) {
        self.store = store
        try? store.seedDefaultPinboardsIfNeeded()
        reloadPinboards()
        reload()
    }

    public var selectedItem: ClipItem? {
        guard items.indices.contains(selectedIndex) else { return nil }
        return items[selectedIndex]
    }

    public func reloadPinboards() {
        pinboards = (try? store.fetchPinboards()) ?? []
    }

    public func recordHide(now: Date = Date()) {
        idlePolicy.recordHide(at: now)
    }

    /// Prepares the shelf when summoned: after 5 minutes idle, resets back to the start of Clipboard;
    /// within 5 minutes, preserves current tab, filter, selection, and scroll position.
    public func prepareForShow(now: Date = Date()) {
        if idlePolicy.shouldResetOnShow(at: now) {
            isBatchUpdating = true
            searchQuery = ""
            activeKind = nil
            activePinboardID = nil
            sortMode = .recent
            isBatchUpdating = false
            selectedIndex = 0
            reload()
            scrollToSelectionToken += 1
        } else {
            reload()
        }
    }

    public func reload() {
        items = (try? store.fetch(pinboardID: activePinboardID, kind: activeKind, query: searchQuery, sort: sortMode, limit: 100)) ?? []
        if items.isEmpty {
            selectedIndex = 0
        } else if selectedIndex >= items.count {
            selectedIndex = items.count - 1
        }
    }

    public func switchPinboard(delta: Int) {
        let tabs: [String?] = [nil] + pinboards.map { Optional($0.id) }
        let currentIdx = tabs.firstIndex(where: { $0 == activePinboardID }) ?? 0
        let nextIdx = (currentIdx + delta + tabs.count) % tabs.count
        activePinboardID = tabs[nextIdx]
    }

    public func togglePinSelected() {
        guard let item = selectedItem else { return }
        if item.pinboardID != nil {
            try? store.assignPinboard(itemID: item.id, pinboardID: nil)
        } else {
            let target = activePinboardID ?? pinboards.first?.id
            try? store.assignPinboard(itemID: item.id, pinboardID: target)
        }
        reload()
    }

    public func assignPinboard(itemID: String, pinboardID: String?) {
        try? store.assignPinboard(itemID: itemID, pinboardID: pinboardID)
        reload()
    }

    public func createPinboard(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let board = Pinboard(name: trimmed, sortOrder: pinboards.count)
        try? store.createPinboard(board)
        reloadPinboards()
        activePinboardID = board.id
    }

    public func moveSelection(by delta: Int) {
        guard !items.isEmpty else { return }
        selectedIndex = max(0, min(items.count - 1, selectedIndex + delta))
        scrollToSelectionToken += 1
    }

    public func pasteSelected(plainTextOnly: Bool = false) {
        guard let item = selectedItem else { return }
        onPaste?(item, plainTextOnly)
    }

    public func pasteSelected(transform: PasteTransform) {
        guard var item = selectedItem, let text = item.plainText else { return }
        item.plainText = transform.apply(to: text)
        onPaste?(item, true)
    }

    public func jumpToContext() {
        guard let targetID = selectedItem?.id else { return }
        isBatchUpdating = true
        searchQuery = ""
        activeKind = nil
        activePinboardID = nil
        sortMode = .recent
        isBatchUpdating = false
        reload()
        if let idx = items.firstIndex(where: { $0.id == targetID }) {
            selectedIndex = idx
            scrollToSelectionToken += 1
        }
    }

    public func pasteAt(_ index: Int, plainTextOnly: Bool = false) {
        guard items.indices.contains(index) else { return }
        selectedIndex = index
        onPaste?(items[index], plainTextOnly)
    }

    public func deleteSelected() {
        guard let item = selectedItem else { return }
        try? store.delete(id: item.id)
        reload()
    }

    public static let primaryFilterKinds: [ClipKind?] = [nil, .code, .text, .screenshot]

    public func cyclePrimaryKind(reverse: Bool = false) {
        let list = Self.primaryFilterKinds
        let currentIdx = list.firstIndex(where: { $0 == activeKind }) ?? 0
        let nextIdx = reverse
            ? (currentIdx - 1 + list.count) % list.count
            : (currentIdx + 1) % list.count
        activeKind = list[nextIdx]
    }

    public func selectPrimaryKind(at index: Int) {
        let list = Self.primaryFilterKinds
        guard list.indices.contains(index) else { return }
        activeKind = list[index]
    }

    public func openQuickLook(editing: Bool = false) {
        guard let item = selectedItem else { return }
        quickLook.show(
            item: item,
            image: fullImage(for: item),
            startEditing: editing,
            onSave: { [weak self] newText in
                guard let self else { return }
                try? self.store.updatePlainText(id: item.id, plainText: newText)
                self.reload()
            },
            onPaste: { [weak self] editedText, plainOnly in
                guard let self else { return }
                var toPaste = item
                if let editedText {
                    toPaste.plainText = editedText
                    if toPaste.blobUTI == "public.html" || toPaste.blobUTI == "public.rtf" {
                        toPaste.blobHash = nil
                        toPaste.blobUTI = nil
                    }
                }
                self.onPaste?(toPaste, plainOnly)
            }
        )
    }

    public func handleEscape() {
        if quickLook.isVisible {
            quickLook.close()
        } else if !searchQuery.isEmpty {
            searchQuery = ""
        } else if activeKind != nil {
            activeKind = nil
        } else {
            onDismiss?()
        }
    }

    private let imageCache: NSCache<NSString, NSImage> = {
        let cache = NSCache<NSString, NSImage>()
        cache.countLimit = 80
        cache.totalCostLimit = 32 * 1024 * 1024 // 32 MB decoded thumbnail cap
        return cache
    }()

    /// Downsampled thumbnail for shelf cards (~20–50× less RAM than full-res Retina PNGs).
    public func imagePreview(for item: ClipItem) -> NSImage? {
        guard item.blobUTI == "public.png" || item.blobUTI == "public.tiff",
              let hash = item.blobHash else { return nil }
        let key = hash as NSString
        if let cached = imageCache.object(forKey: key) {
            return cached
        }
        guard let data = try? store.blobs.read(hash),
              let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return nil
        }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: 640
        ]
        guard let cgThumb = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        let thumb = NSImage(cgImage: cgThumb, size: NSSize(width: cgThumb.width, height: cgThumb.height))
        let cost = cgThumb.bytesPerRow * cgThumb.height
        imageCache.setObject(thumb, forKey: key, cost: cost)
        return thumb
    }

    /// Full-resolution image loaded on demand only for Quick Look.
    public func fullImage(for item: ClipItem) -> NSImage? {
        guard item.blobUTI == "public.png" || item.blobUTI == "public.tiff",
              let hash = item.blobHash,
              let data = try? store.blobs.read(hash) else { return nil }
        return NSImage(data: data)
    }
}
