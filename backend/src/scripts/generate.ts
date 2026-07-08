/**
 * Manually run the curation once (no server, no push):
 *   ANTHROPIC_API_KEY=... npm run generate
 * Useful for testing and for backfilling a day's briefing.
 */
import { curateBriefing } from "../claude/curator.js";
import { saveBriefing } from "../store.js";

const date = process.argv[2] ?? new Date().toISOString().slice(0, 10);

const briefing = await curateBriefing(date);
await saveBriefing(briefing);

console.log(`Saved briefing for ${briefing.date}:`);
for (const [i, story] of briefing.stories.entries()) {
  console.log(`  ${i + 1}. [${story.category}] ${story.headline} — ${story.source}`);
}
