# Cartons Money

How Cartons makes money. The company plan is `REVENUE.md` in the Code root; the ledger is `GTM.md`.

## Price and rail

Free to download (ASC 6825115360), iPhone, iPad and Mac. From 1.2.0, Cartons Pro is $1.99 a month or $14.99 a year after 3 free days, sold through the App Store. Apple keeps 15%. The web app at cartons.jaybulb.com stays free and has no Pro.

## What is actually sold

More than three packages at a time, and the countdown on the Lock Screen and in the Dynamic Island. Three packages at a time, every detail UPS gives, the widgets, notifications, iCloud sync and the archive stay free. Anyone who had Cartons before 1.2.0 keeps everything (`ProPlan.hadItBefore`).

The tracking data belongs to UPS. Cartons reads UPS's own tracking page in a hidden web view and sells none of it. The risk is that UPS changes that page or stops it being read, or that Apple asks whether we may charge for an app built on it (guideline 5.2.2, see `REVIEW.md`). No price fixes that.

## Who pays and why

Someone with a lot of parcels coming, such as a small seller or a busy December.

## Cost to serve

No paid API in the app. The web app is a Worker that loads UPS's tracking page in Cloudflare Browser Rendering, which bills browser time. The caps in the code: 10 lookups a minute per visitor (a LIMITER binding, a brake and not a wall), results cached for 15 minutes, and a warm browser kept for 10 minutes. No dollar cap is set. The worst case is set by the Browser Rendering plan.

## Where we are

- 2026-10-20: renamed from Carton to Cartons, because Carton belongs to another account on the store. The Paid Apps agreement was accepted the same day.
- 2026-10-20: 1.0.0 went to App Review on iOS and Mac. The price moved from free to $0.99 the same day, before the first sale.
- Revenue: no verified number (the App Store Connect key cannot read sales yet).

## Change it

Plan prices live in App Store Connect and in `app/UITests/Cartons.storekit`. Only with Joshua's yes in chat.

*ASC 6825115360. Verified 2026-12-18: free.*
