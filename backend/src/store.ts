import fs from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";
import type { Briefing } from "./types.js";

const dataDir = path.join(path.dirname(fileURLToPath(import.meta.url)), "..", "data");
const briefingsDir = path.join(dataDir, "briefings");
const devicesFile = path.join(dataDir, "devices.json");

async function ensureDirs(): Promise<void> {
  await fs.mkdir(briefingsDir, { recursive: true });
}

// ---- Briefings ----

export async function saveBriefing(briefing: Briefing): Promise<void> {
  await ensureDirs();
  const file = path.join(briefingsDir, `${briefing.date}.json`);
  await fs.writeFile(file, JSON.stringify(briefing, null, 2));
}

export async function getBriefing(date: string): Promise<Briefing | null> {
  // Guard against path traversal in the :date route param.
  if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) return null;
  try {
    const raw = await fs.readFile(path.join(briefingsDir, `${date}.json`), "utf8");
    return JSON.parse(raw) as Briefing;
  } catch {
    return null;
  }
}

/** Today's briefing, falling back to the most recent one available. */
export async function getLatestBriefing(): Promise<Briefing | null> {
  await ensureDirs();
  const files = (await fs.readdir(briefingsDir))
    .filter((f) => f.endsWith(".json"))
    .sort()
    .reverse();
  if (files.length === 0) return null;
  const raw = await fs.readFile(path.join(briefingsDir, files[0]), "utf8");
  return JSON.parse(raw) as Briefing;
}

// ---- Device tokens (for APNs push) ----

export async function addDevice(token: string): Promise<void> {
  const devices = await getDevices();
  if (!devices.includes(token)) {
    devices.push(token);
    await fs.mkdir(dataDir, { recursive: true });
    await fs.writeFile(devicesFile, JSON.stringify(devices, null, 2));
  }
}

export async function getDevices(): Promise<string[]> {
  try {
    return JSON.parse(await fs.readFile(devicesFile, "utf8")) as string[];
  } catch {
    return [];
  }
}

export async function removeDevice(token: string): Promise<void> {
  const devices = (await getDevices()).filter((t) => t !== token);
  await fs.writeFile(devicesFile, JSON.stringify(devices, null, 2));
}
