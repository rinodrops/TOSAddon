# QuickTravel 💧

日本語 · [English](#english)

**v0.2.3 試用版**　行き先を選ぶと、現在のマップや所持品から移動手段を選びます。クリックすると実際に移動や退場を開始します。封鎖戦内部からの退出は実機確認前です。

## 導入

1. ゲームを終了し、`data/` とその下にある QuickTravel Probe や旧 QuickTravel の IPF をゲーム外に退避します。Probe の設定とログは残せます。
2. `_quicktravel-💧-v0.2.3.ipf` を `data/` に置き、ゲームの `addons/quicktravel/` フォルダーを作ります。
3. ゲームを起動します。初期位置は画面左です。星（お気に入り）と家（街）のアイコンが目印です。前提アドオンはありません。日本語クライアントでは日本語、その他では英語で表示します。

## バーの操作

| 操作 | 動作 |
| --- | --- |
| マウスを重ねる | 候補と予想経路が開きます。経路欄を含め、行のどこを押しても今回だけその行き先を選べます。 |
| お気に入り | 既定のクエスト地点へ移動します。未設定なら一覧を開きます。 |
| 街 | 初期値はクラペダです。オルシャ、フェディミアンも選べます。すでに目的の街ならワープしません。 |
| 右クリック | 設定を開きます。タイトル右端の虫眼鏡（−／＋）で小・標準・大を切り替えます。初期値は標準です。小では縮小、大では拡大の虫眼鏡が隠れます。左端の二本線はドラッグ用です。 |
| 封鎖戦 | 設定で紋章を追加できます。集合場所を選び、移動を確認します。到着後、必要なら「1chへ」を押します。イベントの開始操作は行いません。 |

**初めてのお気に入り**　右クリック →「お気に入りを編集」で、マップとクエスト名を見て「＋」で登録し、「選択」で既定にします。「−」で解除します。追跡欄に出ていないクエストも対象です。進行で対象が変わったら、変更先を確認して「更新」を押します。完了したクエストは移動できません。

ピンと街ごとに到着後の ch を設定できます。「ch −」は変更なし、左クリックで次、右クリックで前の番号です。最終到着を確認できた場合だけ、異なる利用可能な ch への変更を一度要求します。戦闘中や閉鎖時は見送ります。バーの位置・固定、表示サイズ、移動ログは全キャラクター共通です。ピン、既定先、ch、表示するアイコンはキャラクター別です。

## 退場とキャンセル

- 通常のフィールドではクエストワープと再使用可能な帰還石を優先します。街外のピンは指定地点への到着を確認します。同じマップにいるだけでは完了しません。
- 通常レイドで家のアイコンを押すか、一覧から街を選ぶと、バラック経由で同じキャラクターに戻る経路を優先します。レイド中に街へのクエストワープや帰還石は試しません。マップ名からしかレイドと判断できない場合は「退場して移動」を押すまで退場しません。
- Instant CC が有効で連携できる場合は委任し、無効・未導入なら内蔵処理を使います。元の場所に戻ったことを確認できれば、必要な追加移動を一度だけ試みます。復帰先が不明な場合や再読込後は行き先をもう一度選んでください。
- マップ切替中に出発地が表示されても、移動を再要求せずに新しいマップ情報を待ちます。復帰直後に今回の Instant CC の予約が残っているときは、解除を最大10秒待ちます。予約の変更や時間切れがあれば、追加移動や ch 変更を行わずに追跡を終えます。
- 「バラック移動まで」はゲームが通知した退場待ち時間です。再被弾で延びることがあります。中止はゲームの標準画面で行います。Instant CC の予約が残ったときは、次のバラック操作で自動選択される可能性があります。再試行せず、予約の状態を確認してください。
- 戦闘中に使える見込みのある街用呪文書は、無料の直行手段がない場合に確認を表示します。New Nexus の No Check が有効でも、QuickTravel の「1枚使う」を押した場合だけ使用します。利用可能なら「消費せずバラック経由」も選べます。「中止」でどちらも取りやめます。
- 経路の表示は見込みです。サーバー側の制限で拒否されても自動で再試行しません。処理中にもう一度押しても要求は重複しません。通常のワープや ch 変更の追跡中にバーを右クリックすると追跡を終了します。すでに送った要求やゲームの確認画面は別途確認してください。

## 試験と復旧

まず街で一覧と既定先を確認し、通常マップで直接移動を試してください。退場してもよい通常レイドで、同じキャラクターへの復帰、到着先、追加移動、消費数を確認します。封鎖戦の集合場所への移動と、内部からの退出は別の試験です。

**全キャラの移動ログ**を ON にすると、既存・新規の全キャラクターの QuickTravel 操作を `addons/quicktravel/travel.log` に英語で追記します。新規導入時は OFF です。共通設定がない場合は旧キャラクター別の設定を引き継ぎ、一度切り替えると全員に適用されます。

同じ `id` の行をたどると、クリック時刻（Unix 時間）、マップ、ch、目的地、経路判定、退場待ち、復帰、停止理由が分かります。連打などで見送った操作も記録します。通常の手動移動やホバーだけでは記録を開始しません。ログは端末内に保存し、キャラクター名、CID、アカウント ID、所持品 ID、チャット本文は含めません。書き込み失敗時は回数を限って再試行します。強制終了時は末尾が残らないことがあります。

**「帰還テスト（実際に退場）」で街を選ぶとバラック経由での移動を試みます。** ログを取るだけならこの操作は不要です。

元に戻すにはゲームを終了し、本体の IPF を `data/` 外に移して、退避しておいた Probe の IPF だけを戻します。設定とログは残せます。

## English

**v0.2.3 preview** · Choose a destination and QuickTravel checks the current map and available routes. Clicking can start travel or leave the map immediately. Exits from inside a Guild Blockade still need live verification.

### Setup

Close the game. Move all QuickTravel Probe and older QuickTravel IPFs out of `data/` and its subfolders. Keep the Probe settings and logs. Put `_quicktravel-💧-v0.2.3.ipf` in `data/`, create `addons/quicktravel/` under the game folder and start the game. No other addons are required. The UI uses Japanese on Japanese clients and English elsewhere.

### Controls

- Hover over the star (**Favorites**) or house (**Town**) to preview destinations and likely routes. Click anywhere on a row, including its route, for one trip or click the button for the default. Favorites opens the list until you set a default. Town starts with Klaipeda and also offers Orsha and Fedimian.
- Right-click the bar to open settings. Drag the two lines on the left to move it. Use the magnifiers (−/+) beside the close button to switch between Small, Standard (default) and Large. Zoom out is hidden at Small and zoom in is hidden at Large. All characters share the bar position, lock, size and travel log setting. Pins, defaults, channels and visible icons are per character.
- In **Edit favorites**, use **+** to pin a quest, **Set** to make it the default and **−** to remove it. Untracked quests are included. Review a changed destination before pressing **Update**. Completed quests become unavailable.
- Set a channel for each pin or town. **ch −** keeps the current channel. Left-click to advance or right-click to go back. QuickTravel requests a different open channel once after final arrival. It skips the change during combat or when arrival is uncertain.
- Enable the **Blockade** crest to choose a guild meeting map. Confirm the trip and click **Go to channel 1** after arrival if needed. This does not start the event.

### Travel and cancellation

In regular fields, QuickTravel prefers a quest warp or reusable town stone. A town requires the correct map. A favorite requires the specific quest location.

In a regular raid, clicking the house or choosing a town from the list prioritizes returning through the barrack as the same character. QuickTravel skips town stones and town quest warps while in the raid. If only the map name suggests a raid, you must click **Leave and travel** to confirm the exit.

QuickTravel delegates to a verified Instant CC or uses the built-in selector when Instant CC is disabled or absent. A verified intermediate return permits one more direct trip. Select the destination again after a reload or an unrecognized return.

If the client still reports the previous map while loading, QuickTravel waits for the new map without sending another request. After re-entry, it waits up to 10 seconds for Instant CC to clear the original selection. A changed selection or timeout stops tracking without requesting another trip or channel change.

The game supplies the time until departure. A new hit can extend it. Cancel in the native dialog. If Instant CC still has a pending selection, check it before another barrack operation. It may select a character on a later visit.

During combat, an eligible town scroll can be offered immediately if free direct travel is unavailable. **Use one** requires a separate click even with No Check enabled. **Barrack • no scroll** appears when available. Cancel stops the trip. The server can still reject an action. QuickTravel never retries it automatically. Clicking again during a pending request does not send another one. Right-click during direct travel or a channel change to stop tracking. Check any outstanding native prompt separately.

### Testing and recovery

Check the menus in town, try direct travel in the field, then test a regular raid when you intend to leave. Check the character, arrival map, onward trip and inventory. Test Blockade meeting maps separately from exits inside the event.

Enable **Travel log for all characters** to append QuickTravel actions for existing and new characters to `addons/quicktravel/travel.log`. Logging defaults to off. Older per-character preferences apply until you set a shared value, including an explicit off.

Follow one `id` to see the time (Unix timestamp), map, channel, destination, route checks, exit countdown, return and outcome. Suppressed clicks also get an entry. Hovering and manual travel do not start a log entry. Logs stay local and omit character names, character and account IDs, inventory IDs and chat. Write retries are limited. A forced exit can lose the last entries.

**Choosing a town under Test return (leaves the map) requests a real barrack return.** Logging alone requires no test trip.

To restore Probe, close the game, move the QuickTravel IPF outside `data/` and restore only the saved Probe IPF. You can keep the settings and logs.
