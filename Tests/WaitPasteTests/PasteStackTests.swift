import Foundation
import Testing
@testable import WaitPasteCore

@Suite("PasteStack Tests")
struct PasteStackTests {
    private func makeItem(_ text: String) -> ClipItem {
        ClipItem(contentHash: BlobStore.sha256Hex(Data(text.utf8)), kind: .text, plainText: text)
    }

    @Test("FIFO ordering pops in first-in first-out order")
    func fifoOrdering() {
        var stack = PasteStack(order: .fifo)
        stack.enqueueAll([makeItem("one"), makeItem("two"), makeItem("three")])

        #expect(stack.count == 3)
        #expect(stack.nextItem?.plainText == "one")
        #expect(stack.popNext()?.plainText == "one")
        #expect(stack.popNext()?.plainText == "two")
        #expect(stack.popNext()?.plainText == "three")
        #expect(stack.popNext() == nil)
        #expect(stack.isEmpty)
    }

    @Test("LIFO ordering pops in last-in first-out order")
    func lifoOrdering() {
        var stack = PasteStack(order: .lifo)
        stack.enqueue(makeItem("first"))
        stack.enqueue(makeItem("second"))

        #expect(stack.orderedItems.map(\.plainText) == ["second", "first"])
        #expect(stack.popNext()?.plainText == "second")
        #expect(stack.popNext()?.plainText == "first")
    }
}
