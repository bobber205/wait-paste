import Foundation

public enum SlackRTFFormatter {
    public static let slackBundleID = "com.tinyspeck.slackmacgap"

    public static func isSlack(bundleID: String?) -> Bool {
        bundleID == slackBundleID
    }

    public static func escapeRTF(_ text: String) -> String {
        var out = ""
        out.reserveCapacity(text.count)
        for ch in text {
            switch ch {
            case "\\": out += "\\\\"
            case "{": out += "\\{"
            case "}": out += "\\}"
            case "\n": out += "\\line\n"
            default:
                if let ascii = ch.asciiValue, ascii >= 32, ascii < 127 {
                    out.append(ch)
                } else {
                    for scalar in ch.unicodeScalars {
                        out += "\\u\(Int32(scalar.value))?"
                    }
                }
            }
        }
        return out
    }

    public static func makeRTF(from text: String, kind: ClipKind) -> Data {
        let header = "{\\rtf1\\ansi\\ansicpg1252\\cocoartf2761{\\fonttbl\\f0\\fswiss\\fcharset0 Helvetica;\\f1\\fnil\\fcharset0 Menlo-Regular;}\\f0\\fs26 "
        let body: String
        if kind == .code {
            body = "{\\f1\\fs24 \(escapeRTF(text))}"
        } else {
            body = formatRichLines(text)
        }
        return Data((header + body + "}").utf8)
    }

    private static func formatRichLines(_ text: String) -> String {
        let lines = text.components(separatedBy: "\n")
        return lines.map { line -> String in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") {
                let itemText = String(trimmed.dropFirst(2))
                return "\\bullet  \(formatInline(itemText))"
            }
            return formatInline(line)
        }.joined(separator: "\\line\n")
    }

    private static func formatInline(_ line: String) -> String {
        var escaped = escapeRTF(line)
        // Bold **text**
        escaped = escaped.replacingOccurrences(
            of: #"\*\*([^*]+)\*\*"#,
            with: #"{\\b $1}"#,
            options: .regularExpression
        )
        // Italic *text*
        escaped = escaped.replacingOccurrences(
            of: #"\*([^*]+)\*"#,
            with: #"{\\i $1}"#,
            options: .regularExpression
        )
        // Inline code `text`
        escaped = escaped.replacingOccurrences(
            of: #"`([^`]+)`"#,
            with: #"{\\f1 $1}"#,
            options: .regularExpression
        )
        return escaped
    }

    public static func escapeHTML(_ text: String) -> String {
        text
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
    }

    public static func makeHTML(from text: String, kind: ClipKind) -> Data {
        if kind == .code {
            return Data("<pre><code>\(escapeHTML(text))</code></pre>".utf8)
        }
        var html = ""
        var inList = false
        for line in text.components(separatedBy: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") {
                if !inList { html += "<ul>"; inList = true }
                html += "<li>\(formatInlineHTML(String(trimmed.dropFirst(2))))</li>"
            } else {
                if inList { html += "</ul>"; inList = false }
                html += "<p>\(formatInlineHTML(line))</p>"
            }
        }
        if inList { html += "</ul>" }
        return Data(html.utf8)
    }

    private static func formatInlineHTML(_ line: String) -> String {
        var s = escapeHTML(line)
        s = s.replacingOccurrences(of: #"\*\*([^*]+)\*\*"#, with: "<strong>$1</strong>", options: .regularExpression)
        s = s.replacingOccurrences(of: #"\*([^*]+)\*"#, with: "<em>$1</em>", options: .regularExpression)
        s = s.replacingOccurrences(of: #"`([^`]+)`"#, with: "<code>$1</code>", options: .regularExpression)
        return s
    }
}
