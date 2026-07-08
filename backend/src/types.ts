export interface Story {
  id: string;
  headline: string;
  /** 2–3 paragraphs of narrative prose explaining the key insight. */
  paragraphs: string[];
  /** Publication name, e.g. "Financial Times" */
  source: string;
  sourceUrl: string;
  imageUrl: string | null;
  category: "finance" | "banking" | "consulting";
}

export interface Briefing {
  /** ISO date, e.g. "2026-07-08" */
  date: string;
  generatedAt: string;
  stories: Story[];
}
