# Changelog

## v2.0 beta – 29 November 2026

### New
- **Several characters (alts)** – add characters from any of your EVE accounts (Add Character…
  uses a private login window) and switch from the character tab at the top left, the Character
  menu (⌃⌘1–9) or Settings. ★ sets your main – the app always opens on it. Build location, stock
  location, refinery and yields, corp buyback and autopilot belong to each character; hubs, price
  checks and the history range are shared. A new character starts blank and gets a "Set up" sheet.
  History syncs for every character in the background; assets, skills, standings and watch lists
  are kept per character. Removing a character asks first, then deletes their history, login and
  settings. A login from 1.x moves over by itself and becomes your main.
- **Settings panel** – one panel on the right of every page (toolbar button, ⌘, or Settings… in the
  app menu), remembered open or closed. Holds every setting, each section marked with the
  character's name or "all characters": build location, material prices, refinery, corp buyback,
  autopilot, price checks, history range, watch-list alerts, characters, confirmations and Start
  Fresh. Replaces the Build Settings panels on Manufacturing and Ore Reprocessing and the separate
  Settings window.
- **Corp Buyback** – a share (default 90%) of a hub's lowest sell price, no fees, any amount.
  Offered as a place to sell on Build vs Sell, Build Planner, Blueprint Payback, Reprocess or Sell
  and Ore Reprocessing, and as a row in Manufacturing's hub table; with Best hub it competes with
  the five hubs.

### Changed
- **Keychain** – every login in one Keychain entry, read once per launch and kept in memory:
  at most one permission question per launch instead of three per character (and none after
  *Always Allow*). Old entries are moved over and deleted on the first launch.
- **Haul Planner** – stacks already aboard an assembled ship (cargo, drone bay, ore hold, crystals,
  containers in ships) are left out and counted in a note.
- **Reprocess or Sell** – pieces with no buyers at a hub are shown as "at least X" in orange with
  the list in a tooltip instead of being counted as 0; verdict reads "Reprocessing gains / loses X";
  headings use the real item name; a key under How It Breaks Down; "All Five Hubs" → "Every Hub".
- **Market** – the price chart scales to the daily averages, period average and fair price, so a
  single freak trade no longer flattens it; a note says how many days were cut off.
- **Autopilot settings** (Route page) are now per character, like in the game.
- Help updated throughout, plus a new article on several characters.

## v1.4 beta – 21 November 2026

### New
- **Reprocess or Sell** (Mine and Sell tabs) – for loot, salvage, modules, packaged ships and empty
  containers: sell it as it is, or reprocess it (and its outputs) for more? Checks all five hubs,
  your Scrapmetal Processing skill, station tax and standings, and can compare reprocessing where
  the item is with hauling it to your refinery. Look Up mode for any item, with a breakdown tree.
- **Build Planner money tiles** – Total Cost, Sells For and Profit (ISK and %), plus Cash profit
  (only the ISK you actually spent), with "Build components myself" taken into account and a note
  on how much building the components saves.
- **Where your stock came from** – stock used by a plan is split into bought or built (at what it
  cost you), mined, looted / other and already had, tracked from the app's first run.
- **Use stock at other stations** (Build Planner) – counts what you have elsewhere and lists what
  to fetch from where.
- **Industry Jobs slot tiles** – Manufacturing, Science and Reactions: how many jobs are running
  and how many more you can start (finished but undelivered jobs still count).

### Changed
- **Market Orders** – the sell table now shows your price against the lowest other price (±%),
  Net Left after sales tax, broker and relisting fees and what the items cost to build, the fair
  price for the region, and sold per day. Status is a symbol; Listed column removed.
- **Reprocessing** is now called **Ore Reprocessing**; everything that isn't ore or ice moved to
  Reprocess or Sell.
- **Manufacturing** – picking a blueprint copy you own sets Runs to the runs left on it (and caps it).
- Every table highlights the selected row.
- Search suggestions open in a floating list that is always on top.
- Pages remember their results while nothing has changed, and ESI data is kept exactly as long as
  CCP says it is fresh – faster page switching, fewer calls to CCP.
- Help updated for every changed page, plus a new Reprocess or Sell article.

## v1.0 beta – 16 November 2026

First public release.

- Five workflow tabs – Pilot, Mine, Build, Sell, Haul – covering character, skills, finances,
  mining, build planning, reprocessing, manufacturing, blueprints, copying, payback,
  market, market orders, hauling, routes and a watch list.
- Login with EVE SSO using PKCE: no client secret, login kept in the Keychain.
- First-run welcome and setup; Settings → Start Fresh.
- Built-in searchable Help with an A–Z index, walk-throughs and a glossary.
- Fair-price checks and market badges (Inflated, Dumped, Quick, Slow, Tight, Wide).
- Local history (wallet, transactions, mining, orders, jobs, net worth, competition).
- App icon: ore crystal turning into ISK.
