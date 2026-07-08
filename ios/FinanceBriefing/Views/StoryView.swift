import SwiftUI

/// One curated story: metadata, headline, optional image, narrative prose,
/// and source attribution with a link to the original.
struct StoryView: View {
    let story: Story
    let position: Int
    let total: Int
    let date: String

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                header
                    .padding(.top, 72)
                    .padding(.bottom, 28)

                Text(story.headline)
                    .font(Theme.headline())
                    .foregroundStyle(Theme.text)
                    .lineSpacing(4)
                    .padding(.bottom, 24)

                if let imageURL = story.imageURL {
                    storyImage(imageURL)
                        .padding(.bottom, 28)
                }

                prose
                    .padding(.bottom, 32)

                attribution
                    .padding(.bottom, 24)

                pagePosition
                    .padding(.bottom, 48)
            }
            .padding(.horizontal, Theme.margin)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Theme.background)
    }

    // MARK: - Sections

    private var header: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(Theme.accent)
                .frame(width: 20, height: 2)
            Text(story.category.uppercased())
                .font(Theme.label)
                .kerning(1.5)
                .foregroundStyle(Theme.accent)
            Spacer()
            Text(formattedDate)
                .font(Theme.meta)
                .foregroundStyle(Theme.textSecondary)
        }
    }

    private func storyImage(_ url: URL) -> some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            default:
                Theme.surface
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 210)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private var prose: some View {
        VStack(alignment: .leading, spacing: Theme.paragraphSpacing) {
            ForEach(Array(story.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph)
                    .font(Theme.body)
                    .foregroundStyle(Theme.text.opacity(0.9))
                    .lineSpacing(7)
            }
        }
    }

    private var attribution: some View {
        VStack(alignment: .leading, spacing: 12) {
            Rectangle()
                .fill(Theme.separator)
                .frame(height: 1)
            Link(destination: story.sourceURL) {
                HStack(spacing: 6) {
                    Text("Source: \(story.source)")
                        .font(Theme.meta)
                        .foregroundStyle(Theme.textSecondary)
                    Text("Read original →")
                        .font(Theme.meta)
                        .foregroundStyle(Theme.accent)
                }
            }
        }
    }

    private var pagePosition: some View {
        HStack {
            Spacer()
            Text("\(position) of \(total)")
                .font(Theme.meta)
                .foregroundStyle(Theme.textSecondary.opacity(0.6))
            Spacer()
        }
    }

    private var formattedDate: String {
        let parser = DateFormatter()
        parser.dateFormat = "yyyy-MM-dd"
        guard let parsed = parser.date(from: date) else { return date }
        let display = DateFormatter()
        display.dateFormat = "MMMM d"
        return display.string(from: parsed)
    }
}

#Preview {
    StoryView(
        story: Story(
            id: "preview",
            headline: "Central banks signal a longer path back to neutral rates",
            paragraphs: [
                "Central banks in the U.S. and Europe pushed back this week against hopes for quick interest-rate cuts. When a central bank cuts rates, borrowing money gets cheaper, which usually speeds the economy up. Policymakers are holding off because \"services inflation\" — price increases in things like restaurants, haircuts, and insurance, as opposed to physical goods — is still running higher than they'd like.",
                "This matters for banks through something called the net interest margin: the gap between what a bank pays depositors for holding their money and what it charges borrowers for loans. Higher rates for longer keep that gap wide, which is good for bank profits even as it makes borrowing more expensive for everyone else.",
                "The area to watch is commercial real estate — office buildings and similar properties bought with loans that eventually come due and need to be refinanced. Regional banks, which are smaller and hold more of these loans relative to their size than giant banks like JPMorgan, are the most exposed if borrowers can't refinance at today's higher rates."
            ],
            source: "Financial Times",
            sourceURL: URL(string: "https://ft.com")!,
            imageURL: nil,
            category: "banking"
        ),
        position: 1,
        total: 5,
        date: "2026-07-08"
    )
}
