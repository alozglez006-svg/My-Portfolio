# Finance Briefing — Backend

Node/TypeScript service that powers the iOS app:

- **Daily at 9am** (cron, configurable via `BRIEFING_CRON`/`TZ`): uses the
  Claude API (`claude-opus-4-8` with the web search + web fetch server tools)
  to find the day's 5 most important finance/banking/consulting stories and
  *write* a beginner-friendly narrative insight for each (jargon defined inline,
  no prior knowledge assumed) — then enriches each story
  with its article's `og:image` and stores the briefing as JSON.
- **APNs push** right after curation: *"Your morning finance briefing is
  ready"* to every registered device (dependency-free HTTP/2 + ES256 client).
- **REST API** for the app and widget.

## API

| Method | Path                      | Description                                  |
|--------|---------------------------|----------------------------------------------|
| GET    | `/api/briefing/today`     | Latest briefing (today, or most recent)      |
| GET    | `/api/briefing/:date`     | Briefing for a date (`YYYY-MM-DD`)           |
| POST   | `/api/devices`            | Register an APNs device token `{ "token" }`  |
| GET    | `/health`                 | Liveness check                               |

Briefing shape (matches the Swift `Briefing`/`Story` models):

```json
{
  "date": "2026-07-08",
  "generatedAt": "2026-07-08T13:00:04.000Z",
  "stories": [
    {
      "id": "a1b2c3d4e5f6",
      "headline": "…",
      "paragraphs": ["…", "…", "…"],
      "source": "Financial Times",
      "sourceUrl": "https://…",
      "imageUrl": "https://… or null",
      "category": "banking"
    }
  ]
}
```

## Setup

```sh
cd backend
npm install
cp .env.example .env   # fill in ANTHROPIC_API_KEY (+ APNS_* for push)
npm run dev            # server + cron
```

Generate a briefing immediately (no server needed):

```sh
npm run generate            # today
npm run generate 2026-07-08 # specific date
```

## Notes

- Storage is flat JSON under `backend/data/` — zero-ops for a single-user app.
  Swap `store.ts` for a database if this grows.
- Push is skipped gracefully when `APNS_*` env vars aren't set, so you can run
  the curation/API without Apple credentials.
- The cron fires at 9:00 in `TZ`; curation takes a couple of minutes (Claude
  searches, reads, and writes), so the push lands shortly after 9. Set
  `BRIEFING_CRON=55 8 * * *` if you want it in hand at 9:00 sharp.
