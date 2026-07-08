import Foundation

/// Client for the briefing backend. Shared between the app and the widget.
/// The widget also reads the last-cached briefing from the shared App Group
/// container so it can render without a network round trip.
struct BriefingAPI {
    /// Set to your deployed backend URL.
    static var baseURL = URL(string: "https://YOUR-BACKEND.example.com")!

    /// App Group shared between app and widget — configure in both targets.
    static let appGroupID = "group.com.yourname.financebriefing"

    private static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    // MARK: - Network

    /// Fetches today's briefing and caches it for the widget.
    static func fetchToday() async throws -> Briefing {
        let url = baseURL.appendingPathComponent("api/briefing/today")
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        let briefing = try decoder.decode(Briefing.self, from: data)
        cache(briefing: briefing, rawData: data)
        return briefing
    }

    // MARK: - App Group cache

    private static var cacheFile: URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: appGroupID)?
            .appendingPathComponent("briefing.json")
    }

    static func cache(briefing: Briefing, rawData: Data) {
        guard let file = cacheFile else { return }
        try? rawData.write(to: file, options: .atomic)
    }

    static func cachedBriefing() -> Briefing? {
        guard let file = cacheFile,
              let data = try? Data(contentsOf: file) else { return nil }
        return try? decoder.decode(Briefing.self, from: data)
    }
}
