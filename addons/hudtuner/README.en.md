# Tweak UI v0.3.0 beta

English · [日本語](README.md)

Pick a HUD element in Tree of Savior to move, hide or resize it. If it has already disappeared, like the casting bar, find it in recent history. For elements the game manages, Tweak UI opens the native HUD editor and shows a before-and-after comparison.

## Install and open

1. Exit the game. Check for AC-Util's `acutil.lua` and `json.lua` in the game's `release/lua/` folder. Addon Manager can install both.
2. Move any older `_hudtuner-*.ipf` files out of `data/`. Put one copy of **`_hudtuner-💧-v0.3.0.ipf`** directly in `data/`. If Discord changed the filename, restore it, including the water drop.
3. Log in and choose **Addons → Tweak UI** from the document icon at the bottom right, or type `/tweakui` in chat. The Japanese client uses Japanese labels. Other clients use English.

This beta is a manual install. Start somewhere safe, out of combat. Avoid having two HUD editors adjust the same element.

## Try moving the casting bar

1. Use a skill with a casting bar. Within five minutes of finishing the cast, open `/tweakui`.
2. Choose **Recently hidden, never edited → Casting bar**. If you already saved a change, look under **All changes** instead.
3. Drag inside the outline of the bar's last position. Use **X** and **Y** for 1 px adjustments. Choose **Save**, then cast again to check the result.
4. To undo it, open **All changes** and click **Reset** beside **Casting bar**. This works even while the bar is absent.

## Pick something on screen

Choose **Pick on screen**. Check the teal outline and name, then click. Use **Overlap** to cycle through frames under the pointer. You edit a whole window, so clicking one skill may select the entire quickslot bar. Drag the two lines in a panel's heading to move it out of the way.

| Control | What it does |
| --- | --- |
| V · Visibility | Switch between **Follow game** and **Hidden**. Hiding moves the frame off screen. Restoring it lets the game decide when it appears. |
| P · Position | Drag inside the outline or use the X and Y buttons. The saved position uses distances from the edges of the screen. |
| S · Scale | Adjust from 80% to 120% in 5% steps. The original scale counts as 100%. The buttons appear only when Tweak UI can establish a baseline. |

- **Save** remembers changes for this character. For temporary frames the button reads **Apply**. Those entries have a `*` and last until you return to the barracks or exit the game.
- **Cancel** discards the preview and returns to the list. **Esc** discards it and closes the editor. Switching targets or changing maps also discards unsaved edits.
- To clear one property, use its **Reset** button and then **Save**. **Reset frame** or **Reset** beside a list entry immediately clears all changes for that frame.

## Find a frame or use the native editor

**Recently hidden, never edited** lists frames that are absent now, were last seen within five minutes and have no confirmed edit this session. An empty list is normal when you first log in. Combine **Currently**, **Edits** and **Last seen** to narrow the list. After you restore an element, look under **Edits → Reset** for the rest of this session.

**All changes** includes hidden frames and saved frames that have yet to appear. If a row says **Not seen**, you can reset it immediately. Wait for the frame to appear once before editing it again.

Pick the minimap and choose **Edit in native HUD**. The game editor opens alongside a movable comparison window. Linked elements move with their parent group. You cannot start native editing in combat.

1. Check **Before** for the preset, visibility, position and scale. For chat, check width and height.
2. Save or cancel in the game editor. **After** shows the final values for the original selection. Changes appear in teal. **Unknown** means the value could not be read. A dash means it does not apply.
3. Choose **List** to return. **Undo native changes in the game editor.** They persist when you reset, pause or remove Tweak UI.

## Pause, recover or uninstall

| Command | Action |
| --- | --- |
| `/tweakui` or `/hudtune` | Open the list, including after a map change. |
| `/tweakui off` | Suspend Tweak UI changes. If the save succeeds, the next login starts paused too. |
| `/tweakui on` | Resume changes. Reset any conflicting frame individually. |
| `/tweakui status` | Show version, errors, Addons registration, saved frames, conflicts and storage status in chat. |

- **Conflict** means a frame rejected an edit or another process may have changed it. Use **All changes → Reset** for that frame. Check whether another addon also controls it.
- **Write failed** means the change did not save. Check write access to `addons/hudtuner/` and the limit of 128 saved frames per character. Pausing still works immediately, but may not carry over to the next login.
- **Unreadable** means Tweak UI paused without overwriting the file. Exit the game. Back up `addons/hudtuner/`, then move the affected `layout_<CID>.txt` and its `.bak` and `.tmp` files out of the folder if present. To try the previous save, copy the backup back and remove only the final `.bak` from its name. CID identifies the character. If you are unsure which file to move, move the entire folder aside for a clean start on all characters.
- **To uninstall**, exit the game and move the Tweak UI IPF out of `data/`. Keep the settings folder if you plan to reinstall.

## Beta notes and feedback

- A brief popup, a new window or another addon's frame may escape detection. Close the editor, hover over the target and reopen it. Confirmation dialogs and some full-screen overlays are protected.
- Without a scale reader, the casting bar and notifications assume a 100% baseline. Tweak UI cannot detect outside scale changes in that case. Other frames require a readable scale.
- The list holds up to 256 entries. History lasts only for this session. Tweak UI saves neither history nor previews and writes no diagnostic log.

If something goes wrong, please tell me **which frame you tried, the steps, what you expected, what happened, your client language and resolution**, and whether changing maps or logging back in made a difference. A screenshot of `/tweakui status` also helps. Please hide any private information.
