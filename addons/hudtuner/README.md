# Tweak UI v0.2.1

画面や最近の表示履歴から HUD を選び、表示・位置・倍率を調整する試用版です。標準 HUD の対象はゲームの編集画面で変更でき、Tweak UI で編集前後の値を比較できます。

## 開く

AC-Util（`acutil.lua`）が必要です。ゲームを終了し、旧版の IPF を退避してから `_hudtuner-💧-v0.2.1.ipf` をゲームの `data/` に置きます。

右下の書類アイコン **Addons → Tweak UI** または `/tweakui` で一覧を開きます。従来の `/hudtune` も使えます。日本語クライアントでは日本語、その他は英語です。左上の二本線や見出しをドラッグすると、一覧・選択案内・編集パネル・比較窓を個別に移動できます。位置はセッション中に保持します。

### 画面から選ぶ

1. **画面から選ぶ** を押すと、編集対象を選ぶ間だけ画面に薄い色が付きます。カーソルを合わせ、枠で囲まれた範囲と名前を確認してクリックします。**一覧へ** で元の一覧に戻れます。
2. UI が重なる場合は **重なり** で候補を順番に切り替えます。独立したウィンドウが編集単位です。スキルを指してもスロットの帯全体が選ばれることがあります。**標準 HUD で編集** が出た場合は、次の「標準 HUD の編集」に進みます。
3. **表示** は「ゲームに従う」と「隠す」を切り替えます。枠内のドラッグで位置を変更し、X・Y のボタンで 1 px ずつ調整します。倍率は変更前を 100% として 80～120% の範囲で 5% ずつ変更できます。
4. **保存** でこのセッションに適用します。**キャンセル** で編集中の変更を取り消し、**Esc** で保存せずに閉じます。別の候補に切り替えると、確定前の変更は取り消されます。

### 標準 HUD の編集

1. 例えばミニマップを選び、**標準 HUD で編集** を押します。連動する枠を選んだ場合は親の項目名を確認してください。標準画面が開き、対象が選択されます。
2. Tweak UI は移動できる比較窓に切り替わります。**標準 HUD で編集中** の間は開始時のプリセット・表示条件・位置・倍率を確認できます。チャットでは幅と高さを表示します。
3. 標準画面で **保存** または **キャンセル** を選びます。画面が閉じると最初の対象の開始時と終了後の値が並び、変わった値が水色になります。読み取れない値は「不明」、倍率を変更できない項目は「—」です。**一覧へ** で元の絞り込みに戻れます。

**標準画面で保存した設定は次回ログイン後も有効です。** 元に戻す場合も標準画面で変更します。標準画面の編集中は Tweak UI 独自の変更を一時解除します。戦闘中は標準編集を開始できず、編集中に戦闘が始まるとゲーム側でキャンセルされます。

### 消えた UI を探す

例えば、詠唱が終わってから `/hudtune` を開きます。初期条件の **最近消えた未編集の UI** には「現在は非表示」「一度も編集を確定していない」「最後に表示を確認してから5分以内」のすべてを満たす UI が新しい順に出ます。詠唱バーを選ぶと最後の位置に枠が出ます。保存すると次に詠唱するときに反映します。

同じ一覧で現在の表示状態、編集状態、最終表示からの時間を個別に変更できます。**変更あり** を押すと時間・表示状態の絞り込みが解除され、隠したものを含めて変更が残っている UI が並びます。変更を取り消したものは「未編集」、一度保存してから復元したものは「復元済み」です。

## マップ移動後

同じキャラクターでマップを移動すると、編集中の画面を閉じ、保存した調整と表示履歴を引き継ぎます。対象の UI が再び表示されたときに調整を反映します。移動前に保存していないプレビューは破棄します。

移動後は **Addons → Tweak UI** または `/tweakui` で開き直せます。画面の準備が済んでいない場合は最長6秒待ちます。待機中は **Esc** で取り消せます。

## Tweak UI の変更を元に戻す

**変更あり・復元・一時停止** は Tweak UI 独自の変更だけが対象です。これらの変更と表示履歴はバラックに戻ったとき、ゲームの再起動時、Lua の再読み込み時に失われます。

- 個別の **戻す** で表示・位置・倍率の変更をそれぞれ解除し、**保存** します。**元に戻す** または一覧の **復元** はその対象の全変更をすぐに解除します。
- `/tweakui off` で全変更を一時解除します。`/tweakui on` で再開します。公式 HUD 編集が開いている間も適用を停止します。
- `/tweakui status` で検出件数とエラー数に加え、初期化、ウィンドウの表示、タイマーの設定、更新回数、Addons への登録を確認できます。正常に開いているときは `frame current shown`、メニューに登録済みなら `Addons OK` と表示されます。ファイルへのログ出力はありません。
- 取り外す場合は全変更を一時解除してからゲームを終了し、Tweak UI の IPF を `data/` の外へ移します。

## 試用版の範囲

- 検出に使うフレーム名は一覧に直接表示しません。表示を確認したものと、変更が残っているものだけを扱います。上限は256件で、変更のない非表示の古い履歴から整理します。
- 標準 UI の定義名、マウス下の親フレーム、利用できる場合は実行中のフレーム列挙を使います。短い表示や、新規・他アドオンの UI を取りこぼす場合があります。見つからない場合は編集を閉じて対象に一度カーソルを合わせ、再度開いてください。
- 標準 HUD に独立した編集項目がない自動配置のボタンは参照のみです。確認ダイアログ、全画面の演出などは対象から外しています。元の倍率を判断できない枠では倍率操作が出ません。
- 「隠す」は対象を一時的に画面外へ移します。解除してもゲームが閉じたウィンドウを強制的に開きません。画面外に動かせない枠やほかの処理が再配置する枠では適用が止まることがあります。
- 模擬試験と日本語クライアントの定義・AC-Util を使った検査を行いました。実機での選択範囲、操作の遮断、拡縮後の当たり判定、表示の取りこぼしは確認が必要です。最初は詠唱バーや FPS などの表示だけの枠でお試しください。

## English

Open **Addons → Tweak UI** at the bottom right or type `/tweakui` or `/hudtune`. Requires AC-Util. Drag a panel by its heading. Choose **Pick on screen** or use the list. By default it shows absent, never-edited frames seen in the last five minutes.

- **Edit in native HUD** opens the game editor. The movable comparison window keeps the original settings for the selected item. Save or cancel in the game editor to see the final values alongside them. Native saves persist across logins.
- After a map change, reopen the editor from Addons or type `/tweakui`. Confirmed adjustments and history stay with the same character for this session. Unconfirmed previews are discarded. Use `/tweakui status` to check the frame, timer, updates and menu registration.
- For other frames, drag the outline, adjust visibility or scale, then choose **Apply**. Press Esc to cancel. Use **All changes** to restore individual frames, `/tweakui off` to pause, or `/tweakui on` to resume. These controls affect only Tweak UI's session overrides.
