# Cartons roadmap

One number first: days until it shows up. Everything below serves that.

## v1.1 (next build, while 1.0 is in review)
- [ ] **Resume here (2026-12-15).** Apple rejected iOS 1.1.0 (3) on 2026-11-26, guideline 2.1(a): the sample number in our review notes (1Z999AA10123456784) is Label Created with no date, and the parser dropped any page without a date. Fixed in app and Worker, build 4, with a "See a sample" package. Left: screenshot QA on iPad Air 11 and Mac, `web/mac.webp` for the landing page, `npx wrangler deploy`, archive and upload build 4, new review notes, then resubmit on Joshua's yes. The live Mac 1.0.0 has the same bug and needs 1.0.1.

## v1 to v10: the tracker people keep
- v3 Widgets: next delivery on the home and lock screen (blocked: the App Group needs Joshua to run `asc web auth login` himself)
- v4 Share sheet: send a tracking link from Mail or Safari straight in
- v5 Live Activity for out-for-delivery day
- v6 Canada Post and USPS (Canada Post 403s plain requests, so it needs the WebKit reader; waiting on one real Canada Post number to build against)
- v7 FedEx and DHL
- v8 Amazon order links
- v10 Apple Watch: the countdown on your wrist

## v10 to v30: every carrier, every device
- v12 Mail scanning: find tracking numbers in your inbox, on device, opt in
- v15 Map of the route with every scan as a stop
- v18 iPad layout with a sidebar
- v22 Delivery photos and signatures where the carrier shows them
- v25 Thirty carriers through one reader per carrier, each with captured page text in the test
- v28 Translations: the app is in 8 languages (es, zh-Hans, ja, de, pt-BR, fr, ko, it) through `Localizable.xcstrings`; the App Store listing is ready in `metadata/<locale>.json` and goes up with the 1.1 version; next Siri phrases, then 11 more languages
- v30 Accessibility: a real-device VoiceOver walkthrough is left (rows read as one sentence, Tuck hidden where text says it, reduced motion stops Tuck and the glyphs, largest Dynamic Type wraps)

## v30 to v60: households and history
- v35 Shared lists for a household through iCloud sharing
- v40 History: what you ordered, from whom, how late it was
- v45 Carrier report card: on-time rate per carrier from your own deliveries
- v50 Returns: track the package going back and the refund
- v55 Porch alerts: out for delivery plus a nudge when it lands
- v60 Vision Pro and Apple TV views

## v60 to v100: the best tracker on the store
- v70 Official carrier APIs where keys allow, page readers as the fallback
- v80 Web app at parity with iOS, synced through iCloud web
- v90 Open data export, JSON and CSV
- v100 Ten years of packages in one calm list

## Ingested 2026-10-22

## Ingested 2026-11-13

## Ingested 2026-11-16

## Ingested 2026-11-18
- [ ] iOS? (Question: ship an iOS version, or check its iOS status?)

## Ingested 2026-11-29
- [ ] Love the animated hero, background and footer; how do we turn it into a reusable model for other landings?

## Ingested 2026-12-13
- [ ] (Note "Cartons") "Still rejected?" Yes, checked with `asc` on 2026-12-13: iOS 1.1.0 is REJECTED, Mac 1.0.0 is live. Read the thread, fix or answer it, send nothing without Joshua's yes.
