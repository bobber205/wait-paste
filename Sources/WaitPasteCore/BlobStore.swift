import Foundation
import CryptoKit

public struct BlobStore: Sendable {
    public let directory: URL

    public init(directory: URL) throws {
        self.directory = directory
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    public static func sha256Hex(_ data: Data) -> String {
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    public func write(_ data: Data) throws -> String {
        let hash = Self.sha256Hex(data)
        let url = directory.appendingPathComponent(hash)
        if !FileManager.default.fileExists(atPath: url.path) {
            try data.write(to: url, options: .atomic)
        }
        return hash
    }

    public func read(_ hash: String) throws -> Data {
        let url = directory.appendingPathComponent(hash)
        return try Data(contentsOf: url)
    }

    public func exists(_ hash: String) -> Bool {
        FileManager.default.fileExists(atPath: directory.appendingPathComponent(hash).path)
    }

    public func pruneOrphans(keeping activeHashes: Set<String>) throws {
        let files = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        for file in files where !activeHashes.contains(file.lastPathComponent) {
            try? FileManager.default.removeItem(at: file)
        }
    }
}
