import Foundation
import Testing
@testable import WaitPasteCore

@Suite("QuickInfo Tests")
struct QuickInfoTests {
    @Test("Matches keywords and builds FIFO Paste Stack group")
    func matchingAndGroupStack() throws {
        let fields = [
            QuickInfoField(label: "Email", keywords: ["email", "mail"], value: "alex@example.com", group: "Contact"),
            QuickInfoField(label: "Street", keywords: ["addr", "address", "street"], value: "123 Lake Rd", group: "Address"),
            QuickInfoField(label: "ZIP", keywords: ["zip", "postal"], value: "98607", group: "Address")
        ]

        let addrMatches = QuickInfoStore.matching("addr", in: fields)
        #expect(addrMatches.map(\.label) == ["Street", "ZIP"])

        let zipMatches = QuickInfoStore.matching("zip", in: fields)
        #expect(zipMatches.map(\.value) == ["98607"])

        let addressStack = QuickInfoStore.clipItems(forGroup: "Address", in: fields)
        #expect(addressStack.map(\.plainText) == ["123 Lake Rd", "98607"])

        var stack = PasteStack(order: .fifo)
        stack.enqueueAll(addressStack)
        #expect(stack.popNext()?.plainText == "123 Lake Rd")
        #expect(stack.popNext()?.plainText == "98607")
    }
}
