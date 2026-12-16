import Foundation

public struct ReleaseInfo: Codable, Equatable, Sendable {
    public let version: String
    public let htmlURL: URL
    public let dmgURL: URL?

    public init(version: String, htmlURL: URL, dmgURL: URL? = nil) {
        self.version = version
        self.htmlURL = htmlURL
        self.dmgURL = dmgURL
    }
}

public enum UpdateChecker {
    private struct GitHubAsset: Decodable {
        let name: String
        let browser_download_url: URL
    }

    private struct GitHubRelease: Decodable {
        let tag_name: String
        let html_url: URL
        let assets: [GitHubAsset]
    }

    public static func parseVersion(_ raw: String) -> [Int] {
        let cleaned = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "^v", with: "", options: .regularExpression)
        return cleaned.split(separator: ".").compactMap { Int($0) }
    }

    public static func isNewer(_ candidate: String, than current: String) -> Bool {
        let a = parseVersion(candidate)
        let b = parseVersion(current)
        let maxCount = max(a.count, b.count)
        for i in 0..<maxCount {
            let av = i < a.count ? a[i] : 0
            let bv = i < b.count ? b[i] : 0
            if av != bv { return av > bv }
        }
        return false
    }

    public static func parseGitHubRelease(_ data: Data) throws -> ReleaseInfo {
        let release = try JSONDecoder().decode(GitHubRelease.self, from: data)
        let dmg = release.assets.first { $0.name.lowercased().hasSuffix(".dmg") }?.browser_download_url
        return ReleaseInfo(version: release.tag_name, htmlURL: release.html_url, dmgURL: dmg)
    }

    public static func fetchLatestRelease(repo: String = "bobber205/wait-paste") async throws -> ReleaseInfo {
        guard let url = URL(string: "https://api.github.com/repos/\(repo)/releases/latest") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 15
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try parseGitHubRelease(data)
    }
}
