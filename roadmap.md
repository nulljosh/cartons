# Cartons roadmap

One number first: days until it shows up. Everything below serves that.

## Now
- [ ] iPhone and iPad 1.1.0 build 4: watch for Apple's answer (build 3 was rejected 2026-11-26 under 2.1(a), fixed)
- [ ] 1.2.0 Cartons Pro, iPhone, iPad and Mac: built; submit after 1.1.0 is approved, in its turn (one submission a week). It also carries the Mac fix for packages with no delivery date; 1.0.0 still shows an error

## v1 to v10: the tracker people keep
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

## Ingested 2026-12-22
- [x] (Note "Cartons") iOS still waiting on Apple? Checked 2026-12-22: yes, iOS 1.1.0 is WAITING_FOR_REVIEW (App Store Connect). Mac 1.0.0 is live. Tracked by the "watch for Apple's answer" item under Now.
