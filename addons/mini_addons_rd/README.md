# Mini Addons RD

**v0.20.0 試用版** · [English](#english)

Tree of Savior の画面表示と操作を 6 つのタブから選べます。New Nexus Addons と Nexus Addons P は不要です。設定の保存にはクライアント付属の `json_imc.lua` を使います。

## 導入

1. ゲームを終了します。従来の Mini Addons、Nexus Addons P、以前の RD の IPF があれば `data/` の外に退避します。設定フォルダーは残してください。New Nexus Addons の IPF と設定はそのままで構いません。
2. 手動導入用 ZIP の `data/` と `addons/` をゲームの同名フォルダーに統合します。`source/` は開発用です。IPF だけで導入するときは空の `addons/mini_addons_rd/` も用意します。
3. ログイン後、**Mini RD**（初期位置は画面左） を押します。新規導入時は自動奉納を含む各機能が OFF です。使いたい行の右にあるスイッチを押してください。左端の二本線をドラッグするとボタンを移動できます。

v0.20.0 では **歯車 → [表示言語](#共通設定と表示サイズ)** を追加しました。日本語・英語・韓国語を同じ IPF で切り替えられます。[PT バフの絞り込み](#pt-バフの絞り込み)も現行の標準 PT 欄に対応しました。どちらも模擬試験済みで、実機未確認です。

v0.19.0 では **戦闘 → [ヴェルニケ報酬を自動受領](#ヴェルニケ報酬を自動受領)** を追加しました。初期 OFF です。ON にすると街で先週分を週に 1 回要求します。

v0.18.0 では **装備 → [ヘアアクセの条件保存](#ヘアアクセの条件保存)** を追加しました。初期 OFF です。よく使う自動付与条件に名前を付け、標準画面で呼び出せます。

v0.17.0 では **装備 → [ステータス付与の反復](#ステータス付与の反復)** を追加しました。初期 OFF です。素材ごとの最大消費量を確認してから開始します。

v0.16.0 では **戦闘 → [入場前に RP を補充](#入場前に-rp-を補充)** を追加しました。初期 OFF です。旧設定を取り込んでも有効になりません。

v0.15.0 では **装備 → [コインの自動使用](#コインの自動使用) ›** を追加しました。初期 OFF です。旧設定で ON にしていた場合も、自動では有効になりません。

v0.14.0 では **戦闘 → 少人数入場の確認を省略** を追加しました。初期 OFF です。ON にすると、通常の自動マッチング中に自分で「4人以下入場」を押した時点で同意します。通常表示と縮小表示の両方で使えます。RD がマッチング開始時に自動で同意することはありません。

PT 同時入場、取り消し、再入場、倍率券のロック時は標準の処理を使います。New Nexus Addons の Indun Panel が分裂・チャレンジで自動同意を予約した場合はそちらに任せます。開始元を判別できず重複のおそれがあるときも、確認を省略しません。

v0.13.0 では **画面 → 女神の加護 ›** に[二段階の自動奉納](#女神の加護の自動奉納)を追加しました。これまでの自動表示はそのままです。**自動奉納は初期 OFF** で、旧設定の取り込みでは有効になりません。

v0.12.0 では「画面」に 2 項目、「交流」に 1 項目を追加しました。すべて初期 OFF です。旧設定を取り込んでも自動で ON になりません。週ボス報酬を含む既存の設定は引き継ぎます。

### 街で使う 3 つの機能

- **画面 → 女神の加護 › → 自動表示**　対象マップで開催を確認すると、一度だけ窓を開きます。自動奉納が OFF ならシルバーは使いません。閉じた窓はマップ移動で開き直しません。
- **交流 → チーム倉庫にカーソル**　クラペダ・オルシャ・フェディミアンで、個人倉庫とチーム倉庫の選択肢を確認できたときに、最初のカーソル位置をチーム倉庫に合わせます。決定は手動です。すでにカーソルを動かした場合や選択肢が異なる場合は移動しません。SkipSwitch と併用できます。住居とレイドは対象外です。
- **画面 → 街のラガナを隠す（試験）**　魔神ラガナの幻影の姿を隠し、OFF または一括停止で元に戻します。実機で消去・再表示と、非表示中にクリックできないことを確認しました。名前だけ残る、見えない場所でクリックが反応するなどの症状があれば OFF にしてください。姿が戻らない場合は OFF のままマップに入り直してください。

### 女神の加護の自動奉納

**画面 → 女神の加護 ›** で倍率と回数を入力し、**数値を保存** または Enter で確定します。倍率は 1～20、回数は 1～99,999,999 の整数です。数値は両段まとめて保存します。保存前に戻ると入力内容は破棄されます。スイッチは個別に保存します。最後に次回の設定を確認し、**自動奉納** を ON にしてください。自動奉納は「自動表示」が OFF でも必要な標準窓を開きます。

| 1段目 | 2段目 | 初期値での動作 |
| --- | --- | --- |
| ON | ON | 20 倍を 10 回、その結果を確認してから 1 倍を最大 99,999,998 回 |
| ON | OFF | 20 倍を 10 回で終了 |
| OFF | ON | 最初から 1 倍で連続奉納 |
| OFF | OFF | 自動奉納なし |

**シルバーを消費します。** 1 段目の初期値は 1 倍の単価 200 回分です。2 段目の初期値は事実上の連続奉納で、1 倍でも所持シルバーを使い切ることがあります。少額で試すなら、両段を 1 回ずつ、倍率を 2 倍と 1 倍にすると単価 3 回分です。

- 対象マップで次の開催開始を検出したときに始めます。開催途中のログイン、設定の変更、窓の開き直しでは開始しません。手動操作中、入力中、設定を保存できない場合は開始を見送ります。
- 標準の **中断**、窓を閉じる、設定を変える、RD の一括停止、マップ移動で今回分を打ち切ります。送信済みの奉納は取り消せません。次回も停止したい場合は **自動奉納** を OFF にしてください。各段階の設定値は残ります。
- シルバー不足、結果のタイムアウト、確認画面、抽選対象の消失、開催終了でも停止します。1 段目で資金が不足しても 2 段目に移りません。他人の当選は自分の回数から引きません。実機での切り替えは未確認です。

### 以前の版からの更新

v0.11.0 では [週ボス報酬](#週ボス報酬) の 2 項目が加わりました。どちらも OFF で始まります。旧設定を取り込んでも自動受領は始まりません。

v0.10.2 で Mini RD の右横の × を廃止しました。商店ボタンの表示は **ボタン → 街で商店ボタンを表示** で切り替えます。更新前の ON/OFF はそのまま引き継ぎます。

v0.10.0 から更新すると、CH 切替窓は本体と同じサイズで始まります。その後は別々に変更できます。

v0.9.1 から更新すると、スイッチ、表示サイズ、保存位置、PT バフの選択を引き継ぎます。追加した **画面** の 1 項目と **交流** の 4 項目はすべて OFF で始まります。

v0.8.0 から更新すると、以前の設定と PT バフの選択はそのまま使えます。追加の 6 項目はすべて OFF で始まります。**装備** に 2 項目、**戦闘** に 1 項目、新しい **交流** タブに 3 項目あります。使いたい機能だけ ON にしてください。旧設定の再取り込みは不要です。

**Mini !** と表示された場合、旧版または P 版の読み込みを検出して RD を停止しています。ゲームを終了し、重複する IPF を確認してください。

## 共通設定と表示サイズ

**Mini RD** を開くと、選択したタブに下線が付きます。右上の **歯車** にカーソルを合わせると「Mini RD の共通設定」と表示されます。クリックすると **共通設定** に切り替わり、**戻る** で元のタブに戻ります。

**表示言語** で **自動・日本語・English・한국어** を選びます。初期値の **自動** は日本語版で日本語、韓国語版で韓国語、その他で英語です。手動選択はすぐに反映され、アカウントごとに保存されます。標準画面やゲームから取得するアイテム名・スキル名などは、クライアントの言語のままです。旧設定を取り込んでも表示言語は変わりません。

**表示サイズ** は **小・標準・大** から選びます。選択中のサイズは背景が明るくなります。変更はすぐに反映され、アカウントごとに保存されます。

初めて使うときは **標準** です。更新時は前回のサイズを引き継ぎます。サイズを選べなかった旧版からの更新では、従来の大きさに相当する **小** で開きます。

設定画面、Mini RD ボタン、商店ボタン、デイリー別窓の大きさが一緒に変わります。CH 切替窓のサイズは「画面」で個別に選びます。画面端で拡大すると、窓が収まるように表示位置を調整します。サイズを元に戻すと、ドラッグして保存した位置に戻ります。カメラのズーム、レイド記録、RP ゲージ、標準の PT 欄、他のアドオンの表示は変わりません。

**一括停止** を押すと、各機能の ON／OFF を保ったまま更新を止めます。停止中は通常画面の上部に **再開** が現れます。停止中も共通設定で表示サイズと言語を変更できます。移動済みのカーソルやカメラ、閉じたペットメニューは元に戻りません。

**位置を戻す** を押し、確認画面で確定すると、Mini RD ボタン、デイリー別窓、レイド記録、CH 切替窓を初期位置に戻します。各機能の設定と表示サイズは維持します。

## PT バフの絞り込み

v0.20.0 からは、標準の PT 欄に表示できる通常バフだけが候補になります。以前選んだバフが対象外になると、**選択中** の件数が減ることがあります。対象外の ID も RD の設定に残るため、選び直しや旧設定の取り込み直しは不要です。表示できる選択が 1 件もないときや一覧を取得できないときは、標準表示を維持します。

**表示 → PT バフの絞り込み ›** で移動できる選択ウィンドウが開きます。表示できる選択があれば **選択中**、なければ **すべて** から始まります。

- 左列の上から下へ 12 件、続いて右列に 12 件を表示します。画面が狭い場合は列数や行数が減ります。行にカーソルを合わせると名前の全文と ID が表示されます。
- バフ名の一部や ID を入力し、**検索** または Enter を押します。タブを切り替えても検索条件は残ります。入力欄の **×** で解除できます。
- **PT で見た** には、ほかの PT メンバーに付いた通常バフのうち、標準の PT 欄に表示できるものが残ります。絞り込みが OFF の間や表示から外したバフも対象です。一括停止中は記録しません。履歴はメモリー内だけに保持し、キャラクター変更、ログアウト、アドオンの再初期化で消えます。タブを押し直すと一覧に新しい候補が加わります。
- 行を押すたびに ON／OFF が切り替わり、その場で保存されます。**選択中** で OFF にした行は、再検索するかタブを押し直すまで残るので、同じ行を押すと元に戻せます。

ウィンドウ右上の **×** または Esc で表示タブに戻ります。「PT バフの絞り込み」の右端のスイッチを ON にすると、ほかの PT メンバーの通常バフのうち選んだものだけが表示されます。デバフ、自分のバフ、分離バフはそのままです。標準欄の枠数を上限に左から詰めます。選択が空のとき、OFF にしたとき、一括停止中は標準表示に戻ります。

以前の選択を引き継ぐ場合は、**歯車 → 旧設定を引き継ぐ** で移行元を選び、**PT バフのみ** を選択して **バフのみ適用** を押します。ほかの項目は変わりません。取り込み前の件数は、旧版で選んだバフのうち現行の PT 欄で使えるものと対象外のものです。使えるバフがない場合や一覧を読めない場合は、PT バフの選択とスイッチを変更しません。

## 所持品の表示加工とイコル検索

「装備」の 2 つのスイッチを個別に切り替えられます。どちらも標準のバッグと超過枠で動作します。

- **所持品スロットの表示加工** は、製造書に完成品、通常カードに絵柄、スキルジェムにスキルの画像、アシスターカードにモンスターの画像を表示します。取引不可のイコルには `NoTrade` が付きます。エーテルジェムや一部の旧世代のイコル・ベルト・ショルダーには色枠を加えます。
- **イコルの OR 検索** を ON にして、所持品の検索欄で `力 敏捷` と入力し、検索を実行すると、いずれかを含むオプションがあるイコルが明るく表示されます。RD では半角・全角スペースのどちらでも区切れます。複数語のときは品名、レジェンド接頭辞、イヤリングの職名も対象です。カテゴリと詳細条件は維持されます。追加の一致はバッグ内だけに反映され、標準のタブの印や自動移動は変わりません。

### Inventory Plus と併用するとき

| Inventory Plus の状態 | RD の動作 |
| --- | --- |
| 「インベントリスロット改造」が ON | RD は等級枠だけを追加します。 |
| 「イコルオプション検索」が ON | 検索は Inventory Plus が担当します。RD の検索を使うには、そちらの検索を OFF にします。 |
| 「アイテム個数まとめ」が ON | まとめて薄く表示された重複分は検索で強調しません。 |
| 「分類表示」を開いている間 | 2 項目とも待機します。「バッグ表示」に戻すと自動で再開します。 |

RD のスイッチは ON のままです。オレンジ色の ON にカーソルを合わせると、分担や待機の理由を確認できます。

## コインの自動使用

**装備 → コインの自動使用 ›** で対象範囲を選び、**街で自動使用** を ON にします。変更後は Mini RD を閉じると処理を開始します。対象は **女神の証（サウレ）** の 1、100、1,000、5,000、10,000、50,000、1,000,000 の7種類です。ほかの女神の証、傭兵団や王国再建団のコイン、報酬箱は使いません。

| 対象範囲 | 使用するタイミング |
| --- | --- |
| **新規取得分**（初期値） | 街での取得通知と、新しい所持品の増加を照合できたときだけ使います。既存分と同じ枠にまとまった場合と、街に戻った時点で所持していた分は使いません。 |
| **所持分も含む** | 街への入場時と設定変更後に、手持ちの対象品も使います。街での追加取得も対象です。ログイン時の在庫やダンジョンから持ち帰った分を残したい場合は「新規取得分」を選んでください。 |

標準の右クリックと同じ処理で使用し、所持数が減って額面分の残高が増えたことを確認してから次に進みます。ロック品や使用できない品は除外します。取引、倉庫操作、女神の加護の操作中は使いません。週ボス報酬の自動受領が同時に始まる場合は、その処理を待ちます。

応答が8秒を超えた場合や残高の変化が一致しない場合は処理を停止し、項目に **!** を表示します。所持品と残高を確認し、再開する場合は OFF → ON にしてください。設定を開くだけで再使用することはありません。

## 装備のオプションと製造

- **装備 → オプション数値表** を ON にし、オプション設定でイコル、ベルト、ショルダーを選びます。現在値と再抽選結果の横に、判明した上限を表示します。変更対象の行を選ぶと標準の候補表が開き、最小値と最大値を確認できます。手動で閉じた表は同じ行を選択している間は開き直しません。再抽選や結果の選択は手動です。
- **装備 → 製造素材と数量をセット** は、レシピを開いたときに素材を登録し、手持ちで作れる最大数を初期値にします。製造前に数量を確認してください。数を手入力した後は上書きしません。素材が不足している場合や、ロック中の素材、個体や代替品の選択が必要な素材がある場合は全体を手動でセットしてください。**製造は自動で開始しません。**

## ヴェルニケ報酬を自動受領

**戦闘 → ヴェルニケ報酬を自動受領** は「ヴェルニケ階層・ラウンド」や「週ボス報酬」とは別に設定できます。旧設定の取り込みやバックアップからの復旧では有効になりません。

- [日本公式の案内](https://treeofsavior.jp/page/newsview.php?n=687)に合わせ、サーバー時刻の月曜 6 時に週が切り替わり、**月曜 9 時**から標準の「先週の報酬を受け取る」と同じ要求を送ります。月曜 6 時より前は前の受領期間です。
- 街に入ったとき、街で ON にしたとき、街にいる間に受領開始時刻を迎えたときが対象です。順位画面や取引中の画面を閉じ、ほかの自動処理が終わるまで待ちます。
- 同じ RD 設定を使うアカウントで週 1 回までです。要求する週を先に保存します。キャラクター変更、再起動、OFF から ON への切り替えでも同じ週は自動再送しません。保存できない場合は送信を止めます。
- **「要求しました」と表示されても、受領の成否はゲーム側で決まります。** 未参加・受領済みでも要求することがあります。ON の間に標準ボタンから手動で要求した週も記録します。別の PC や OFF の間の操作は検出できません。報酬が届かないときは標準の順位画面で手動受領をお試しください。

## ヘアアクセの条件保存

**装備 → ヘアアクセの条件保存** を ON にし、ヘアアクセとスクロールを選んで標準の自動付与設定を開きます。画面下部の「戻る」の左に **プリセット** が表示されます。

1. 標準画面で条件を設定し、**プリセット** を押します。名前を入力して **新規保存** を押すと、このアカウントで使える一覧に追加されます。同じ名前は重複して保存できません。
2. 一覧で **適用** を押すと、最大 3 行のオプションと最低値、AND／OR、ランク上昇時に停止する設定を呼び出します。ランク上昇だけを停止条件にすることもできます。現在のアクセのランクやスクロールの等級に合わない行があると、元の入力を残してお知らせします。
3. **適用すると回数欄は空になります。** 今回の上限を入力し、条件と消費枚数を確認して、標準の開始ボタンを押してください。適用だけでスクロールは消費されません。
4. 保存済みの条件を変更するには、標準画面で条件を編集し、一覧で **上書き → 確定** を押します。**削除 → 確定** でその名前の登録を消せます。5 件目からは一覧下部の矢印でページを切り替えます。

対象装備、スクロール、回数は保存しません。反復中の編集はできません。反復の実行と停止はゲームの標準機能を使います。P 版の高速化や目標ランクまでの継続は含みません。

## ステータス付与の反復

**装備 → ステータス付与の反復** を ON にすると、装備管理のアップグレード欄に反復用の操作が表示されます。ON にしただけで素材を消費することはありません。標準の単発ボタンも使えます。

1. 武器、防具、ベルト、肩装備など、標準画面でステータスを付与できる装備を 1 点選びます。首飾り・指輪、通常強化、スキル錬成、旧単独画面は対象外です。
2. **目標ランク**（初期 20）と **最大回数**（初期 5）をそれぞれ 1～20 で指定します。例えばランク 17 から目標 20、最大 5 回で開始し、3 回目に 20 に達するとそこで終了します。
3. **反復開始** を押し、装備名、ランク、回数と、各素材・通貨の **1 回分 / 最大消費量** を確認します。最大消費量は単価 × 最大回数です。承認後、毎回 1 回分を確認して実行します。最大回数分をまとめて確保する必要はありません。
4. 途中でやめるには **停止** を押します。**送信済みの 1 回は取り消せません。** 応答を待つ間は再開できないことがあります。

成功通知と同じ装備のランク上昇を確認して次へ進みます。目標・回数上限に達したとき、失敗、結果不明、費用変更、材料不足、装備の変更やロック、手動操作、タブ移動、画面閉鎖、一括停止でも止まります。再開にはもう一度確認が必要です。目標・回数と実行途中の状態はファイルに保存しません。

## 入場前に RP を補充

**戦闘 → 入場前に RP を補充** を ON にすると、街で次に標準の入場画面を開いたときに、装備中のレリックの RP を満タンにします。**画面を開いた時点でエクトナイトを消費するため、入場を取りやめても素材は戻りません。** 画面を開いたまま ON にした場合は、次に開いたときから有効です。

- 1 個で 10 RP 回復する 2 種類を使います。RP が 648／1,000 なら 36 個、999／1,000 なら 1 個です。ロック品や 1 個で 1,000 RP 回復する素材は使いません。満タンにできない場合は不足を知らせ、素材を使いません。
- マップ読み込み直後、再入場やマッチング中、手動の素材選択中、標準機能や Dungeon RP Charger の補充と重なる場合は見送ります。標準機能と New Nexus Addons の設定は変更しません。
- Indun Panel 経由でも、標準の入場画面を確認できれば対象です。RD は入場を待たせません。直接入場やすぐにマッチングが始まる場合は、補充が間に合わないことがあります。
- 成功通知、RP、素材数の変化を確認してから完了を知らせます。8 秒以内に確認できなければ、そのマップでは再試行しません。スイッチにカーソルを合わせて状態を確認できます。

## 週ボス報酬

**戦闘 → 週ボス報酬 ›** で設定します。自動受領と「1段目を残す」は個別に選べます。

- **自動受領** を ON にすると、次に街に入ったときから報酬を確認します。初期選択の **先週** は先週の累積ダメージ報酬と受領できる系統順位報酬、**今週** は今週の累積ダメージ報酬が対象です。職別順位報酬は対象外です。設定の変更だけで受領することはありません。
- **1段目を残す** を ON にすると、RD は累積ダメージ報酬の 1 段目を自動受領から除きます。標準の累積ダメージ報酬画面には **2段目から受領** が加わります。自動受領が OFF でも、このボタンで表示中の週の 2 段目以降を受け取れます。1 段目が受領済みでも 2 段目は残しません。
- **標準の一括受領ボタンは 1 段目も受け取ります。** RD のボタンとは別に使えます。標準の個別受領もこれまでどおり使えます。

RD は 1 件ずつ受領し、対象の受領結果を確認してから次へ進みます。手動で始めた場合は報酬画面を閉じると止まります。自動受領中にコンテンツ情報や報酬画面を開いた場合も後続の処理を中断します。設定の OFF、一括停止、マップ移動は送信済みの要求を取り消しません。

週や受領状況が不明な場合は処理を保留します。**戦闘 → 週ボス報酬** の下部と標準の報酬画面で確認してください。応答が途切れた場合は対象を保存し、次回も結果が不明なまま同じ要求を送りません。

## 週ボスのビルド集計

**戦闘 → 週ボスのビルド集計** を ON にして週ボスのランキングを開きます。読み込み後に右上の **ビルド集計** を押すと、閲覧済みの職の記録をチーム別にまとめて最大 100 チームまで表示します。チーム名や職名にカーソルを合わせると詳細が読めます。

**この系統を集計** または **全系統を集計** を押すと、未取得の職を順番に照会します。**集計を中止**、窓を閉じる操作、週や職の変更で次の照会を止めます。応答を確認できない場合も停止します。取得済みの職数を確認し、必要に応じて再度集計してください。

職別の上位記録のうち、チーム名と最高ダメージが一致する職だけを並べます。「取得分のみ」では順位も暫定です。全職を取得しても職別の掲載範囲外にある職は分かりません。集計はメモリー内だけで行い、週を切り替えるとリセットします。

## チャットとメンバー情報

**交流** タブの 7 項目は個別に選べます。

- **追加チャット窓の移動拡張** で追加窓を画面端まで移動できます。ドラッグを離した後の位置保存はゲームが行います。
- **メンバー情報を追加** は、チャット、PT、ギルド、フレンドやフィールド上のキャラクターの右クリックメニューに項目を追加します。相手を特定できるときだけ表示し、選んだときだけゲームの `/memberinfo` コマンドで照会します。
- **チャットのリンクボタン** は入力欄の右に現在地、PT 募集、所持品のボタンを追加します。標準の外枠内に収めるため、文字を入力できる幅が少し狭くなります。宛先が長く入力の余地が少ないときは 3 ボタンが一時的に隠れます。現在地と募集はカーソル位置に挿入し、宛先と下書きを保持します。PT に所属し、リンク参加が許可されている場合のみ募集リンクを挿入できます。所持品ボタンはバッグを開閉します。チャット入力中、標準バッグからのドラッグでもアイテムリンクを挿入できます。左 Ctrl ＋クリックは標準操作を使います。Inventory Plus の分類表示中や製造などで素材を選択中は RD のドラッグ補助を止めます。**本文の送信は手動です。**
- **グループチャット切替** を ON にし、グループ宛ての入力欄で宛先名をクリックします。別の所属グループを選ぶと下書きとリンクを残して宛先が変わります。同名の候補には部屋 ID が付きます。退出や改名などで候補と一致しなくなった場合は選択し直します。宛先を確認してから手動で送信してください。
- **一部のシステム通知を隠す** は、パーフェクトの発動・消滅とブラックマーケットの開催告知を識別できた場合にチャット欄で隠します。プレイヤーの発言、エラー、報酬、標準の画面告知は残します。OFF にするとチャット履歴に残っている行を再表示します。
- **フィールドボス通知** と **バウバス通知** は、識別できた出現・消滅を自分のチャット欄に記録します。場所が分かれば名前の前に表示します。バウバスだけを見たい場合は後者だけを ON にします。両方 ON でも、同じボス・場所での同じ通知は 5 秒間に一度にまとめます。ギルドには送信せず、旧設定のギルド通知も引き継ぎません。

## CH 切替の常設窓

**画面 → CH 切替の常設窓** を ON にすると画面右側に表示されます。上部の二本線をドラッグして移動できます。位置はアカウントごとに保存します。

- **画面 → CH 窓のサイズ** で、本体と別に **小・標準・大** を選べます。常設窓が OFF でも設定できます。新規導入時は標準です。更新時は初回だけ本体のサイズを引き継ぎ、その後はアカウントごとに選んだサイズを保存します。
- 1 段に最大 5 CH を表示します。クラペダの 10 CH は上段に 1～5 CH、下段に 6～10 CH が並びます。人数だけが変わったときはボタンの位置を保ち、該当する CH の表示だけを更新します。
- 金枠が現在の CH です。ボタンの上段は CH 番号、下段は人数で、標準の混雑度に合わせて白・黄・赤で表示します。カーソルを合わせると標準の CH 情報が表示されます。
- 移動したい CH をクリックすると、ゲームの CH 選択処理を呼びます。New Nexus の **No Check** が有効なときは確認なしで移動する場合があります。現在の CH、閉鎖中の CH、情報の更新待ちのときは移動できません。移動制限中は窓を隠します。

## 49 項目の動作と制限

| タブ | スイッチ | 動作 |
| --- | --- | --- |
| 表示 | デイリークエストの別窓 | 標準クエスト欄にある対象デイリーを別窓に表示します。ドラッグで移動できます。進捗を読めないときは「—」を表示します。 |
| 表示 | PT メンバーのマップと CH | 自分以外のオンラインメンバーの PT 欄にチャンネルと場所を表示します。 |
| 表示 | レリックの RP ゲージ | 自キャラのゲージの下に RP を中央揃えで表示します。名前、称号、ギルド表示や MiniGaugeText の SP 数値と重なる場合は下の空きに移します。空きがない間やコロニーでは非表示です。補充はしません。 |
| 表示 | 分離バフの背景を隠す | 標準の背景を透明にします。別のスキンに変更された場合はそちらを維持します。 |
| 表示 | PT バフの絞り込み | 項目名で一覧を開きます。右のスイッチで絞り込みを切り替えます。 |
| 画面 | 入場時ズーム | マップに入った後に一度適用します。初期値は 336、− と ＋ で 10 ずつ変更できます。手動ズームは次の入場まで維持できます。 |
| 画面 | 左上にキャラクター名 | 標準のチーム名をキャラクター名に置き換えます。 |
| 画面 | クエスト欄を隠す | 標準クエスト欄を隠します。デイリー別窓は独立して切り替えられます。 |
| 画面 | PT 欄の幅を調整 | 表示中のバフ・デバフ欄を残して右側の余白を縮めます。高さは標準のままです。 |
| 画面 | 自動マッチ画面を背面に | マッチング中だけ標準の表示順を下げます。終了・停止時に復元します。ほかのアドオンが変更した表示順を優先します。少人数入場には同意しません。 |
| 画面 | 女神の加護 › | 自動表示と[二段階の自動奉納](#女神の加護の自動奉納)を個別に設定します。 |
| 画面 | 街のラガナを隠す（試験） | 該当する幻影の姿を隠します。OFF で同じ個体の表示を戻します。 |
| 画面 | CH 切替の常設窓 | 現在の CH と各 CH の人数を 5 列で表示します。選択したときだけ移動を要求します。 |
| ボタン | インスタンスの小ボタン非表示 | インスタンス内で既存の小ボタンを隠します。対象は旧配置を含め最大 8 個です。右下の新メニューは残します。 |
| ボタン | 街で商店ボタンを表示 | ON にすると、利用できる街で設定画面を閉じたときに Mini RD の下にマーケットと商店 2 種のボタンが出ます。各ボタンを押すと対応する画面が開きます。OFF にすると、街への再入場や再ログイン後も非表示のままです。 |
| ボタン | クポルポーション欄を隠す | 表示を隠します。位置の記憶には未対応です。 |
| ボタン | ペットメニューを隠す | コンパニオン用のリングメニューを閉じます。 |
| ボタン | 街で選択曲を再生 | ON にして街の標準 BGM プレイヤーで曲を再生します。次の街への入場時に曲名と行が一致すれば一度だけ再生します。手動停止やリスト変更後は再生を見送ります。 |
| 戦闘 | 追加報酬券のお知らせ | 原版の対象 6 レイド・12 種類の券に限定し、所持時に画面内で一度通知します。券は使いません。 |
| 戦闘 | レイド記録をコンパクトに | 従来版の半透明の背景で、クリアタイムの下に個人記録を表示します。フレンド記録がある場合は下に広がります。ドラッグした位置を記憶します。 |
| 戦闘 | 復活窓を移動・カーソル合わせ | 窓をドラッグ可能にします。コンテンツ復活窓ではマウス操作時に先頭ボタンへ一度カーソルを移動します。クリックはしません。 |
| 戦闘 | キャラ別オートキャスト | ゲームのオートキャスト設定をキャラクターごとに記録し、次の入場時に復元します。初回は現在値を使います。全キャラクターで同じ設定を使う場合は、この項目を OFF にできます。 |
| 戦闘 | PT の死亡・復活通知 | PT 欄の HP が 0 になったときと回復したときに、自分の画面に一度ずつ通知します。初回取得やマップ・CH 変更時には通知しません。 |
| 戦闘 | ヴェルニケ階層・ラウンド | 前回の入力階層を、選択可能な範囲内なら初期値にします。ラウンドのクリア時に進捗を通知します。入場確認と結果画面は標準のままです。 |
| 戦闘 | 週ボスのビルド集計 | 職別のランキングからチームごとの最高ダメージと、同じ記録に載った職を表示します。 |
| 戦闘 | 少人数入場の確認を省略 | 通常の自動マッチング中に「4人以下入場」を押すと、確認を省いて同意します。 |
| 戦闘 | [入場前に RP を補充](#入場前に-rp-を補充) | 街で入場画面を開くと、エクトナイトでレリックの RP を補充します。 |
| 戦闘 | [ヴェルニケ報酬を自動受領](#ヴェルニケ報酬を自動受領) | 月曜 9 時以降、街で先週分を週 1 回要求します。 |
| 戦闘 | 週ボス報酬 › 自動受領 | 街への入場時に選んだ週の報酬を確認します。[対象と停止方法](#週ボス報酬) |
| 戦闘 | 週ボス報酬 › 1段目を残す | 累積ダメージ報酬の 1 段目を除外し、標準画面に手動受領用のボタンを追加します。 |
| 装備 | アーク・エンブレム忘れ | 対象のハードレイド 17 種の入場画面で、空の装備枠を一度通知します。装備は変更しません。 |
| 装備 | ヴァカリネ装備通知 | レイド内で加護付き装備を 5 点以上検出すると、一度だけ本人に通知します。外部への送信はありません。 |
| 装備 | 錬成スキルの説明 | スキル錬成の専用画面で、現在のスキルと候補のアイコンにカーソルを合わせると説明が出ます。 |
| 装備 | 錬成素材をセット | 専用画面で装備を選び、必要な素材と数量が揃ったときにセットします。錬成開始と候補の確定は手動です。 |
| 装備 | 所持品スロットの表示加工 | バッグに画像や等級枠、取引不可の表示を追加します。 |
| 装備 | イコルの OR 検索 | 確定した検索語のいずれかに一致するオプションを持つイコルを強調します。 |
| 装備 | オプション数値表 | 上限を表示して、変更対象を選ぶと標準の候補表を開きます。 |
| 装備 | 製造素材と数量をセット | レシピを開いたときに素材と数量を入力します。 |
| 装備 | [ステータス付与の反復](#ステータス付与の反復) | 装備管理で目標ランク、回数と費用を確認し、選んだ 1 点に繰り返し付与します。 |
| 装備 | [ヘアアクセの条件保存](#ヘアアクセの条件保存) | 自動付与の条件に名前を付け、標準画面で呼び出します。回数は毎回入力します。 |
| 装備 | [コインの自動使用](#コインの自動使用) | 街で女神の証（サウレ）を使います。対象範囲を選べます。 |
| 交流 | 追加チャット窓の移動拡張 | 追加したチャット窓を画面端まで動かせます。 |
| 交流 | メンバー情報を追加 | 右クリックメニューから相手の情報を照会できます。 |
| 交流 | チャットのリンクボタン | 現在地と PT 募集の挿入、所持品の開閉とアイテムリンクの挿入を補助します。 |
| 交流 | グループチャット切替 | 宛先名から別のグループを選べます。 |
| 交流 | 一部のシステム通知を隠す | パーフェクトの発動・消滅とブラックマーケット告知が対象です。 |
| 交流 | フィールドボス通知 | 出現・消滅と判明した場所を自分のチャット欄に表示します。 |
| 交流 | バウバス通知 | バウバスだけを個別に通知できます。 |
| 交流 | チーム倉庫にカーソル | 3 都市の倉庫で初期位置をチーム倉庫に合わせます。選択の決定は手動です。 |

各行のスイッチはクリックで切り替えます。つまみが左なら **OFF**、右なら **ON** です。オレンジ色の **ON** にカーソルを合わせると、待機の理由や競合・停止の状態を確認できます。たとえばレイド記録の窓が閉じているときは、開くと適用される旨が表示されます。待機中もクリックすると OFF になります。

「利用不可」の行は OFF → ON で再試行できます。

## 設定の引き継ぎと復帰

RD を初めて使うアカウントで利用できる旧設定があれば、最初に **Mini RD** を開いたときに案内します。**新規で始める** と全項目 OFF で始められます。すでに RD を使っている場合は現在の設定が優先されます。手動で取り込むときは **歯車** → **旧設定を引き継ぐ** を押してください。

1. 単体版と Nexus P の両方があるときは、どちらか一方を選びます。片方ならそのまま変更点が表示されます。
2. 全タブを取り込む場合は、範囲の選択肢があれば **全項目** を選びます。**現在 → 引き継ぎ後** の一覧で、ON から OFF になる項目も確認してください。変更点が多い場合は一覧をスクロールできます。
3. **まとめて適用** で全タブの変更を一度に保存します。**キャンセル** や画面を閉じる操作では取り込みません。変更がない場合は適用ボタンを表示しません。保存失敗時は既存の設定を維持します。

週ボス報酬の 2 項目と対象週、女神の加護の全設定、倉庫の初期選択、ラガナの非表示、少人数入場の確認省略、コインの自動使用と対象範囲、入場前の RP 補充、ステータス付与の反復、ヘアアクセの条件保存とプリセット、ヴェルニケ報酬の自動受領と要求記録は取り込みません。対象はほかの 38 機能の ON／OFF、入場時ズーム値、PT バフの選択です。旧設定にない値や無効な値は取り込みません。RD の表示サイズ、位置、一括停止状態、キャラクター別のオートキャスト記録はそのまま残ります。前回のヴェルニケの階層と BGM の選曲は RD で記憶した値を使います。

- RD の保存先は `addons/mini_addons_rd/<AID>.json` です。旧設定と他アドオンの設定は変更しません。設定を読めないときは上書きを止めます。ゲーム終了後にファイルを退避し、必要に応じて同名の `.bak` から復元してください。
- 以前の環境に戻すときは、ゲームを終了して `_mini_addons_rd-💧-v0.20.0.ipf` を `data/` の外に移します。元の IPF は利用するクライアントへの対応を確認してから戻してください。

## 確認状況

49 項目を対象に、配布 IPF から読み戻した Lua で模擬試験を行っています。実機での確認範囲は次のとおりです。

| 確認範囲 | 項目 |
| --- | --- |
| 実機で確認 | レイド記録の配置、表示サイズ、PT バフ選択窓の外観、チャットのリンクとタブの位置、ラガナの非表示・復元と非表示中のクリック無効化、女神の加護の設定画面 |
| 実機で一部確認 | v0.8.0 と v0.10.2 の試用報告があります。v0.7.0〜v0.8.0 で追加した各機能の個別確認と、戦闘中の PT バフの絞り込みは未完了です。 |
| 実機未確認 | 表示言語の切り替え、週ボス・ヴェルニケの報酬受領、イベント中の自動奉納、倉庫の初期選択、少人数入場の確認省略、コインの自動使用、入場前の RP 補充、ステータス付与の反復、ヘアアクセの条件保存 |

日本語版の標準 UI と、New Nexus Addons v1.3.7 の関連関数を使い、読み込み順を入れ替えて試験しています。対象は Indun Panel、Dungeon RP Charger、Quickslot Operate、Separate Buff Custom、Continue Reinforce、Inventory Plus、Archeology Helper、No Check、Silent Velnice Ranking です。実際の画面での重なりや、他のアドオンとの同時動作は未確認です。日本語版のボス通知と告知は、受信形式によって検出できない場合があります。

**女神の加護の自動奉納はシルバーを消費します。** 所持品の自動使用はサウレのコインと RP 補充用のエクトナイトに限ります。ステータス付与は反復開始時に確認した範囲で素材と通貨を使います。報酬受領は週ボスとヴェルニケに限ります。この版には装備の自動着脱、会話の自動決定、チャット本文の自動送信はありません。

## 原版から変わった点

原版の 56 項目のうち、48 項目に RD の機能が対応します。6 項目は標準機能を利用し、そのうちヘアアクセに条件保存を追加したため、RD の機能一覧は 49 項目です。旧設定から取り込めるスイッチはこのうち 38 項目です。

| 原版の機能 | この版での扱い |
| --- | --- |
| 自分・他キャラクター・ボスのエフェクト濃度、CH 表示、コロニー復活タイマー | 標準の個別設定や表示を利用します。RD の CH 切替窓は別に使えます。 |
| ヘアアクセの自動付与 | 標準の反復機能を使います。RD で条件を保存し、回数は毎回入力します。 |
| コイン商店の数量上限拡張 | 証商店の交換確認で 10,000 以上を受け付けないため見送りました。標準の上限内で費用を確かめて分けて交換してください。コインの自動使用は別の機能です。 |
| クールタイム中の連打音抑制 | 原版の方法ではスキル入力も止まり、他のアドオンに操作が伝わらない場合があります。RD は標準の入力と警告音を維持します。 |

原版で設定なしに働いていた補助のうち、EP13 評判商店の右クリック、共通メニューや標準 HUD の強制表示、BGM ボタンの消音、トークンワープの残り時間、FPS 数値入力、出品・強化の初期数量、イベントアイテム・ジェム装着・ロースティングの操作変更は含みません。レイド記録と追加報酬券の通知は「戦闘」で個別に選べます。原版で休止中だった機能も有効にしません。

[不具合の報告先](https://github.com/rinodrops/TOSAddon/issues)には、RD とクライアントのバージョン、併用アドオン、対象機能、再現操作、期待した結果と実際の結果をお知らせください。アカウント ID やキャラクター名は伏せてください。

[原作と変更点](../../NOTICE.md#mini-addons-rd) ・ [P 版のライセンス](LICENSE)

## English

Mini Addons RD v0.20.0 runs without either Nexus edition. Exit the game, move any original Mini Addons, Nexus Addons P and older RD IPFs out of `data/` and keep their settings. New Nexus Addons can stay installed. Merge the manual ZIP's `data/` and `addons/` directories into the game directory. **Mini !** means RD detected the original or P and stopped.

### Display language

Open **Mini RD** and click the gear. The second row under **General settings** offers **Auto**, **日本語**, **English** and **한국어**. Auto uses Japanese on the Japanese client, Korean on the Korean client and English everywhere else. The selection takes effect immediately and is saved per account. Imports keep it. Game windows, item and skill names use the client's language. Language switching has been tested in simulations only.

### Velnice auto-claim

Enable **Battle → Velnice auto-claim** separately from the floor and round display and weekly boss rewards. It starts off and stays off when importing legacy settings or recovering a backup.

- The season resets Monday at 06:00 server time. Claims open at **09:00**. Before 06:00 on Monday the previous claim window still applies. See the [official guide](https://treeofsavior.com/page/guide/view.php?n=42).
- RD requests last week's reward in town, including when you enable the switch there or stay through the opening time. It waits for the ranking window and trade screens to close and other automatic actions to finish.
- RD records the week before sending. Characters sharing this account's RD settings get at most one automatic request per week, even across restarts and setting changes. A failed save stops the request. Manual clicks on the standard claim button while enabled count toward this limit. RD cannot see claims made on another PC or while disabled.
- **The message confirms a request only.** The game decides eligibility. RD may send a request even if you skipped that week or already claimed. If you did not receive the reward, check the standard ranking window and claim manually.

### Hair enchant presets

Enable **Gear → Hair enchant presets**. Select a hair accessory and a scroll, then open the standard auto-enchant settings. **Presets** appears to the left of the Back button. This feature starts off.

1. Set the conditions in the standard window. Click **Presets**, enter a unique name and click **Save new**. The list is shared by characters on this account.
2. Click **Apply** to restore up to three options with minimum values, AND/OR mode and the stop-on-rank-up setting. You can also save rank-up alone. If any condition is unavailable for the current rank or scroll grade, RD keeps your existing inputs.
3. **Applying a preset clears the attempt count.** Enter a new limit, review the conditions and scroll cost, then start the run with the standard button. Applying a preset spends no scrolls.
4. Edit the conditions in the standard window and use **Overwrite → Confirm** to update an entry. Use **Delete → Confirm** to remove one. Page arrows let you browse more than four presets.

RD saves no gear, scroll or attempt count. Preset editing is unavailable during a run. The game controls repeats and stopping. Fast mode and target-rank runs from Nexus P are excluded.

### Repeat stat upgrades

Enable **Gear → Repeat stat upgrades** to add controls to the equipment manager's Upgrade tab. The switch starts off. Enabling it does not spend materials. The standard single-attempt button stays available.

1. Select one eligible weapon, armor piece, belt or shoulder item. Necklaces, rings, regular reinforcement, skill enchantment and the old standalone window are excluded.
2. Set **Target rank** (default 20) and **Max attempts** (default 5). Each accepts 1–20.
3. Click **Start repeats**. Check the gear, current and target ranks, attempt limit and cost per material or currency. The maximum is the cost per attempt multiplied by the limit. Confirm to begin. RD checks funds for one attempt at a time.
4. Click **Stop** to end the run. **An attempt already submitted cannot be canceled.** The start button may stay disabled while a result is pending.

RD waits for a success message and a higher rank on the same item. It stops at either limit and on failure, an uncertain result, a cost change, insufficient materials, a locked or replaced item, manual intervention, a tab change, window closure or Pause. Restarting requires a new confirmation. The two numbers and run progress are never saved to disk.

### Refill RP before entry

**Battle → Refill RP before entry** starts off. When enabled, the next time you open the standard entry window in town, RD uses 10 RP Ectonite to fill the equipped relic. **Canceling entry does not return spent materials.** At 648/1,000 RP this takes 36 pieces. At 999/1,000 it takes one. RD skips locked items and 1,000 RP materials. If supplies are insufficient, RD spends nothing.

RD skips the initial map load, reentry, active matchmaking, manual material selection and overlapping refills by the client or Dungeon RP Charger. Indun Panel entries are eligible if the standard window opens. Direct or fast entry can bypass the refill. RD never delays entry. Completion requires a success event and matching RP and material counts. If the result remains unclear after eight seconds, RD will not retry on that map. Hover over the switch for its status.

### Auto-use coins

Under **Gear → Auto-use coins**, choose a scope and turn on **Auto-use in town**. It starts off even after importing old settings. Close Mini RD to apply the change. Only Saule certificates worth 1, 100, 1,000, 5,000, 10,000, 50,000 or 1,000,000 qualify.

- **New only** is the default. RD matches an in-town pickup with a new stack. It skips coins merged with existing stacks and those brought back to town.
- **Include held** also spends eligible coins already in the bag on town entry or after setup, including at login.

RD uses the standard right-click action and checks the stack decrease and corresponding balance increase before continuing. It skips locked and unavailable items and avoids trading, storage and Goddess' Grace windows. A weekly reward check takes priority on town entry. If a response takes over eight seconds or the amounts disagree, RD stops and displays **!**. Check your bag and balance before switching the feature off and on to resume.

### Short-party entry

**Battle → Skip short-party prompt** starts off. When enabled, clicking the short-party entry button during regular auto matching gives consent immediately in either window size. RD never consents at the start of a match. Party entry, cancellation, reentry and locked tickets keep the standard behavior. RD defers to Indun Panel for its automatic Singularity and Challenge consent and keeps the prompt if the source of a potentially overlapping match is unclear.

### Two-stage Goddess' Grace offers

Under **HUD → Goddess' Grace**, choose each stage's multiplier (1–20) and count (1–99,999,999). Use **Save values** or Enter to save both rows. Going back discards unsaved numbers. Switches save immediately. Review the next event summary before enabling **Auto-offer**. This option starts off and cannot be enabled by importing old settings.

**This spends silver.** Both stages are selected by default. The first makes ten offers at 20×, costing 200 base units. The second makes up to 99,999,998 offers at 1×, which can exhaust your silver. Turn off either stage to use just the other. Turn off Auto-offer to keep your settings without spending. For a small test, use one offer at 2× and one at 1×.

RD opens the standard window when the next event starts on an eligible map, even when Auto-open is off. It waits for your own results before advancing. Joining mid-event or reopening the window does not start a sequence. Use the game's stop button, close the event window, change the settings or pause RD to stop for this event. A submitted offer cannot be canceled. A timeout, map change, lack of silver or prizes, blocking dialog or event end stops both stages. The sequence has only been tested in simulations.

### Other town settings

- **HUD → Goddess' Grace → Auto-open** opens the window once per event on an eligible map. Leave Auto-offer off to keep all bids manual.
- **Chat → Focus team storage** moves the initial selection to Team Storage in Klaipeda, Orsha and Fedimian when both storage choices match. You still confirm the choice. Manual movement takes priority. SkipSwitch can open the menu. Housing and raid dialogs are excluded.
- **HUD → Hide Ragana (test)** hides the apparition's model in town. Turning it off or pausing RD restores the same actor. If the name or click target remains, switch it off. If the model stays hidden, reenter the map with this option off.

### General settings and UI size

Open **Mini RD**. The underline marks the active tab. Click the gear at the top right for **General settings**. Under **UI size**, select **Small**, **Standard** or **Large**. The lighter segment shows the current size. The panel, launcher, shop buttons and daily quest window resize immediately. The channel switcher has its own size setting. Use **Back** to return to the previous tab.

New accounts start at **Standard**. RD saves your choice per account and keeps it when you update. If your version predates the size setting, **Small** preserves your previous layout.

Click the switch next to an option to toggle it. The knob moves left for OFF and right for ON. Each feature starts off on a fresh install. Upgrading from v0.9.1 keeps your settings, window positions and party buff selection. The five new options start off. Drag the left edge to move the button. Under the gear, **Pause all** stops updates without clearing any switches. While paused, **Resume** is also available above the tabs. Confirm **Reset position** to reset the RD button, daily quest window, raid record and channel switcher. Hover over an amber **ON** switch to see why a feature is waiting or suspended. Clicking it turns the option off.

| Tab | Options |
| --- | --- |
| View | Daily quest window, party locations, relic RP centered below the gauges with clearance for names and MiniGaugeText, transparent background for separated buffs and a party buff filter. |
| HUD | Zoom once on map entry, character name, hide quest list, trim party panel width, lower the standard window during matchmaking without accepting entry, and switch channels from a movable window. |
| Tools | Hide up to eight instance buttons, show three shop shortcuts below the collapsed RD button in town, hide Kupole potions or the companion menu, resume a previously played song on the next town visit if the playlist still matches. |
| Battle | Local ticket alert for six raids, translucent raid records with saved positioning and space for friends, movable revive window with one-time cursor positioning in mouse mode, per-character auto-cast preference, party death and revival alerts, Velnice floor memory and round notifications, weekly boss builds, [short-party entry](#short-party-entry), [RP refills](#refill-rp-before-entry), [Velnice auto-claim](#velnice-auto-claim) and two [weekly boss reward options](#weekly-boss-rewards). |
| Gear | Missing ark and seal alerts for 17 hard raid IDs, a local alert for five pieces with Vakarine’s Blessing, skill tooltips and material placement in the dedicated skill enchant window. Rolls and choices are manual. This tab also includes bag slot decorations, ichor OR search, option ranges, a crafting helper, [Hair enchant presets](#hair-enchant-presets), [Repeat stat upgrades](#repeat-stat-upgrades) and [Auto-use coins](#auto-use-coins). |
| Chat | Extend the drag area for extra chat windows, add member info to context menus, and show map, party and inventory buttons next to the chat input. Switch group chats, filter notices and track field bosses or Baubas. |

**Tools → Shop buttons in town** controls the three shortcuts below Mini RD when the settings panel is closed. Turn it off to keep them hidden across map changes and logins. The update keeps your saved choice and removes the temporary hide button (×) next to Mini RD.

### Weekly boss rewards

Open **Battle → Weekly boss rewards**. Both switches start off, including after an upgrade or import.

- **Auto-claim** checks on your next town entry. **Last week** (the default) includes damage rewards and eligible base class ranking rewards. **This week** includes damage rewards only. Neither selection claims individual class ranking rewards.
- **Keep the first tier** excludes damage tier 1 from RD claims. It also adds **Claim tiers 2+** to the game's damage rewards window for the displayed week. You can use it with Auto-claim off. **The game's own claim-all button still includes tier 1.**

RD waits for each claim to be confirmed. Close the rewards window to stop a manual sequence. Opening the content or rewards window interrupts automatic claims. Turning a switch off or pausing RD stops further requests. Requests already sent cannot be canceled. If a result is unclear, check the status at the bottom of the RD rewards panel and the game's rewards screen. RD records an unresolved request to avoid sending it again.

### Other controls

**Gear → Option ranges** shows known caps on ichors, belts and shoulders. Selecting an option opens the game's list of possible rolls and ranges. You still choose whether to reroll and which result to keep.

**Gear → Fill crafting materials** fills a newly opened recipe with available materials and sets the maximum feasible quantity. Check the quantity before crafting. RD keeps manual edits and leaves recipes with missing, locked or ambiguous materials for manual selection. You must start crafting yourself.

**Battle → Weekly boss builds** adds **Builds** to the weekly ranking. Choose **Scan class tree** or **Scan all trees** to request missing rankings. The list shows up to 100 teams by best damage. Only classes with matching team and damage records appear together. Hover for details. Check the number of classes loaded. Even a complete scan can miss classes outside their leaderboard cutoff. Changing class, changing week, closing the window or pressing **Stop scan** stops further requests. Unconfirmed responses time out. Results stay in memory for the selected week only.

**Chat** lets you move extra chat windows to the screen edges. Choose **Member info** in a supported chat, party, guild, friend or character menu to run the game's `/memberinfo` command for that team. The chat buttons insert your location or a party invitation at the cursor, or toggle your inventory. The three buttons share the original bar with the input field and hide when a long recipient leaves too little space to type. Allow link joining in your party settings first. Dragging an item from the regular bag while chat is open can insert an item link. RD skips this in Inventory Plus category view and during material selection. Left Ctrl + click remains available. The recipient stays the same and you send the message yourself.

**HUD → CH size** lets you choose **Small**, **Standard** or **Large** even while the switcher is off. It defaults to **Standard** on a fresh install. On upgrade it inherits your current UI size once. RD then saves the two sizes separately for each account.

**HUD → Channel switcher** shows up to five channels per row. In Klaipeda, channels 1–5 occupy the first row and 6–10 the second. Population changes update only the affected entries and leave the buttons in place. Drag the header to reposition the window. The gold border marks your current channel. The number below each channel is its population, colored according to the game's traffic level. Hover for details. A click uses the game's channel selection handler. New Nexus **No Check** may skip confirmation. Your current channel, closed channels and stale entries are unavailable.

**Chat → Switch group chats** lets you click the group name in the input bar and pick another group. Matching names include the room ID. RD checks the room again before switching. Your draft and links stay in place. Check the recipient and send manually.

**Chat → Hide selected notices** hides recognized Perfect effect changes and Black Market announcements in chat. It preserves regular messages and on-screen announcements. Turn it off to restore rows still in the log. **Field boss alerts** and **Baubas alerts** show appearances and disappearances locally with the location when known. Enable only the latter to follow Baubas alone. RD combines duplicate alerts within five seconds. Guild announcements are never sent or imported.

**Gear → Bag slot decorations** adds card art, skill gem icons, recipe results, assister portraits and NoTrade labels on untradable ichors. Colored borders identify known aether gem tiers and some older ichors, belts and shoulders.

**Gear → Ichor OR search** highlights ichors matching any of the space-separated terms in a submitted inventory search. Multiple terms also match item names, legend prefixes and earring classes. Extra hits appear in the regular bags and overflow slots. Category filters, tab indicators and navigation stay under the game's control.

When Inventory Plus handles slot decoration, RD adds only grade borders. When its ichor search is active, RD leaves searches to Inventory Plus. Duplicates dimmed by item merging stay dim. Both RD options pause in category view and resume automatically in bag view.

### Party buff filter

In v0.20.0 the picker follows the game's party display rules. The **Selected** count may drop after a game update. RD keeps previously selected IDs that the game no longer displays, even when you edit or import other choices. You do not need to import them again. If none of your selections qualify or the list is unavailable, RD leaves the standard display in place. This change has been tested in simulations only.

Open **View → Filter party buffs ›**. The picker opens on **Selected** if any of your choices qualify, or **All** otherwise. Read down the left column first, then the right. Each page holds up to 24 entries. Smaller screens show fewer rows or a single column.

- Hover over a row for the full name and ID. Search by name or ID and press Enter. The search stays active across tabs. Click **×** in the search field to clear it.
- **Seen in party** lists eligible buffs observed on other party members, including buffs hidden by RD and buffs seen while the filter is off. Click the tab again to refresh it. Pausing RD stops recording. The history stays in memory and clears on a character change, logout or add-on reload.
- Click a row to toggle and save it immediately. Unchecked rows in **Selected** stay in place until you search or select a tab again, so a second click restores a choice.

Press Esc or click **×** in the top right to return to **View**. Use the switch on the right to enable the filter. Only other members' regular buffs are filtered. Debuffs and your own buffs stay visible. Turning the filter off, clearing the selection or pausing RD restores the standard display.

To keep your other settings when upgrading, choose **Import settings** under the gear, select the source, then choose **Party buffs only** and **Apply buffs**. The preview shows how many selected buffs are eligible or skipped. An unreadable or empty list leaves your filter unchanged.

On first use, RD offers to import compatible settings for this account or **Start fresh**. Existing RD users keep their settings. To import again, use the gear and **Import settings**. Choose **Original** or **Nexus P** if both are available. Choose **All settings** if prompted. Review the changes across all six tabs and click **Apply all** once, or **Cancel** to keep the current values. RD skips Velnice auto-claim and its request history, hair enchant settings and presets, repeat stat upgrades, RP refill permission, both coin settings, the short-party prompt setting, all Goddess' Grace settings, storage focus, Ragana visibility, both weekly reward switches and the target week. It can import the other 38 switches, the entry zoom level and selected party buffs. Missing or invalid values are skipped. RD keeps its display language, UI size, positions, pause state and individual auto-cast records. A failed save leaves the previous settings active.

RD writes only to its own settings directory. RD supports weekly boss and Velnice reward claims. Automatic offers spend silver. RD can also use the selected Saule coins, 10 RP Ectonite and the materials and currency you approve for stat upgrades. RD never clicks a revive button, uses tickets, equips gear, confirms dialog responses or sends chat messages automatically. Exit the game and remove the RD IPF to uninstall.

### Test coverage

Simulations exercise all 49 options using the Lua from the packaged IPF. They include selected New Nexus Addons v1.3.7 callbacks in both load orders.

- **Checked in game** — Raid record layout, size labels, the party buff picker layout, chat link placement, tab captions, hiding and restoring Ragana without leaving a click target, and the Goddess' Grace settings screen.
- **Partially checked** — Players tried v0.8.0 and v0.10.2. Individual checks of the v0.7.0 and v0.8.0 additions and party buff filtering in combat remain incomplete.
- **Simulations only** — Language switching, weekly boss and Velnice claims, automatic offers during an event, storage focus, the short-party shortcut, coin use, RP refills, repeat stat upgrades and hair enchant presets.

Live Japanese boss and system messages may use different formats. Please include versions and reproduction steps in [reports](https://github.com/rinodrops/TOSAddon/issues).

### Changes from the original

RD covers 48 of the original 56 options. The game provides six, including hair enchant repeats. RD's hair preset helper brings its total to 49. Imports cover 38 switches.

| Original option | Current behavior |
| --- | --- |
| Effect opacity for yourself, others and bosses, channel display and colony respawn timer | Use the game's settings and indicators. RD's channel switcher is optional. |
| Automatic hair enchanting | The game repeats the enchantment. RD saves conditions. Set the attempt count each time. |
| Higher coin shop quantity limit | Certificate shops reject quantities above 9,999 at review. Split large orders manually and check each cost. Auto-use coins is independent. |
| Silence cooldown warnings | The original method drops skill input and can prevent other add-ons from seeing it. RD keeps the game's input handling and warning sounds. |

RD omits the old EP13 reputation shop shortcut, forced changes to shared menus and the HUD, the BGM mute shortcut, token warp countdown, numeric FPS entry, preset listing and enhancement quantities, and special handling for event items, gem insertion and roasting. Raid records and ticket alerts have separate Battle switches. Dormant options remain inactive.
