# Tree of Savior Addons 💧

日本語 · [English](#english) · [配布ファイル / Releases](https://github.com/rinodrops/TOSAddon/releases)

艶姫（rinodrops）が開発・保守する Tree of Savior の非公式アドオンです。日本語環境で動作確認を行っています。英語・韓国語環境での動作報告も歓迎します。

## アドオン一覧

アドオン名から詳しい使い方と設定方法を確認できます。

| アドオン | 主な機能 | 必要なもの | 手動導入用 ZIP |
| --- | --- | --- | --- |
| [CloverFinder RD](addons/cloverfinder_rd/README.md) | 特別な敵をマークと音で通知 | `acutil.lua`、`json.lua` | `cloverfinder_rd-v1.0.0-manual.zip` |
| [Mini Addons RD](addons/mini_addons_rd/README.md)（試用版） | PT バフの絞り込み、所持品加工、週ボス・ヴェルニケ報酬など 49 項目 | Nexus 不要 | `mini_addons_rd-v0.20.0-manual.zip` |
| [Popup Quest Warp RD](addons/popupquestwarp_rd/README.md) | クエストの行き先、街の帰還石・スクロール、お気に入りを一覧表示 | コマンドのみ `acutil.lua` | `popupquestwarp_rd-v1.0.1-manual.zip` |
| [SkipSwitch](addons/skipswitch/README.md) | NPC の会話送りとカードブックの確認省略を個別に切り替え | なし | `skipswitch-v1.1.0-manual.zip` |
| [tpJoyExt RD](addons/tpjoyext_rd/README.md) | ゲームパッド用の40枠を上下2段に表示 | `tpUtil`（別途導入） | `tpjoyext_rd-v1.0.0-manual.zip` |
| [VakarineSwitch](addons/vakarineswitch/README.md)（テスト版） | 復讐用の全身着脱、アニマスの付け替え、HPポーションの継続回復解除 | Vakarine Equip を無効化 | `vakarineswitch-v1.0.10-manual.zip` |

インストール後の IPF ファイル名には **💧** が入ります。原作を引き継いだ派生版は名前の末尾に **RD** が付きます。

## インストール

ゲームを終了し、旧版をお使いの場合は[リリースノート](#リリースノート)で移行手順を確認してください。導入方法は2通りです。

- **Addon Manager**　表のアドオン名で検索し、使いたいものをインストールします。
- **手動導入**　[Releases](https://github.com/rinodrops/TOSAddon/releases) で公開済みのバージョンを確認し、該当する `-manual.zip` を展開します。中の `data/` と `addons/` をゲームの同名フォルダーに統合します。`source/` がある場合、ゲームにコピーする必要はありません。

**tpUtil は自動でインストールされません。** tpJoyExt RD の導入前に、Addon Manager で `tpUtil` を検索して別途インストールしてください。手動導入の場合も必要です。導入済みの場合はそのまま使えます。

CloverFinder RD には、Addon Manager が導入する `release/lua/acutil.lua` と `release/lua/json.lua` が必要です。

## リリースノート

### Mini Addons RD

**v0.20.0 試用版**　[共通設定](addons/mini_addons_rd/README.md#共通設定と表示サイズ)で表示言語を自動・日本語・English・한국어から選べます。アカウント別に保存します。標準の PT 欄の変更で[バフの選択一覧](addons/mini_addons_rd/README.md#pt-バフの絞り込み)が空になる問題も修正しました。[原版から変わった点](addons/mini_addons_rd/README.md#原版から変わった点)もまとめました。言語切り替えと PT バフの修正は模擬試験済みで、実機未確認です。

**v0.19.0 試用版**　**戦闘 → [ヴェルニケ報酬を自動受領](addons/mini_addons_rd/README.md#ヴェルニケ報酬を自動受領)** を追加しました。初期 OFF です。月曜 9 時以降に街で先週分を週 1 回要求します。未参加・受領済みの場合も要求することがあります。模擬試験済みで、実機未確認です。

**v0.18.0 試用版**　**装備 → [ヘアアクセの条件保存](addons/mini_addons_rd/README.md#ヘアアクセの条件保存)** を追加しました。初期 OFF です。自動付与条件に名前を付け、標準画面で呼び出せます。適用後は今回の回数を入力して手動で開始します。模擬試験済みで、実機未確認です。

**v0.17.0 試用版**　**装備 → [ステータス付与の反復](addons/mini_addons_rd/README.md#ステータス付与の反復)** を追加しました。初期 OFF です。装備管理で目標ランクと最大回数を選び、素材ごとの最大消費量を確認して開始します。失敗や結果不明で停止します。模擬試験済みで、実機未確認です。

**v0.16.0 試用版**　**戦闘 → [入場前に RP を補充](addons/mini_addons_rd/README.md#入場前に-rp-を補充)** を追加しました。初期 OFF です。街で入場画面を開くと、満タンに必要な数だけ 10 RP のエクトナイトを使います。入場を取りやめても素材は戻りません。模擬試験済みで、実機未確認です。

**v0.15.0 試用版**　**装備 → [コインの自動使用](addons/mini_addons_rd/README.md#コインの自動使用)** を追加しました。初期 OFF です。対象は女神の証（サウレ）の額面付き7種です。「所持分も含む」を選ぶと、街への入場時や設定変更後にバッグの対象品も使います。模擬試験済みで、実機未確認です。

**v0.14.0 試用版**　**戦闘 → 少人数入場の確認を省略** を追加しました。初期 OFF です。通常の自動マッチング中に「4人以下入場」を押したときだけ、最後の確認を省きます。Indun Panel の自動同意を優先します。模擬試験済みで、実機未確認です。

**v0.13.0 試用版**　**画面 → 女神の加護** に[二段階の自動奉納](addons/mini_addons_rd/README.md#女神の加護の自動奉納)を追加しました。初期 OFF です。有効にするとゲーム内のシルバーを消費します。既定は 20 倍を 10 回、その後 1 倍で連続奉納です。各段階を個別に無効にできます。模擬試験済みで、実機未確認です。

**v0.12.0 試用版**　女神の加護の自動表示、チーム倉庫へのカーソル移動、街のラガナ非表示（試験）を追加しました。すべて初期 OFF です。この版では奉納や会話の決定は手動です。3 項目は模擬試験済みで、実機未確認です。[使い方と制限](addons/mini_addons_rd/README.md#街で使う-3-つの機能)

**v0.11.0 試用版**　**戦闘 → 週ボス報酬** に「自動受領」と「1段目を残す」を追加しました。どちらも初期 OFF です。週と受領状況を確認できた報酬だけを 1 件ずつ処理します。受領処理は模擬試験済みで、実機未確認です。[対象と停止方法](addons/mini_addons_rd/README.md#週ボス報酬)

**v0.10.2 試用版**　Mini RD の右横にあった商店ボタンを一時的に隠す × を廃止しました。表示の切り替えは **ボタン → 街で商店ボタンを表示** にまとめました。現在の ON/OFF はそのまま引き継ぎます。模擬試験済みで、実機未確認です。[操作と設定](addons/mini_addons_rd/README.md)

**v0.10.1 試用版**　CH 切替窓を 5 列にし、クラペダの 10 CH を 2 段に収めました。**画面 → CH 窓のサイズ** で本体と別に小・標準・大を選べます。更新時は本体のサイズを引き継ぎます。人数が変わったときは該当する CH の表示だけを更新します。模擬試験済みで、実機未確認です。[操作と設定](addons/mini_addons_rd/README.md#ch-切替の常設窓)

**v0.10.0 試用版**　「画面」に4列の CH 切替窓を追加しました。「交流」ではグループチャット切替、一部のシステム通知の非表示、フィールドボス通知、バウバス通知を個別に選べます。v0.9.1 の設定を引き継ぎ、追加した 5 項目はすべて OFF で始まります。通知は自分のチャット欄にだけ表示します。実機ではクラペダの 10 CH が 3 段になることを確認しました。[操作・制限と移行](addons/mini_addons_rd/README.md) ・ [出典](NOTICE.md#mini-addons-rd)

**v0.9.1 試用版**　チャットのリンクボタンを使うと入力内容が下にずれる問題に対応しました。標準の外枠を保ち、宛先が長く入力欄が狭いときは追加ボタンを一時的に隠します。設定と PT バフ選択のタブは、文字と下線の中心を固定しました。v0.9.0 の設定は引き継がれます。実機試用ではチャット欄とタブに問題は見られませんでした。[操作・制限と移行](addons/mini_addons_rd/README.md) ・ [出典](NOTICE.md#mini-addons-rd)

**v0.9.0 試用版**　「装備」にオプション数値表と製造素材・数量の設定、「戦闘」に週ボスのビルド集計を追加しました。「交流」から追加チャット窓の移動範囲、メンバー情報、チャットのリンクボタンを選べます。全 33 項目とも Nexus は不要です。v0.8.0 の設定を維持し、追加 6 項目は OFF で始まります。再抽選・製造の確定と本文の送信は手動です。

### CloverFinder RD

**v1.0.0**　金・銀・青・赤・エリート・チャレンジの6種類を検出します。出現直後にバフが反映されない敵は再確認し、敵が消えたらマークも消します。

- **旧版からの移行**　設定をバックアップし、旧 Clover Finder の IPF を `data/` の外に退避します。`addons/cloverfinder/setting.json` を残すと、RD 版の初回起動時に設定を引き継ぎます。パーティー通知は新規導入時には OFF、旧版で有効にしていた場合は ON のままです。
- **動作確認**　`/clover test` で自分の頭上に4秒間マークが出て、効果音が鳴ります。テストではパーティーチャットに送信しません。

Toukibi さんの Clover Finder v2.0.1 をもとにしています。[コマンド一覧](addons/cloverfinder_rd/README.md#コマンド) ・ [原作とライセンス](NOTICE.md#cloverfinder-rd)

### Popup Quest Warp RD

**v1.0.1**　ワープ一覧をゲーム標準の半透明メニューに合わせました。街の見出しやクエストにカーソルを合わせると、その行が淡い金色になります。

**v1.0.0**　Toukibi さんの Popup Quest Warp v1.0.1 を移植しました。一部のメインクエストの開始地点を一覧に加え、スクロールの残数を合算して更新します。旧 IPF を外し、初回起動まで旧設定フォルダーを残してください。[設定の引き継ぎと操作](addons/popupquestwarp_rd/README.md)

### SkipSwitch

**v1.1.0**　NPC と BOOK の ON/OFF、パネルの位置と開閉状態を全キャラクター共通で自動保存します。初回は両方 OFF です。**BOOK を ON にすると、再起動後もカードブック使用時の確認を省略します。** [設定の保存とリセット](addons/skipswitch/README.md#設定の保存とリセット)

**v1.0.0**　画面左の **SS** を押して、2つのスイッチを開きます。折りたたんでも、タブの **N** と **B** で有効な機能が分かります。

- **NPC**　文字を高速表示し、通常の台詞を自動で送ります。選択肢や OK が出たら止まるので、選択と決定は自分で行います。会話中でも切り替えられます。
- **BOOK**　**ON の間にカードブックを使うと、確認なしで消費されます。** スイッチの切り替えだけで消費されることはありません。

旧 FastRead の IPF は `data/` の外に退避してください。カードブックの確認を表示するには、BOOK と New Nexus Addons の **No Check** を両方 OFF にします。

カードブックの機能は menimani さんの [FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) に着想を得ました。SkipSwitch は rinodrops の独自実装です。[操作と併用時の注意](addons/skipswitch/README.md)

### tpJoyExt RD

**v1.0.0**　ゲームパッドのクイックスロットを上下2段に並べ、合計40枠を同時に使えます。肩ボタンの組み合わせで枠を選びます。L2＋R2 は上段中央です。

| 画面上の位置 | 左端 | 左から2番目 | 中央 | 右から2番目 | 右端 |
| --- | --- | --- | --- | --- | --- |
| 上段 | L1＋L2 | L2＋R1 | L2＋R2 | L1＋R2 | R1＋R2 |
| 下段 | L1 | L2 | L1＋R1 | R2 | R1 |

旧 tpJoyExt の設定をバックアップしたら、旧版の IPF だけを `data/` の外に退避し、初回起動まで設定フォルダーを残します。旧版との同時使用はできません。

原作は TP＠黒猫亭さんの [tpJoyExt v0.2.5](https://github.com/kuronekotei/ToSAddon/tree/9b8abc939df81cd533926727d7a2ac408087559d/tpJoyExt) です。[設定の引き継ぎ](addons/tpjoyext_rd/README.md#旧版からの移行) ・ [変更履歴](addons/tpjoyext_rd/CHANGELOG.md) ・ [原作と参考資料](NOTICE.md)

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
| [CloverFinder RD](addons/cloverfinder_rd/README.md#english) | Marks special enemies and plays a sound | `acutil.lua` and `json.lua` | `cloverfinder_rd-v1.0.0-manual.zip` |
| [Mini Addons RD](addons/mini_addons_rd/README.md#english) (preview) | 49 options including party buff filters, weekly boss and Velnice rewards | No Nexus dependency | `mini_addons_rd-v0.20.0-manual.zip` |
| [Popup Quest Warp RD](addons/popupquestwarp_rd/README.md#english) | Lists quest destinations, town stones, scrolls and favorite maps | `acutil.lua` for commands only | `popupquestwarp_rd-v1.0.1-manual.zip` |
| [SkipSwitch](addons/skipswitch/README.md#english) | Toggles NPC dialogue advancement and card book prompts independently | None | `skipswitch-v1.1.0-manual.zip` |
| [tpJoyExt RD](addons/tpjoyext_rd/README.md#english) | Displays 40 gamepad quickslots in two rows | `tpUtil` (install separately) | `tpjoyext_rd-v1.0.0-manual.zip` |
| [VakarineSwitch](addons/vakarineswitch/README.md#english) (test build) | Re-equips gear, refreshes Animus and cancels HP potion regeneration for Revenge builds | Disable Vakarine Equip | `vakarineswitch-v1.0.10-manual.zip` |

Every installed IPF filename includes **💧**. The **RD** suffix identifies forks.

### Installation

Close the game first. If you use an older addon, check the [release notes](#release-notes) for migration instructions. Choose one installation method.

- **Addon Manager** — Search for the addon by its name in the table and install it.
- **Manual installation** — Check [Releases](https://github.com/rinodrops/TOSAddon/releases) for published versions. Download the matching `-manual.zip`, extract it and merge the `data/` and `addons/` folders into the matching folders in your game directory. Leave any `source/` folder outside the game directory.

**[tpUtil](https://github.com/kuronekotei/ToSAddon/tree/master/tpUtil) is not installed automatically.** Before installing tpJoyExt RD, even from the manual ZIP, search for `tpUtil` in Addon Manager and install it separately. Skip this step if you already have tpUtil.

CloverFinder RD requires `release/lua/acutil.lua` and `release/lua/json.lua`. Addon Manager supplies both files.

### Release notes

#### Mini Addons RD

**v0.20.0 preview** adds a [language selector](addons/mini_addons_rd/README.md#display-language) under the gear. Choose Auto, Japanese, English or Korean per account. The [party buff filter](addons/mini_addons_rd/README.md#party-buff-filter) now follows the updated party window rules, fixing an empty picker. Both changes have been tested in simulations only. See [changes from the original](addons/mini_addons_rd/README.md#changes-from-the-original).

**v0.19.0 preview** adds [Velnice auto-claim](addons/mini_addons_rd/README.md#velnice-auto-claim) under **Battle**. It starts off. From Monday 09:00 server time, RD requests last week's reward in town once per week. It may send a request even if you skipped the week or already claimed. Tested in simulations only.

**v0.18.0 preview** adds [Hair enchant presets](addons/mini_addons_rd/README.md#hair-enchant-presets) under **Gear**. It starts off. Save named conditions, apply them in the standard window, enter a new attempt count and start manually. Tested in simulations only.

**v0.17.0 preview** adds [Repeat stat upgrades](addons/mini_addons_rd/README.md#repeat-stat-upgrades) under **Gear**. It starts off. Choose a target rank and attempt limit, then confirm the maximum costs in the equipment manager. A failed or unverified attempt stops the run. Tested in simulations only.

**v0.16.0 preview** adds [Refill RP before entry](addons/mini_addons_rd/README.md#refill-rp-before-entry) under **Battle**. The switch starts off. Opening the entry window in town spends enough 10 RP Ectonite to fill your relic. Canceling entry does not return the materials. Tested in simulations only.

**v0.15.0 preview** adds [Auto-use coins](addons/mini_addons_rd/README.md#auto-use-coins) under **Gear**. This option starts off and covers seven Saule certificate denominations. **Include held** also uses eligible coins already in your inventory on town entry or after setup. Tested in simulations only.

**v0.14.0 preview** adds [Skip short-party prompt](addons/mini_addons_rd/README.md#short-party-entry) under **Battle**. The switch starts off. It skips the last confirmation only when you click the button during regular auto matching. Indun Panel keeps its own automatic consent. Tested in simulations only.

**v0.13.0 preview** adds [two-stage Goddess' Grace offers](addons/mini_addons_rd/README.md#two-stage-goddess-grace-offers). Auto-offer starts off and spends silver when enabled. The default sequence makes ten offers at 20× and continues at 1×. Each stage has its own switch. Only simulations have been run.

**v0.12.0 preview** adds automatic display of Goddess' Grace, initial focus on Team Storage and an experimental option to hide Ragana. All three start off and have simulation coverage only. Bids and dialog confirmation are manual in that version. [Details](addons/mini_addons_rd/README.md#english)

**v0.11.0 preview** adds **Auto-claim** and **Keep the first tier** under **Battle → Weekly boss rewards**. Both start off. RD checks the week and eligibility before claiming one reward at a time. The new controls have simulation coverage and await in-game testing. [Scope and controls](addons/mini_addons_rd/README.md#weekly-boss-rewards)

**v0.10.2 preview** removes the × next to Mini RD that temporarily hid the shop shortcuts. Use **Tools → Shop buttons in town** to show or hide them. The update keeps your saved choice. This change has simulation coverage and awaits in-game testing. [Settings](addons/mini_addons_rd/README.md#english)

**v0.10.1 preview** fits Klaipeda’s ten channels into two rows of five. Choose **Small**, **Standard** or **Large** under **HUD → CH window size**. The switcher inherits your current UI size on upgrade and saves its own size from then on. Population changes update only the affected entries. These changes have simulation coverage and await in-game testing. [Settings](addons/mini_addons_rd/README.md#english)

**v0.10.0 preview** adds a four-column channel switcher to HUD. Chat gains group switching, a system message filter and separate local alerts for field bosses and Baubas. Updates preserve v0.9.1 settings. All five additions start off. In-game testing showed that the ten channels in Klaipeda took three rows. [Installation and limitations](addons/mini_addons_rd/README.md#english)

**v0.9.1 preview** keeps chat text and links inside the original input bar. The extra buttons hide when a long recipient leaves too little room to type. The settings and party buff tabs now center their labels over the underline independently of mouse state. Existing settings carry over. An in-game check found no further chat alignment or tab movement issues. [Installation and limitations](addons/mini_addons_rd/README.md#english)

**v0.9.0 preview** adds option ranges, a crafting helper, weekly boss builds and a Chat tab with three switches for popup placement, member info and link buttons. All 33 options work independently of Nexus. Updates from v0.8.0 keep your preferences and start all six new switches off. You confirm rolls, start crafting and send messages yourself.

#### CloverFinder RD for special enemies

**v1.0.0** — Detects gold, silver, blue, red, elite and challenge targets. It checks again if a buff appears late and removes the marker when the enemy disappears.

- **Migration** — Back up your settings and move the original Clover Finder IPF out of `data/`. Keep `addons/cloverfinder/setting.json` in place for the first launch. Party notifications start OFF on a fresh install. If you enabled them in the original addon, the imported settings keep them ON.
- **Preview** — Enter `/clover test` to see a four-second marker above your character and hear the sound. This sends no party message.

Based on Clover Finder v2.0.1 by Toukibi. [Commands](addons/cloverfinder_rd/README.md#commands) · [Credits and license](addons/cloverfinder_rd/README.md#license)

#### Popup Quest Warp RD for quest and town travel

**v1.0.1** — The warp list uses the game's translucent menu background. Hover over a town or quest to highlight its row in pale gold.

**v1.0.0** — This port of Toukibi’s Popup Quest Warp v1.0.1 adds eligible main quest starts and updates scroll totals across stacks. Remove the old IPF and keep its settings folder until the first launch. [Migration and controls](addons/popupquestwarp_rd/README.md#english)

#### SkipSwitch for NPC dialogue and card books

**v1.1.0** — SkipSwitch remembers both switches, the panel position and whether the panel is open. All characters using the same game installation share these settings. Both switches default to OFF. **If you turn BOOK on, it keeps skipping the card book prompt after a restart.** [Saving and resetting settings](addons/skipswitch/README.md#saving-and-resetting-settings)

**v1.0.0** — Click **SS** on the left to open the two switches. When the panel is collapsed, **N** and **B** show which switches are active.

- **NPC** — Reveals text quickly and advances ordinary dialogue automatically. It stops at choices and OK prompts for you to decide. You can toggle it during a conversation.
- **BOOK** — **Using a card book while this is ON consumes it without confirmation.** Toggling the switch alone never uses an item.

Move the original FastRead IPF out of `data/`. To see the card book prompt, turn off both BOOK and **No Check** in New Nexus Addons.

I built SkipSwitch independently. The card book feature takes inspiration from [FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) by menimani. [Controls and compatibility](addons/skipswitch/README.md#english)

#### tpJoyExt RD for gamepads

**v1.0.0** — Displays all 40 quickslots in two rows. Hold the shoulder buttons shown below and press a face button to use a slot. L2+R2 selects the middle group in the top row.

| Row | Far left | Left | Center | Right | Far right |
| --- | --- | --- | --- | --- | --- |
| Top | L1+L2 | L2+R1 | L2+R2 | L1+R2 | R1+R2 |
| Bottom | L1 | L2 | L1+R1 | R2 | R1 |

Back up your settings, move the original tpJoyExt IPF out of `data/` and leave the settings folder in place until the first launch. The two versions cannot run together.

Based on [tpJoyExt v0.2.5](https://github.com/kuronekotei/ToSAddon/tree/9b8abc939df81cd533926727d7a2ac408087559d/tpJoyExt) by TP＠黒猫亭. [Settings migration](addons/tpjoyext_rd/README.md#switching-from-tpjoyext) · [Changelog (Japanese)](addons/tpjoyext_rd/CHANGELOG.md) · [Credits and references (Japanese)](NOTICE.md)

### Contact

- **In-game team name** — 艶姫 ([rinodrops](https://github.com/rinodrops))
- **Discord** — Rino/艶姫 (username `rinodrops`)

When reporting a bug, please include the addon name, version and what you were doing when the problem occurred.

### Repository layout

Each folder under [addons/](addons/) matches a `file` entry in [addons.json](addons.json). It contains a user guide, Lua and XML files in `src/` and tests in `tests/`. The shared [build tools](tools/) save IPF and ZIP files to `_dist/`. [Building, testing and adding addons (Japanese)](docs/development.md)
