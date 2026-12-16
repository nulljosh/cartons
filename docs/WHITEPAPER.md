# Cartons Technical Whitepaper

**v0.2** | December 2026

Cartons is a package tracker that answers one question first: how many days until it arrives. It works without an account, without API keys, and the app talks to no server of ours.

## The core mechanic
Carriers guard their tracking APIs. UPS issues keys only to holders of a UPS shipping account, and its public site blocks scripted requests. A person with a browser, though, can always read their own tracking page. Cartons does exactly that: it opens UPS's tracking page in a hidden WebKit view on the user's device, waits for the page's scripts to render the result, and reads the text a person would see.

`UPSPage.parse` turns that text into a status. The current step is the one the progress bar marks "active". The delivery date sits under "Estimated delivery", or "Delivered On" once it lands. Dates come as "Tuesday, October 27", "10/27/2026", "Today" or "Tomorrow", and all four resolve to a day, with a January date seen in December rolling into the next year. The countdown is whole days from today to that day.

A package whose label was just created has no date anywhere on the page. The reader gives a date three seconds to appear, then shows the status and progress without a countdown.

## Widget and Live Activity
After each check the app writes a small summary of the active packages to an App Group. The widget reads only that, and counts down at midnight on its own. A Live Activity follows one package and updates on each check.

## The website
A browser can't read another site's page, so a Cloudflare Worker does it. It loads UPS's page in headless Chrome, reads the text with `worker/parse.js`, the twin of the Swift parser, and caches the answer for 15 minutes. The list itself stays in the browser.

## Storage and sync
The list is a small JSON array in UserDefaults, mirrored to NSUbiquitousKeyValueStore when sync is on. Devices merge by tracking number. Nothing leaves the user's devices except page loads to ups.com and the iCloud copy. The website also sends the tracking number to the Worker.

## Limits
The reader depends on UPS's wording. A test (`tests/ParseCheck.swift`) holds real captured page text, so a change on UPS's side shows up as a failing check rather than a silent wrong date. The official API client in `cli/ups.py` is the drop-in upgrade when keys are available.

Apache License 2.0, 2026 Joshua Trommel.
