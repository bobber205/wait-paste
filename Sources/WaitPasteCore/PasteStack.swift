import Foundation

public enum PasteStackOrder: String, Codable, CaseIterable, Sendable {
    case fifo = "FIFO"
    case lifo = "LIFO"
}

public struct PasteStack: Equatable, Sendable {
    public var order: PasteStackOrder
    public private(set) var items: [ClipItem]

    public init(order: PasteStackOrder = .fifo, items: [ClipItem] = []) {
        self.order = order
        self.items = items
    }

    public var isEmpty: Bool { items.isEmpty }
    public var count: Int { items.count }

    public var orderedItems: [ClipItem] {
        order == .fifo ? items : items.reversed()
    }

    public var nextItem: ClipItem? {
        order == .fifo ? items.first : items.last
    }

    public mutating func enqueue(_ item: ClipItem) {
        items.append(item)
    }

    public mutating func enqueueAll(_ newItems: [ClipItem]) {
        items.append(contentsOf: newItems)
    }

    @discardableResult
    public mutating func popNext() -> ClipItem? {
        guard !items.isEmpty else { return nil }
        return order == .fifo ? items.removeFirst() : items.removeLast()
    }

    public mutating func remove(id: String) {
        items.removeAll { $0.id == id }
    }

    public mutating func clear() {
        items.removeAll()
    }
}
