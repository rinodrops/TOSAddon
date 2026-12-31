# RD Mini Addons

[日本語](README.md) · **English** · [한국어](README.ko.md)

Customize the Tree of Savior interface and common actions with 50 options across six tabs. Use RD on its own, with New Nexus Addons, or with [Nexus Addons P](#nexus-p).

[Installation and updates](#installation-and-updates) · [Import settings](#import-settings) · [General settings](#general-settings) · [Recovery and removal](#recovery-and-removal) · [Changes from the original](#changes-from-the-original) · [Testing and support](#testing-and-support)

**Browse by tab** · [View](#view) · [HUD](#hud) · [Tools](#tools) · [Battle](#battle) · [Gear](#gear) · [Chat](#chat)

## Installation and updates

1. Exit the game. Move the original **standalone Mini Addons** IPF out of `data/`. Keep its settings. Use only one Nexus package at a time.
2. In **Addon Manager**, search for **RD Mini Addons** and install or update it. For a manual installation, move any older RD IPF out of `data/`, then download `mini_addons_rd-v1.3.0-manual.zip` from [Releases](https://github.com/rinodrops/TOSAddon/releases). Merge `data/` and `addons/` into the matching game folders. Leave `source/` in the archive.
3. After logging in, choose **Addons → RD Mini Addons** from the document icon at the bottom right or type `/minird`. If RD finds old settings, follow the steps below or choose **Start fresh**.

Choose **Start fresh** to begin with every feature off. RD updates keep your settings, so you can skip the import. RD uses the game’s `json_imc.lua` to save settings. If you install only the IPF, also create `addons/mini_addons_rd/`.

If **Mini !** appears, RD detected the original standalone addon and paused. Exit the game and check for duplicate IPFs. Keep only one RD IPF in `data/` when switching to Addon Manager.

> **Before enabling automatic actions**
>
> [Auto-offer](#goddess-grace-offers) spends silver. [RP refills](#refill-rp-before-entry) use Ectonite as soon as you open the entry window. [Auto-use coins](#auto-use-coins) uses Saule certificates in town. [Repeat stat upgrades](#repeat-stat-upgrades) requires you to confirm the maximum cost. Importing old settings cannot turn these features on.

<a name="nexus-p"></a>

## Using Nexus Addons P

You can open RD settings while the Mini Addons module in P (P-mini) is running. For example, use P for the daily quest window and RD for equipment reminders. RD leaves your P settings alone.

- **P wait** in amber means P handles the feature. The switch stays on the right because RD is still enabled. Hover to see the reason. You can turn RD off while it waits. If you turn off the matching feature in P, RD resumes displays as soon as it can. **Part** or **Partial** means RD yields only the overlapping part, such as your own RP bar.
- With P v2.33.2, turn off the **Kupole potion panel, party list width or split buff background** option in P and turn it on in RD. Leave the rest of P-mini enabled. When both hide options are off, the game shows the panel only if your main Kupole supports automatic potion use.
- **P only** means RD waits even if the individual P option is off. For the quest tracker, short-party entry prompt, popup chat movement and field boss notices, disable P-mini and restart the game to use RD. The three options above also keep this safeguard on older versions or when RD cannot verify the update.
- RD waits while it checks P or cannot confirm a setting. If RD asks for a **restart**, leave the matching P feature off and restart the game. RD skips missed entries, purchases and reward claims. If P claims all weekly boss rewards, RD cannot keep the first tier.

RD also waits if another P module controls the split buff background or collapses the party list to icons. Only the affected option waits.

## Import settings

Use the first-run prompt or open **Addons → RD Mini Addons → gear → Import settings**. RD leaves the source files untouched.

1. Choose **Original** or **Nexus P** if RD finds both. With one source, RD goes straight to the preview.
2. Choose **All settings** when offered. Scroll through **Current → New** for all six tabs, including switches that will turn off.
3. Click **Apply all** to save, or **Cancel** to keep your current settings. The button appears only if something would change. A failed save keeps the previous settings.

To transfer only your party buff settings, select the source and choose **Party buffs only** and **Apply buffs**. The preview shows how many selected buffs are eligible or skipped. An unreadable or empty list leaves your filter unchanged.

| Settings | What happens |
| --- | --- |
| Importable | 38 switches, map entry zoom and party buff selections. Missing or invalid values are skipped. |
| Set up in RD | Goddess' Grace, Ragana visibility, Team Storage focus, short-party consent, RP refills, weekly boss and Velnice rewards, coin use, stat upgrades and hair enchant presets. Claim history, the target week, coin scope and saved presets stay local to RD. |
| Kept on this account | Display language, window sizes and positions, pause state, per-character auto-cast preferences, last Velnice floor and town music. |

## General settings

The **Addons** menu and `/minird` use AC-Util. If menu registration fails, open settings with the **RD Mini** button. All features work without AC-Util. While paused, click **Mini II** and choose **Resume**.

Drag the two lines on the left to move settings. Click **×** at the top right to close. Choosing the menu entry or command again keeps the current view and edits. The inventory and character windows cover the settings panel, shop bar and channel switcher where they overlap.

The active tab is underlined. Use the switch on the right to turn an option on or off. Click any option marked **›** to see its settings. Hover over an amber **ON** to see why an option is waiting or suspended. For **Unavailable**, switch the option off and back on to retry.

Open the gear at the top right of **RD Mini**. Click **Back** to return to the previous tab.

- **Language** offers **Auto**, **日本語**, **English** and **한국어**. Auto uses Japanese on the Japanese client, Korean on the Korean client and English elsewhere. Game windows and item and skill names follow the client language.
- **UI size** offers **Small**, **Standard** (default) and **Large**. It resizes the panel, launcher and daily quest window together. Shop icons and the [channel switcher](#channel-switcher) each have their own size. Language and size changes take effect immediately and are saved per account.
- **Reset position** restores the settings panel, shop bar, daily quest window, raid record and channel switcher to their initial positions after confirmation.
- **Pause all** stops RD without clearing your switches. Click **Resume** above the tabs to continue. Pausing leaves the cursor and camera where they are and keeps closed menus closed.

## View

| Option | What it does |
| --- | --- |
| Daily quest window | Shows tracked daily quests in a movable window. A dash means progress is unavailable. |
| Party map and channel | Adds the map and channel to each online party member’s row except your own. |
| [Character gauges](#character-gauges) | Choose HP colors, markers and values separately for yourself and other players. You can also show your stamina and RP together. |
| Hide split buff background | Makes the default background transparent and respects custom skins. |
| [Filter party buffs](#filter-party-buffs) | Click the name to choose buffs. The switch on the right enables the filter. |

### Character gauges

Open **View → Character gauges ›**. The **Self** and **Others** columns apply to visible overhead gauges, including players outside your party. The upper-left HUD and the party list stay unchanged.

- **HP percentage** shows a whole percentage above the left edge of the bar. RD rounds down and shows at least 1% while you are alive. It can show a percentage even when exact totals are unavailable. Both switches start off.
- **HP % font size** applies to you and other players. Drag the slider to preview sizes from 13 (default) to 36. Release to save. The − and + buttons adjust the size by one.
  - When the percentage needs more space or would overlap a marker or shield, it moves to the left of the bar. RD tries the right side if space is tight. The percentage returns when it fits again. The optional label appears only when it fits above the percentage.
- **Label** adds a left-aligned state name above the percentage. Select Off (default), UI (follow the RD display language), Japanese, English, or Korean. The name disappears in the normal range and at zero HP.
- **Revenge cutoff** lets you choose 44% (default) or 34%. At 40% HP, for example, the 44% setting shows Revenge and the 34% setting shows the normal state. The language and cutoff apply to both columns.
- **HP markers** shows one dot at the selected Revenge cutoff and one at 90% for Perfect. Changing the cutoff moves the Revenge dot. Each dot lights up in range and stays hollow otherwise. RD limits the indicators to relevant effects when it recognizes your gear or buffs. These are estimates based on HP.
- **HP bar colors** uses green for Perfect (90% or higher), crimson for Revenge (1% through the selected cutoff) and bright orange otherwise. Turn it off to restore the original palette. The cutoff still applies to colors and markers when percentages are hidden.
- **Current / max** shows values on each bar. With bar colors off, the HP text changes color instead. RD omits exact values when only a ratio is available. RD hides state labels and markers that would overlap a shield. It also hides any text or markers that conflict with MiniGaugeText or Vakarine Equip until space is available. Hover over the switch for details.
- **Stamina + RP** controls both extra bars for your character. The four rows are HP, SP, stamina and RP. Without a relic, only the first three appear. The stack is 25 px high without numbers. Switching this off restores two bars at their original height. This setting never refills RP.

The previous **Relic RP gauge** setting carries over to **Stamina + RP**. Colors, markers and values start off. A fresh installation keeps the original gauges until you customize them. Pausing RD or entering a colony map restores the original display.

### Filter party buffs

Open **View → Filter party buffs ›**. The picker opens on **Selected** if any of your choices qualify, or **All** otherwise. Read down the left column first, then the right. Each page holds up to 24 entries. Smaller screens show fewer rows or a single column.

- Hover over a row for the full name and ID. Search by name or ID and press Enter. The search stays active across tabs. Click **×** in the search field to clear it.
- **Seen in party** lists eligible buffs observed on other party members, including buffs hidden by RD and buffs seen while the filter is off. Click the tab again to refresh it. Pausing RD stops recording. The history stays in memory and clears on a character change, logout or add-on reload.
- Click a row to toggle and save it immediately. Unchecked rows in **Selected** stay in place until you search or select a tab again, so a second click restores a choice.

Press Esc or click **×** in the top right to return to **View**. Use the switch on the right to enable the filter. Only other members' regular buffs are filtered. Debuffs and your own buffs stay visible. Turning the filter off, clearing the selection or pausing RD restores the standard display.

The picker follows the game's party display rules. The **Selected** count may drop after a game update. RD keeps previously selected IDs that the game no longer displays, even when you edit or import other choices. You do not need to import them again. If none of your selections qualify or the list is unavailable, RD leaves the standard display in place.

## HUD

| Option | What it does |
| --- | --- |
| Zoom | Applies once on map entry. Adjust the default of 336 in steps of 10. Manual changes last until the next map. |
| Character name | Shows the character’s name in place of the team name at the top left. |
| Hide quest list | Hides the standard quest tracker. The daily quest window works independently. |
| Fit party width | Trims the right margin while keeping visible buffs, debuffs and the original row height. |
| Lower matching window | Lowers the window during matching and restores its position in the window stack afterward. Respects other add-ons’ changes and never consents to entry. |
| [Goddess' Grace › Auto-open and Auto-offer](#goddess-grace-offers) | Opens the event window once on an eligible map. Configure automatic offers separately. |
| Hide Ragana | Hides Ragana’s apparition in town. Turn this off or pause RD to restore it. If it stays hidden, turn the option off and reenter the map. |
| [Channel switcher](#channel-switcher) | Shows the current channel and population in rows of five. Click a channel to request a move. |

### Goddess' Grace offers

**HUD → Goddess' Grace → Auto-open** opens the window once per event on an eligible map. Leave Auto-offer off to keep all bids manual.

**Auto-offer spends silver.** Both stages are selected by default. The first costs 200 times the base price. The second can exhaust your silver even at 1×. To try a small run, set one offer at 2× and one at 1×. The total is three times the base price.

Under **HUD → Goddess' Grace**, choose each stage's multiplier (1–20) and count (1–99,999,999). Use **Save values** or Enter to save both rows. Going back discards unsaved numbers. Switches save immediately. Review the next event summary before enabling **Auto-offer**. This option starts off and cannot be enabled by importing old settings.

| First | Second | With the default numbers and Auto-offer on |
| --- | --- | --- |
| ON | ON | Make 10 offers at 20×. Wait for the tenth result, then switch to 1× for up to 99,999,998 offers. |
| ON | OFF | Stop after 10 offers at 20×. |
| OFF | ON | Start at 1× and continue up to the second limit. |
| OFF | OFF | Make no automatic offers. |

RD opens the standard window at the start of the next event on an eligible map, even with Auto-open off. It waits for your own results before advancing. Other players’ wins do not count toward your total. Joining mid-event, editing settings or reopening the window cannot start a sequence. RD skips the start if you are already interacting with the event, editing values or unable to save.

Use the game’s stop button, close the event window, change the offer settings, or pause RD to stop this event. **Submitted offers cannot be canceled.** A timeout, map change, lack of silver or prizes, blocking dialog or event end stops both stages. If funds run out in the first stage, RD stops there. Turn **Auto-offer** off to skip future events without losing your settings.

### Channel switcher

**HUD → CH size** lets you choose **Small**, **Standard** or **Large** even while the switcher is off. It defaults to **Standard** on a fresh install. RD saves the two sizes separately for each account.

**HUD → Channel switcher** shows up to five channels per row. In Klaipeda, channels 1–5 occupy the first row and 6–10 the second. Population changes update only the affected entries and leave the buttons in place. Drag the header to reposition the window. The gold border marks your current channel. The number below each channel is its population, colored according to the game's traffic level. Hover for details. A click uses the game's channel selection handler. New Nexus Addons’ **No Check** may skip confirmation. Your current channel, closed channels and stale entries are unavailable. RD hides the window while channel changes are restricted.

## Tools

| Option | What it does |
| --- | --- |
| Hide instance buttons | Hides up to eight small buttons inside instances. The new bottom-right menu stays visible. |
| Shop buttons in town | In supported towns, the Market, Mercenary Badge Shop and Goddess Token Shop appear in a column to the left of the TP and event icons at the top right. Drag the two lines next to the top icon to move all three. You can use them while settings are open. Turn this off to keep them hidden across logins. |
| Shop icon size | Use − and + to choose 44, 56 (default) or 64 px. Size and position are saved per account. **Reset position** in general settings anchors the icons to the top right again and keeps your chosen size. |
| Hide Kupole potions | Hides the potion bar. RD does not save its position. |
| Hide pet menu | Closes the companion’s radial menu. |
| Play town BGM | Play a track in town with the game’s BGM player. RD replays it once on your next town visit if the title and row still match. Stopping playback or changing the playlist can prevent replay. |
| [Boss entry](#boss-entry) | Add two raid entry buttons above the Favorites list on the content board. |

### Boss entry

Turn on **Tools → Boss entry → Show buttons on Favorites** (off by default). Open Favorites on the content board. Both buttons stay above the list, leaving all ten slots available.

- **Enter Weekly Boss Raid** shows this week’s remaining attempts and starts a **normal run**. Use the game’s Weekly Boss Raid tab for practice.
- **Enter Joint Strike Raid** works during the server’s admission window. For re-entry after the deadline, use the game’s Joint Strike Raid tab.

**Skip normal confirmation** is on by default. When you can accept the relevant weekly quest, only **Skip with a quest reminder** applies. It starts off, so you still see the reminder. Turn both off to confirm every entry. These options apply only to RD’s buttons.

**Using Nexus Addons P v2.35.0?** If P automatically collects weekly boss rewards, the board may be invisible for about 10 seconds after you log in to town. Wait for collection to finish, then press F10 again.

## Battle

| Option | What it does |
| --- | --- |
| Reward ticket alert | Shows a local reminder when you have a qualifying ticket for one of six raids. Covers 12 ticket types and never spends them. |
| Compact raid record | Places the clear time above personal and friend records on a translucent panel. Drag it to save its position. |
| Move panel and cursor | Makes the revive window movable. In mouse mode, the cursor moves once to the first revive button inside an instance. You click it yourself. |
| Auto-cast per character | Remembers the current auto-cast setting for each character and restores it on entry. Leave this off to share a single setting. |
| Party death and revival | Notifies you when a party member’s HP reaches zero or recovers. Skips initial loading and map or channel changes. |
| Velnice floor and rounds | Restores the last floor if available and reports round clears. The game handles confirmation and results. |
| [Weekly boss builds](#weekly-boss-builds) | Groups class rankings by team and best damage. |
| [Skip short-party prompt](#skip-short-party-prompt) | During normal matching, clicking the short-party button gives consent immediately. |
| [Refill RP before entry](#refill-rp-before-entry) | Uses Ectonite when you open the entry window in town. |
| [Velnice auto-claim](#velnice-auto-claim) | Requests last week’s reward in town once a week starting at 09:00 Monday, server time. |
| [Weekly boss rewards › Auto-claim](#weekly-boss-rewards) | Checks the selected week’s rewards when you enter town. |
| [Weekly boss rewards › Keep the first tier](#weekly-boss-rewards) | Skips the first damage tier and adds a separate button for the higher tiers. |

### Weekly boss builds

**Battle → Weekly boss builds** adds **Builds** to the weekly ranking. Choose **Scan class tree** or **Scan all trees** to request missing rankings. The list shows up to 100 teams by best damage. Only classes with matching team and damage records appear together. Rankings marked **Partial** may change as more classes load. Hover for details. Check the number of classes loaded. Even a complete scan can miss classes outside their leaderboard cutoff. Changing class, changing week, closing the window or pressing **Stop scan** stops further requests. Unconfirmed responses time out. Results stay in memory for the selected week only.

### Skip short-party prompt

**Battle → Skip short-party prompt** starts off. When enabled, clicking the short-party entry button during regular auto matching gives consent immediately in either window size. RD never consents at the start of a match. Party entry, cancellation, reentry and locked tickets keep the standard behavior. RD defers to Indun Panel for its automatic Singularity and Challenge consent and keeps the prompt if the source of a potentially overlapping match is unclear.

### Refill RP before entry

**Battle → Refill RP before entry** starts off. When enabled, the next time you open the standard entry window in town, RD fills the equipped relic using Ectonite worth 10 RP per piece. **Canceling entry does not return spent materials.** At 648/1,000 RP this takes 36 pieces. At 999/1,000 it takes one. RD skips locked items and 1,000 RP materials. If supplies are insufficient, RD spends nothing.

RD skips the initial map load, reentry, active matchmaking, manual material selection and overlapping refills by the client or Dungeon RP Charger. Indun Panel entries are eligible if the standard window opens. Direct or fast entry can bypass the refill. RD never delays entry. Completion requires a success event and matching RP and material counts. If the result remains unclear after eight seconds, RD will not retry on that map. Hover over the switch for its status.

### Velnice auto-claim

Enable **Battle → Velnice auto-claim** separately from the floor and round display and weekly boss rewards. It starts off and stays off when importing legacy settings or recovering a backup.

- The season resets Monday at 06:00 server time. Claims open at **09:00**. Before 06:00 on Monday the previous claim window still applies. See the [official guide](https://treeofsavior.com/page/guide/view.php?n=42).
- RD requests last week's reward in town, including when you enable the switch there or stay through the opening time. It waits for the ranking window and trade screens to close and other automatic actions to finish.
- RD records the week before sending. Characters sharing this account's RD settings get at most one automatic request per week, even across restarts and setting changes. A failed save stops the request. Manual clicks on the standard claim button while enabled count toward this limit. RD cannot see claims made on another PC or while disabled.
- **The message confirms a request only.** The game decides eligibility. RD may send a request even if you skipped that week or already claimed. If you did not receive the reward, check the standard ranking window and claim manually.

### Weekly boss rewards

Open **Battle → Weekly boss rewards**. Both switches start off on a fresh install. Importing old settings cannot turn them on.

- **Auto-claim** checks on your next town entry. **Last week** (the default) includes damage rewards and eligible base class ranking rewards. **This week** includes damage rewards only. Neither selection claims individual class ranking rewards.
- **Keep the first tier** excludes damage tier 1 from RD claims. It also adds **Claim tiers 2+** to the game's damage rewards window for the displayed week. You can use it with Auto-claim off. **The game's own claim-all button still includes tier 1.**

RD waits for each claim to be confirmed. Close the rewards window to stop a manual sequence. Opening the content or rewards window interrupts automatic claims. Turning a switch off or pausing RD stops further requests. Requests already sent cannot be canceled. If a result is unclear, check the status at the bottom of the RD rewards panel and the game's rewards screen. RD records an unresolved request to avoid sending it again. Changing maps stops further requests.

## Gear

| Option | What it does |
| --- | --- |
| Ark and seal reminder | Warns once about empty gear slots in the entry windows for 17 hard raids. Equipment stays unchanged. |
| Vakarine alert | Shows a local alert once per raid when you wear at least five pieces with Vakarine’s Blessing. |
| Enchanted skill tips | Hover over the current or proposed skill icon in the skill enchant window to see its description. |
| Fill skill materials | Fills the required materials when available. Start the enchantment and choose the result yourself. |
| [Bag slot decorations](#bag-decorations-and-ichor-search) | Adds item images, grade borders and trade restrictions to bag slots. |
| [Ichor OR search](#bag-decorations-and-ichor-search) | Highlights ichors with options matching any submitted search term. |
| [Option ranges](#options-and-crafting) | Shows known caps and opens the game’s option list when you choose a row. |
| [Fill crafting materials](#options-and-crafting) | Fills available materials and the maximum craftable quantity. Check the amount before starting. |
| [Repeat stat upgrades](#repeat-stat-upgrades) | Repeats upgrades on one item after you confirm the target, attempt limit and costs. |
| [Hair enchant presets](#hair-enchant-presets) | Saves named conditions for the game's auto-enchant feature. Enter the attempt limit each time. |
| [Auto-use coins › Auto-use in town](#auto-use-coins) | Uses eligible Saule certificates in town according to your chosen scope. |

### Bag decorations and ichor search

**Gear → Bag slot decorations** adds card art, skill gem icons, recipe results, assister portraits and NoTrade labels on untradable ichors. Colored borders identify known aether gem tiers and some older ichors, belts and shoulders.

**Gear → Ichor OR search** highlights ichors matching any of the space-separated terms in a submitted inventory search. For example, enter `STR DEX` to find either option on an English client. Multiple terms also match item names, legend prefixes and earring classes. Extra hits appear in the regular bags and overflow slots. Category filters, tab indicators and navigation stay under the game's control.

**Using Inventory Plus from New Nexus Addons**

| Inventory Plus setting | What RD does |
| --- | --- |
| Slot decorations | Adds grade borders only. |
| Ichor option search | Leaves searching to Inventory Plus. Turn its search off to use RD’s. |
| Merged stacks | Keeps dimmed duplicates dim. |
| Category view | Pauses both features until you return to bag view. |

### Options and crafting

**Gear → Option ranges** shows known caps on ichors, belts and shoulders. Selecting an option opens the game's list of possible rolls and ranges. You still choose whether to reroll and which result to keep.

**Gear → Fill crafting materials** fills a newly opened recipe with available materials and sets the maximum feasible quantity. Check the quantity before crafting. RD keeps manual edits and leaves recipes with missing, locked or ambiguous materials for manual selection. You must start crafting yourself.

### Repeat stat upgrades

Enable **Gear → Repeat stat upgrades** to add controls to the equipment manager's Upgrade tab. The switch starts off. Enabling it does not spend materials. The standard single-attempt button stays available.

1. Select one eligible weapon, armor piece, belt or shoulder item. Necklaces, rings, regular reinforcement, skill enchantment and the old standalone window are excluded.
2. Set **Target rank** (default 20) and **Max attempts** (default 5). Each accepts 1–20.
3. Click **Start repeats**. Check the gear, current and target ranks, attempt limit and cost per material or currency. The maximum is the cost per attempt multiplied by the limit. Confirm to begin. RD checks funds for one attempt at a time.
4. Click **Stop** to end the run. **An attempt already submitted cannot be canceled.** The start button may stay disabled while a result is pending.

RD waits for a success message and a higher rank on the same item. It stops at either limit and on failure, an uncertain result, a cost change, insufficient materials, a locked or replaced item, manual intervention, a tab change, window closure or Pause. Restarting requires a new confirmation. The two numbers and run progress are never saved to disk.

### Hair enchant presets

Enable **Gear → Hair enchant presets**. Select a hair accessory and a scroll, then open the standard auto-enchant settings. **Presets** appears to the left of the Back button. This feature starts off.

1. Set the conditions in the standard window. Click **Presets**, enter a unique name and click **Save new**. The list is shared by characters on this account.
2. Click **Apply** to restore up to three options with minimum values, AND/OR mode and the stop-on-rank-up setting. You can also save rank-up alone. If any condition is unavailable for the current rank or scroll grade, RD keeps your existing inputs.
3. **Applying a preset clears the attempt count.** Enter a new limit, review the conditions and scroll cost, then start the run with the standard button. Applying a preset spends no scrolls.
4. Edit the conditions in the standard window and use **Overwrite → Confirm** to update an entry. Use **Delete → Confirm** to remove one. Page arrows let you browse more than four presets.

RD saves no gear, scroll or attempt count. Preset editing is unavailable during a run. The game controls repeats and stopping. Fast mode and target-rank runs from Nexus P are excluded.

### Auto-use coins

Under **Gear → Auto-use coins**, choose a scope and turn on **Auto-use in town**. It starts off even after importing old settings. Close RD Mini to apply the change. Only Saule certificates worth 1, 100, 1,000, 5,000, 10,000, 50,000 or 1,000,000 qualify.

| Scope | When coins are used |
| --- | --- |
| **New only** (default) | RD matches a pickup in town with a new stack. It skips coins merged with existing stacks and those brought back to town. |
| **Include held** | RD also uses eligible coins already in your bag on town entry or after setup. This includes coins held at login and those brought back from a dungeon. |

RD uses the standard right-click action and checks the stack decrease and corresponding balance increase before continuing. It skips locked and unavailable items and avoids trading, storage and Goddess' Grace windows. A weekly reward check takes priority on town entry. If a response takes over eight seconds or the amounts disagree, RD stops and displays **!**. Check your bag and balance before switching the feature off and on to resume.

## Chat

| Option | What it does |
| --- | --- |
| Extend chat window drag | Lets you drag extra chat windows to the screen edges. The game saves the final position. |
| Member info in menus | Adds **Member info** to supported chat, party, guild, friend and character menus. Selecting it runs `/memberinfo` for the identified team. |
| [Chat link buttons](#links-and-recipients) | Inserts map or party links and lets you open the bag to link items. You send the message. |
| [Switch group chats](#links-and-recipients) | Click the recipient to switch groups without losing your draft. |
| Hide selected notices | Hides recognized Perfect effect changes and Black Market announcements in chat. Messages, errors, rewards and screen notices stay visible. Turn off to restore rows still in the log. |
| Field boss alerts | Shows recognized appearances and disappearances locally with the location when known. RD never posts them to the guild. |
| Baubas alerts | Enable only this option to follow Baubas alone. When both alerts are on, identical events at the same location appear once per five seconds. |
| Focus team storage | In Klaipeda, Orsha and Fedimian, selects Team Storage initially when both storage choices match. You confirm. Respects a moved cursor and skips housing and raid dialogs. Works with SkipSwitch. |

### Links and recipients

**Chat** lets you move extra chat windows to the screen edges. Choose **Member info** in a supported chat, party, guild, friend or character menu to run the game's `/memberinfo` command for that team. The chat buttons insert your location or a party invitation at the cursor, or toggle your inventory. The three buttons share the original bar with the input field and hide when a long recipient leaves too little space to type. Allow link joining in your party settings first. Dragging an item from the regular bag while chat is open can insert an item link. RD skips this in Inventory Plus category view and during material selection. Left Ctrl + click remains available. The recipient stays the same and you send the message yourself.

**Chat → Switch group chats** lets you click the group name in the input bar and pick another group. Matching names include the room ID. RD checks the room again before switching. Your draft and links stay in place. Check the recipient and send manually.

## Recovery and removal

- **Settings will not load** — RD stops overwriting an unreadable file. Exit the game, move `addons/mini_addons_rd/<AID>.json` to a safe location and, if needed, copy `<AID>.json.bak` to `<AID>.json`. Each account has a separate file.
- **Remove RD or restore your previous setup** — Exit the game and move the `_mini_addons_rd-💧-*.ipf` file out of `data/`. Only restore previous IPFs compatible with your client.
- **Ragana stays hidden** — Turn off **Hide Ragana** and reenter the map.

## Changes from the original

RD covers 48 of the original 56 options. The game provides six, including hair enchant repeats. Hair presets and boss entry shortcuts bring RD's total to 50. Imports cover 38 switches.

| Original option | Current behavior |
| --- | --- |
| Effect opacity for yourself, others and bosses, channel display and colony respawn timer | Use the game's settings and indicators. RD's channel switcher is optional. |
| Automatic hair enchanting | The game repeats the enchantment. RD saves conditions. Set the attempt count each time. |
| Higher coin shop quantity limit | Certificate shops reject quantities above 9,999 at review. Split large orders manually and check each cost. Auto-use coins is independent. |
| Silence cooldown warnings | The original method drops skill input and can prevent other add-ons from seeing it. RD keeps the game's input handling and warning sounds. |

RD omits the old EP13 reputation shop shortcut, forced changes to shared menus and the HUD, the BGM mute shortcut, token warp countdown, numeric FPS entry, preset listing and enhancement quantities, and special handling for event items, gem insertion and roasting. Raid records and ticket alerts have separate Battle switches. Dormant options remain inactive.

## Testing and support

Simulations cover 50 options using the Lua extracted from the packaged IPF. We checked the Japanese client’s UI definitions and ran selected New Nexus Addons v1.3.7 callbacks in both load orders, including Indun Panel, Dungeon RP Charger, Quickslot Operate, Separate Buff Custom, Continue Reinforce, Inventory Plus, Archeology Helper, No Check and Silent Velnice Ranking.

| Coverage | Features |
| --- | --- |
| Checked in the Japanese client | Favorites button placement, normal Weekly Boss Raid entry and attempt count, closed Joint Strike Raid button, Gauge alignment for your character and other players, raid record layout, size labels, party buff picker layout, chat link placement, tab captions, hiding and restoring Ragana without leaving a click target, and the Goddess' Grace settings screen. |
| Partially checked | Party buff filtering in combat, bag decorations and search, and equipment alerts still need individual checks. |
| Simulations only | Joint Strike Raid entry, all four confirmation settings, Addons menu, `/minird`, independent shop bar, HP color and marker changes at the thresholds, gear and effect detection, language switching, current party buff eligibility, weekly boss and Velnice claims, automatic offers during an event, storage focus, the short-party shortcut, coin use, RP refills, repeat stat upgrades and hair enchant presets. |

Windows may overlap with some display settings or add-on combinations. Some Japanese boss and system messages may use unrecognized formats.

Report problems on **Discord (`rinodrops`)** or [GitHub Issues](https://github.com/rinodrops/TOSAddon/issues). Include your RD and client versions, other add-ons, the affected option, steps to reproduce, and expected and actual results. Hide account IDs and character names, including in screenshots.

[Credits and changes](../../NOTICE.md#rd-mini-addons) · [Nexus Addons P license](LICENSE)
