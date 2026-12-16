import Foundation

public struct PasteboardSnapshot: Sendable {
    public var plainText: String?
    public var fileURLs: [URL]
    public var hasImage: Bool
    public var imageUTI: String?
    public var imagePixelWidth: Int?
    public var imagePixelHeight: Int?
    public var pasteboardTypes: Set<String>
    public var sourceAppBundleID: String?
    public var sourceAppName: String?

    public init(
        plainText: String? = nil,
        fileURLs: [URL] = [],
        hasImage: Bool = false,
        imageUTI: String? = nil,
        imagePixelWidth: Int? = nil,
        imagePixelHeight: Int? = nil,
        pasteboardTypes: Set<String> = [],
        sourceAppBundleID: String? = nil,
        sourceAppName: String? = nil
    ) {
        self.plainText = plainText
        self.fileURLs = fileURLs
        self.hasImage = hasImage
        self.imageUTI = imageUTI
        self.imagePixelWidth = imagePixelWidth
        self.imagePixelHeight = imagePixelHeight
        self.pasteboardTypes = pasteboardTypes
        self.sourceAppBundleID = sourceAppBundleID
        self.sourceAppName = sourceAppName
    }
}

public enum ContentClassifier {
    private static let screenshotBundleIDs: Set<String> = [
        "com.apple.screencaptureui",
        "com.apple.screencapture",
        "cc.ffitch.shottr",
        "pl.maketheweb.cleanshotx",
        "com.cleanshot.CleanShotX"
    ]

    private static let screenshotAppNames: Set<String> = [
        "screencapture",
        "screenshot",
        "cleanshot x",
        "shottr",
        "monosnap",
        "skitch"
    ]

    private static let codeBundleIDs: Set<String> = [
        "com.apple.dt.Xcode",
        "com.microsoft.VSCode",
        "com.todesktop.230313mzl4w4u92", // Cursor
        "dev.zed.Zed",
        "com.googlecode.iterm2",
        "com.apple.Terminal",
        "dev.warp.Warp-Stable",
        "com.mitchellh.ghostty"
    ]

    public static func classify(_ snapshot: PasteboardSnapshot) -> ClipKind {
        // 1. Files (unless it's a single screenshot image file)
        if !snapshot.fileURLs.isEmpty {
            if snapshot.fileURLs.count == 1, isScreenshotFilename(snapshot.fileURLs[0].lastPathComponent) {
                return .screenshot
            }
            return .file
        }

        // 2. Images & Screenshots
        if snapshot.hasImage {
            return isScreenshot(snapshot) ? .screenshot : .image
        }

        // 3. Text-based classification (URL, Code, Text)
        guard let raw = snapshot.plainText?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return .text
        }

        if isSingleURL(raw) {
            return .url
        }

        if looksLikeCode(raw, sourceAppBundleID: snapshot.sourceAppBundleID) {
            return .code
        }

        return .text
    }

    public static func isScreenshot(_ snapshot: PasteboardSnapshot) -> Bool {
        if let bundle = snapshot.sourceAppBundleID, screenshotBundleIDs.contains(bundle) {
            return true
        }
        if let name = snapshot.sourceAppName?.lowercased(), screenshotAppNames.contains(name) {
            return true
        }
        if snapshot.pasteboardTypes.contains("com.apple.is-screenshot") {
            return true
        }
        // macOS Cmd+Ctrl+Shift+4 writes public.png / public.tiff with no source URL
        if snapshot.imageUTI == "public.png",
           !snapshot.pasteboardTypes.contains("public.url"),
           !snapshot.pasteboardTypes.contains("public.html"),
           let w = snapshot.imagePixelWidth, let h = snapshot.imagePixelHeight,
           w >= 100, h >= 100 {
            // Heuristic: PNG copied directly from screen capture tools without HTML/URL context
            if snapshot.sourceAppBundleID == nil || snapshot.sourceAppBundleID == "com.apple.Preview" {
                return true
            }
        }
        return false
    }

    private static func isScreenshotFilename(_ name: String) -> Bool {
        let lower = name.lowercased()
        let isImageExt = lower.hasSuffix(".png") || lower.hasSuffix(".jpg") || lower.hasSuffix(".jpeg") || lower.hasSuffix(".heic")
        return isImageExt && (lower.hasPrefix("screenshot ") || lower.hasPrefix("screen shot ") || lower.hasPrefix("cleanshot "))
    }

    private static func isSingleURL(_ text: String) -> Bool {
        guard !text.contains("\n"), !text.contains(" ") else { return false }
        guard let url = URL(string: text),
              let scheme = url.scheme?.lowercased(),
              ["http", "https", "mailto", "file"].contains(scheme),
              url.host != nil || scheme == "mailto" || scheme == "file" else {
            return false
        }
        return true
    }

    public static func looksLikeCode(_ text: String, sourceAppBundleID: String? = nil) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        // JSON object or array
        if (trimmed.hasPrefix("{") && trimmed.hasSuffix("}")) || (trimmed.hasPrefix("[") && trimmed.hasSuffix("]")) {
            if let data = trimmed.data(using: .utf8),
               (try? JSONSerialization.jsonObject(with: data)) != nil {
                return true
            }
        }

        // Markdown code fence or diff
        if trimmed.hasPrefix("```") || trimmed.hasPrefix("diff --git ") || trimmed.hasPrefix("@@ ") {
            return true
        }

        // Common code keywords / syntax signals
        let codePatterns = [
            "func ", "struct ", "class ", "enum ", "protocol ", "import ",
            "const ", "let ", "var ", "function ", "export ", "return ",
            "def ", "async def ", "SELECT ", "INSERT INTO ", "CREATE TABLE ",
            "#!/bin/", "=>", "->", "::", "&&", "||", "!="
        ]
        var score = 0
        for pattern in codePatterns where trimmed.contains(pattern) {
            score += 1
        }
        if trimmed.contains("{") && trimmed.contains("}") { score += 1 }
        if trimmed.contains(";") && trimmed.contains("\n") { score += 1 }
        if let bundle = sourceAppBundleID, codeBundleIDs.contains(bundle), score >= 1 {
            return true
        }
        return score >= 2
    }
}
