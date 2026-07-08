import crypto from "node:crypto";
import fs from "node:fs";
import http2 from "node:http2";
import { getDevices, removeDevice } from "../store.js";

/**
 * Minimal APNs client: HTTP/2 + ES256 provider-token auth, no dependencies.
 * Docs: https://developer.apple.com/documentation/usernotifications/sending-notification-requests-to-apns
 */

interface ApnsConfig {
  keyPath: string;
  keyId: string;
  teamId: string;
  bundleId: string;
  host: string;
}

function config(): ApnsConfig | null {
  const { APNS_KEY_PATH, APNS_KEY_ID, APNS_TEAM_ID, APNS_BUNDLE_ID, APNS_ENV } = process.env;
  if (!APNS_KEY_PATH || !APNS_KEY_ID || !APNS_TEAM_ID || !APNS_BUNDLE_ID) return null;
  return {
    keyPath: APNS_KEY_PATH,
    keyId: APNS_KEY_ID,
    teamId: APNS_TEAM_ID,
    bundleId: APNS_BUNDLE_ID,
    host:
      APNS_ENV === "production"
        ? "https://api.push.apple.com"
        : "https://api.sandbox.push.apple.com",
  };
}

/** ES256-signed provider token, cached for ~50 minutes (APNs allows 20–60). */
let cachedToken: { value: string; issuedAt: number } | null = null;

function providerToken(cfg: ApnsConfig): string {
  const now = Math.floor(Date.now() / 1000);
  if (cachedToken && now - cachedToken.issuedAt < 50 * 60) return cachedToken.value;

  const header = base64url(JSON.stringify({ alg: "ES256", kid: cfg.keyId }));
  const claims = base64url(JSON.stringify({ iss: cfg.teamId, iat: now }));
  const signingInput = `${header}.${claims}`;
  const key = fs.readFileSync(cfg.keyPath, "utf8");
  const signature = crypto
    .sign("sha256", Buffer.from(signingInput), { key, dsaEncoding: "ieee-p1363" })
    .toString("base64url");

  cachedToken = { value: `${signingInput}.${signature}`, issuedAt: now };
  return cachedToken.value;
}

function base64url(input: string): string {
  return Buffer.from(input).toString("base64url");
}

/**
 * Sends the 9am briefing notification to every registered device.
 * Tapping opens the app to the top story (the app reads topStoryId).
 */
export async function sendBriefingPush(topStoryId: string): Promise<void> {
  const cfg = config();
  if (!cfg) {
    console.warn("[apns] Not configured (set APNS_* env vars) — skipping push");
    return;
  }
  const devices = await getDevices();
  if (devices.length === 0) {
    console.log("[apns] No registered devices");
    return;
  }

  const payload = JSON.stringify({
    aps: {
      alert: {
        title: "Morning Briefing",
        body: "Your morning finance briefing is ready",
      },
      sound: "default",
    },
    topStoryId,
  });

  const session = http2.connect(cfg.host);
  const token = providerToken(cfg);

  try {
    const results = await Promise.allSettled(
      devices.map((device) => sendOne(session, cfg, token, device, payload)),
    );
    const sent = results.filter((r) => r.status === "fulfilled").length;
    console.log(`[apns] Sent ${sent}/${devices.length} notifications`);
  } finally {
    session.close();
  }
}

function sendOne(
  session: http2.ClientHttp2Session,
  cfg: ApnsConfig,
  token: string,
  device: string,
  payload: string,
): Promise<void> {
  return new Promise((resolve, reject) => {
    const req = session.request({
      ":method": "POST",
      ":path": `/3/device/${device}`,
      authorization: `bearer ${token}`,
      "apns-topic": cfg.bundleId,
      "apns-push-type": "alert",
      "apns-priority": "10",
      "content-type": "application/json",
    });

    let status = 0;
    let body = "";
    req.on("response", (headers) => {
      status = Number(headers[":status"] ?? 0);
    });
    req.on("data", (chunk) => (body += chunk));
    req.on("end", () => {
      if (status === 200) {
        resolve();
      } else {
        // 410 = token no longer valid for this app; stop pushing to it.
        if (status === 410) void removeDevice(device);
        reject(new Error(`APNs ${status} for ${device.slice(0, 8)}…: ${body}`));
      }
    });
    req.on("error", reject);
    req.end(payload);
  });
}
