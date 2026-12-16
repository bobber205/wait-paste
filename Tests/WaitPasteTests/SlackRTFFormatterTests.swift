import Foundation
import Testing
@testable import WaitPasteCore

@Suite("SlackRTFFormatter Tests")
struct SlackRTFFormatterTests {
    @Test("Detects Slack bundle ID")
    func detectsSlack() {
        #expect(SlackRTFFormatter.isSlack(bundleID: "com.tinyspeck.slackmacgap"))
        #expect(!SlackRTFFormatter.isSlack(bundleID: "com.apple.Safari"))
    }

    @Test("Formats bold, italic, bullets, and code into valid RTF")
    func formatsRTF() throws {
        let rich = try #require(String(data: SlackRTFFormatter.makeRTF(from: "- **Bold** and *italic* `code`", kind: .text), encoding: .utf8))
        #expect(rich.hasPrefix("{\\rtf1"))
        #expect(rich.contains("\\bullet"))
        #expect(rich.contains("{\\b Bold}"))
        #expect(rich.contains("{\\i italic}"))
        #expect(rich.contains("{\\f1 code}"))

        let code = try #require(String(data: SlackRTFFormatter.makeRTF(from: "let x = { 1 }", kind: .code), encoding: .utf8))
        #expect(code.contains("\\f1"))
        #expect(code.contains("\\{ 1 \\}"))
    }

    @Test("Formats bold, italic, bullets, and code into Slack-friendly HTML")
    func formatsHTML() throws {
        let rich = try #require(String(data: SlackRTFFormatter.makeHTML(from: "- **Bold** and *italic* `code`\n- Second <item>", kind: .text), encoding: .utf8))
        #expect(rich == "<ul><li><strong>Bold</strong> and <em>italic</em> <code>code</code></li><li>Second &lt;item&gt;</li></ul>")

        let code = try #require(String(data: SlackRTFFormatter.makeHTML(from: "a < b && c > d", kind: .code), encoding: .utf8))
        #expect(code == "<pre><code>a &lt; b &amp;&amp; c &gt; d</code></pre>")
    }
}
