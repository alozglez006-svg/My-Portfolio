import Foundation
import SwiftUI

@MainActor
final class BriefingViewModel: ObservableObject {
    enum State: Equatable {
        case loading
        case loaded
        case failed(String)
    }

    @Published var state: State = .loading
    @Published var briefing: Briefing?
    /// Index of the story currently on screen (drives the pager).
    @Published var currentIndex: Int = 0

    init() {
        // Show the cached briefing instantly, then refresh.
        if let cached = BriefingAPI.cachedBriefing() {
            briefing = cached
            state = .loaded
        }
        Task { await refresh() }
    }

    func refresh() async {
        if briefing == nil { state = .loading }
        do {
            briefing = try await BriefingAPI.fetchToday()
            state = .loaded
        } catch {
            if briefing == nil {
                state = .failed("Couldn't load today's briefing. Pull to retry.")
            }
        }
    }

    func jumpToTopStory() {
        currentIndex = 0
    }

    /// financebriefing://story/<id>
    func handleDeepLink(_ url: URL) {
        guard url.scheme == "financebriefing", url.host == "story",
              let id = url.pathComponents.dropFirst().first,
              let index = briefing?.stories.firstIndex(where: { $0.id == id })
        else {
            jumpToTopStory()
            return
        }
        currentIndex = index
    }
}
