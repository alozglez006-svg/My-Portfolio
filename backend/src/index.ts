import express from "express";
import cron from "node-cron";
import { curateBriefing } from "./claude/curator.js";
import { sendBriefingPush } from "./push/apns.js";
import { addDevice, getBriefing, getLatestBriefing, saveBriefing } from "./store.js";

const app = express();
app.use(express.json());

// ---- API for the iOS app & widget ----

/** Today's briefing (falls back to the most recent one available). */
app.get("/api/briefing/today", async (_req, res) => {
  const briefing = await getLatestBriefing();
  if (!briefing) {
    res.status(404).json({ error: "No briefing available yet" });
    return;
  }
  res.json(briefing);
});

/** A specific day's briefing: /api/briefing/2026-07-08 */
app.get("/api/briefing/:date", async (req, res) => {
  const briefing = await getBriefing(req.params.date);
  if (!briefing) {
    res.status(404).json({ error: "No briefing for that date" });
    return;
  }
  res.json(briefing);
});

/** Device token registration for the 9am push. */
app.post("/api/devices", async (req, res) => {
  const token = req.body?.token;
  if (typeof token !== "string" || !/^[0-9a-f]{64}$/i.test(token)) {
    res.status(400).json({ error: "Invalid device token" });
    return;
  }
  await addDevice(token);
  res.status(204).end();
});

app.get("/health", (_req, res) => res.json({ ok: true }));

// ---- Daily 9am job: curate with Claude, then notify ----

export async function runDailyBriefing(): Promise<void> {
  const date = new Date().toISOString().slice(0, 10);
  console.log(`[briefing] Curating briefing for ${date}…`);
  const briefing = await curateBriefing(date);
  await saveBriefing(briefing);
  console.log(`[briefing] Saved ${briefing.stories.length} stories for ${date}`);
  const top = briefing.stories[0];
  console.log(`[briefing] Top story: ${top.headline}`);
  await sendBriefingPush(top.id);
}

const schedule = process.env.BRIEFING_CRON ?? "0 9 * * *";
cron.schedule(schedule, () => {
  runDailyBriefing().catch((err) => console.error("[briefing] Daily run failed:", err));
});

const port = Number(process.env.PORT ?? 3000);
app.listen(port, () => {
  console.log(`Finance Briefing backend on :${port} (briefing cron: "${schedule}", TZ: ${process.env.TZ ?? "system"})`);
});
