import Foundation
import Testing
@testable import WaitPasteCore

@Suite("PasteTransform Tests")
struct TransformTests {
    @Test("All text transforms produce expected output")
    func allTransforms() {
        #expect(PasteTransform.trimWhitespace.apply(to: "  hello \n ") == "hello")
        #expect(PasteTransform.unwrapLines.apply(to: "line one\n  line two\n\nline three") == "line one line two line three")
        #expect(PasteTransform.prettyJSON.apply(to: "{\"b\":2,\"a\":1}").contains("\"a\" : 1"))
        #expect(PasteTransform.base64Decode.apply(to: "aGVsbG8=") == "hello")
        #expect(PasteTransform.slugify.apply(to: "Hello, WaitPaste 2026!") == "hello-waitpaste-2026")
        #expect(PasteTransform.extractURLs.apply(to: "Visit https://example.com and https://wait.dev now") == "https://example.com\nhttps://wait.dev")
        #expect(PasteTransform.wrapCodeFence.apply(to: "let x = 1") == "```\nlet x = 1\n```")
    }
}
