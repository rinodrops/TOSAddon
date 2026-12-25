# VakarineSwitch 💧

日本語 · [English](#english)

復讐を使うキャラクター向けに、全身着脱、アニマスの付け替え、HP ポーションの継続回復解除を個別に操作できます。前提アドオンはありません。日本語クライアントでは日本語、それ以外では英語で表示します。

[導入](#導入) · [バーの操作](#バーの操作) · [設定](#設定) · [中断と復元](#中断と復元) · [診断ログ](#診断ログ)

## 導入

**併用するアドオンを確認してください。** New Nexus Addons では **Vakarine Equip 本体を OFF** にします。右クリックで自動着脱だけを切るとバフ処理が残ることがあります。Auto Keeper の装備着脱とポーション解除も無効にします。旧 Vakarine Helper は外してください。

ゲームを終了し、次のいずれかの方法で導入します。試用版から移行する場合は、先に未復帰の装備がないことを確認し、`addons/vakarineswitch/` をバックアップしてください。設定と復元記録は残し、古い `_vakarineswitch-💧-*.ipf` だけを `data/` の外に移します。

- **Addon Manager** で `VakarineSwitch` を検索してインストールします。
- **手動導入** では [Releases](https://github.com/rinodrops/TOSAddon/releases) から `vakarineswitch-v1.0.22-manual.zip` を取得し、`data/` と `addons/` をゲームの同名フォルダーに統合します。

起動前に `data/` にある VakarineSwitch の IPF が1つだけで、設定用の `addons/vakarineswitch/` があることを確認します。手動展開時に空フォルダーが省略された場合は作成してください。

## バーの操作

**3つのスイッチは初期 OFF です。** 鎧とネックレスのアイコンは1回だけ実行するボタンで、隣のスイッチが OFF でも動作します。鎧はネックレスが対象なら最後に装着可能なアニマスを着けます。小瓶に黄色い斜線がある間は低 HP でもポーションの継続回復を止めます。

上段は HP の残量と細いゲージ、ポーションの小瓶、設定の歯車です。下段は左に全身着脱、右にアニマスの操作をまとめています。

**バーの位置・位置固定・表示サイズ・全身着脱の確認・診断ログは、同じゲームフォルダーを使う全キャラクターで共通です。** バーの3つのスイッチ、対象部位、通常のネックレスの登録、成功音、復元記録はキャラクター別です。復讐やヴァカリネの恩恵がないキャラクターにもバーが表示されます。

新規導入時は画面左端から16、上から320の位置に表示されます。旧版から更新すると、共通設定がない場合に最初に読み込んだ保存済みの位置と固定状態を引き継ぎます。位置は左端の二本線で変更できます。画面の再初期化後はバーを再表示し、解像度が変わってはみ出した場合は、固定中でも画面内に戻します。

| 操作 | 動作 |
| --- | --- |
| 左端の二本線をドラッグ | バーを移動 |
| 鎧をクリック | 全身着脱を1回実行。確認の吹き出しが出たら3秒以内にもう一度鎧をクリック。右のスイッチはレイド入場後の自動着脱 |
| ネックレスをクリック | アニマスを装着または付け直し。右のスイッチは入場後と退場後の自動実行 |
| 白い小瓶をクリック | HP ポーションの継続回復を付与・更新時に解除。黄色い斜線があれば ON |
| 歯車をクリック、またはバーを右クリック | 表示サイズ、通常のネックレスの登録・解除、通常のネックレスに戻す、復元、対象部位、位置固定、成功音 |

**鎧ボタンで手動着脱する場合**は、全身着脱で下げた HP 率を保つため、自動スイッチが両方 OFF でも最後にアニマスを着けます。通常のネックレスからは直接アニマスに替え、アニマスを装着中なら同じ個体を付け直します。装着できるアニマスがない場合や候補が複数ある場合は元のネックレスを戻して理由を表示します。ネックレスを対象から外すと、鎧ボタンではネックレスを変更しません。

**JSR でネックレスだけを替える場合**は、鎧 OFF・ネックレス ON にします。町で親善試合を終えた後や女神像・アンビリカルコードの効果を受けた後は、必要に応じて手動でネックレスを押します。入場後と町・フィールドへの退場後は自動で付け直します。レイドの判定にはマップ情報を使い、通常の移動では操作しません。

マップ移動直後はバーに `HP --%` と表示します。ゲームの `GAME_START_3SEC` 通知を受けてから HP と装備の確認を始めます。自動着脱はその後、装備と所持品が揃い次第1回だけ行います。準備確認は0.2秒間隔で最大25回、最長5秒です。時間切れ、戦闘中、または待機中に手動で着脱した場合は、その回の自動着脱を見送ります。

- ネックレスボタンでアニマスを付け直すときは、通常のネックレスを一度着けてから元のアニマスに戻します。アニマスを複数持っている場合は、使う品を先に装着してください。
- ネックレスボタンを押すと、装備中のネックレスと所持品を確認します。アニマスがなければ「アニマスが見つかりません」、所持していても使えなければ「アニマスを装着できません」と2秒間表示します。どちらの場合も装備は変更しません。
- 全身着脱は武器2セット、防具、肩、ベルト、腕輪2個、ネックレスの計13枠が対象です。空き枠と設定で除外した部位は飛ばします。所持品に空きを確保してください。両方 ON のときは、入場後の全身着脱の最後にアニマスを着けます。全身の対象からネックレスを外してもネックレス単独の操作は有効です。
- **斜線ありの間は低 HP でも継続回復を止めます。** 飲んだ瞬間の回復や既に起きた回復は残るため、HP が45%未満に収まるとは限りません。HP・SP 複合回復、リバイブ、ヒールは対象外です。ポーションを自動で使用する機能はありません。
- **HP の数字がオレンジ**なら復讐が有効である目安です。状態バフを確認できればそちらを優先します。確認できない場合は復讐の値があるときに限り、ヴァカリネの恩恵が4つ以上なら **45%未満**（45%ちょうどは白）、それ以外は **35%以下** を目安にします。判定には表示用に切り捨てる前の HP 比率を使います。

## 設定

歯車または右クリックで開き、右上の **−／＋** で小・標準・大を1段階ずつ切り替えます。カーソルを合わせると現在のサイズと変更先がわかります。最小・最大では使えないボタンが隠れます。新規導入時は標準、更新時は保存済みのサイズを使います。サイズ設定がなかった旧版では小から始まります。位置固定中もその場で変更でき、画面端での一時的な位置補正は保存位置に影響しません。

右下に金色の矢印があるアイコンは、クリックしたときに1回だけ実行します。自動着脱は隣のスイッチで切り替えます。つまみが右なら ON、左なら OFF です。橙色の下線は他のアドオンとの競合による休止を示します。カーソルを合わせると現在の設定と競合先を確認できます。

インベントリやキャラクター情報を開くと、重なった部分のバー・設定窓・通知はその後ろに隠れます。

設定画面にはゲーム標準の半透明の黒い背景を使っています。見出しや部位、スイッチにカーソルを合わせると、その行が淡い金色になります。

バーを右クリックすると、装着中の品と**通常のネックレス**のアイコンと名前が表示されます。設定を開くだけでは装備は変わりません。見出しを押すと、候補の名前と装備に必要なレベルを4件ずつ確認できます。

- **自動選択**（水色）では、所持品にある装着可能な通常のネックレスから、必要レベルが最も高い品を選びます。候補が複数あるときは、折りたたんだ状態でも個数を表示します。最高レベルが同じ品が複数ある場合や、必要レベルを比較できない場合は「要登録」と表示し、選択を保留します。
- **手動登録**（金色）を使うには、希望の品を装着し、**通常のネックレス → 装着中のネックレスを登録** を押します。手動登録が最優先です。登録品が使えないときは他の品に切り替えません。**登録解除** で自動選択に戻ります。登録・解除だけでは着脱しません。
- **通常のネックレスに戻す** で表示中の品に替えます。所持品が変わって別の品が選ばれた場合は、表示を確認してからもう一度押してください。
- **全身着脱の対象** では、チェックした部位を着脱します。**位置固定** は全キャラクター共通です。
- **成功音** を OFF から ON にすると、保存後に1回試聴できます。以後はアニマスの装着を確認したときに鳴ります。

## 中断と復元

**腕輪2個が復元対象なら、元の2個が左右逆でも自動で復元済みになります。** 旧版の記録もログイン後に確認します。左右を入れ替える操作は不要です。「別の品」は同名でも別の個体を装着している場合、「空き」は未装着の場合です。片方だけを対象にした場合は、その枠だけを確認します。

全身着脱の前に、対象の武器セットを装備画面で選べるか確認します。防具と腕輪を先に戻し、武器は1番、2番の順に装備先を選んで主武器と補助武器を戻します。終了時には元の選択に戻します。処理中は装備やセットを手動で変更しないでください。

2番セットは主武器と補助武器が一緒に外れることがあります。両方装着している場合、対象部位の「主武器2」「補助武器2」は両方にチェックを入れるか、両方のチェックを外してください。設定が異なると、除外した品を外さないよう全身着脱を開始しません。

**鎧が金色の間は確認待ちです。** 3秒以内にもう一度鎧を押すと確定します。そのまま待つと確認は消えます。確認中に戦闘が終わっても、2回目のクリックまでは開始しません。

**鎧の水色の枠は戦闘解除待ちです。** 「開始待ち　鎧で取消」の間は、鎧を押すと予約を取り消せます。設定を開く、バーの別のボタンを押す、対象装備や武器セットを変える操作でも予約は消えます。すでに着脱が始まっている場合は「装着再開待ち　取消不可」と表示され、取り消せません。いずれも待機は最長30秒です。

**紫の枠は手動着脱の実行中です。** 全身着脱では、最後のネックレス装着や空き枠の復元も鎧の枠で示します。ネックレス単独の操作ではネックレスだけが紫色になります。戦闘解除後に装着を再開すると、鎧の枠は水色から紫色に戻ります。完了または中断すると通常の色に戻ります。

歯車で確認の頻度を設定できます。**全身着脱を毎回確認**（初期 OFF）を ON にすると、戦闘外でも確認します。OFF のときだけ **戦闘中のみ確認**（初期 ON）が表示されます。両方 OFF なら1回で確定し、戦闘中はそのまま解除を待ちます。

**「約8秒」などの表示は、開始または再開までの目安です。** ゲームの着脱制限通知と最後の被弾から約10秒のうち、遅い方に合わせます。再び被弾すると表示が更新されます。解除時刻が不明なとき、予想を過ぎても戦闘が続いたとき、30秒の期限に間に合わない見込みのときは秒数を表示しません。

最初の取り外し要求をゲームが拒否し、制限時間を通知した場合に限り、必要な確認を経て解除後に1回だけ取り外しを再試行します。着脱途中の制限通知や単なる応答待ちの時間切れで取り外しを再送することはありません。

**ネックレス単独**は、戦闘中でもゲームが許可すればアニマスを付け替えられます。アンビリカルコードを受けた直後も同じ操作です。入退場時の自動着脱や右クリックからの装備変更は戦闘中に予約されません。

**全身着脱の途中で戦闘になった場合**も、0.2秒ごとに最長30秒間、解除を確認します。解除後は装備を確認し、残りの装着を続けます。取り外しの途中なら、それ以上外さずに空いた部位を戻します。着脱開始後は鎧を押しても中断しません。

**「空き枠を復元中」** は、全身着脱や「復元する」の途中で装備が抜けた場合の自動復元です。着脱要求の反映を1件につき最大3秒待ちます。復元時は空いた対象枠に限り、所持品にある元の個体を最大3回試します。別の品を着けた部位は上書きしません。戦闘中は再試行を止め、解除後も残り回数を引き継ぎます。

30秒以内に戦闘が解除されない場合や、マップやキャラクターを変更した場合は中断します。再ログイン時に以前の記録だけで自動装着することはありません。**赤い未復帰警告が残ったら、戦闘を離れて装備を確認し、右クリック → 復元する** を選びます。復元できない場合は元の品を手動で装着してください。

旧版で通常のネックレスからアニマスへの交換が中断し、**「装備未復帰　ネックレス」** が残ることがあります。アニマスを装着中で、記録が登録済みの通常のネックレス1点だけなら、右クリック → **通常のネックレスに戻す** を選べます。元のネックレスの装着が確認されると警告が消えます。その後、ネックレスアイコンでアニマスを装着できます。設定ファイルの削除は不要です。

「装備未復帰　主武器2 ほか10件」は、主武器2を含む計11枠が元に戻っていないことを示します。`addons/vakarineswitch/` の `layout.json` に共通の位置と固定状態を、それ以外の JSON ファイルにキャラクター別の設定と復元記録を保存します。書き込みができない場合は装備を外す前に停止します。復元が終わるまで記録を削除しないでください。

## 診断ログ

**診断ログとエラーログは初期 OFF です。** v1.0.21 以前から更新した場合も、旧版での設定にかかわらず OFF で始まります。

不具合を調べるときは、操作の前に歯車 → **診断ログ（全キャラ共通）** を ON にしてください。両方のログが有効になり、設定は次回起動後も保持されます。OFF に戻すと記録が止まり、既存のログは残ります。画面の警告や装備の復元記録は OFF でも機能します。

`addons/vakarineswitch/diagnostic.log` で、同じ `id` の行をたどると1回の操作を確認できます。`char` はキャラクター ID の末尾4桁です。名前や装備の個体 ID は記録しません。

- `prompt` は確認表示、`confirm` は2回目のクリックです。`queue_wait` から `queue_ready` までは着脱開始前の待機です。取り消した場合は `cancel` と理由を記録します。
- `source=pc` と `source=actor` は自分の戦闘状態、`source=damage` は直近の被弾、`source=notice` はゲームの着脱制限通知による待機です。`equip_lock` に残り秒数、再試行時の `start` に `retry=1` が残ります。初回の取り外しが遅れて反映された場合は `late_removal` を記録し、復元を優先します。
- `combat_wait` の `source` は着脱途中で待機に入った理由です。`combat_resume` が再開を示します。どちらの待機も `wait_ms` が実際の待機時間（ミリ秒）です。残り秒数の更新は記録しません。
- `retry` は空き枠への装着要求です。`retry_result` に部位、復元の回数、確認結果が残ります。`confirmed` は装着確認、`timeout` は時間内に確認できなかったことを示します。
- `finish` は終了、`stop` は中断です。`missing=none` は未復帰なし、`missing=unknown` はマップ移動などで確認できなかった場合です。

診断ログは1ファイルの上限が1 MB（1,000,000バイト）です。上限を超える前にファイルを切り替え、直前の1世代だけを `diagnostic.previous.log` に残します。ログが ON の間、Lua エラーなどは別の `errors.log` に記録します。

不具合を報告するときは、発生場面、3つのスイッチの状態、通知内容を添えてください。ログを共有する場合は、該当する操作と同じ `id` の行だけで十分です。共有前に時刻、マップ名、キャラクター ID の末尾などを必要に応じて伏せてください。設定や復元記録の JSON は不要です。

## English

VakarineSwitch lets you re-equip gear, refresh Animus and cancel HP potion regeneration independently on Revenge builds. It runs on its own. The UI uses Japanese on Japanese clients and English elsewhere.

[Install](#install) · [Controls](#controls) · [Settings](#settings) · [Recovery](#recovery) · [Diagnostic log](#diagnostic-log)

### Install

**Check for conflicts first.** Disable **Vakarine Equip itself** in New Nexus Addons. Turning off only automatic swaps can leave buff handling active. Disable the overlapping gear and potion features in Auto Keeper and remove Vakarine Helper.

Close the game before installing. If you used a test build, resolve any missing gear warnings first and back up `addons/vakarineswitch/`. Keep your settings and recovery files in place. Move the old `_vakarineswitch-💧-*.ipf` out of `data/`.

- **Addon Manager** — Search for `VakarineSwitch` and install it.
- **Manual install** — Download `vakarineswitch-v1.0.22-manual.zip` from [Releases](https://github.com/rinodrops/TOSAddon/releases). Merge its `data/` and `addons/` folders into your game directory.

Before starting the game, check that `data/` contains only one VakarineSwitch IPF and that `addons/vakarineswitch/` exists. Create the folder if your ZIP tool skipped it.

### Controls

**All three switches start off.** The armor and necklace icons still work when the switches beside them are off. A manual gear swap equips Animus last if the necklace slot is included and a suitable Animus is available. A yellow slash over the bottle stops HP potion regeneration even at low HP.

**All characters using the same game directory share the bar position, position lock, UI size, gear swap confirmation and diagnostic log settings** in `addons/vakarineswitch/layout.json`. Each character keeps separate bar switches, slot exclusions, necklace registration, sound preferences and recovery records. The bar also appears on characters without Revenge or Vakarine’s Grace.

New installations start 16 pixels from the left and 320 pixels from the top. On upgrade, the first saved character layout loaded becomes the shared layout unless a shared file already exists. The bar reappears after a UI reset and moves back on screen after a resolution change, even when locked.

- The top row shows your HP percentage and a thin gauge, the potion button and settings. The bottom row groups gear controls on the left and Animus controls on the right.
- Drag the two lines on the left. Click the gear or right-click the bar for UI size, slot exclusions, position lock, sound, necklace registration and recovery.
- Click the armor to re-equip gear once. To help keep your HP percentage low, this manual action equips Animus last even with both automatic switches off. It goes straight from a regular necklace to Animus or re-equips the same Animus you were wearing. If no single usable Animus can be selected, it restores the original necklace and explains why. Excluding the necklace leaves it untouched.
- The switch next to the armor controls automatic gear changes after raid entry. Turn on both switches to finish that automatic swap with Animus. The 13 slots include both weapon sets, armor, shoulder, belt, both bracelets and the necklace. Leave inventory space for all selected items.
- Click the necklace to equip or refresh Animus. Its switch runs after raid entry and after returning to town or the field. For necklace-only JSR runs, use armor OFF and necklace ON. Refresh manually after a duel, statue buff or Lifeline as needed. Both switches ON combine the entry actions. Excluding the necklace from full gear does not disable the separate Animus action.
- Keep a usable regular necklace in your inventory to refresh Animus. The addon briefly equips that necklace before putting the same Animus back on. If you own multiple copies of Animus, equip the one you want first.
- Clicking the necklace checks your equipped necklace and inventory. The bar shows **Animus not found** if you have no Animus or **Cannot equip Animus** if you have one but cannot use it. Both messages last two seconds and leave your gear unchanged.
- Click the white bottle to toggle cancellation. **A yellow slash cancels HP potion regeneration even at low HP.** The initial heal remains. Combined HP/SP effects, Revive and Heal are excluded. No items are consumed automatically. HP can exceed 45%.
- **Orange HP text** indicates likely Revenge activation. A confirmed state buff takes priority. Otherwise, the addon requires a positive Revenge stat and checks your unrounded HP ratio. With four or more Vakarine bonuses, the estimate applies **below 45%**. Exactly 45% stays white. With fewer bonuses, it applies **at or below 35%**.

After a map change, the bar shows `HP --%` until the game sends `GAME_START_3SEC`. HP and gear checks begin then. Automatic swaps run once when equipment and inventory are ready. The addon checks every 0.2 seconds, up to 25 times over five seconds. A timeout, combat or a manual swap while waiting cancels that automatic swap.

### Settings

Click the gear or right-click the bar. Use **−** and **+** in the upper right to move one step between Small, Standard and Large. Hover to see the current and next sizes. Buttons disappear at their limits. New installations start at Standard. Updates keep your saved size. Older layouts without a size start at Small. The change takes effect immediately, even when locked. Fitting the bar on screen preserves its saved position.

Click an icon with a gold arrow to run the action once. The switch beside it controls automatic swaps. The knob sits on the right when on and on the left when off. An orange underline means another addon is blocking the action. Hover over the switch to see its state and any conflict.

The inventory and character window cover the bar, settings and notices where they overlap.

The settings panel uses the game's translucent black menu background. Hover over a section heading, gear slot or switch to highlight it in pale gold.

Right-click the bar to see the equipped item and the **Regular necklace** by name and icon. Opening settings leaves your gear unchanged. Expand **Regular necklace** to see candidates and their required levels, four per page.

- **Auto** (light blue) picks the usable regular necklace with the highest required level in your inventory. The collapsed row shows the number of candidates when there are several. If the highest level is tied or levels cannot be compared, the panel shows **Register** and waits for a manual choice.
- For **Manual** (gold), equip your preferred item, then select **Regular necklace → Register equipped necklace**. Registration takes priority. If that item is unavailable, the addon stops. **Unregister** restores automatic selection. Neither action changes your gear.
- **Equip regular necklace** equips the displayed item. If your inventory changes and a different item is selected, check the updated selection before clicking again.
- Expand **Full gear slots** and check the slots to re-equip. **Lock bar** applies to all characters.
- Turn **Sound** from OFF to ON to hear a single preview after the setting is saved. The sound then plays when an Animus equip is confirmed.

### Recovery

**When both bracelets are tracked, wearing the original pair in either order completes bracelet recovery.** This also applies to older records when you log in. “Changed” means a different item is equipped, even if it has the same name. “Empty” means the slot is vacant. If only one slot was tracked, the addon checks that slot alone.

“Missing gear  Main 2 and 10 more” means that 11 slots still need to be restored, including the main hand of the second weapon set.

Before removing gear, the addon checks that it can select each required weapon set in the equipment window. It restores armor and bracelets first, then the main and off-hand items in each weapon set. It returns to the original selection when finished. Avoid switching sets or changing gear during the operation.

The game may remove both weapons in set two together. If both slots are occupied, check or clear **Main 2** and **Off-hand 2** together. With mixed settings, the addon stops before removing any gear to protect the excluded item.

**Gold means the armor button needs confirmation.** Click it again within three seconds to confirm. Let the prompt expire to skip the swap. If combat ends while the prompt is open, you still need to click again to start.

**Light blue means the addon is waiting for combat to end.** When you see **Waiting to start**, click armor to cancel. Opening settings, pressing another button on the bar or changing your selected gear or active weapon set also cancels the queue. **Waiting to resume** means the swap has already started and cannot be canceled. Each wait lasts up to 30 seconds.

**Purple means a manual swap is in progress.** The armor button indicates a full gear swap, including the final necklace step and empty-slot recovery. Only the necklace button turns purple for a necklace-only swap. The armor border changes from light blue back to purple when equipping resumes. The normal color returns when the swap finishes or stops.

In settings, turn on **Always confirm gear swaps** (default OFF) to require two clicks even outside combat. When this is off, **Confirm only in combat** (default ON) appears. With both off, one click confirms the swap. The addon still waits for combat to end.

**A time such as ~8s is an estimate of how long until the swap starts or resumes.** The addon waits for the equipment lock reported by the game and for about ten seconds after your last hit. Another hit updates the estimate. The time disappears if the estimate is unknown, combat outlasts it or the wait would reach the 30-second limit.

If the game rejects the first removal and reports the remaining lock time, the addon asks for confirmation if needed, waits for the lock to expire and retries once. Later lock messages and timeouts never trigger another removal.

**Click the necklace icon** to equip or refresh Animus whenever the game permits it, even in combat or immediately after receiving Lifeline. Automatic swaps and changes from the right-click menu do not queue during combat.

**If combat starts during a swap**, the addon checks every 0.2 seconds for up to 30 seconds. Once combat ends, it checks your gear and finishes equipping the remaining items. If interrupted while removing gear, it leaves the remaining items on and restores the empty slots. Clicking armor cannot cancel a swap that has already started.

**Restoring empty slots** means a full swap or a restore operation left gaps. The addon allows up to three seconds for each request. It makes up to three recovery attempts per empty slot using the original item from your inventory. It leaves replacement gear alone. Combat pauses recovery and preserves the remaining attempts.

Waiting ends after 30 seconds in combat. Changing maps or characters also stops the operation. Saved records alone never trigger automatic equipment changes on login. If a red warning persists, leave combat, inspect your equipment and right-click the bar to **Restore gear**. Re-equip the original items yourself if necessary. Keep the recovery files in `addons/vakarineswitch/` until the warning clears.

An interrupted swap to Animus in an older version may leave a **Missing gear  Necklace** warning. If you are wearing Animus and the recovery record contains only your registered regular necklace, right-click the bar and select **Equip regular necklace**. Once the original necklace is back on, the warning clears. Click the necklace icon to equip Animus again. Keep your settings files.

### Diagnostic log

**Diagnostic and error logging are off by default.** Upgrading from v1.0.21 or earlier turns both off, even if you previously enabled diagnostic logging.

To troubleshoot a problem, open the gear menu and turn on **Diagnostic log (all characters)** before reproducing it. This enables both logs for all characters and persists across restarts. Turning it off stops new entries and keeps the existing files. On-screen warnings and gear recovery records remain available with logging off.

In `addons/vakarineswitch/diagnostic.log`, follow the same `id` across lines to review a single operation. The `char` field contains the last four digits of the character ID. The log omits character names and item IDs.

- `prompt` marks the confirmation prompt and `confirm` marks the second click. A queued swap waits from `queue_wait` to `queue_ready`. A `cancel` entry includes the reason.
- The wait source is a combat flag (`pc` or `actor`), recent damage (`damage`) or an equipment lock message (`notice`). The `equip_lock` entry gives the remaining seconds. A second `start` with `retry=1` records the single retry. If the original removal arrives late, `late_removal` marks the switch to recovery.
- The `source` in `combat_wait` identifies what paused a swap. The addon logs `combat_resume` when it resumes. For either kind of wait, `wait_ms` gives the actual duration in milliseconds. Countdown updates do not generate log entries.
- `retry` records a request to fill an empty slot. `retry_result` shows the slot, recovery round and outcome. `confirmed` indicates that the item was equipped. `timeout` means the addon could not confirm it in time.
- `finish` marks the end of a swap and `stop` marks an interruption. `missing=none` means no gear remains missing. `missing=unknown` means the addon could not check, for example during a map change.

Each diagnostic log holds up to 1 MB (1,000,000 bytes). The addon keeps the preceding file as `diagnostic.previous.log`. While logging is on, Lua errors and other failures go to a separate `errors.log` file.

When reporting a problem, include what you did, the three switch states and the message shown. If you share a log, include just the lines with the same `id` as the affected operation. You can redact timestamps, map names and the last four digits of your character ID. Keep your settings and recovery JSON files private.
