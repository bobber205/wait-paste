import Foundation

public struct QuickInfoField: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public var label: String
    public var keywords: [String]
    public var value: String
    public var group: String

    public init(id: String = UUID().uuidString, label: String, keywords: [String], value: String, group: String) {
        self.id = id
        self.label = label
        self.keywords = keywords
        self.value = value
        self.group = group
    }

    public func toClipItem() -> ClipItem {
        ClipItem(
            id: "quickinfo-\(id)",
            contentHash: BlobStore.sha256Hex(Data(value.utf8)),
            kind: .text,
            title: label,
            plainText: value,
            sourceAppName: "Quick Info"
        )
    }
}

public struct QuickInfoStore: Sendable {
    public let fileURL: URL

    public init(directory: URL = ClipboardStore.defaultDirectory) {
        self.fileURL = directory.appendingPathComponent("quick-info.json")
    }

    public func load() -> [QuickInfoField] {
        guard let data = try? Data(contentsOf: fileURL),
              let fields = try? JSONDecoder().decode([QuickInfoField].self, from: data) else {
            return []
        }
        return fields
    }

    public func save(_ fields: [QuickInfoField]) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(fields)
        try data.write(to: fileURL, options: .atomic)
    }

    public static func matching(_ query: String, in fields: [QuickInfoField]) -> [QuickInfoField] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let populated = fields.filter { !$0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        guard !q.isEmpty else { return populated }
        return populated.filter { field in
            field.label.lowercased().contains(q) ||
            field.group.lowercased().contains(q) ||
            field.keywords.contains(where: { $0.lowercased().contains(q) }) ||
            field.value.lowercased().contains(q)
        }
    }

    public static func clipItems(forGroup group: String, in fields: [QuickInfoField]) -> [ClipItem] {
        fields
            .filter { $0.group.caseInsensitiveCompare(group) == .orderedSame && !$0.value.isEmpty }
            .map { $0.toClipItem() }
    }
}
