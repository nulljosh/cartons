# App Review prep

## Privacy nutrition label
Data Not Collected. Cartons has no account, no analytics and no server for the app. Tracking numbers stay on the device and in the user's own iCloud key-value store.

## Review notes to add for 1.2.0
Cartons Pro is an auto-renewing subscription, $1.99 a month or $14.99 a year after a 3-day free trial. Settings, then Get Cartons Pro, opens the plans; so does adding a fourth package. It adds any number of packages at once and the Lock Screen countdown. See a sample can still be followed on the Lock Screen for free.

## Review notes (1.1.0, build 4)
Build 4 fixes the bug you reported under 2.1(a), where tracking showed no details.

The cause: our notes gave you UPS's sample number, 1Z999AA10123456784. UPS lists it as Label Created with no delivery date, and Cartons wrongly treated a package without a date as UPS not answering. It now shows the status, progress steps, service and destination for these packages, with "No delivery date yet" where the countdown goes. We checked this on an iPad Air 11-inch simulator.

To try it, no account needed:
1. On the empty Packages screen, tap See a sample. It adds a made-up package, labeled Sample package, that shows the full countdown without asking UPS.
2. Open it and tap Follow on Lock Screen to start the Live Activity.
3. Add the Cartons Countdown widget from the Home Screen.
4. For a live lookup, tap +, enter 1Z999AA10123456784 and open it. The answer comes from UPS's public tracking page and can take up to 20 seconds. Any real UPS number works too and shows a countdown once UPS has set a date.

You can also add a package by sharing a UPS email or link from Mail or Safari to Cartons.

Check every number in these notes in the build being sent. Build 3 was rejected because the sample number here had no delivery date and the app showed an error for it.

## Screenshots
`brand/screenshots/iphone/` (6.9 inch, Cartons-QA-Max simulator, status bar 9:41) and `brand/screenshots/mac/`. They use the `-demo` launch flag (debug builds only): sample packages on UPS's published example number pattern, no real shipment.

## Risks to weigh before submitting
- **Reading UPS's site.** UPS's website terms restrict automated access, and Apple's guideline 5.2.2 asks apps that use a third-party service to be permitted under its terms. Cartons opens the page on the user's own device for the user's own package, the way a browser would, which is the strongest version of this, but a reviewer or UPS could still object. Deliveries dropped UPS live status at some point, likely for this reason. The fallback is the official UPS API (`cli/ups.py`), which needs a UPS shipping account for keys.
- **Trademark.** The listing says "UPS" as a factual description of the carrier supported. No UPS logo or brown-and-gold styling anywhere.
- **Name.** "Cartons" had no exact match in a store search on 2026-10-20, but App Store Connect is the real test. Probe it before building the listing around it.
