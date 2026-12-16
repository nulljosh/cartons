<img src="icon.svg?v=2" width="80" alt="Cartons icon">

![mac](https://img.shields.io/badge/Mac-1.0.0_live-8c5a2c) ![ios](https://img.shields.io/badge/iPhone_·_iPad-1.1.0_in_progress-8c5a2c) ![license](https://img.shields.io/badge/license-Apache_2.0-8c5a2c) ![tests](https://github.com/nulljosh/cartons/actions/workflows/test.yml/badge.svg)

Cartons tracks your packages and tells you how many days until each one shows up.

Paste a UPS tracking number, or the whole link from a shipping email. Cartons reads the status straight from UPS, works out the delivery date and puts a countdown next to the package. If UPS has no date yet, you see where the package stands instead. There's no account. The app has no server either: your list stays on your device and syncs through iCloud.

## Features
- A countdown to the delivery day for every package
- Status, progress, last scan, service and destination, even before UPS sets a date
- Paste a number or a full link; tracking numbers on the clipboard are picked up
- A notification when a package moves, and Tuck cheering once when it lands
- Archive for delivered packages, and iCloud sync
- A sample package, so you can look around before you have a real one
- On iPhone and iPad: a countdown widget, a Live Activity, and sharing from Mail or Safari
- A web app with the same countdown, list kept in your browser
- Eight languages besides English

## How it works
![How Cartons works](docs/architecture.svg)

## Run it
```
xcodegen generate && open Cartons.xcodeproj
tests/run.sh               # Swift parser check against real UPS page text
node worker/parse.test.mjs # the web parser, same page text
node --test tests/web.test.mjs # site links and Worker routes (npm ci first)
npx wrangler deploy        # website and /api/track
```

`cli/ups.py` is a terminal tracker for when you have UPS API keys. The rest of the docs are in [docs/](docs/).

Apache License 2.0, 2026 Joshua Trommel.
