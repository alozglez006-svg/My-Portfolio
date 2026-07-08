# Finance Briefing — iOS

A morning finance/banking/consulting briefing app in Anthropic's aesthetic:
cream `#F5F3F0` backgrounds, charcoal `#1A1A1A` text, terracotta `#D97757` accent,
SF Pro typography, generous whitespace.

## Structure

```
ios/
├── FinanceBriefing/            # App target
│   ├── FinanceBriefingApp.swift   # Entry point, push registration, deep links
│   ├── ViewModels/BriefingViewModel.swift
│   ├── Views/
│   │   ├── BriefingView.swift     # Vertical pager of today's stories
│   │   └── StoryView.swift        # Narrative prose story view
│   └── Resources/Fonts/CooperLtBTRegular.ttf  # Headline font (see step 7)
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
7. **Custom font: Cooper Lt BT**. Headlines (`Theme.headline`) are set in
   Cooper Lt BT, a licensed display serif. The `.ttf` is already in the repo
   at `FinanceBriefing/Resources/Fonts/CooperLtBTRegular.ttf`, and its exact
   PostScript name — `CooperLtBT-Regular`, read from the file's own name
   table — is already wired into `headlineFontName` in `Theme.swift`. In
   Xcode you still need to register it:
   - Drag `CooperLtBTRegular.ttf` into the project, checking **both** the
     `FinanceBriefing` and `FinanceBriefingWidget` target membership boxes —
     the widget extension has its own bundle and won't see a font added only
     to the app.
   - In **each** target's Info settings, add a "Fonts provided by application"
     (`UIAppFonts`) array containing `CooperLtBTRegular.ttf`.
   - Without this step, SwiftUI silently falls back to the system font (no
     crash) — if headlines don't look right, this is almost always why.
   - This file is the Light/Regular cut only. If you license Bold or Italic
     cuts later, add them the same way and reference their own PostScript
     names (e.g. as a second `Theme` font for emphasis).

## Behavior

- **Widget** shows the top story (terracotta category mark + headline, image on
  medium size). Tapping opens the app to that story.
- **App** presents today's stories as a vertical pager; each story is 2–3
  paragraphs of curated prose with source attribution and a link to the original.
  Swipe vertically to browse; pull down to refresh.
- **9am push** ("Your morning finance briefing is ready") is sent by the backend;
  tapping it opens the top story. Device tokens are registered automatically via
  `POST /api/devices` on first launch.
