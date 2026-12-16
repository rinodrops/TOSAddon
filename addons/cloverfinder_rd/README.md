# CloverFinder RD 💧

日本語 · [English](#english)

近くに特別なバフを持つ敵が現れると、頭上にマークを表示し、効果音を鳴らします。Toukibi さんの [Clover Finder v2.0.1](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/Do-It-Yourself/With_ipf/CloverFinder) をもとにした非公式の派生版です。

| 対象 | マーク |
| --- | --- |
| 金色・銀色 | 宝石箱。背景の色で区別します |
| 青色 | 経験値 |
| 赤色 | 仲間の呼び出し |
| エリート | フィールドボス |
| チャレンジモード | ダンジョン入口 |

## 導入と移行

1. ゲームを終了してください。旧版を使っていた場合は `addons/cloverfinder/` をバックアップし、`_cloverfinder-⛄-*.ipf` を `data/` の外に退避します。**旧版とは併用できません。**
2. 旧版の `addons/cloverfinder/setting.json` を元の場所に残します。RD 版の設定がないときにだけ、有効状態、言語、パーティー通知の設定を引き継ぎます。旧設定は書き換えません。
3. 配布用 ZIP を使う場合は、`data/` と `addons/` をゲームの同名フォルダーに統合します。`source/` はソース一式です。ゲームへのコピーは不要です。
4. Addon Manager が導入する `acutil.lua` と `json.lua` が `release/lua/` に必要です。起動後、チャット欄で `/clover test` を実行します。自分の頭上に4秒間マークが現れ、効果音が鳴ります。テストでパーティーへの発言は行いません。

新規導入時は検出が有効で、パーティー通知は無効です。**旧設定でパーティー通知が有効だった場合は引き継がれます。** 設定の保存先は `addons/cloverfinder_rd/setting.json` です。

## コマンド

| 入力 | 動作 |
| --- | --- |
| `/clover on` ・ `/clover off` | 検出を開始・停止します。停止時にマークを消します |
| `/clover party on` ・ `/clover party off` | 検出をパーティーチャットに通知するか切り替えます |
| `/clover jp` ・ `/clover ja` ・ `/clover en` | 通知を日本語・英語に切り替えます |
| `/clover test` | 自分のキャラクターで表示と音を確認します |
| `/clover status` | 検出状態、走査回数、周囲の敵の数、検出数、エラー数を表示します |
| `/clover reset` | 初期設定に戻します。パーティー通知も無効になります |
| `/clover ?` | コマンド一覧を表示します |

敵が現れた直後は0.25秒ごとに確認し、判定できなかった敵もその後2秒ごとに再確認します。範囲外に出た敵が戻ると、再び通知することがあります。問題の報告には、マップ名と `/clover status` の結果を添えて[ご連絡ください](../../README.md#連絡先)。

---

## English

CloverFinder RD marks nearby enemies with special buffs and plays a sound. This unofficial fork of [Clover Finder v2.0.1 by Toukibi](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/Do-It-Yourself/With_ipf/CloverFinder) detects gold, silver, blue, red, elite and challenge targets. Gold and silver share a jewel box icon with different backgrounds.

### Installation and migration

1. Close the game. Back up `addons/cloverfinder/` and move the old `_cloverfinder-⛄-*.ipf` out of `data/` if installed. **Do not run both versions together.**
2. Leave `addons/cloverfinder/setting.json` in place. RD imports the enabled state, language and party chat preference only when its own settings file is missing. The original file stays unchanged.
3. For manual installation, merge the ZIP’s `data/` and `addons/` folders into the matching game folders. Keep `source/` outside the game directory.
4. This addon requires `acutil.lua` and `json.lua` in `release/lua/`. Addon Manager supplies both files. Start the game and enter `/clover test` in chat to see a four-second marker above your character and hear the sound. The preview sends no party message.

A fresh installation enables detection and disables party chat. **An imported setting can enable party chat.** RD saves settings in `addons/cloverfinder_rd/setting.json`.

### Commands

| Command | Action |
| --- | --- |
| `/clover on` or `/clover off` | Start or stop detection. Stopping clears the markers. |
| `/clover party on` or `/clover party off` | Enable or disable party chat notifications. |
| `/clover jp`, `/clover ja` or `/clover en` | Switch notifications between Japanese and English. |
| `/clover test` | Preview the marker and sound on your character. |
| `/clover status` | Show the current state, scan count, nearby enemy count, detections and errors. |
| `/clover reset` | Restore defaults, including turning off party chat. |
| `/clover ?` | Show the available commands. |

New enemies are checked every 0.25 seconds, then every two seconds if detection is delayed. Enemies that leave the area and return may trigger another alert. Please include the map name and the output of `/clover status` when [reporting a problem](../../README.md#contact).

## License

Clover Finder v2.0.1 by Toukibi. Modified by rinodrops on 2026-12-16 to handle delayed buffs, disappearing actors, settings migration and marker cleanup. CloverFinder RD is distributed under the [GNU General Public License v3](LICENSE), without warranty. The manual ZIP includes source and build tools. From its `source/` directory, run `node tools/build.cjs cloverfinder_rd` with Node.js 22.2 or later.
