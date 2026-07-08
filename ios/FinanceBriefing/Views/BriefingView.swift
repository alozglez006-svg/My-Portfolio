import SwiftUI

/// Root screen: a vertical pager of today's curated stories.
/// Swipe up/down to move between stories; each story scrolls internally.
struct BriefingView: View {
    @EnvironmentObject private var viewModel: BriefingViewModel

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            switch viewModel.state {
            case .loading:
                ProgressView()
                    .tint(Theme.accent)

            case .failed(let message):
                errorView(message)

            case .loaded:
                if let briefing = viewModel.briefing {
                    storyPager(briefing)
                }
            }
        }
    }

    private func storyPager(_ briefing: Briefing) -> some View {
        TabView(selection: $viewModel.currentIndex) {
            ForEach(Array(briefing.stories.enumerated()), id: \.element.id) { index, story in
                StoryView(
                    story: story,
                    position: index + 1,
                    total: briefing.stories.count,
                    date: briefing.date
                )
                .tag(index)
                .rotationEffect(.degrees(-90)) // counter-rotate pages…
                .frame(width: UIScreen.main.bounds.width,
                       height: UIScreen.main.bounds.height)
            }
        }
        .frame(width: UIScreen.main.bounds.height,
               height: UIScreen.main.bounds.width)
        .rotationEffect(.degrees(90)) // …so the TabView pages vertically
        .frame(width: UIScreen.main.bounds.width,
               height: UIScreen.main.bounds.height)
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
        .refreshable { await viewModel.refresh() }
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Text(message)
                .font(Theme.body)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            Button("Retry") {
                Task { await viewModel.refresh() }
            }
            .font(Theme.meta)
            .foregroundStyle(Theme.accent)
        }
        .padding(Theme.margin)
    }
}
