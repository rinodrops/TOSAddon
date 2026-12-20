# Mini Addons RD

**v0.3.1 試用版** · [English](#english)

Tree of Savior の画面表示と操作を 4 つのタブから選べます。New Nexus Addons と Nexus Addons P は不要です。設定の保存にはクライアント付属の `json_imc.lua` を使います。

## 導入

1. ゲームを終了します。従来の Mini Addons、Nexus Addons P、以前の RD の IPF があれば `data/` の外に退避します。設定フォルダーは残してください。New Nexus Addons の IPF と設定はそのままで構いません。
2. 手動導入用 ZIP の `data/` と `addons/` をゲームの同名フォルダーに統合します。`source/` は開発用です。IPF だけで導入するときは空の `addons/mini_addons_rd/` も用意します。
3. ログイン後、**Mini RD**（初期位置は画面左） を押します。新規導入時は全項目 OFF です。使いたい行の右にあるスイッチを押してください。左端の二本線をドラッグするとボタンを移動できます。

**Mini !** と表示された場合、旧版または P 版の読み込みを検出して RD を停止しています。ゲームを終了し、重複する IPF を確認してください。

## 表示倍率を試す

**Mini RD** を開き、下段の **表示倍率** で **100%・115%・130%** のいずれかを押します。緑色の角括弧が現在の倍率です。画面を開いたまま何度でも変更できます。倍率はアカウントごとに保存され、初期値は従来と同じ 100% です。

| 表示倍率 | 設定画面の幅 × 高さ | デイリー別窓の幅 × 高さ | 主な文字サイズの指定 |
| --- | --- | --- | --- |
| 100% | 318 × 240 | 258 × 62 | 14 |
| 115% | 366 × 276 | 297 × 71 | 16 |
| 130% | 413 × 312 | 335 × 81 | 18 |

設定画面、Mini RD ボタン、商店ボタン、デイリー別窓の文字やボタンが一緒に拡大します。画面端で拡大した場合は表示位置を内側に調整します。倍率を戻すと、ドラッグして保存した位置に戻ります。カメラのズーム、レイド記録、RP ゲージ、標準の PT 欄、他のアドオンの倍率は変わりません。

**一括停止** 中も倍率を変更できます。旧設定の取り込み中は下段に確認操作が表示されます。倍率を変えるときは取り込みを完了するか **戻る** を押してください。

## 16 項目の動作と制限

| タブ | スイッチ | 動作 |
| --- | --- | --- |
| 表示 | デイリークエストの別窓 | 標準クエスト欄にある対象デイリーを別窓に表示します。ドラッグで移動できます。進捗を読めないときは「—」を表示します。 |
| 表示 | PT メンバーのマップと CH | 自分以外のオンラインメンバーの PT 欄にチャンネルと場所を表示します。 |
| 表示 | レリックの RP ゲージ | 自キャラのゲージの下に RP を中央揃えで表示します。名前、称号、ギルド表示や MiniGaugeText の SP 数値と重なる場合は下の空きに移します。空きがない間やコロニーでは非表示です。補充はしません。 |
| 表示 | 分離バフの背景を隠す | 標準の背景を透明にします。別のスキンに変更された場合はそちらを維持します。 |
| 画面 | 入場時ズーム | マップに入った後に一度適用します。初期値は 336、− と ＋ で 10 ずつ変更できます。手動ズームは次の入場まで維持できます。 |
| 画面 | 左上にキャラクター名 | 標準のチーム名をキャラクター名に置き換えます。 |
| 画面 | クエスト欄を隠す | 標準クエスト欄を隠します。デイリー別窓は独立して切り替えられます。 |
| 画面 | PT 欄の幅を調整 | 表示中のバフ・デバフ欄を残して右側の余白を縮めます。高さは標準のままです。 |
| ボタン | インスタンスの小ボタン非表示 | インスタンス内で既存の小ボタンを隠します。対象は旧配置を含め最大 8 個です。右下の新メニューは残します。 |
| ボタン | 街で商店ボタンを表示 | 設定を閉じると Mini RD の下にマーケットと商店 2 種のボタンが出ます。押したときだけ標準の処理を呼びます。× で次の入場まで隠せます。 |
| ボタン | クポルポーション欄を隠す | 表示を隠します。位置の記憶には未対応です。 |
| ボタン | ペットメニューを隠す | コンパニオン用のリングメニューを閉じます。 |
| 戦闘 | 追加報酬券のお知らせ | 原版の対象 6 レイド・12 種類の券に限定し、所持時に画面内で一度通知します。券は使いません。 |
| 戦闘 | レイド記録をコンパクトに | 従来版の半透明の背景で、クリアタイムの下に個人記録を表示します。フレンド記録がある場合は下に広がります。ドラッグした位置を記憶します。 |
| 戦闘 | 復活窓を移動・カーソル合わせ | 窓をドラッグ可能にします。コンテンツ復活窓ではマウス操作時に先頭ボタンへ一度カーソルを移動します。クリックはしません。 |
| 戦闘 | キャラ別オートキャスト | ゲームのオートキャスト設定をキャラクターごとに記録し、次の入場時に復元します。初回は現在値を使います。全キャラクターで同じ設定を使う場合は、この項目を OFF にできます。 |

各行のスイッチはクリックで切り替えます。つまみが左なら **OFF**、右なら **ON** です。オレンジ色の **ON** にカーソルを合わせると、待機の理由や競合・停止の状態を確認できます。たとえばレイド記録の窓が閉じているときは、開くと適用される旨が表示されます。待機中もクリックすると OFF になります。

**一括停止**で各機能の処理を止め、**再開**で選択した機能だけを再開します。移動済みのカーソルやカメラ、閉じたペットメニューは元に戻りません。**位置を戻す**は RD ボタン、デイリー別窓、レイド記録を初期位置に戻します。「利用不可」の行は OFF → ON で再試行できます。

## 設定の引き継ぎと復帰

移行したいタブで **旧設定を選択** → **単体版** または **Nexus P** を押すと、現在の値と取込後の値が並びます。**4 項目を適用**でそのタブだけを確定します。**戻る**で取り消します。必要なタブごとに繰り返してください。旧設定がなくても手動で設定できます。RD v0.1.0 の 4 項目および v0.2.x の設定は自動で引き継ぎます。

- RD の保存先は `addons/mini_addons_rd/<AID>.json` です。旧設定と他アドオンの設定は変更しません。設定を読めないときは上書きを止めます。ゲーム終了後にファイルを退避し、必要に応じて同名の `.bak` から復元してください。
- 以前の環境に戻すときは、ゲームを終了して `_mini_addons_rd-💧-v0.3.1.ipf` を `data/` の外に移します。元の IPF は利用するクライアントへの対応を確認してから戻してください。

## 確認状況

原版 56 項目のうち、上の **16 項目は配布 IPF から読み戻した Lua で模擬試験済み**です。v0.2.0 の実機で判明したレイド記録の重なりと RP ゲージの右寄りを修正しました。v0.3.0 でレイド記録の表示が改善したことを実機で確認しました。v0.3.1 では行間とスイッチの幅を詰め、RP と名前の重なりを避ける処理を追加しました。3 段階の倍率で操作範囲と設定の復元を模擬試験しました。新しいスイッチと RP の位置は実機未確認です。日本語版の UI 定義・標準関数を照合し、New Nexus Addons v1.3.7 の Indun Panel と Separate Buff Custom の関連関数を前後両方の順で読み込んで試験しました。実際の配置や表示の重なり、他アドオンとの同時動作は確認が必要です。

別の 5 項目には標準 UI で使える機能があります。自分・他キャラクター・ボスのエフェクト濃度の個別保存、CH 名と混雑度の表示、コロニーの復活タイマーです。標準 Lua で模擬確認し、RD には重ねて実装していません。残る 35 項目は未収録です。この版には、所持品の自動使用、報酬受領、装備操作、会話選択、チャット送信の処理はありません。

[不具合の報告先](https://github.com/rinodrops/TOSAddon/issues)には、RD とクライアントのバージョン、併用アドオン、対象機能、再現操作、期待した結果と実際の結果をお知らせください。アカウント ID やキャラクター名は伏せてください。

[原作と変更点](../../NOTICE.md#mini-addons-rd) ・ [P 版のライセンス](LICENSE)

## English

Mini Addons RD v0.3.1 runs without either Nexus edition. Exit the game, move any original Mini Addons, Nexus Addons P and older RD IPFs out of `data/` and keep their settings. New Nexus Addons can stay installed. Merge the manual ZIP's `data/` and `addons/` directories into the game directory. **Mini !** means RD detected the original or P and stopped.

Click **Mini RD** and select **100%, 115% or 130%** under **UI size** at the bottom. Green brackets mark the current size. Changes apply immediately and are saved per account. The default is 100%. This scales the panel, launcher, shop buttons and daily quest window. Camera zoom, raid records, the RP gauge, party rows and other add-ons retain their own sizes. You can change the size while paused. Finish or cancel an import to see the size buttons again.

Click the switch next to an option to toggle it. The knob moves left for OFF and right for ON. All 16 start off on a fresh install. Drag the left edge to move the button. **Pause all** stops updates. **Reset position** resets the RD button, daily quest window and raid record. Hover over an amber **ON** switch to see why a feature is waiting or suspended. Clicking it turns the option off.

| Tab | Options |
| --- | --- |
| Display | Daily quest window, party locations, relic RP centered below the gauges with clearance for names and MiniGaugeText, transparent background for separated buffs. |
| HUD | Zoom once on map entry, character name, hide quest list, trim party panel width. |
| Buttons | Hide up to eight instance buttons, show three shop shortcuts below the collapsed RD button in town, hide Kupole potions or the companion menu. |
| Battle | Local ticket alert for six raids, translucent raid records with saved positioning and space for friends, movable revive window with one-time cursor positioning in mouse mode, per-character auto-cast preference. |

**Import settings** previews the current tab from **Original** or **Nexus P**. Choose **Apply 4 options** or **Back**. Repeat for other tabs. RD only writes to its own settings directory. It never clicks a revive button, uses tickets or items, equips gear, collects rewards, chooses dialog responses or sends chat. Exit the game and remove the RD IPF to uninstall.

These 16 options have simulation coverage, including selected New Nexus Addons v1.3.7 callbacks in both load orders. The revised raid record was confirmed in game in v0.3.0. The compact switches and RP placement in v0.3.1 have simulation coverage only. The Japanese client provides alternatives for five more options, covering three effect opacity settings, channel information and the colony respawn timer. The other 35 original options are absent from this preview. Please include versions and reproduction steps in [reports](https://github.com/rinodrops/TOSAddon/issues).
