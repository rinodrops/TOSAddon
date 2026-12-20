# Mini Addons RD

**v0.1.0 試用版** · [English](#english)

Tree of Savior の画面に欲しい情報を選んで表示できます。New Nexus Addons と Nexus Addons P は不要です。設定の保存にはクライアント付属の `json_imc.lua` を使います。

## 導入

1. ゲームを終了します。従来の Mini Addons と Nexus Addons P の IPF があれば `data/` の外に退避します。設定フォルダーは残してください。New Nexus Addons の IPF と設定はそのままで構いません。
2. 手動導入用 ZIP の `data/` と `addons/` をゲームの同名フォルダーに統合します。`source/` は開発用です。IPF だけで導入するときは空の `addons/mini_addons_rd/` も用意します。
3. ログイン後、画面左の **Mini RD** を押します。初回は全項目 OFF です。表示したい行の OFF を押してください。左端の二本線をドラッグするとボタンを移動できます。

## 表示と操作

| スイッチ | 画面の変化 |
| --- | --- |
| デイリークエストの別窓 | 標準クエスト欄の対象デイリーを別窓に表示します。右寄りに出る窓はドラッグで移動できます。進捗が読めないときは「—」を表示します。 |
| PT メンバーのマップと CH | 自分以外のオンラインメンバーの PT 欄にチャンネルと場所を表示します。 |
| レリックの RP ゲージ | レリック装備時に自分の頭上のゲージに RP を追加します。コロニーでは非表示です。補充はしません。 |
| 分離バフの背景を隠す | 標準の分離バフ欄の背景を透明にします。OFF で元に戻します。ほかのスキンに変更されていた場合は維持します。 |

**一括停止**で表示を元に戻し、**再開**で選択した機能だけを再開します。**位置を戻す**でボタンと別窓を初期位置に戻します。「待機」は対象が出ていない状態、「競合回避」は別の表示を優先している状態です。「利用不可」の行は OFF → ON で再試行できます。

## 設定の引き継ぎと復帰

**旧設定を選択** → **単体版** または **Nexus P** を押すと、現在の値と取込後の値が並びます。**4 項目を適用**で確定します。**戻る**で取り消します。元の設定が見つからないときは手動で設定できます。移行対象はこの版の 4 項目だけです。所持品の使用、報酬受領、装備操作、会話選択、チャット送信の処理はありません。

- RD の保存先は `addons/mini_addons_rd/<AID>.json` です。旧設定と他アドオンの設定は変更しません。設定を読めないときは上書きを止めます。ゲーム終了後にファイルを退避し、必要に応じて同名の `.bak` から復元してください。
- 以前の環境に戻すときは、ゲームを終了して `_mini_addons_rd-💧-v0.1.0.ipf` を `data/` の外に移します。元の IPF は利用するクライアントへの対応を確認してから戻してください。

## 確認状況

4 項目とも配布 IPF の Lua を使った模擬試験済みで、ゲーム内の表示・操作は未確認です。日本語版の UI 定義、標準関数、New Nexus Addons v1.3.7 の関連処理を照合しました。実際の配置や表示の重なり、他アドオンとの同時動作には確認が必要です。原版の残り 52 項目はこの試用版には含まれません。

[不具合の報告先](https://github.com/rinodrops/TOSAddon/issues)には、RD とクライアントのバージョン、併用アドオン、対象機能、再現操作、期待した結果と実際の結果をお知らせください。アカウント ID やキャラクター名は伏せてください。

[原作と変更点](../../NOTICE.md#mini-addons-rd) ・ [P 版のライセンス](LICENSE)

## English

Mini Addons RD runs without either Nexus edition. Exit the game, move the original Mini Addons and Nexus Addons P IPFs out of `data/`, and keep their settings. New Nexus Addons can stay installed. Merge the manual ZIP's `data/` and `addons/` directories into the game directory.

Click **Mini RD** to select the daily quest window, party locations, your relic RP gauge and the separated buff background. All four start off. Drag the left edge to move the button. Use **Pause all** to temporarily restore the normal display. **Reset position** brings back both windows.

**Import settings** previews four switches from **Original** or **Nexus P**. Click **Apply 4 options** to copy them or **Back** to cancel. Only the RD settings directory is written. No items, equipment, claims, dialog choices or chat messages are automated. Exit the game and remove the RD IPF to uninstall.

This preview covers four of the original 56 options. All four have simulation coverage. In-game rendering and interoperability still need player feedback. Please include versions and reproduction steps in [reports](https://github.com/rinodrops/TOSAddon/issues).
