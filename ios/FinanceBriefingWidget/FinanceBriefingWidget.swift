import WidgetKit
import SwiftUI

// MARK: - Timeline

struct BriefingEntry: TimelineEntry {
    let date: Date
    let story: Story?
    let image: Image?
}

struct BriefingProvider: TimelineProvider {
    func placeholder(in context: Context) -> BriefingEntry {
        BriefingEntry(date: .now, story: .sample, image: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (BriefingEntry) -> Void) {
        completion(BriefingEntry(date: .now, story: BriefingAPI.cachedBriefing()?.topStory ?? .sample, image: nil))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BriefingEntry>) -> Void) {
        Task {
            // Prefer fresh data; fall back to the App Group cache.
            let briefing = (try? await BriefingAPI.fetchToday()) ?? BriefingAPI.cachedBriefing()
            let story = briefing?.topStory
            let image = await loadImage(for: story)
            let entry = BriefingEntry(date: .now, story: story, image: image)

            // Refresh hourly; the 9am briefing will be picked up shortly after it lands.
            let next = Calendar.current.date(byAdding: .hour, value: 1, to: .now)!
            completion(Timeline(entries: [entry], policy: .after(next)))
        }
    }

    /// Widgets can't use AsyncImage — fetch and downscale the image up front.
    private func loadImage(for story: Story?) async -> Image? {
        guard let url = story?.imageURL,
              let (data, _) = try? await URLSession.shared.data(from: url),
              let uiImage = UIImage(data: data) else { return nil }
        return Image(uiImage: uiImage)
    }
}

// MARK: - Views

struct BriefingWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: BriefingEntry

    var body: some View {
        content
            .containerBackground(for: .widget) {
                Color(red: 0.961, green: 0.953, blue: 0.941) // #F5F3F0
            }
            // Tapping opens the app at the top story.
            .widgetURL(URL(string: "financebriefing://story/\(entry.story?.id ?? "")"))
    }

    private let charcoal = Color(red: 0.102, green: 0.102, blue: 0.102)
    private let terracotta = Color(red: 0.851, green: 0.467, blue: 0.341)

    @ViewBuilder
    private var content: some View {
        if let story = entry.story {
            switch family {
            case .systemSmall: small(story)
            default: medium(story)
            }
        } else {
            Text("Your briefing arrives at 9am")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(charcoal.opacity(0.55))
        }
    }

    /// Small: accent mark + headline only. No clutter.
    private func small(_ story: Story) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            accentLabel(story)
            Text(story.headline)
                .font(.system(size: 14, weight: .semibold, design: .serif))
                .foregroundStyle(charcoal)
                .lineSpacing(2)
                .lineLimit(5)
            Spacer(minLength: 0)
        }
    }

    /// Medium: headline beside the story image.
    private func medium(_ story: Story) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                accentLabel(story)
                Text(story.headline)
                    .font(.system(size: 15, weight: .semibold, design: .serif))
                    .foregroundStyle(charcoal)
                    .lineSpacing(2)
                    .lineLimit(4)
                Spacer(minLength: 0)
                Text(story.source)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(charcoal.opacity(0.55))
            }
            if let image = entry.image {
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 96, height: 96)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
        }
    }

    private func accentLabel(_ story: Story) -> some View {
        HStack(spacing: 6) {
            Rectangle()
                .fill(terracotta)
                .frame(width: 14, height: 2)
            Text(story.category.uppercased())
                .font(.system(size: 10, weight: .semibold))
                .kerning(1.2)
                .foregroundStyle(terracotta)
        }
    }
}

// MARK: - Widget

@main
struct FinanceBriefingWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "FinanceBriefingWidget", provider: BriefingProvider()) { entry in
            BriefingWidgetView(entry: entry)
        }
        .configurationDisplayName("Morning Briefing")
        .description("Today's top finance story, curated each morning.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Sample data

extension Story {
    static let sample = Story(
        id: "sample",
        headline: "Central banks signal a longer path back to neutral rates",
        paragraphs: [],
        source: "Financial Times",
        sourceURL: URL(string: "https://ft.com")!,
        imageURL: nil,
        category: "banking"
    )
}
