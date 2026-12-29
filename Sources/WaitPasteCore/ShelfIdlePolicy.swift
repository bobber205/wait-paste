import Foundation

/// Tracks when the shelf was last dismissed and decides whether the next open
/// should reset to the beginning of the Clipboard list.
public struct ShelfIdlePolicy: Sendable {
    public let timeout: TimeInterval
    public private(set) var lastHiddenAt: Date?

    public init(timeout: TimeInterval = 300) {
        self.timeout = timeout
    }

    public mutating func recordHide(at now: Date = Date()) {
        lastHiddenAt = now
    }

    public func shouldResetOnShow(at now: Date = Date()) -> Bool {
        guard let lastHiddenAt else { return true }
        return now.timeIntervalSince(lastHiddenAt) >= timeout
    }
}
