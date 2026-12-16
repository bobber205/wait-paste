import Foundation
import Testing
@testable import WaitPasteCore

@Suite("WaitPasteCore ClipboardStore Tests")
struct ClipboardStoreTests {
    private func makeTempStore() throws -> (ClipboardStore, URL) {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("waitpaste-tests-\(UUID().uuidString)", isDirectory: true)
        let store = try ClipboardStore(directory: dir)
        return (store, dir)
    }

    @Test("Insert, deduplicate, and bump recency")
    func insertAndDeduplicate() throws {
        let (store, dir) = try makeTempStore()
        defer { try? FileManager.default.removeItem(at: dir) }

        let t1 = Date(timeIntervalSince1970: 1_700_000_000)
        let t2 = Date(timeIntervalSince1970: 1_700_000_060)
        let t3 = Date(timeIntervalSince1970: 1_700_000_120)

        let first = try store.insert(ClipDraft(kind: .text, plainText: "Hello WaitPaste", sourceAppName: "Notes"), now: t1)
        _ = try store.insert(ClipDraft(kind: .code, plainText: "let x = 42", sourceAppName: "Xcode"), now: t2)
        let bumped = try store.insert(ClipDraft(kind: .text, plainText: "Hello WaitPaste", sourceAppName: "Safari"), now: t3)

        #expect(bumped.id == first.id)
        let items = try store.fetch()
        #expect(items.count == 2)
        #expect(items.first?.id == first.id)
        #expect(items.first?.sourceAppName == "Safari")
    }

    @Test("FTS5 search matches plain text, source app, and OCR text")
    func fts5Search() throws {
        let (store, dir) = try makeTempStore()
        defer { try? FileManager.default.removeItem(at: dir) }

        _ = try store.insert(ClipDraft(kind: .code, plainText: "func renderShelf() {}", sourceAppName: "Cursor"))
        let shot = try store.insert(ClipDraft(kind: .screenshot, blobData: Data([0x89, 0x50, 0x4E, 0x47]), blobUTI: "public.png", sourceAppName: "screencapture"))
        try store.updateOCRText(id: shot.id, ocrText: "Fatal error: database locked")

        let codeHits = try store.fetch(query: "renderShelf")
        #expect(codeHits.count == 1)
        #expect(codeHits.first?.kind == .code)

        let ocrHits = try store.fetch(query: "database")
        #expect(ocrHits.count == 1)
        #expect(ocrHits.first?.id == shot.id)

        let kindFiltered = try store.fetch(kind: .screenshot)
        #expect(kindFiltered.count == 1)
        #expect(kindFiltered.first?.id == shot.id)
    }

    @Test("Blob round-trip and orphan cleanup on delete")
    func blobRoundTripAndCleanup() throws {
        let (store, dir) = try makeTempStore()
        defer { try? FileManager.default.removeItem(at: dir) }

        let bytes = Data("fake-png-payload".utf8)
        let item = try store.insert(ClipDraft(kind: .screenshot, blobData: bytes, blobUTI: "public.png"))
        let hash = try #require(item.blobHash)

        #expect(store.blobs.exists(hash))
        #expect(try store.blobs.read(hash) == bytes)

        try store.delete(id: item.id)
        #expect(!store.blobs.exists(hash))
    }

    @Test("Retention pruning preserves pinned items")
    func retentionPruningPreservesPinned() throws {
        let (store, dir) = try makeTempStore()
        defer { try? FileManager.default.removeItem(at: dir) }

        let pinboard = Pinboard(id: "snippets", name: "Snippets", sortOrder: 0)
        try store.createPinboard(pinboard)

        let oldDate = Date(timeIntervalSince1970: 1_600_000_000)
        let now = Date(timeIntervalSince1970: 1_700_000_000)

        let pinned = try store.insert(ClipDraft(kind: .text, plainText: "Keep me forever", pinboardID: pinboard.id), now: oldDate)
        _ = try store.insert(ClipDraft(kind: .text, plainText: "Old unpinned"), now: oldDate)
        let recent = try store.insert(ClipDraft(kind: .text, plainText: "Fresh clip"), now: now)

        try store.prune(maxItems: 100, maxAgeDays: 30, now: now)
        let remaining = try store.fetch()
        let ids = Set(remaining.map(\.id))
        #expect(ids == Set([pinned.id, recent.id]))
    }

    @Test("Grouped by type and Most Pasted sort modes")
    func sortModes() throws {
        let (store, dir) = try makeTempStore()
        defer { try? FileManager.default.removeItem(at: dir) }

        let t1 = Date(timeIntervalSince1970: 1_700_000_000)
        let t2 = Date(timeIntervalSince1970: 1_700_000_010)
        let t3 = Date(timeIntervalSince1970: 1_700_000_020)

        let shot = try store.insert(ClipDraft(kind: .screenshot, plainText: "shot"), now: t1)
        let text = try store.insert(ClipDraft(kind: .text, plainText: "plain"), now: t2)
        let code = try store.insert(ClipDraft(kind: .code, plainText: "let a = 1"), now: t3)

        let grouped = try store.fetch(sort: .groupedByType)
        #expect(grouped.map(\.kind) == [.code, .text, .screenshot])

        try store.recordPaste(id: text.id, now: t3)
        try store.recordPaste(id: text.id, now: t3)
        let mostPasted = try store.fetch(sort: .mostPasted)
        #expect(mostPasted.first?.id == text.id)
        #expect(mostPasted.first?.pasteCount == 2)
        #expect(Set(mostPasted.map(\.id)) == Set([shot.id, text.id, code.id]))
    }

    @Test("Default Pinboard seeding, renaming, and deletion")
    func pinboardCRUD() throws {
        let (store, dir) = try makeTempStore()
        defer { try? FileManager.default.removeItem(at: dir) }

        try store.seedDefaultPinboardsIfNeeded()
        var boards = try store.fetchPinboards()
        #expect(boards.map(\.name) == ["Snippets", "Links"])

        try store.renamePinboard(id: "snippets", name: "Code Snippets")
        boards = try store.fetchPinboards()
        #expect(boards.first { $0.id == "snippets" }?.name == "Code Snippets")

        try store.deletePinboard(id: "links")
        boards = try store.fetchPinboards()
        #expect(boards.count == 1)
    }
}
