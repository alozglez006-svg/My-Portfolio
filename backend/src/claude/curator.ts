import Anthropic from "@anthropic-ai/sdk";
import crypto from "node:crypto";
import type { Briefing, Story } from "../types.js";

const client = new Anthropic();

const SYSTEM_PROMPT = `You are the curator of a premium morning briefing on finance, banking, and consulting, read by professionals in those industries.

Each morning you search the news and select the 5 most consequential stories from the last 24 hours. For each story you write the insight yourself — 2 to 3 paragraphs of clear narrative prose that explain what happened and, more importantly, why it matters. You are not summarizing headlines; you are explaining the key insight a smart reader should take away. Write like a sharp analyst briefing a colleague: concrete, direct, no filler, no hype.

Rules:
- Exactly 5 stories, ordered by importance. The first story is the day's most important and appears on the reader's home screen widget.
- Mix of categories across finance (markets, deals, macro), banking, and consulting where the day's news allows.
- Each story must come from a real article you found via search. Include the publication name and the exact article URL.
- Headlines: write your own — specific and informative, not clickbait, under 12 words.
- Paragraphs: 2–3 per story, each 2–4 sentences. The last paragraph should say why it matters or what to watch next.
- Category must be exactly one of: "finance", "banking", "consulting".`;

const OUTPUT_INSTRUCTIONS = `Respond with ONLY a JSON object in this exact shape — no prose before or after it:

{
  "stories": [
    {
      "headline": "string",
      "paragraphs": ["string", "string", "string"],
      "source": "Publication Name",
      "sourceUrl": "https://exact-article-url",
      "category": "finance" | "banking" | "consulting"
    }
  ]
}`;

/**
 * Runs the daily curation: search the news with Claude, write the narrative
 * insight for each story, then enrich each story with its article's og:image.
 */
export async function curateBriefing(date: string): Promise<Briefing> {
  const stream = client.messages.stream({
    model: "claude-opus-4-8",
    max_tokens: 64000,
    thinking: { type: "adaptive" },
    system: SYSTEM_PROMPT,
    tools: [
      { type: "web_search_20260209", name: "web_search", max_uses: 12 },
      { type: "web_fetch_20260209", name: "web_fetch", max_uses: 8 },
    ],
    messages: [
      {
        role: "user",
        content: `Today is ${date}. Search for the most important finance, banking, and consulting news from the last 24 hours and produce today's briefing.\n\n${OUTPUT_INSTRUCTIONS}`,
      },
    ],
  });

  const message = await stream.finalMessage();

  if (message.stop_reason === "refusal") {
    throw new Error("Claude declined the curation request");
  }

  const text = message.content
    .filter((block): block is Anthropic.TextBlock => block.type === "text")
    .map((block) => block.text)
    .join("\n");

  const parsed = extractJson(text);
  const stories = await Promise.all(
    parsed.stories.slice(0, 5).map(async (raw): Promise<Story> => ({
      id: crypto.createHash("sha1").update(`${date}:${raw.sourceUrl}`).digest("hex").slice(0, 12),
      headline: raw.headline,
      paragraphs: raw.paragraphs,
      source: raw.source,
      sourceUrl: raw.sourceUrl,
      imageUrl: await fetchOgImage(raw.sourceUrl),
      category: raw.category,
    })),
  );

  return { date, generatedAt: new Date().toISOString(), stories };
}

interface RawStory {
  headline: string;
  paragraphs: string[];
  source: string;
  sourceUrl: string;
  category: Story["category"];
}

/** Pull the JSON object out of the response, tolerating code fences or stray prose. */
function extractJson(text: string): { stories: RawStory[] } {
  const start = text.indexOf("{");
  const end = text.lastIndexOf("}");
  if (start === -1 || end === -1) {
    throw new Error(`No JSON found in curation response: ${text.slice(0, 200)}`);
  }
  const parsed = JSON.parse(text.slice(start, end + 1)) as { stories?: RawStory[] };
  if (!Array.isArray(parsed.stories) || parsed.stories.length === 0) {
    throw new Error("Curation response contained no stories");
  }
  for (const story of parsed.stories) {
    if (!story.headline || !Array.isArray(story.paragraphs) || !story.sourceUrl) {
      throw new Error(`Malformed story in curation response: ${JSON.stringify(story).slice(0, 200)}`);
    }
  }
  return { stories: parsed.stories };
}

/** Best-effort: pull the article's og:image so the widget and app can show it. */
async function fetchOgImage(articleUrl: string): Promise<string | null> {
  try {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 8000);
    const response = await fetch(articleUrl, {
      signal: controller.signal,
      headers: { "User-Agent": "Mozilla/5.0 (compatible; FinanceBriefingBot/1.0)" },
    });
    clearTimeout(timer);
    if (!response.ok) return null;
    const html = (await response.text()).slice(0, 200_000);
    const match =
      html.match(/<meta[^>]+property=["']og:image["'][^>]+content=["']([^"']+)["']/i) ??
      html.match(/<meta[^>]+content=["']([^"']+)["'][^>]+property=["']og:image["']/i);
    const url = match?.[1] ?? null;
    return url && url.startsWith("http") ? url : null;
  } catch {
    return null;
  }
}
