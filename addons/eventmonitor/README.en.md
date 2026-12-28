# Event Monitor

[日本語](README.md) · English · [한국어](README.ko.md)

Keep the latest `/event` progress on screen after the center notification fades. You can move the window, adjust its width, or leave just an **EM** tab at the edge of the screen.

## First use

The window opens automatically the first time you log in. Its controls follow the client's language setting. Japanese and Korean have their own labels. All other settings use English. The game supplies the event text.

- **Automatic checks** start at first login on the global, Korean, and Japanese services when you play in English, Korean, or Japanese. Once your character is ready, the open window sends `/event` once. No setup is needed. During an event, it checks every **five minutes**. Click **Refresh** to check sooner.
- **Manual refresh only** means automatic checks and **Refresh** are unavailable. This includes other languages that use English button labels. If your game supports `/event`, type it in chat. If another addon registers `/event` with AC-Util, Event Monitor shows a warning and stops sending the command.

AC-Util is optional for normal use, including docking the window.

## Controls

| Action | Result |
| --- | --- |
| Drag the title bar | Move the window. The EM tab faces the nearest screen edge. |
| Drag the double line opposite the EM tab | Change the width without changing the font size. The title shows the width as you drag. |
| Click the EM tab | Dock the window and pause automatic checks. Click again to restore its position and width. If automatic checks are available, the window refreshes once or waits for a request that is already in progress. |
| Gear → UI size | Choose XXS, XS, Small, Standard, or Large. Click **Back** to return to your progress. |
| Gear → Reset width or Reset position | Restore the default width for the selected size or reset the position independently. |
| Gear → Hide completely | Hide the tab as well and stop automatic checks. This option is available only when AC-Util provides a way to reopen the window. The hint below the button tells you how. |
| **Addons → Event Monitor** at the bottom right or `/eventmonitor` | Expand a docked window or reopen a hidden one. A fully hidden window keeps its previous result and refresh schedule. |

Long messages wrap and scroll. The window layout and visibility are shared by your team on each server. Active progress is saved per character. If you type `/event` or `/이벤트` in a client that accepts it, the normal center notification still appears. Event Monitor records recognized replies even while hidden.

## Troubleshooting

- **Missing window** — Check both edges for the EM tab. If you hid it completely, use **Addons → Event Monitor** or `/eventmonitor`. If you removed AC-Util after hiding the window, reinstall it to reopen the window. Earlier test builds keep their saved settings, including a fully hidden window.
- **No active event** — A recognized no-event message delays the next automatic check for the entire team by 24 hours. You can check sooner with **Refresh** where supported.
- **Update failed** — A reply took longer than about four seconds or could not be displayed. Automatic checks pause without a second attempt using an alias. The previous result may be out of date. A successful **Refresh** or manual `/event` clears the pause. Changing maps during a request can delay the next automatic check by up to five minutes.
- **Center notifications** — The addon skips a center notification only when it can match it to its own request. Manual input, an event change, or a no-event message may still produce a center notification.
- **Settings unavailable** — Close the game and check that the `addons/eventmonitor/` folder exists and is writable. Automatic checks pause if settings cannot be saved.

If the window fails to appear, check `addons/eventmonitor/startup.log` for the most recent startup, menu, timer, and display status. This log omits account and character IDs, chat, and notification text.

## Event coverage

During the Japanese gift bag event, a test build showed the event title, free draw count, and ticket count on three lines. The ticket count updated automatically after a ticket was used. First-login checks in English and Korean were simulated. We have yet to verify the actual replies or whether the command appears in chat in those languages. Other events and the no-event response still need in-game testing.

## Installation and removal

1. Close the game. Move any manually installed Event Monitor or Event Probe IPF out of the game's `data` folder. Keep your settings folder.
2. Search for **Event Monitor** in Addon Manager and install or update it. For a manual installation, extract `eventmonitor-v1.1.0-manual.zip` and merge its `data/` and `addons/` folders into the matching game folders.
3. Check that `data/_eventmonitor-💧-v1.1.0.ipf` and the `addons/eventmonitor/` settings folder are present, then start the game.

To remove the addon, close the game and move its IPF out of `data/`. You can keep the settings folder for later use.
