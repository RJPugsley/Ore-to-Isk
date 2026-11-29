# EVE: Ore to ISK – v2.0 beta

A free macOS companion for EVE Online's industrial players:
**mine → refine → build → sell → haul**, with the numbers worked out for you.

## What's new in 2.0
- **Several characters** – add your alts from any of your EVE accounts and switch between them
  from the character tab at the top left, the Character menu or ⌃⌘1–9. Each character has their own
  build location, stock location, refinery, corp buyback and autopilot settings; a new alt starts
  blank and gets a quick setup. History syncs for every character in the background. ★ picks the
  character the app opens on. Removing a character deletes everything the app saved for them.
- **Settings panel on every page** – every setting in one place on the right of the window
  (toolbar button or ⌘,): the character's own settings first, then the shared ones, then
  characters, confirmations and Start Fresh.
- **Corp Buyback** – if your corporation buys at, say, 90% of Jita sell, turn it on in Settings.
  It shows up wherever you choose where to sell (Build vs Sell, Build Planner, Blueprint Payback,
  Reprocess or Sell, Ore Reprocessing, Manufacturing) with no sales tax or broker fee.
- **One Keychain question** – all logins are kept in one Keychain entry and read once when the
  app opens, so macOS asks at most once (press *Always Allow*), not three times per character.
- **Haul Planner** leaves out what's already aboard your ships (cargo, drones, crystals) – it
  moves with the ship.
- **Reprocess or Sell** – pieces with no buyers at a hub are flagged ("at least …") instead of
  quietly counted as 0; clearer verdicts; a key under the breakdown; real item names in headings.
- **Market chart** – one freak trade no longer squashes the price history.

See **CHANGELOG.md** for the full list.

## Install
1. Download **EVE-Ore-to-ISK-2.0-beta.dmg** below and drag the app into Applications
   (replace the old one – your login, settings and history are kept; your existing character
   becomes your main).
2. This beta isn't notarised by Apple yet. The first time, macOS blocks it: open it once, click **Done**,
   then **System Settings → Privacy & Security → Open Anyway**.
3. Updating from 1.x: macOS asks for your Mac password a few times on the first launch while the
   app moves your login into its new single Keychain entry. Press **Always Allow** – after that it
   won't ask again for this version.
4. New to the app? Log in with your EVE character on the welcome screen.

Requires macOS 14 Sonoma or later. SHA-256 of the .dmg: `SHA256_HERE`

## Known limits (beta)
- No combined "all characters" totals yet – each page shows the character you're looking at.
- Not notarised or sandboxed yet; the App Store version comes later.
- First launch downloads CCP's static data (a few minutes).

## Privacy
Login on CCP's own page (PKCE, no secret). The app only talks to CCP and zKillboard. Nothing is collected.

---
EVE Online and the EVE logo are the registered trademarks of CCP hf. This app is not affiliated with or
endorsed by CCP hf. It was created under the EVE Developer License Agreement.
