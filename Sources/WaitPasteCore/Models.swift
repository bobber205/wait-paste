import Foundation

public enum ClipKind: String, Codable, CaseIterable, Sendable {
    case code
    case text
    case screenshot
    case image
    case url
    case file
}

public enum ClipSortMode: String, Codable, CaseIterable, Sendable {
    case recent
    case groupedByType
    case mostPasted
}

public struct Pinboard: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public var name: String
    public var sortOrder: Int

    public init(id: String = UUID().uuidString, name: String, sortOrder: Int = 0) {
        self.id = id
        self.name = name
        self.sortOrder = sortOrder
    }
}

public struct ClipItem: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let contentHash: String
    public var kind: ClipKind
    public var title: String?
    public var plainText: String?
    public var ocrText: String?
    public var blobHash: String?
    public var blobUTI: String?
    public var sourceAppBundleID: String?
    public var sourceAppName: String?
    public var pinboardID: String?
    public var pasteCount: Int
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: String = UUID().uuidString,
        contentHash: String,
        kind: ClipKind,
        title: String? = nil,
        plainText: String? = nil,
        ocrText: String? = nil,
        blobHash: String? = nil,
        blobUTI: String? = nil,
        sourceAppBundleID: String? = nil,
        sourceAppName: String? = nil,
        pinboardID: String? = nil,
        pasteCount: Int = 0,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.contentHash = contentHash
        self.kind = kind
        self.title = title
        self.plainText = plainText
        self.ocrText = ocrText
        self.blobHash = blobHash
        self.blobUTI = blobUTI
        self.sourceAppBundleID = sourceAppBundleID
        self.sourceAppName = sourceAppName
        self.pinboardID = pinboardID
        self.pasteCount = pasteCount
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public struct ClipDraft: Sendable {
    public var kind: ClipKind
    public var title: String?
    public var plainText: String?
    public var ocrText: String?
    public var blobData: Data?
    public var blobUTI: String?
    public var sourceAppBundleID: String?
    public var sourceAppName: String?
    public var pinboardID: String?

    public init(
        kind: ClipKind,
        title: String? = nil,
        plainText: String? = nil,
        ocrText: String? = nil,
        blobData: Data? = nil,
        blobUTI: String? = nil,
        sourceAppBundleID: String? = nil,
        sourceAppName: String? = nil,
        pinboardID: String? = nil
    ) {
        self.kind = kind
        self.title = title
        self.plainText = plainText
        self.ocrText = ocrText
        self.blobData = blobData
        self.blobUTI = blobUTI
        self.sourceAppBundleID = sourceAppBundleID
        self.sourceAppName = sourceAppName
        self.pinboardID = pinboardID
    }
}
