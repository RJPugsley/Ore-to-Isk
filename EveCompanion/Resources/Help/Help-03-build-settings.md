---
id: build-settings
title: Build Settings
section: Getting Started
also: Build
order: 30
icon: slider.horizontal.3
keywords: buyback, corp buyback, corporation buyback, settings, build location, facility, structure, rigs, ME rig, TE rig, facility tax, material hub, price basis, stock location, refinery, yield, refinery yield, ice yield, refinery tax, setup, Raitaru, Azbel, Sotiyo, NPC station
related: characters, manufacturing, reprocessing, build-planner, walk-reprocess-or-sell
summary: Tell the app where you build, where you buy materials, where your stock is and how well your refinery works. The welcome screen asks for these the first time.
---
Build Settings is where the app learns the parts of your setup that it can't read from the game. They're the first sections of the **Settings panel** on the right of the window. It's there on every page: open or close it with the sidebar button at the top right of the toolbar, or **⌘,**. The app remembers whether you left it open. See [Settings Panel & About](help:settings-window) for everything else in the panel.

## Each character has their own

With more than one character, the top of the Settings panel says whose settings you're looking at, and each section's title ends with that character's name or *all characters*. **Build Location**, **Count Stock At**, the **Refinery**, **Corp Buyback** and **Autopilot** belong to that character – switch character and they change with them. The **material hub** and **price basis** are shared by all your characters. See [Several characters (alts)](help:characters).

## Build Location

- **System**: type the name of the system where you run manufacturing jobs. The app looks up that system's live **cost index**, which changes how much each job costs to start.
- **Facility**: an NPC station, or a player structure (Raitaru, Azbel or Sotiyo). Structures have their own material and time bonuses.
- **Rigs (ME / TE)**: if the structure has manufacturing rigs, enter their material and time bonuses.
- **Facility tax**: NPC stations charge 0.25%. Player structures set their own tax, so ask the owner or look at the job window in the game.

## Material Prices

- **Price at**: the trade hub whose prices you use for materials.
- **Cost materials at**: *Sell orders* means what it costs to buy them now. *Buy orders* means what you'd get by selling yours.
- **Use materials I already own**: when ticked, materials you already have count as **free**, so the profit shown is the cash you actually make. Untick it to see the profit as if you had to buy everything.
- **Count stock at**: the station or container where you keep your building materials, or *Everywhere*.

## Refinery

This is where you reprocess (refine) ore.

1. Pick the station or structure.
2. In the game, open the Reprocessing window there, drop in some ore, and read the **yield %** it shows.
3. Type that number in here and choose the ore it was measured on. The app removes your own skill bonuses from it, so it knows the refinery's own bonus. It then works out the right yield for every other ore with your skill for that ore.
4. Do the same with some ice for the **ice yield**. Refinery rigs treat ore and ice separately.
5. Enter the **refinery tax**, if the owner charges one.

Until you enter a yield (it starts at 0), the app assumes a plain NPC station.

**Count ore at the refinery as minerals**: when ticked, ore waiting at your refinery counts as the minerals it would give you, both on Manufacturing and in the Build Planner.

> The game rounds the yield % it shows, so the app's mineral totals can be a tiny bit different from the game's (about 0.05%).

## Corp Buyback

If your corporation buys what you hand in at a share of a hub's price, turn on **My corporation has a buyback** and enter what it pays – for example **90%** of the lowest sell price at **Jita**. Like the refinery, this belongs to the character you're looking at, so each character can have their own corp's deal.

When it's on, **Corp Buyback** appears wherever you choose where to sell – Build vs Sell, the Build Planner (it follows Build vs Sell's choice), Blueprint Payback, Reprocess or Sell and Ore Reprocessing – and as a **Buyback** row in Manufacturing's hub table. It pays your percentage of that hub's lowest sell price for **any amount**, with **no sales tax and no broker fee**. With **Best hub** chosen, the buyback competes with the five hubs, so the app picks it whenever it pays more.

