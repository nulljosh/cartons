# Cartons loop handoff (2026-12-15, late evening)

## What the loop is
Get Cartons approved on iPhone and iPad, and keep the app, site and repo at the same standard.

Rules for every tick:
- Never reply to Apple or submit without Joshua's yes. He said yes to submitting 1.1.0 build 4 on 2026-12-15.
- Never put a real tracking number or Joshua's address in code, tests, screenshots, the web page, the store text or any file in this repo.
- Run `git status` first and stage by exact path. Another session may be mid-edit.
- A push deploys nothing. Deploy the site with `npx wrangler deploy`.

## Where things stand
- Mac 1.0.0 is live. It still shows an error for packages with no delivery date.
- Apple rejected iPhone 1.1.0 build 3 on 2026-11-26 under 2.1(a): the sample number in our notes had no date, and the app showed an error. Build 4 fixes it. `asc versions list --app 6825115360` is the truth on its state.
- The earlier 4.3(a) spam verdict was not repeated in that last message.
- The site, its tracking and the new landing are live.

## Next, in order
1. Watch Apple's answer on build 4.
2. Ship Mac 1.0.1 with the same fix.
3. Work `roadmap.md` in order.

## Restart prompt
```
/loop Read docs/LOOP-HANDOFF.md in ~/Documents/Code/cartons, check Apple's answer on iPhone 1.1.0 build 4, then do the next item. Never submit or reply to Apple without Joshua's yes.
```
