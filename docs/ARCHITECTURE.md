# Architecture

Cartons is a UPS package tracker that shows how many days are left until each package arrives. You paste a tracking number or a link. It runs as one SwiftUI app for iPhone, iPad and Mac, and as a web page with a small Cloudflare Worker behind it. There is no account. It gets delivery details by reading UPS's own public tracking page, so no UPS API key is needed.

## How it runs

iPhone, iPad and Mac: one app target builds for all three. `Store.swift` holds the list and `UPSPage.swift` loads the tracking page in a hidden `WKWebView`, waits for the page's scripts, and parses the visible text for status, delivery date, last scan, service, destination and progress steps. A status change between two checks raises a local notification.

iPhone extras: a background refresh task re-checks packages when iOS allows it. A widget extension shows the countdown on the Home Screen and Lock Screen, a followed package gets a Live Activity, and a share extension picks tracking numbers out of text or links shared from other apps.

Web: `web/app.js` keeps the list in the browser and asks `/api/track/<number>` for each one. The Worker in `worker/index.js` opens UPS's page in a headless browser (Cloudflare Browser Rendering), parses it with `worker/parse.js`, caches the result for 15 minutes and rate limits each visitor.

Terminal: `cli/ups.py` uses UPS's official API and needs your own UPS developer keys.

## Files

| File | What it does |
|---|---|
| `app/Cartons/CartonsApp.swift` | App entry, splash, first run pages, tabs, background refresh |
| `app/Cartons/UPSPage.swift` | Loads and parses the UPS tracking page |
| `app/Cartons/Store.swift` | Package list, archive, iCloud sync, notifications, Live Activity updates |
| `app/Cartons/PackageList.swift` | Package and archive screens, add sheet and detail |
| `app/Cartons/SettingsView.swift` | Profile, sync and app settings |
| `app/Cartons/Mascot.swift` | The box character used for the splash and onboarding |
| `app/Cartons/Brand.swift` | Colours, bundled typeface, small platform shims |
| `app/Cartons/Shortcuts.swift` | "Next delivery" for Siri and Shortcuts, answered from the last check |
| `app/Cartons/CalendarSheet.swift` | Adds the delivery day to Calendar (iPhone) |
| `app/Cartons/AppPro.swift` + `CartonsPro.swift` | The optional Pro subscription through StoreKit |
| `app/Shared/Shared.swift` | Code shared with the extensions: snapshots, number matching, day counting |
| `app/Widgets/CartonsWidgets.swift` | Countdown widget and Live Activity |
| `app/Share/ShareViewController.swift` | Share sheet extension |
| `worker/index.js` | Serves the site and `/api/track` |
| `worker/parse.js` | JavaScript twin of the Swift parser |
| `web/index.html`, `web/app.js`, `web/scene.js` | Landing page, web tracker and scenery |
| `tests/ParseCheck.swift`, `worker/parse.test.mjs` | Parser checks for the app and the Worker |
| `project.yml` | XcodeGen description of the app, extensions and UI tests |
| `scripts/gen_font.py` | Builds and checks Cartons Sans |

## The two parsers

The app and the Worker read the same page text, so their parsers are kept in step. A page with no delivery date is treated as a real answer, because UPS shows none while only the label exists. When UPS rewords its page, both parsers and their tests change together.

## Where data lives

- App: the package list is in `UserDefaults` and, with sync on, copied to iCloud key-value storage. Merging takes every number from both sides.
- Widgets and the share extension: an App Group holds a snapshot of active packages and the numbers waiting to be added.
- Web: the list stays in the browser's `localStorage`. To draw the last scan on a map, the page sends the city and region to Open-Meteo's geocoder.
- Server: the Worker stores no list. It only caches recent lookups.

## Build and deploy

`xcodegen generate` creates the Xcode project. `tests/run.sh` compiles the parser with a small harness and runs it.

CI (`.github/workflows/test.yml`) runs the web parser, site and font checks, builds the app for the iPhone simulator and macOS, and on pull requests that touch the app runs a UI test that buys Pro from a local StoreKit test store.

App Store builds are exported with the plists in `scripts/`. The website and Worker are deployed with `npx wrangler deploy` using `wrangler.toml`; a push does not deploy.
