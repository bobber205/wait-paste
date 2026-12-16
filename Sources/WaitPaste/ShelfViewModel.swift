import Foundation
import AppKit
import Combine
import WaitPasteCore

@MainActor
public final class ShelfViewModel: ObservableObject {
    @Published public var items: [ClipItem] = []
    @Published public var selectedIndex: Int = 0
    @Published public var searchQuery: String = "" {
        didSet { reload() }
    }
    @Published public var activeKind: ClipKind? = nil {
        didSet { reload() }
    }
    @Published public var sortMode: ClipSortMode = .recent {
        didSet { reload() }
    }

    public let store: ClipboardStore
    public var onPaste: ((ClipItem, Bool) -> Void)?
    public var onDismiss: (() -> Void)?

    public init(store: ClipboardStore) {
        self.store = store
        reload()
    }

    public var selectedItem: ClipItem? {
        guard items.indices.contains(selectedIndex) else { return nil }
        return items[selectedIndex]
    }

    public func reload() {
        items = (try? store.fetch(kind: activeKind, query: searchQuery, sort: sortMode, limit: 100)) ?? []
        if items.isEmpty {
            selectedIndex = 0
        } else if selectedIndex >= items.count {
            selectedIndex = items.count - 1
        }
    }

    public func moveSelection(by delta: Int) {
        guard !items.isEmpty else { return }
        selectedIndex = max(0, min(items.count - 1, selectedIndex + delta))
    }

    public func pasteSelected(plainTextOnly: Bool = false) {
        guard let item = selectedItem else { return }
        onPaste?(item, plainTextOnly)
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

    public func handleEscape() {
        if !searchQuery.isEmpty {
            searchQuery = ""
        } else {
            onDismiss?()
        }
    }

    public func imagePreview(for item: ClipItem) -> NSImage? {
        guard let hash = item.blobHash, let data = try? store.blobs.read(hash) else { return nil }
        return NSImage(data: data)
    }
}
