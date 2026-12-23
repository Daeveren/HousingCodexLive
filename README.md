# Housing Codex

Housing Codex helps you find housing decorations in World of Warcraft Retail, see where they come from, and keep track of the ones you still want.

## Getting started

Install with [CurseForge](https://www.curseforge.com/wow/addons/housing-codex) or download the addon ZIP from [GitHub Releases](https://github.com/Daeveren/HousingCodexLive/releases). For a manual install, extract the `HousingCodex` folder into `_retail_/Interface/AddOns/`. The file `HousingCodex.toc` goes directly inside that folder.

Type `/hc` or left-click the Housing Codex minimap button to open the window. Right-click the button to open settings, or Shift-right-click to jump to **Progress**. The addon compartment and LibDataBroker displays support the same clicks. To assign a keyboard shortcut, open `/hc settings` › **Keybind** and click the button next to **Toggle Window**.

## Features

### Catalog

- **Decor grid.** Browse by category or search by name. With the default filters, searches of three or more characters (two in Chinese or Korean) can also find vendor and faction names or an exact patch such as `12.1.5`. Accents are optional.
- **3D preview.** Select a piece to inspect its model, source, size, dye options, and patch when known.
- **Filters.** Narrow the grid by ownership, wishlist, promotional stock, vendor currency, patch, tracking availability, indoor or outdoor use, dyes, first-acquisition bonus, or catalog tags. Turn on **Hide Shop Items** to exclude shop decor.
- **Wishlist and hidden items.** Star an item to save it. Shift-click it in the wishlist to remove it. To hide it from Housing Codex lists, right-click and choose **Hide this item**. Restore it under `/hc settings` › **See Hidden Items**.
- **Item controls.** Shift-click a trackable tile to start or stop Blizzard's decor tracking. Right-click for **Link to Chat** or **Copy Wowhead Link**.

### Source tabs

- **Quests.** Browse rewards by expansion and zone. **Incomplete** shows quests with rewards you still need. **Complete** shows quests whose decor you already have.
- **Achievements.** Browse rewards by achievement category and check your completion progress.
- **Vendors.** Browse by expansion and zone, or filter by currency. Shift-click an item on this tab to set or clear its seller's waypoint when coordinates are available.
- **Drops.** Find boss loot, treasures, other drops, Endeavor rewards, and Shop decor. **Hide Shop Items** also filters this tab.
- **Professions.** Browse crafted decor and see your collection progress for each profession.
- **PvP.** Find rewards from battleground and rated-PvP achievements, Honor vendors, and Alterac Valley vendors.
- **Renown.** Find reputation rewards by expansion and faction, see the standing they require, and locate their vendors.

### Collection progress

The **Progress** tab breaks down your visible collection by source, expansion, category, and profession. **Most Progressed** takes you to groups you are close to finishing. While a holiday or Timewalking week with decor is running, the tab opens with its pieces, how many you have, and when it ends. The sidebar also shows recent decor gains and placement budgets captured at your own plots. The collection history counts learned decor across the account even when you hide items from the dashboard totals.

### While you play

- **Vendor map pins.** Find sellers with missing decor on the world map. Hover a pin for stock and collection details.
- **Zone overlay.** See missing decor on the map you are viewing, grouped by source. Expand the panel and hover an item for a 3D preview.
- **Endeavors panel.** In a neighborhood, see house XP when available, initiative progress, and recent progress on unfinished tasks.
- **Merchant windows.** An addon icon marks decor for sale. A green checkmark shows which pieces you own.
- **Bags and banks.** The same markers identify decor in bags, the character bank, and the warband bank.
- **Vendor tooltips.** Hover over a known decor vendor to see your progress and the names of missing pieces.
- **Treasure Hunt waypoints.** Accept a supported Decor Treasure Hunt in a housing zone to set a waypoint when automatic waypoints are enabled.

## Help and feedback

Type `/hc help` for the command list, `/hc welcome` to reopen the introduction, or `/hc whatsnew` for the feature showcase. If the catalog fails to load, `/hc retry` starts a fresh load. For a bug report, include the output of `/hc version` and any catalog diagnostics it prints. [Report an issue or request a feature](https://github.com/Daeveren/HousingCodexLive/issues).
