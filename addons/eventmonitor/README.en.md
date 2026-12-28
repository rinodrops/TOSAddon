# Event Monitor

[日本語](README.md) · English · [한국어](README.ko.md)

Keep the latest `/event` progress on screen after the center notification fades. You can move the window, adjust its width, or leave just an **EM** tab at the edge of the screen.

## First use

The window opens automatically the first time you log in. Its controls follow the client's language setting. Japanese and Korean have their own labels. All other settings use English. The game supplies the event text.

- **English and Korean clients** — If your game supports `/event`, type it in chat. Event Monitor keeps recognized replies in the window. The regular center notification still appears.
- **Japanese service with Japanese selected** — Event Monitor checks when your character is ready and every five minutes during an event. Click **Refresh** to check sooner. If another addon has registered `/event` with AC-Util or the command is unavailable, automatic checks and the button are disabled.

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

Long messages wrap and scroll. The window layout and visibility are shared by your team on each server. Active progress is saved per character. A recognized reply to a manual `/event` is recorded even while the window is hidden.

## Troubleshooting

- **Missing window** — Check both edges for the EM tab. If you hid it completely, use **Addons → Event Monitor** or `/eventmonitor`. If you removed AC-Util after hiding the window, reinstall it to reopen the window. Earlier test builds keep their saved settings, including a fully hidden window.
- **No active event** — A recognized no-event message delays the next automatic check for the entire team by 24 hours. You can check sooner with **Refresh** where supported.
- **Update failed** — A reply took longer than about four seconds or could not be displayed. The previous result may be out of date. A successful **Refresh** or manual `/event` clears the pause. Changing maps during a request can delay the next automatic check by up to five minutes.
- **Center notifications** — The addon skips a center notification only when it can match it to its own request. Manual input, an event change, or a no-event message may still produce a center notification.
- **Settings unavailable** — Close the game and check that the `addons/eventmonitor/` folder exists and is writable. Automatic checks pause if settings cannot be saved.

If the window fails to appear, check `addons/eventmonitor/startup.log` for the most recent startup, menu, timer, and display status. This log omits account and character IDs, chat, and notification text.

## Event coverage

During the Japanese gift bag event, a test build showed the event title, free draw count, and ticket count on three lines. The ticket count updated automatically after a ticket was used. Other events and the no-event response have yet to be verified in game.

## Installation and removal

1. Close the game. Move any Event Probe or earlier Event Monitor IPF out of the game's `data` folder.
2. Search for **Event Monitor** in Addon Manager and install it. For a manual installation, extract `eventmonitor-v1.0.0-manual.zip` and merge its `data/` and `addons/` folders into the matching game folders.
3. Check that `data/_eventmonitor-💧-v1.0.0.ipf` and the `addons/eventmonitor/` settings folder are present, then start the game.

To remove the addon, close the game and move its IPF out of `data/`. You can keep the settings folder for later use.
