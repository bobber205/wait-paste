import Foundation
import Testing
@testable import WaitPasteCore

@Suite("ContentClassifier and PrivacyFilter Tests")
struct ClassifierAndPrivacyTests {
    @Test("Classifies screenshots vs regular images")
    func screenshotVsImage() {
        let macShot = PasteboardSnapshot(
            hasImage: true,
            imageUTI: "public.png",
            imagePixelWidth: 1440,
            imagePixelHeight: 900,
            sourceAppBundleID: "com.apple.screencaptureui",
            sourceAppName: "Screenshot"
        )
        #expect(ContentClassifier.classify(macShot) == .screenshot)

        let shotFile = PasteboardSnapshot(
            fileURLs: [URL(fileURLWithPath: "/Users/alex/Desktop/Screenshot 2026-12-16 at 10.00.00 AM.png")]
        )
        #expect(ContentClassifier.classify(shotFile) == .screenshot)

        let slackFrontmostShot = PasteboardSnapshot(
            hasImage: true,
            imageUTI: "public.png",
            imagePixelWidth: 1200,
            imagePixelHeight: 800,
            pasteboardTypes: ["public.png", "public.tiff"],
            sourceAppBundleID: "com.tinyspeck.slackmacgap",
            sourceAppName: "Slack"
        )
        #expect(ContentClassifier.classify(slackFrontmostShot) == .screenshot)

        let webImage = PasteboardSnapshot(
            hasImage: true,
            imageUTI: "public.jpeg",
            imagePixelWidth: 800,
            imagePixelHeight: 600,
            pasteboardTypes: ["public.url", "public.html"],
            sourceAppBundleID: "com.apple.Safari",
            sourceAppName: "Safari"
        )
        #expect(ContentClassifier.classify(webImage) == .image)
    }

    @Test("Classifies URLs, code, files, and regular text")
    func urlCodeFileAndText() {
        #expect(ContentClassifier.classify(PasteboardSnapshot(plainText: "https://wait-home.bobber205.workers.dev")) == .url)
        #expect(ContentClassifier.classify(PasteboardSnapshot(plainText: "{\"ok\": true, \"count\": 3}")) == .code)
        #expect(ContentClassifier.classify(PasteboardSnapshot(plainText: "func greet() -> String {\n    return \"hi\"\n}")) == .code)
        #expect(ContentClassifier.classify(PasteboardSnapshot(plainText: "Pick up groceries after school")) == .text)
        #expect(ContentClassifier.classify(PasteboardSnapshot(fileURLs: [URL(fileURLWithPath: "/tmp/report.pdf")])) == .file)
    }

    @Test("PrivacyFilter blocks concealed pasteboard types and password managers")
    func privacyFilterExclusions() {
        let filter = PrivacyFilter()

        #expect(filter.shouldIgnore(pasteboardTypes: ["public.utf8-plain-text", "org.nspasteboard.ConcealedType"], sourceAppBundleID: "com.apple.Safari"))
        #expect(filter.shouldIgnore(pasteboardTypes: ["org.nspasteboard.TransientType"], sourceAppBundleID: nil))
        #expect(filter.shouldIgnore(pasteboardTypes: ["public.utf8-plain-text"], sourceAppBundleID: "com.1password.1password"))
        #expect(filter.shouldIgnore(pasteboardTypes: ["public.utf8-plain-text"], sourceAppBundleID: "com.apple.Passwords"))

        #expect(!filter.shouldIgnore(pasteboardTypes: ["public.utf8-plain-text"], sourceAppBundleID: "com.apple.Notes"))
    }
}
