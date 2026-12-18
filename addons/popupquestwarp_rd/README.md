# Popup Quest Warp RD 💧

日本語 · [English](#english)

クエストの行き先、街の帰還石、ワープスクロールを小さなバーから選べます。Toukibi さんの [Popup Quest Warp v1.0.1](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/PopupQuestWarp) をもとにした非公式の派生版です。

## 導入と移行

1. ゲームを終了し、旧版の `_popupquestwarp-⛄-v1.0.1.ipf` を含む旧 IPF を `data/` の外に移します。設定フォルダーは残します。
2. Addon Manager から導入するか、手動配布 ZIP の `data/` と `addons/` をゲームフォルダーに統合します。`source/` はビルド用です。
3. `data/_popupquestwarp_rd-💧-v1.0.1.ipf` と `addons/popupquestwarp_rd/` を確認します。設定フォルダーがない場合は作成してください。

初回起動時に `addons/popupquestwarp/setting.json` と `setting_sub.json` があれば、位置、表示方向、帰還石の表示、街の開閉、お気に入りを引き継ぎます。旧設定には書き込みません。新しい設定は全キャラクター共通で `addons/popupquestwarp_rd/setting.json` に保存します。

## 操作

- 一覧の背景にはゲーム標準の半透明の黒を使っています。街の見出しやクエストにカーソルを合わせると、その行が淡い金色になります。
- **ワープの矢印にカーソルを合わせる**と一覧が開きます。バーと一覧から離れると閉じます。一覧を開くだけでは移動や消費は発生しません。
- **左側**は街とお気に入りです。街の見出しを押すと折りたたみ、その街のクエストは右側に移ります。**右側**はマップ名順のクエスト一覧です。マップ名の星でお気に入りを切り替えます。
- クエスト名を押すと標準のワープ処理を呼び出します。高レベル地域の確認や移動制限はゲームに従います。クエストの進行で行き先が変わったときは一覧を見直してください。
- 帰還石・スクロールのアイコンを押すとそのアイテムを使用します。**スクロールは消費されます。** 同じ種類の残数は複数の束を合計し、使用時にロックや期限切れを確認します。誤操作を防ぐため、使用・移動の要求後3秒間は次の要求を受け付けません。
- バーの二本線をドラッグして移動します。右クリックメニューから更新、表示する帰還石、縦横、位置固定、位置のリセットを選べます。

Addon Manager の `acutil.lua` が使える場合、`/ppqw` でバーの表示を切り替えられます。`/ppqw update` は再読み込み、`/ppqw resetpos` は位置のリセット、`/ppqw jp` と `/ppqw en` は言語切り替えです。`/ppqw reset` はお気に入りを含む RD 版の設定を初期化します。

## English

Popup Quest Warp RD is an unofficial port of Toukibi’s [Popup Quest Warp v1.0.1](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/PopupQuestWarp). It puts quest destinations, town stones and warp scrolls on a compact bar.

### Installation and migration

1. Close the game. Move any old Popup Quest Warp IPF outside `data/`. Keep the original settings folder.
2. Use Addon Manager or merge the manual ZIP’s `data/` and `addons/` directories into the game directory. Keep `source/` outside the game directory.
3. Check for `data/_popupquestwarp_rd-💧-v1.0.1.ipf` and create `addons/popupquestwarp_rd/` if your ZIP tool skipped it.

On first launch, the addon reads `setting.json` and `setting_sub.json` from `addons/popupquestwarp/` if available. It imports the position, orientation, visible stones, town sections and bookmarks. All characters share the new `addons/popupquestwarp_rd/setting.json`. The original files remain unchanged.

### Controls

- The list uses the game's translucent black menu background. Hover over a town heading or quest to highlight its row in pale gold.
- Hover over the warp arrow to open the list. Moving away closes it. Opening the list does not use an item or initiate travel.
- The left column contains towns and favorites. Collapse a town to move its quests to the right column. The right column groups quests by map. Click a star to toggle a favorite.
- Click a quest to use the standard warp action. Game restrictions and high-level destination prompts still apply. If the quest destination changes before you click, review the updated list.
- Click a stone or scroll to use it. **Scrolls are consumed.** Counts include all stacks. Locked and expired stacks are skipped when selecting an item. The addon ignores further item or travel requests for three seconds after each request.
- Drag the handle to move the bar. Right-click to refresh, choose visible stones, switch orientation, lock the position or reset it.

With Addon Manager’s `acutil.lua`, use `/ppqw` to toggle the bar, `/ppqw update` to refresh, `/ppqw resetpos` to reset its position, and `/ppqw jp` or `/ppqw en` to switch languages. `/ppqw reset` resets all RD preferences, including favorites.

## License

Popup Quest Warp v1.0.1 by Toukibi. Modified by rinodrops on 2026-12-19 to update quest eligibility and inventory handling, combine the bar and popup in one addon, and migrate settings. Distributed under the [GNU General Public License v3](LICENSE), without warranty. The manual ZIP includes the corresponding source and build tools. From its `source/` directory, run `node tools/build.cjs popupquestwarp_rd` with Node.js 22.2 or later.
