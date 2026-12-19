# QuickTravel 💧

日本語 · [English](#english)

**v0.1.0 試用版**　行き先を選ぶと、現在のマップや所持品から移動手段を選びます。クリックすると実際に移動や退場を開始します。封鎖戦内部からの退出は実機確認前です。

## 導入

1. ゲームを終了し、`data/` とその下にある QuickTravel Probe や旧 QuickTravel の IPF をゲーム外に退避します。Probe の設定とログは残せます。
2. `_quicktravel-💧-v0.1.0.ipf` を `data/` に置き、ゲームの `addons/quicktravel/` フォルダーを作ります。
3. ゲームを起動します。画面左の「お気に入り」「街」が目印です。前提アドオンはありません。日本語クライアントでは日本語、その他では英語で表示します。

## バーの操作

| 操作 | 動作 |
| --- | --- |
| マウスを重ねる | 一覧に候補と利用できそうな経路を表示します。行の選択は今回だけ有効です。 |
| お気に入り | 既定のクエスト地点へ移動します。未設定なら一覧を開きます。 |
| 街 | 初期値はクラペダです。オルシャ、フェディミアンも選べます。すでに目的の街ならワープしません。 |
| 右クリック | 設定を開きます。左端の二本線はドラッグ用です。 |
| 封鎖戦 | 設定で追加できます。集合場所を選び、移動を確認します。到着後、必要なら「1chへ」を押します。イベントの開始操作は行いません。 |

**初めてのお気に入り**　右クリック →「お気に入りを編集」で、マップとクエスト名を見て「＋」で登録し、「選択」で既定にします。「−」で解除します。追跡欄に出ていないクエストも対象です。進行で対象が変わったら、変更先を確認して「更新」を押します。完了したクエストは移動できません。

ピンと街ごとに到着後の ch を設定できます。「ch −」は変更なし、左クリックで次、右クリックで前の番号です。最終到着を確認できた場合だけ、異なる利用可能な ch への変更を一度要求します。戦闘中や閉鎖時は見送ります。バーの位置・固定は共通、その他の設定はキャラクター別です。

## 退場とキャンセル

- クエストワープと再使用可能な帰還石を優先します。街外のピンは指定地点への到着を確認します。同じマップにいるだけでは完了しません。
- 直行できないレイドではバラック経由で同じキャラクターに復帰します。Instant CC が有効で連携できる場合は委任し、無効・未導入なら内蔵処理を使います。元の場所に戻ったことを確認できれば、必要な追加移動を一度だけ試みます。復帰先が不明な場合や再読込後は行き先をもう一度選んでください。
- 「バラック移動まで」はゲームが通知した退場待ち時間です。再被弾で延びることがあります。中止はゲームの標準画面で行います。Instant CC の予約が残ったときは、次のバラック操作で自動選択される可能性があります。再試行せず、予約の状態を確認してください。
- 戦闘中に使える見込みのある街用呪文書は、無料の直行手段がない場合に確認を表示します。New Nexus の No Check が有効でも、QuickTravel の「1枚使う」を押した場合だけ使用します。利用可能なら「消費せずバラック経由」も選べます。「中止」でどちらも取りやめます。
- 経路の表示は見込みです。サーバー側の制限で拒否されても自動で再試行しません。通常のワープや ch 変更の追跡中にバーを右クリックすると追跡を終了します。すでに送った要求やゲームの確認画面は別途確認してください。

## 試験と復旧

まず街で一覧と既定先を確認し、通常マップで直接移動を試してください。退場してもよい通常レイドで、同じキャラクターへの復帰、到着先、追加移動、消費数を確認します。封鎖戦の集合場所への移動と、内部からの退出は別の試験です。

「診断ログ」を ON にすると `addons/quicktravel/travel.log` に経路・公式残秒・実行結果を英語で記録します。初期値は OFF です。**「診断」で街を選ぶと実際にバラック経由の帰還を試みます。** ログを見るだけなら「診断」を押す必要はありません。

元に戻すにはゲームを終了し、本体の IPF を `data/` 外に移して、退避しておいた Probe の IPF だけを戻します。設定とログは残せます。

## English

**v0.1.0 preview** · Choose a destination and QuickTravel checks the current map and available routes. Clicking can start travel or leave the map immediately. Exits from inside a Guild Blockade still need live verification.

### Setup

Close the game. Move all QuickTravel Probe and older QuickTravel IPFs out of `data/` and its subfolders. Keep the Probe settings and logs. Put `_quicktravel-💧-v0.1.0.ipf` in `data/`, create `addons/quicktravel/` under the game folder and start the game. No other addons are required. The UI uses Japanese on Japanese clients and English elsewhere.

### Controls

- Hover over **Favorites** or **Town** to preview destinations and likely routes. Click a row for one trip or click the button for the default. Favorites opens the list until you set a default. Town starts with Klaipeda and also offers Orsha and Fedimian.
- Right-click the bar to open settings. Drag the two lines on the left to move it. All characters share position and lock. Other settings are per character.
- In **Edit favorites**, use **+** to pin a quest, **Set** to make it the default and **−** to remove it. Untracked quests are included. Review a changed destination before pressing **Update**. Completed quests become unavailable.
- Set a channel for each pin or town. **ch −** keeps the current channel. Left-click to advance or right-click to go back. QuickTravel requests a different open channel once after final arrival. It skips the change during combat or when arrival is uncertain.
- Enable **Blockade** to choose a guild meeting map. Confirm the trip and click **Go to channel 1** after arrival if needed. This does not start the event.

### Travel and cancellation

QuickTravel prefers a quest warp or reusable town stone. A town requires the correct map. A favorite requires the specific quest location. If a direct route is blocked in a raid, QuickTravel can return through the barrack as the same character. It delegates to a verified Instant CC or uses the built-in selector when disabled or absent. A verified intermediate return permits one more direct trip. Select the destination again after a reload or an unrecognized return.

The game supplies the time until departure. A new hit can extend it. Cancel in the native dialog. If Instant CC still has a pending selection, check it before another barrack operation. It may select a character on a later visit.

During combat, an eligible town scroll can be offered immediately if free direct travel is unavailable. **Use one** requires a separate click even with No Check enabled. **Barrack • no scroll** appears when available. Cancel stops the trip. The server can still reject an action. QuickTravel never retries it automatically. Right-click during direct travel or a channel change to stop tracking. Check any outstanding native prompt separately.

### Testing and recovery

Check the menus in town, try direct travel in the field, then test a regular raid when you intend to leave. Check the character, arrival map, onward trip and inventory. Test Blockade meeting maps separately from exits inside the event.

Enable **Logging** to record decisions, countdowns and results in `addons/quicktravel/travel.log`. Logging starts off. **Selecting a town under Test requests a real barrack return.** Logging alone requires no test trip.

To restore Probe, close the game, move the QuickTravel IPF outside `data/` and restore only the saved Probe IPF. You can keep the settings and logs.
