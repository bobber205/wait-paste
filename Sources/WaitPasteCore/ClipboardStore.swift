import Foundation
import SQLite3

public enum ClipboardStoreError: Error, LocalizedError, Sendable {
    case openFailed(String)
    case sqlFailed(String)

    public var errorDescription: String? {
        switch self {
        case .openFailed(let msg): return "SQLite open failed: \(msg)"
        case .sqlFailed(let msg): return "SQLite error: \(msg)"
        }
    }
}

private let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

public final class ClipboardStore: @unchecked Sendable {
    public let databaseURL: URL
    public let blobs: BlobStore
    private var db: OpaquePointer?

    public static var defaultDirectory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("WaitPaste", isDirectory: true)
    }

    public init(directory: URL = ClipboardStore.defaultDirectory) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        self.databaseURL = directory.appendingPathComponent("waitpaste.sqlite")
        self.blobs = try BlobStore(directory: directory.appendingPathComponent("blobs", isDirectory: true))

        var handle: OpaquePointer?
        if sqlite3_open_v2(
            databaseURL.path,
            &handle,
            SQLITE_OPEN_CREATE | SQLITE_OPEN_READWRITE | SQLITE_OPEN_FULLMUTEX,
            nil
        ) != SQLITE_OK {
            let msg = handle.flatMap { String(cString: sqlite3_errmsg($0)) } ?? "Unknown error"
            sqlite3_close(handle)
            throw ClipboardStoreError.openFailed(msg)
        }
        self.db = handle
        try configureSchema()
    }

    deinit {
        if let db { sqlite3_close(db) }
    }

    private func exec(_ sql: String) throws {
        var errMsg: UnsafeMutablePointer<CChar>?
        if sqlite3_exec(db, sql, nil, nil, &errMsg) != SQLITE_OK {
            let msg = errMsg.map { String(cString: $0) } ?? lastErrorMessage()
            sqlite3_free(errMsg)
            throw ClipboardStoreError.sqlFailed(msg)
        }
    }

    private func lastErrorMessage() -> String {
        db.flatMap { String(cString: sqlite3_errmsg($0)) } ?? "Unknown SQLite error"
    }

    private func configureSchema() throws {
        try exec("""
        PRAGMA journal_mode = WAL;
        PRAGMA foreign_keys = ON;

        CREATE TABLE IF NOT EXISTS pinboards (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            sort_order INTEGER NOT NULL DEFAULT 0
        );

        CREATE TABLE IF NOT EXISTS items (
            rowid INTEGER PRIMARY KEY AUTOINCREMENT,
            id TEXT NOT NULL UNIQUE,
            content_hash TEXT NOT NULL UNIQUE,
            kind TEXT NOT NULL,
            title TEXT,
            plain_text TEXT,
            ocr_text TEXT,
            blob_hash TEXT,
            blob_uti TEXT,
            source_app_bundle_id TEXT,
            source_app_name TEXT,
            pinboard_id TEXT REFERENCES pinboards(id) ON DELETE SET NULL,
            paste_count INTEGER NOT NULL DEFAULT 0,
            created_at REAL NOT NULL,
            updated_at REAL NOT NULL
        );

        CREATE INDEX IF NOT EXISTS idx_items_updated_at ON items(updated_at DESC);
        CREATE INDEX IF NOT EXISTS idx_items_kind ON items(kind);
        CREATE INDEX IF NOT EXISTS idx_items_pinboard ON items(pinboard_id);

        CREATE VIRTUAL TABLE IF NOT EXISTS items_fts USING fts5(
            title,
            plain_text,
            ocr_text,
            source_app_name,
            content='items',
            content_rowid='rowid',
            tokenize='unicode61'
        );

        CREATE TRIGGER IF NOT EXISTS items_ai AFTER INSERT ON items BEGIN
            INSERT INTO items_fts(rowid, title, plain_text, ocr_text, source_app_name)
            VALUES (new.rowid, new.title, new.plain_text, new.ocr_text, new.source_app_name);
        END;

        CREATE TRIGGER IF NOT EXISTS items_ad AFTER DELETE ON items BEGIN
            INSERT INTO items_fts(items_fts, rowid, title, plain_text, ocr_text, source_app_name)
            VALUES ('delete', old.rowid, old.title, old.plain_text, old.ocr_text, old.source_app_name);
        END;

        CREATE TRIGGER IF NOT EXISTS items_au AFTER UPDATE ON items BEGIN
            INSERT INTO items_fts(items_fts, rowid, title, plain_text, ocr_text, source_app_name)
            VALUES ('delete', old.rowid, old.title, old.plain_text, old.ocr_text, old.source_app_name);
            INSERT INTO items_fts(rowid, title, plain_text, ocr_text, source_app_name)
            VALUES (new.rowid, new.title, new.plain_text, new.ocr_text, new.source_app_name);
        END;
        """)
    }

    public static func computeContentHash(kind: ClipKind, plainText: String?, blobHash: String?) -> String {
        var payload = Data()
        payload.append(Data(kind.rawValue.utf8))
        payload.append(0)
        if let plainText { payload.append(Data(plainText.utf8)) }
        payload.append(0)
        if let blobHash { payload.append(Data(blobHash.utf8)) }
        return BlobStore.sha256Hex(payload)
    }

    @discardableResult
    public func insert(_ draft: ClipDraft, now: Date = Date()) throws -> ClipItem {
        let blobHash: String? = try draft.blobData.map { try blobs.write($0) }
        let contentHash = Self.computeContentHash(kind: draft.kind, plainText: draft.plainText, blobHash: blobHash)
        let ts = now.timeIntervalSince1970

        try exec("BEGIN IMMEDIATE;")
        do {
            if let existing = try findByContentHash(contentHash) {
                let sql = "UPDATE items SET updated_at = ?, source_app_bundle_id = COALESCE(?, source_app_bundle_id), source_app_name = COALESCE(?, source_app_name) WHERE id = ?;"
                try withStatement(sql) { stmt in
                    sqlite3_bind_double(stmt, 1, ts)
                    bindOptionalText(stmt, 2, draft.sourceAppBundleID)
                    bindOptionalText(stmt, 3, draft.sourceAppName)
                    bindText(stmt, 4, existing.id)
                    guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
                }
                try exec("COMMIT;")
                var updated = existing
                updated.updatedAt = now
                return updated
            }

            let id = UUID().uuidString
            let sql = """
            INSERT INTO items (id, content_hash, kind, title, plain_text, ocr_text, blob_hash, blob_uti, source_app_bundle_id, source_app_name, pinboard_id, paste_count, created_at, updated_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?);
            """
            try withStatement(sql) { stmt in
                bindText(stmt, 1, id)
                bindText(stmt, 2, contentHash)
                bindText(stmt, 3, draft.kind.rawValue)
                bindOptionalText(stmt, 4, draft.title)
                bindOptionalText(stmt, 5, draft.plainText)
                bindOptionalText(stmt, 6, draft.ocrText)
                bindOptionalText(stmt, 7, blobHash)
                bindOptionalText(stmt, 8, draft.blobUTI)
                bindOptionalText(stmt, 9, draft.sourceAppBundleID)
                bindOptionalText(stmt, 10, draft.sourceAppName)
                bindOptionalText(stmt, 11, draft.pinboardID)
                sqlite3_bind_double(stmt, 12, ts)
                sqlite3_bind_double(stmt, 13, ts)
                guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
            }
            try exec("COMMIT;")

            return ClipItem(
                id: id,
                contentHash: contentHash,
                kind: draft.kind,
                title: draft.title,
                plainText: draft.plainText,
                ocrText: draft.ocrText,
                blobHash: blobHash,
                blobUTI: draft.blobUTI,
                sourceAppBundleID: draft.sourceAppBundleID,
                sourceAppName: draft.sourceAppName,
                pinboardID: draft.pinboardID,
                pasteCount: 0,
                createdAt: now,
                updatedAt: now
            )
        } catch {
            try? exec("ROLLBACK;")
            throw error
        }
    }

    public func fetch(
        pinboardID: String? = nil,
        kind: ClipKind? = nil,
        query: String? = nil,
        sort: ClipSortMode = .recent,
        limit: Int = 200
    ) throws -> [ClipItem] {
        var clauses: [String] = []
        var bindings: [Any] = []
        var usesFTS = false

        if let q = query?.trimmingCharacters(in: .whitespacesAndNewlines), !q.isEmpty {
            usesFTS = true
            let tokens = q.split(whereSeparator: { $0.isWhitespace })
                .map { token -> String in
                    let cleaned = token.replacingOccurrences(of: "\"", with: "")
                    return "\"\(cleaned)\"*"
                }
                .joined(separator: " ")
            clauses.append("items_fts MATCH ?")
            bindings.append(tokens)
        }

        if let pinboardID {
            clauses.append("items.pinboard_id = ?")
            bindings.append(pinboardID)
        }

        if let kind {
            clauses.append("items.kind = ?")
            bindings.append(kind.rawValue)
        }

        let whereSQL = clauses.isEmpty ? "" : "WHERE " + clauses.joined(separator: " AND ")
        let orderSQL: String
        switch sort {
        case .recent:
            orderSQL = "ORDER BY items.updated_at DESC"
        case .mostPasted:
            orderSQL = "ORDER BY items.paste_count DESC, items.updated_at DESC"
        case .groupedByType:
            orderSQL = """
            ORDER BY CASE items.kind
                WHEN 'code' THEN 0
                WHEN 'text' THEN 1
                WHEN 'screenshot' THEN 2
                WHEN 'url' THEN 3
                WHEN 'image' THEN 4
                ELSE 5
            END ASC, items.updated_at DESC
            """
        }

        let fromSQL = usesFTS
            ? "FROM items JOIN items_fts ON items.rowid = items_fts.rowid"
            : "FROM items"

        let sql = """
        SELECT items.id, items.content_hash, items.kind, items.title, items.plain_text, items.ocr_text,
               items.blob_hash, items.blob_uti, items.source_app_bundle_id, items.source_app_name,
               items.pinboard_id, items.paste_count, items.created_at, items.updated_at
        \(fromSQL)
        \(whereSQL)
        \(orderSQL)
        LIMIT ?;
        """

        return try withStatement(sql) { stmt in
            var idx: Int32 = 1
            for value in bindings {
                if let str = value as? String { bindText(stmt, idx, str) }
                idx += 1
            }
            sqlite3_bind_int(stmt, idx, Int32(limit))

            var results: [ClipItem] = []
            while sqlite3_step(stmt) == SQLITE_ROW {
                results.append(readItem(stmt))
            }
            return results
        }
    }

    public func updateOCRText(id: String, ocrText: String) throws {
        try withStatement("UPDATE items SET ocr_text = ? WHERE id = ?;") { stmt in
            bindText(stmt, 1, ocrText)
            bindText(stmt, 2, id)
            guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
        }
    }

    public func updatePlainText(id: String, plainText: String, now: Date = Date()) throws {
        let meta: (ClipKind, String?)? = try withStatement("SELECT kind, blob_hash FROM items WHERE id = ? LIMIT 1;") { stmt in
            bindText(stmt, 1, id)
            guard sqlite3_step(stmt) == SQLITE_ROW else { return nil }
            let kind = ClipKind(rawValue: columnText(stmt, 0) ?? "text") ?? .text
            return (kind, columnText(stmt, 1))
        }
        guard let (kind, blobHash) = meta else { return }
        let newHash = Self.computeContentHash(kind: kind, plainText: plainText, blobHash: blobHash)
        try withStatement("UPDATE items SET plain_text = ?, content_hash = ?, updated_at = ? WHERE id = ?;") { stmt in
            bindText(stmt, 1, plainText)
            bindText(stmt, 2, newHash)
            sqlite3_bind_double(stmt, 3, now.timeIntervalSince1970)
            bindText(stmt, 4, id)
            guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
        }
    }

    public func itemCount() throws -> Int {
        try withStatement("SELECT COUNT(*) FROM items;") { stmt in
            guard sqlite3_step(stmt) == SQLITE_ROW else { return 0 }
            return Int(sqlite3_column_int(stmt, 0))
        }
    }

    public func lastUpdatedAt() throws -> Date? {
        try withStatement("SELECT MAX(updated_at) FROM items;") { stmt in
            guard sqlite3_step(stmt) == SQLITE_ROW, sqlite3_column_type(stmt, 0) != SQLITE_NULL else {
                return nil
            }
            return Date(timeIntervalSince1970: sqlite3_column_double(stmt, 0))
        }
    }

    public func recordPaste(id: String, now: Date = Date(), bumpRecency: Bool = true) throws {
        if bumpRecency {
            try withStatement("UPDATE items SET paste_count = paste_count + 1, updated_at = ? WHERE id = ?;") { stmt in
                sqlite3_bind_double(stmt, 1, now.timeIntervalSince1970)
                bindText(stmt, 2, id)
                guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
            }
        } else {
            try withStatement("UPDATE items SET paste_count = paste_count + 1 WHERE id = ?;") { stmt in
                bindText(stmt, 1, id)
                guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
            }
        }
    }

    public func createPinboard(_ pinboard: Pinboard) throws {
        try withStatement("INSERT OR REPLACE INTO pinboards (id, name, sort_order) VALUES (?, ?, ?);") { stmt in
            bindText(stmt, 1, pinboard.id)
            bindText(stmt, 2, pinboard.name)
            sqlite3_bind_int(stmt, 3, Int32(pinboard.sortOrder))
            guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
        }
    }

    public func fetchPinboards() throws -> [Pinboard] {
        try withStatement("SELECT id, name, sort_order FROM pinboards ORDER BY sort_order ASC, name ASC;") { stmt in
            var results: [Pinboard] = []
            while sqlite3_step(stmt) == SQLITE_ROW {
                results.append(Pinboard(
                    id: columnText(stmt, 0) ?? "",
                    name: columnText(stmt, 1) ?? "",
                    sortOrder: Int(sqlite3_column_int(stmt, 2))
                ))
            }
            return results
        }
    }

    public func seedDefaultPinboardsIfNeeded() throws {
        let existing = try fetchPinboards()
        guard existing.isEmpty else { return }
        try createPinboard(Pinboard(id: "snippets", name: "Snippets", sortOrder: 0))
        try createPinboard(Pinboard(id: "links", name: "Links", sortOrder: 1))
    }

    public func renamePinboard(id: String, name: String) throws {
        try withStatement("UPDATE pinboards SET name = ? WHERE id = ?;") { stmt in
            bindText(stmt, 1, name)
            bindText(stmt, 2, id)
            guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
        }
    }

    public func deletePinboard(id: String) throws {
        try withStatement("DELETE FROM pinboards WHERE id = ?;") { stmt in
            bindText(stmt, 1, id)
            guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
        }
    }

    public func assignPinboard(itemID: String, pinboardID: String?) throws {
        try withStatement("UPDATE items SET pinboard_id = ? WHERE id = ?;") { stmt in
            bindOptionalText(stmt, 1, pinboardID)
            bindText(stmt, 2, itemID)
            guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
        }
    }

    public func delete(id: String) throws {
        let hadBlob: Bool = try withStatement("SELECT blob_hash IS NOT NULL FROM items WHERE id = ?;") { stmt in
            bindText(stmt, 1, id)
            guard sqlite3_step(stmt) == SQLITE_ROW else { return false }
            return sqlite3_column_int(stmt, 0) != 0
        }
        try withStatement("DELETE FROM items WHERE id = ?;") { stmt in
            bindText(stmt, 1, id)
            guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
        }
        if hadBlob {
            try pruneOrphanBlobs()
        }
    }

    public func prune(maxItems: Int = 1000, maxAgeDays: Int = 30, now: Date = Date()) throws {
        let cutoff = now.timeIntervalSince1970 - Double(maxAgeDays * 86400)
        try withStatement("DELETE FROM items WHERE pinboard_id IS NULL AND updated_at < ?;") { stmt in
            sqlite3_bind_double(stmt, 1, cutoff)
            guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
        }
        let overflowSQL = """
        DELETE FROM items
        WHERE pinboard_id IS NULL
          AND id NOT IN (
              SELECT id FROM items WHERE pinboard_id IS NULL ORDER BY updated_at DESC LIMIT ?
          );
        """
        try withStatement(overflowSQL) { stmt in
            sqlite3_bind_int(stmt, 1, Int32(maxItems))
            guard sqlite3_step(stmt) == SQLITE_DONE else { throw ClipboardStoreError.sqlFailed(lastErrorMessage()) }
        }
        try pruneOrphanBlobs()
    }

    public func pruneOrphanBlobs() throws {
        let active: Set<String> = try withStatement("SELECT DISTINCT blob_hash FROM items WHERE blob_hash IS NOT NULL;") { stmt in
            var set = Set<String>()
            while sqlite3_step(stmt) == SQLITE_ROW {
                if let cStr = sqlite3_column_text(stmt, 0) {
                    set.insert(String(cString: cStr))
                }
            }
            return set
        }
        try blobs.pruneOrphans(keeping: active)
    }

    private func findByContentHash(_ hash: String) throws -> ClipItem? {
        let sql = """
        SELECT id, content_hash, kind, title, plain_text, ocr_text,
               blob_hash, blob_uti, source_app_bundle_id, source_app_name,
               pinboard_id, paste_count, created_at, updated_at
        FROM items WHERE content_hash = ? LIMIT 1;
        """
        return try withStatement(sql) { stmt in
            bindText(stmt, 1, hash)
            guard sqlite3_step(stmt) == SQLITE_ROW else { return nil }
            return readItem(stmt)
        }
    }

    private func withStatement<T>(_ sql: String, body: (OpaquePointer) throws -> T) throws -> T {
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK, let stmt else {
            throw ClipboardStoreError.sqlFailed(lastErrorMessage())
        }
        defer { sqlite3_finalize(stmt) }
        return try body(stmt)
    }

    private func bindText(_ stmt: OpaquePointer, _ index: Int32, _ value: String) {
        sqlite3_bind_text(stmt, index, value, -1, SQLITE_TRANSIENT)
    }

    private func bindOptionalText(_ stmt: OpaquePointer, _ index: Int32, _ value: String?) {
        if let value { bindText(stmt, index, value) } else { sqlite3_bind_null(stmt, index) }
    }

    private func columnText(_ stmt: OpaquePointer, _ index: Int32) -> String? {
        sqlite3_column_text(stmt, index).map { String(cString: $0) }
    }

    private func readItem(_ stmt: OpaquePointer) -> ClipItem {
        ClipItem(
            id: columnText(stmt, 0) ?? "",
            contentHash: columnText(stmt, 1) ?? "",
            kind: ClipKind(rawValue: columnText(stmt, 2) ?? "text") ?? .text,
            title: columnText(stmt, 3),
            plainText: columnText(stmt, 4),
            ocrText: columnText(stmt, 5),
            blobHash: columnText(stmt, 6),
            blobUTI: columnText(stmt, 7),
            sourceAppBundleID: columnText(stmt, 8),
            sourceAppName: columnText(stmt, 9),
            pinboardID: columnText(stmt, 10),
            pasteCount: Int(sqlite3_column_int(stmt, 11)),
            createdAt: Date(timeIntervalSince1970: sqlite3_column_double(stmt, 12)),
            updatedAt: Date(timeIntervalSince1970: sqlite3_column_double(stmt, 13))
        )
    }
}
