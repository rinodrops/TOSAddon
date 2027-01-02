# Tree of Savior Addons 💧

日本語 · [English](#english) · [配布ファイル / Releases](https://github.com/rinodrops/TOSAddon/releases)

艶姫（rinodrops）が開発・保守する Tree of Savior の非公式アドオンです。日本語環境で動作確認を行っています。英語・韓国語環境での動作報告も歓迎します。

## アドオン一覧

アドオン名から詳しい使い方と設定方法を確認できます。

| アドオン | 主な機能 | 必要なもの | 手動導入用 ZIP |
| --- | --- | --- | --- |
| [Event Monitor](addons/eventmonitor/README.md) · [English](addons/eventmonitor/README.en.md) · [한국어](addons/eventmonitor/README.ko.md) | `/event` の進捗を小窓に表示。日本語・英語・韓国語で自動更新 | 単独で動作。完全に非表示にするには `acutil.lua` | `eventmonitor-v1.1.0-manual.zip` |
| [ObjectFinder](addons/cloverfinder_rd/README.md) | 特殊モンスターの接近通知、地図表示と名前検索（旧 CloverFinder RD） | `acutil.lua`、`json.lua` | `cloverfinder_rd-v2.1.0-manual.zip` |
| [RD Mini Addons](addons/mini_addons_rd/README.md) · [English](addons/mini_addons_rd/README.en.md) · [한국어](addons/mini_addons_rd/README.ko.md) | キャラクターゲージ、PT バフの絞り込み、所持品の表示、報酬受領など 50 項目 | 単独で動作。Addons とコマンドに `acutil.lua` | `mini_addons_rd-v1.3.0-manual.zip` |
| [RD Popup Quest Warp](addons/popupquestwarp_rd/README.md) | クエストの行き先、街の帰還石・スクロール、お気に入りを一覧表示 | コマンドのみ `acutil.lua` | `popupquestwarp_rd-v1.0.2-manual.zip` |
| [SkipSwitch](addons/skipswitch/README.md) | NPC の会話送りとカードブックの確認省略を個別に切り替え | なし | `skipswitch-v1.2.1-manual.zip` |
| [RD tpJoyExt](addons/tpjoyext_rd/README.md) | ゲームパッド用の40枠を上下2段に表示 | `tpUtil`（別途導入） | `tpjoyext_rd-v1.1.2-manual.zip` |
| [VakarineSwitch](addons/vakarineswitch/README.md) | 復讐用の全身着脱、アニマスの付け替え、HPポーションの継続回復解除 | Vakarine Equip を無効化 | `vakarineswitch-v1.0.23-manual.zip` |

インストール後の IPF ファイル名には **💧** が入ります。原作を引き継いだ派生版は名前の末尾に **RD** が付きます。

## インストール

**RD 版をお使いの方へ**　Mini Addons、tpJoyExt、Popup Quest Warp の RD 版は名前の先頭に RD が付きます。導入済みの RD 版は通常どおり更新できます。入れ直しは不要です。

ゲームを終了し、旧版をお使いの場合は各アドオンの説明書や[リリースノート](#リリースノート)で移行手順を確認してください。導入方法は2通りです。

- **Addon Manager**　表のアドオン名で検索し、使いたいものをインストールします。
- **手動導入**　[Releases](https://github.com/rinodrops/TOSAddon/releases) で公開済みのバージョンを確認し、該当する `-manual.zip` を展開します。中の `data/` と `addons/` をゲームの同名フォルダーに統合します。`source/` がある場合、ゲームにコピーする必要はありません。

**tpUtil は自動でインストールされません。** RD tpJoyExt の導入前に、Addon Manager で `tpUtil` を検索して別途インストールしてください。手動導入の場合も必要です。導入済みの場合はそのまま使えます。

ObjectFinder には、Addon Manager が導入する `release/lua/acutil.lua` と `release/lua/json.lua` が必要です。

## リリースノート

### Event Monitor

**v1.1.0**　日本・グローバル・韓国の各サービスで、日本語・英語・韓国語のどの組み合わせでも初回から自動取得します。開催中は 5 分ごとに更新し、開催なしの通知を認識すると次の確認まで 24 時間空けます。手入力の `/event` と `/이벤트` は中央にも通知が出ます。[使い方と再表示の方法](addons/eventmonitor/README.md)

**v1.0.0**　`/event` の結果を移動・幅調整できる小窓に残します。EM タブで収納すると自動更新が止まり、展開すると再取得します。

### ObjectFinder

**v2.1.0**　「検出対象」「特殊モンスター」の色見本をクリックして、13種類のマーカーの色を個別に設定できます。60色から選ぶかカラーコードを入力し、ミニマップ上で変更前と変更後を比較できます。[色の変え方](addons/cloverfinder_rd/README.md#マーカーの色を変える)

**v2.0.1**　設定と共通設定の見出しを透明にし、左端に移動用の二本線を追加しました。

**v2.0.0**　CloverFinder RD から改称しました。特殊モンスターの接近通知に加え、ミニマップとエリアマップで対象を探せます。右下の **Addons → ObjectFinder** または `/finder` で設定を開きます。通常モンスターは「検出対象」で地図表示を ON にすると、`/finder ポポ` で「ポポリオン」などを強調できます。

Addon Manager では CloverFinder RD をそのまま更新してください。設定と `/clover` は引き続き使えます。旧 Clover Finder・Object Detector との併用は避けてください。[導入と移行](addons/cloverfinder_rd/README.md#導入と移行)

**v1.0.0（CloverFinder RD）**　金・銀・青・赤・エリート・チャレンジの6種類を検出します。出現直後にバフが反映されない敵は再確認し、敵が消えたらマークも消します。

- **旧版からの移行**　設定をバックアップし、旧 Clover Finder の IPF を `data/` の外に退避します。`addons/cloverfinder/setting.json` を残すと、ObjectFinder の設定がないときに旧設定を引き継ぎます。パーティー通知は新規導入時には OFF、旧版で有効にしていた場合は ON のままです。
- **動作確認**　`/clover test` で自分の頭上に4秒間マークが出て、効果音が鳴ります。テストではパーティーチャットに送信しません。

Toukibi さんの Clover Finder v2.0.1 をもとにしています。[コマンド一覧](addons/cloverfinder_rd/README.md#コマンド) ・ [原作とライセンス](NOTICE.md#objectfinder)

### RD Mini Addons

**v1.3.0**　「ボタン → ボス入場」で「お気に入り」に週間ボスレイドとボス協同戦の入場ボタンを追加できます。初期設定は OFF です。

**v1.2.2**　「表示 → キャラクターゲージ」で HP 割合の文字サイズを 13～36 に調整できます。スライダーを動かすとゲーム画面の数字が変わります。

**v1.2.1**　シールドが HP の割合に重なると、数字が左へ移動します。シールドが消えると元の位置に戻ります。

**v1.2.0**　「表示 → キャラクターゲージ」で、自分と他の人の HP 割合を別々に表示できます。割合の上には状態名も表示できます。復讐の基準を 44%（初期値）と 34% から選ぶと、点もその位置に移ります。

**v1.1.4**　Nexus Addons P v2.33.2 のクポルポーション欄、PT 欄の幅、分離バフの背景を個別に OFF にすると、その項目を RD で設定できます。

**v1.1.3**　待機中のスイッチには ON の位置に「P待機」などを表示します。カーソルを合わせると理由が分かります。

**v1.1.2**　Nexus Addons P と併用できます。P 版と競合する項目は設定を保って待機します。[併用時の制限](addons/mini_addons_rd/README.md#nexus-p)

**v1.1.1**　RD Mini Addons に改称しました。チャンネル、PT バフ、ヘアアクセのプリセット、週次ビルドの各窓も、設定窓と同じくタイトル行の背景を透明にしました。

**v1.1.0**　右下の **Addons → Mini Addons RD** または `/minird` で設定を開きます。街の商店アイコンは右上に縦に並び、位置と大きさを個別に設定できます。Addons を使えない場合は従来の **Mini RD** ボタンが表示されます。

**v1.0.1**　インベントリやキャラクター情報を開いたときに、Mini RD ボタンと設定パネルが手前に残る問題を修正しました。

**v1.0.0**　norisan さんの Mini Addons を現行 UI に対応させました。自分と他のプレイヤーの HP 表示を別々に設定でき、PT バフは一覧から選べます。単独でも New Nexus Addons と一緒でも使えます。歯車から日本語・英語・韓国語を選べます。

- **旧版からの移行**　旧単体版 Mini Addons の IPF を外し、設定フォルダーを残してください。初回に移行元を選んで変更点を確認できます。新規で始めると全機能が OFF です。
- **自動操作**　自動奉納、コイン使用、入場前の RP 補充、報酬の自動受領は RD で個別に有効にします。[使い方と消費条件](addons/mini_addons_rd/README.md) ・ [実機での確認範囲](addons/mini_addons_rd/README.md#testing-and-support) ・ [原作とライセンス](NOTICE.md#rd-mini-addons)

### RD Popup Quest Warp

**v1.0.2**　RD Popup Quest Warp に改称しました。右クリックメニューの名前も同じになり、お気に入りや表示設定は引き継がれます。

**v1.0.1**　ワープ一覧をゲーム標準の半透明メニューに合わせました。街の見出しやクエストにカーソルを合わせると、その行が淡い金色になります。

**v1.0.0**　Toukibi さんの Popup Quest Warp v1.0.1 を移植しました。一部のメインクエストの開始地点を一覧に加え、スクロールの残数を合算して更新します。旧 IPF を外し、初回起動まで旧設定フォルダーを残してください。[設定の引き継ぎと操作](addons/popupquestwarp_rd/README.md)

### SkipSwitch

**v1.2.1**　インベントリやキャラクター情報の手前に SS とサイズ選択が残る問題を修正しました。

**v1.2.0**　NPC と BOOK がスライドスイッチになりました。歯車か SS の右クリックで「小・標準・大」を選べます。

**v1.1.0**　NPC と BOOK の ON/OFF、パネルの位置と開閉状態を全キャラクター共通で自動保存します。初回は両方 OFF です。**BOOK を ON にすると、再起動後もカードブック使用時の確認を省略します。** [設定の保存とリセット](addons/skipswitch/README.md#設定の保存とリセット)

**v1.0.0**　画面左の **SS** を押して、2つのスイッチを開きます。折りたたんでも、タブの **N** と **B** で有効な機能が分かります。

- **NPC**　文字を高速表示し、通常の台詞を自動で送ります。選択肢や OK が出たら止まるので、選択と決定は自分で行います。会話中でも切り替えられます。
- **BOOK**　**ON の間にカードブックを使うと、確認なしで消費されます。** スイッチの切り替えだけで消費されることはありません。

旧 FastRead の IPF は `data/` の外に退避してください。カードブックの確認を表示するには、BOOK と New Nexus Addons の **No Check** を両方 OFF にします。

カードブックの機能は menimani さんの [FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) に着想を得ました。SkipSwitch は rinodrops の独自実装です。[操作と併用時の注意](addons/skipswitch/README.md)

### RD tpJoyExt

**v1.1.2**　RD tpJoyExt に改称しました。登録窓の見出しを透明にし、左端の二本線が移動の目印になりました。

**v1.1.1**　空き枠を右クリックして、ポーズや F8 のチャットマクロを登録できます。登録はキャラクター別に保存し、マップ移動後に復元します。特性の ON/OFF が確定すると、アイコンの明暗もすぐに切り替わります。

**v1.0.0**　初回公開。ゲームパッドのクイックスロットを上下2段に並べ、合計40枠を同時に使えます。肩ボタンの組み合わせで枠を選びます。L2＋R2 は上段中央です。

| 画面上の位置 | 左端 | 左から2番目 | 中央 | 右から2番目 | 右端 |
| --- | --- | --- | --- | --- | --- |
| 上段 | L1＋L2 | L2＋R1 | L2＋R2 | L1＋R2 | R1＋R2 |
| 下段 | L1 | L2 | L1＋R1 | R2 | R1 |

[RD 版を更新する](addons/tpjoyext_rd/README.md#rd-版の更新)際は tpUtil と設定フォルダーを残してください。旧 tpJoyExt と hotkeyabilityforjoy は無効にします。**本文のあるマクロは実行時に発言します。**

原作は TP＠黒猫亭さんの [tpJoyExt v0.2.5](https://github.com/kuronekotei/ToSAddon/tree/9b8abc939df81cd533926727d7a2ac408087559d/tpJoyExt) です。[設定の引き継ぎ](addons/tpjoyext_rd/README.md#旧版からの移行) ・ [変更履歴](addons/tpjoyext_rd/CHANGELOG.md) ・ [原作と参考資料](NOTICE.md)

### VakarineSwitch

**v1.0.23**　設定窓のタイトル行を透明にしました。常駐バーの表示と操作は変わりません。

**v1.0.22**　診断ログとエラーログの初期設定を OFF にしました。旧版からの更新後も、歯車の「診断ログ（全キャラ共通）」を ON にした場合だけ記録します。既存ログと装備の復元記録は残ります。

**v1.0.21**　初回公開。復讐向けの全身着脱、アニマスの付け替え、HP ポーションの継続回復解除を個別に操作できます。初期設定では、戦闘中に鎧を2回押すと、戦闘が終わってから着脱します。手動着脱中は紫色、戦闘解除待ちは水色の枠で示します。待ち時間を推定できるときは残り秒数も表示します。

併用前に New Nexus Addons の Vakarine Equip 本体と Auto Keeper の重複機能を無効にし、旧 Vakarine Helper を外してください。[導入と試用版からの移行](addons/vakarineswitch/README.md#導入) ・ [中断と復元](addons/vakarineswitch/README.md#中断と復元)

## 連絡先

- ゲーム内チーム名　**艶姫**（[rinodrops](https://github.com/rinodrops)）
- Discord　**Rino/艶姫**（ID `rinodrops`）

不具合のご連絡には、アドオン名、バージョン、発生したときの操作を添えていただけると助かります。

## リポジトリの構成

[addons/](addons/) 内の各フォルダー名は [addons.json](addons.json) の `file` と同じです。各フォルダーの README に使い方、`src/` に Lua と XML、`tests/` にテストを収録しています。[tools/](tools/) の共通ツールで作成した IPF と ZIP は `_dist/` に出力されます。[ビルド・テスト・アドオン追加の手順](docs/development.md)

---

## English

I’m 艶姫 (rinodrops). I develop and maintain these unofficial addons for Tree of Savior. I test them with the game’s display language set to Japanese. Feedback from players using English or Korean is welcome.

### Addons

Select an addon name to open its English guide.

| Addon | What it does | Requires | Manual ZIP |
| --- | --- | --- | --- |
| [Event Monitor](addons/eventmonitor/README.en.md) · [日本語](addons/eventmonitor/README.md) · [한국어](addons/eventmonitor/README.ko.md) | Keeps `/event` progress on screen. Auto-refresh in Japanese, English, and Korean | Standalone. `acutil.lua` to hide it completely | `eventmonitor-v1.1.0-manual.zip` |
| [ObjectFinder](addons/cloverfinder_rd/README.md#english) | Nearby special monster alerts, map markers and name search (formerly CloverFinder RD) | `acutil.lua` and `json.lua` | `cloverfinder_rd-v2.1.0-manual.zip` |
| [RD Mini Addons](addons/mini_addons_rd/README.en.md) · [日本語](addons/mini_addons_rd/README.md) · [한국어](addons/mini_addons_rd/README.ko.md) | 50 options including character gauges, party buff filters, bag decorations and reward claims | Standalone. `acutil.lua` for Addons and the command | `mini_addons_rd-v1.3.0-manual.zip` |
| [RD Popup Quest Warp](addons/popupquestwarp_rd/README.md#english) | Lists quest destinations, town stones, scrolls and favorite maps | `acutil.lua` for commands only | `popupquestwarp_rd-v1.0.2-manual.zip` |
| [SkipSwitch](addons/skipswitch/README.md#english) | Toggles NPC dialogue advancement and card book prompts independently | None | `skipswitch-v1.2.1-manual.zip` |
| [RD tpJoyExt](addons/tpjoyext_rd/README.md#english) | Displays 40 gamepad quickslots in two rows | `tpUtil` (install separately) | `tpjoyext_rd-v1.1.2-manual.zip` |
| [VakarineSwitch](addons/vakarineswitch/README.md#english) | Re-equips gear, refreshes Animus and cancels HP potion regeneration for Revenge builds | Disable Vakarine Equip | `vakarineswitch-v1.0.23-manual.zip` |

Every installed IPF filename includes **💧**. The **RD** suffix identifies forks.

### Installation

**Already using an RD edition?** Mini Addons, tpJoyExt and Popup Quest Warp now have RD at the start of their names. Update your existing RD installation as usual. Your settings carry over.

Close the game first. If you use an older addon, check its guide or the [release notes](#release-notes) for migration instructions. Choose one installation method.

- **Addon Manager** — Search for the addon by its name in the table and install it.
- **Manual installation** — Check [Releases](https://github.com/rinodrops/TOSAddon/releases) for published versions. Download the matching `-manual.zip`, extract it and merge the `data/` and `addons/` folders into the matching folders in your game directory. Leave any `source/` folder outside the game directory.

**[tpUtil](https://github.com/kuronekotei/ToSAddon/tree/master/tpUtil) is not installed automatically.** Before installing RD tpJoyExt, even from the manual ZIP, search for `tpUtil` in Addon Manager and install it separately. Skip this step if you already have tpUtil.

ObjectFinder requires `release/lua/acutil.lua` and `release/lua/json.lua`. Addon Manager supplies both files.

### Release notes

#### Event Monitor

**v1.1.0** — Automatic checks start at first login in English, Korean, and Japanese on the global, Korean, and Japanese services. Event Monitor checks every five minutes during an event and waits 24 hours after a recognized no-event message. Manual `/event` and `/이벤트` commands keep the center notification. [Controls and how to reopen the window](addons/eventmonitor/README.en.md)

**v1.0.0** — Keep `/event` progress in a movable window with adjustable width. Click the EM tab to dock the window and pause automatic checks. Click again to reopen it and refresh.

#### ObjectFinder

**v2.1.0** — Click a swatch in Objects or Special monsters to customize any of the 13 marker colors. Choose a preset or enter a hex code and compare the colors side by side on the minimap. [Change marker colors](addons/cloverfinder_rd/README.md#change-marker-colors)

**v2.0.1** — The settings window now has a transparent header with a drag handle on the left.

**v2.0.0** — CloverFinder RD is now ObjectFinder. Receive nearby alerts for special monsters and search both maps by name. Open **Addons → ObjectFinder** or type `/finder`. Enable **Monsters** under **Objects**, then type `/finder Kepa` to highlight matching monsters.

Update the existing CloverFinder RD entry in Addon Manager. Your settings and `/clover` commands still work. Avoid running the original Clover Finder or Object Detector alongside ObjectFinder. [Installation and migration](addons/cloverfinder_rd/README.md#installation-and-migration)

**v1.0.0 (CloverFinder RD)** — Detects gold, silver, blue, red, elite and challenge targets. It checks again if a buff appears late and removes the marker when the enemy disappears.

- **Migration** — Back up your settings and move the original Clover Finder IPF out of `data/`. Keep `addons/cloverfinder/setting.json` in place for the first launch. Party notifications start OFF on a fresh install. If you enabled them in the original addon, the imported settings keep them ON.
- **Preview** — Enter `/clover test` to see a four-second marker above your character and hear the sound. This sends no party message.

Based on Clover Finder v2.0.1 by Toukibi. [Commands](addons/cloverfinder_rd/README.md#commands) · [Credits and license](addons/cloverfinder_rd/README.md#license)

#### RD Mini Addons

**v1.3.0** — Add Weekly Boss Raid and Joint Strike Raid buttons to Favorites under Tools → Boss entry. They are off by default.

**v1.2.2** — Adjust the HP percentage font size from 13 to 36 in View → Character gauges. Drag the slider to preview the size in game.

**v1.2.1** — HP percentages move to the left when a shield would cover them and return when the shield clears.

**v1.2.0** — In View → Character gauges, enable HP percentages separately for yourself and other players. Optionally show Perfect or Revenge above the percentage. The Revenge marker follows your chosen cutoff of 44% (default) or 34%.

**v1.1.4** — With Nexus Addons P v2.33.2, turn off individual options in P to let RD handle the Kupole potion panel, party list width or split buff background.

**v1.1.3** — Switches show “P wait” and other short labels in place of ON. Hover for the reason.

**v1.1.2** — RD keeps your preferences and shows why individual features are waiting when Nexus Addons P is active. [Compatibility notes](addons/mini_addons_rd/README.en.md#nexus-p)

**v1.1.1** — Renamed to RD Mini Addons. The channel, party buff, hair accessory preset and weekly build windows now have transparent headers like the settings window.

**v1.1.0** — Open settings from **Addons → Mini Addons RD** at the bottom right or type `/minird`. Move and resize the column of town shop icons at the top right. The **Mini RD** button remains available if the Addons menu is unavailable.

**v1.0.1** — Fixed the Mini RD button and settings panel appearing over the inventory and character window.

**v1.0.0** — This release adapts norisan’s Mini Addons to the current UI. Customize your own HP display separately from other players’ gauges and choose which party buffs to show. RD works on its own or with New Nexus Addons. Use the gear menu to choose Japanese, English or Korean.

- **Migration** — Remove the original standalone Mini Addons IPF. Keep their settings folders. On first launch, choose a source and review the changes or start fresh with all features off.
- **Automatic actions** — Enable offers, coin use, RP refills and reward claims individually in RD. [Guide and costs](addons/mini_addons_rd/README.en.md) · [In-game testing](addons/mini_addons_rd/README.en.md#testing-and-support) · [Credits and license](NOTICE.md#rd-mini-addons)

#### RD Popup Quest Warp for quest and town travel

**v1.0.2** — Renamed to RD Popup Quest Warp in the catalog and context menu. Your favorites and display settings carry over.

**v1.0.1** — The warp list uses the game's translucent menu background. Hover over a town or quest to highlight its row in pale gold.

**v1.0.0** — This port of Toukibi’s Popup Quest Warp v1.0.1 adds eligible main quest starts and updates scroll totals across stacks. Remove the old IPF and keep its settings folder until the first launch. [Migration and controls](addons/popupquestwarp_rd/README.md#english)

#### SkipSwitch for NPC dialogue and card books

**v1.2.1** — Fixed the bar and size selector appearing over the inventory and character window.

**v1.2.0** — NPC and BOOK now use slide switches. Click the gear or right-click SS to choose Small, Standard or Large.

**v1.1.0** — SkipSwitch remembers both switches, the panel position and whether the panel is open. All characters using the same game installation share these settings. Both switches default to OFF. **If you turn BOOK on, it keeps skipping the card book prompt after a restart.** [Saving and resetting settings](addons/skipswitch/README.md#saving-and-resetting-settings)

**v1.0.0** — Click **SS** on the left to open the two switches. When the panel is collapsed, **N** and **B** show which switches are active.

- **NPC** — Reveals text quickly and advances ordinary dialogue automatically. It stops at choices and OK prompts for you to decide. You can toggle it during a conversation.
- **BOOK** — **Using a card book while this is ON consumes it without confirmation.** Toggling the switch alone never uses an item.

Move the original FastRead IPF out of `data/`. To see the card book prompt, turn off both BOOK and **No Check** in New Nexus Addons.

I built SkipSwitch independently. The card book feature takes inspiration from [FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) by menimani. [Controls and compatibility](addons/skipswitch/README.md#english)

#### RD tpJoyExt for gamepads

**v1.1.2** — Renamed to RD tpJoyExt. The shortcut editor now has a transparent header with a drag handle on the left.

**v1.1.1** — Right-click an empty slot to assign a pose or an F8 chat macro. Shortcuts persist per character across map changes. Ability icons brighten or dim as soon as the game confirms a toggle.

**v1.0.0** — The first release displays all 40 quickslots in two rows. Hold the shoulder buttons shown below and press a face button to use a slot. L2+R2 selects the middle group in the top row.

| Row | Far left | Left | Center | Right | Far right |
| --- | --- | --- | --- | --- | --- |
| Top | L1+L2 | L2+R1 | L2+R2 | L1+R2 | R1+R2 |
| Bottom | L1 | L2 | L1+R1 | R2 | R1 |

When [updating RD](addons/tpjoyext_rd/README.md#updating-rd), keep tpUtil and your settings folder. Disable the original tpJoyExt and hotkeyabilityforjoy. **A macro with text sends a message when used.**

Based on [tpJoyExt v0.2.5](https://github.com/kuronekotei/ToSAddon/tree/9b8abc939df81cd533926727d7a2ac408087559d/tpJoyExt) by TP＠黒猫亭. [Settings migration](addons/tpjoyext_rd/README.md#switching-from-tpjoyext) · [Changelog (Japanese)](addons/tpjoyext_rd/CHANGELOG.md) · [Credits and references (Japanese)](NOTICE.md)

#### VakarineSwitch

**v1.0.23** — The settings window now has a transparent header. The equipment bar works as before.

**v1.0.22** — Diagnostic and error logging now start off on new installations and upgrades. To enable both, open the gear menu and turn on **Diagnostic log (all characters)**. Existing logs and gear recovery records are preserved.

**v1.0.21** — First public release. Re-equip gear, refresh Animus and cancel HP potion regeneration independently. By default, clicking armor twice in combat queues a swap for when combat ends. The border turns purple during a manual swap and light blue while waiting for combat to end. An estimated wait time appears when available.

Disable Vakarine Equip in New Nexus Addons and overlapping features in Auto Keeper. Remove Vakarine Helper. [Installation and migration](addons/vakarineswitch/README.md#install) · [Recovery](addons/vakarineswitch/README.md#recovery)

### Contact

- **In-game team name** — 艶姫 ([rinodrops](https://github.com/rinodrops))
- **Discord** — Rino/艶姫 (username `rinodrops`)

When reporting a bug, please include the addon name, version and what you were doing when the problem occurred.

### Repository layout

Each folder under [addons/](addons/) matches a `file` entry in [addons.json](addons.json). It contains a user guide, Lua and XML files in `src/` and tests in `tests/`. The shared [build tools](tools/) save IPF and ZIP files to `_dist/`. [Building, testing and adding addons (Japanese)](docs/development.md)
