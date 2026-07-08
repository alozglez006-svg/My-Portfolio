import Foundation

/// One curated story: a written 2–3 paragraph insight, not just a headline.
struct Story: Identifiable, Codable, Equatable {
    let id: String
    let headline: String
    /// Narrative prose explaining the key insight, as paragraphs.
    let paragraphs: [String]
    /// Publication name, e.g. "Financial Times"
    let source: String
    /// Link to the original article
    let sourceURL: URL
    /// Optional lead image for the story
    let imageURL: URL?
    /// Category: finance | banking | consulting
    let category: String

    enum CodingKeys: String, CodingKey {
        case id, headline, paragraphs, source, category
        case sourceURL = "sourceUrl"
        case imageURL = "imageUrl"
    }
}

/// The morning briefing: an ordered set of stories for one day.
/// The first story is the top story shown in the widget.
struct Briefing: Codable, Equatable {
    /// ISO date, e.g. "2026-07-08"
    let date: String
    let generatedAt: Date
    let stories: [Story]

    var topStory: Story? { stories.first }
}
