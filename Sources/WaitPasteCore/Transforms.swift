import Foundation

public enum PasteTransform: String, CaseIterable, Identifiable, Sendable {
    case trimWhitespace = "Trim Whitespace"
    case unwrapLines = "Unwrap Lines"
    case prettyJSON = "Pretty-Print JSON"
    case base64Decode = "Base64 Decode"
    case slugify = "Slugify"
    case extractURLs = "Extract URLs"
    case wrapCodeFence = "Wrap in Code Fence"

    public var id: String { rawValue }

    public func apply(to text: String) -> String {
        switch self {
        case .trimWhitespace:
            return text.trimmingCharacters(in: .whitespacesAndNewlines)

        case .unwrapLines:
            return text
                .components(separatedBy: .newlines)
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
                .joined(separator: " ")

        case .prettyJSON:
            guard let data = text.data(using: .utf8),
                  let obj = try? JSONSerialization.jsonObject(with: data),
                  let pretty = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                  let str = String(data: pretty, encoding: .utf8) else {
                return text
            }
            return str

        case .base64Decode:
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let data = Data(base64Encoded: trimmed),
                  let decoded = String(data: data, encoding: .utf8) else {
                return text
            }
            return decoded

        case .slugify:
            let lowered = text.lowercased()
            let allowed = lowered.map { ch -> Character in
                (ch.isLetter || ch.isNumber) ? ch : "-"
            }
            return String(allowed)
                .split(separator: "-", omittingEmptySubsequences: true)
                .joined(separator: "-")

        case .extractURLs:
            guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else {
                return text
            }
            let range = NSRange(text.startIndex..., in: text)
            let urls = detector.matches(in: text, range: range).compactMap { $0.url?.absoluteString }
            return urls.isEmpty ? text : urls.joined(separator: "\n")

        case .wrapCodeFence:
            return "```\n\(text)\n```"
        }
    }
}
