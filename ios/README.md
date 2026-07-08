# Finance Briefing — iOS

A morning finance/banking/consulting briefing app in Anthropic's aesthetic:
cream `#F5F3F0` backgrounds, charcoal `#1A1A1A` text, terracotta `#D97757` accent,
generous whitespace. Type is mixed on purpose: Cooper Lt BT for headlines, Lora
for body/meta text, bold SF Pro for subtitle labels — see step 7 below.

## Structure

```
ios/
├── FinanceBriefing/            # App target
│   ├── FinanceBriefingApp.swift   # Entry point, push registration, deep links
│   ├── ViewModels/BriefingViewModel.swift
│   ├── Views/
│   │   ├── BriefingView.swift     # Vertical pager of today's stories
│   │   └── StoryView.swift        # Narrative prose story view
│   └── Resources/Fonts/            # Headline + body fonts (see step 7)
│       ├── CooperLtBTRegular.ttf
│       └── LoraVariableFont_wght.ttf
├── FinanceBriefingWidget/      # Widget extension target
│   └── FinanceBriefingWidget.swift  # Small + medium home screen widget
└── Shared/                     # Compiled into BOTH targets
    ├── Models/Story.swift
    ├── Networking/BriefingAPI.swift
    └── Theme/Theme.swift
```

## Xcode setup

The Swift sources are project-ready but you create the Xcode project locally:

1. **New project** → iOS App, SwiftUI, name `FinanceBriefing`. Delete the
   generated `ContentView.swift`/`App.swift` and drag in `FinanceBriefing/`
   and `Shared/`.
2. **Widget extension**: File → New → Target → Widget Extension, name
   `FinanceBriefingWidget` (uncheck "Include Configuration App Intent").
   Replace the generated Swift file with `FinanceBriefingWidget/FinanceBriefingWidget.swift`.
   Add the three `Shared/` files to this target's membership too.
3. **App Group** (lets the widget read the cached briefing): in *Signing &
   Capabilities* for **both** targets, add App Groups →
   `group.com.yourname.financebriefing`. Update `BriefingAPI.appGroupID` to match.
4. **Push Notifications**: add the *Push Notifications* capability to the app
   target. Create an APNs key in the Apple Developer portal (Keys → new key,
   enable APNs) — the backend needs the `.p8` file, Key ID, and Team ID.
5. **Deep link scheme**: app target → Info → URL Types → add URL scheme
   `financebriefing`. Widget taps and the 9am notification open
   `financebriefing://story/<id>`.
6. **Backend URL**: set `BriefingAPI.baseURL` in `Shared/Networking/BriefingAPI.swift`
   to your deployed backend.
7. **Custom fonts: Cooper Lt BT + Lora**. Three type roles, three treatments:
   headlines (`Theme.headline`) are Cooper Lt BT; body and meta text
   (`Theme.body`, `Theme.meta` — paragraphs, source, date, page position) are
   Lora at regular weight; subtitle/eyebrow labels (`Theme.label`, e.g. the
   "BANKING" category tag) stay on the system font, set bold. Both `.ttf`
   files are already in the repo under `FinanceBriefing/Resources/Fonts/`,
   and their exact PostScript names — `CooperLtBT-Regular` and `Lora-Regular`,
   both read from each file's own name table — are already wired into
   `Theme.swift`. In Xcode you still need to register them:
   - Drag both `.ttf` files into the project, checking **both** the
     `FinanceBriefing` and `FinanceBriefingWidget` target membership boxes —
     the widget extension has its own bundle and won't see fonts added only
     to the app.
   - In **each** target's Info settings, add a "Fonts provided by application"
     (`UIAppFonts`) array containing both filenames.
   - Without this step, SwiftUI silently falls back to the system font (no
     crash) — if type doesn't look right, this is almost always why.
   - `LoraVariableFont_wght.ttf` is a variable font (weight axis 400–700);
     `Font.custom("Lora-Regular", size:)` resolves it at its default instance
     (400 / Regular), matching the "regular weight" body treatment used here.
   - `CooperLtBTRegular.ttf` is the Light/Regular cut only. If you license
     Bold or Italic cuts of either family later, add them the same way and
     reference their own PostScript names.

## Behavior

- **Widget** shows the top story (terracotta category mark + headline, image on
  medium size). Tapping opens the app to that story.
- **App** presents today's stories as a vertical pager; each story is 2–3
  paragraphs of curated prose with source attribution and a link to the original.
  Swipe vertically to browse; pull down to refresh.
- **9am push** ("Your morning finance briefing is ready") is sent by the backend;
  tapping it opens the top story. Device tokens are registered automatically via
  `POST /api/devices` on first launch.
