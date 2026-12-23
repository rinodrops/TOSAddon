# SkipSwitch 💧

日本語 · [English](#english)

画面左の **SS** を押してパネルを開きます。初回は **両方 OFF** です。もう一度押すと設定を保ったまま折りたためます。タブに **N** が出ていれば NPC が、**B** が出ていれば BOOK が有効です。左端のつまみをドラッグするとパネルを移動できます。

**表示サイズ** は右端の歯車か **SS の右クリック** で開きます。折りたたみ中でも右クリックできます。小・標準・大を選ぶとすぐに反映され、もう一度同じ操作で閉じます。初回は「標準」、以前の設定ファイルがある場合は「小」から始まります。選んだサイズは全キャラクター共通です。インベントリやキャラクター情報を開くと、重なった部分のバーとサイズ選択はその後ろに隠れます。

| スイッチ | ON にすると | 手動のままの操作 |
| --- | --- | --- |
| **NPC** | 文字を高速表示し、通常の台詞を自動で送ります。挨拶の後に選択肢があるときは、一覧を表示したところで止まります。 | OK、選択肢、文字・数量の入力、報酬選択、クエスト受諾、購入や消費の確認 |
| **BOOK** | 自分でカードブックを使ったとき、召喚の確認を省略します。 | レジェンドカードの解放など、ほかのアイテムの確認 |

**BOOK を ON にすると、再起動やキャラクター変更の後も、カードブックを使うと確認なしで消費されます。** ボタンの切り替えや設定の復元だけでアイテムを使うことはありません。ロックやクールダウンなどのゲーム側の判定は有効です。

## 導入

1. ゲームを終了します。旧 FastRead が入っていれば、`_fastread-…ipf` を `data` の外へ退避します。旧設定の移行は不要です。
2. Addon Manager で `SkipSwitch` を検索してインストールまたは更新します。手動の場合は旧 SkipSwitch の IPF を退避し、[Releases](https://github.com/rinodrops/TOSAddon/releases) の `skipswitch-v1.2.1-manual.zip` を展開します。中の `data/` と `addons/` をゲームの同名フォルダーに統合してください。
3. ゲームを起動し、使いたい機能を ON にします。会話中でも切り替えられ、ログアウトは不要です。

アドオン本体は IPF 1本です。m2util、tpUtil、Nexus などの前提アドオンはありません。

## 設定の保存とリセット

v1.1.0 から、NPC と BOOK の切り替え、パネルの開閉や移動を行うたびに `addons/skipswitch/settings.json` に設定を保存します。同じゲームフォルダーを使う全キャラクターで共通です。v1.0.0 からの更新直後は両方 OFF で、パネルは折りたたまれています。

- **初期状態に戻す**　ゲームを終了し、`settings.json` を別の場所に移してから起動します。
- **保存できないとき**　`addons/skipswitch/` が存在し、書き込めることを確認してください。保存に失敗してもその場で切り替えられます。次回は保存済みの設定を読み込み、読み取れない場合は両方 OFF で起動します。

## 会話が止まったとき

自動で次に進むのは、ゲームが「次へ」として通知した台詞だけです。倉庫の種類などは自分で選んでください。最後の OK や、種類を判別できない画面も手動です。NPC を OFF にしたときや、会話終了、相手の変更、マップ移動があったときには、保留中の台詞送りを取り消します。

## BOOK が OFF でも確認が出ないとき

New Nexus Addons の **No Check** もカードブックの確認を省略します。確認を表示したい場合は、BOOK と No Check を両方 OFF にしてください。SkipSwitch はほかのアドオンの設定を変更しません。

カードブックの機能は menimani さんの [FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) に着想を得ました。NPC 会話送りを含めて rinodrops が独自に実装しています。[連絡先](../../README.md#連絡先) · [出典](../../NOTICE.md#skipswitch)

---

## English

Click **SS** on the left to open the panel. **Both switches default to OFF.** Click **SS** again to collapse it without changing either switch. **N** and **B** on the tab show when NPC and BOOK are on. Drag the handle on the left edge to move the panel.

Click the gear or **right-click SS** to open **UI size**, even when the tab is collapsed. Choose Small, Standard or Large for an immediate preview. Click the gear or right-click SS again to close the selector. New installations start at Standard. Existing settings without a size start at Small. All characters share the selected size. The inventory and character window cover the bar and size selector where they overlap.

| Switch | When ON | You still handle |
| --- | --- | --- |
| **NPC** | Reveals text quickly, advances ordinary dialogue automatically and stops when the choice menu appears. | OK prompts, choices, text and quantity input, reward selection, quest acceptance, purchases and confirmation prompts |
| **BOOK** | Skips the summoning prompt when you use a card book. | Other item prompts, including legend card unlocks |

**With BOOK on, using a card book consumes it without confirmation, even after you restart or change characters.** Toggling the button or restoring settings never uses an item. The game still checks item locks and cooldowns.

### Installation

1. Close the game. If you use FastRead, move `_fastread-…ipf` out of `data`. No settings migration is needed.
2. Search for `SkipSwitch` in Addon Manager and install or update it. For a manual update, move the old SkipSwitch IPF out of `data/`. Extract `skipswitch-v1.2.1-manual.zip` from [Releases](https://github.com/rinodrops/TOSAddon/releases) and merge the `data/` and `addons/` folders into the matching folders in your game directory.
3. Launch the game and turn on the features you want. You can toggle NPC during a conversation without logging out.

SkipSwitch ships as a single IPF and has no addon dependencies.

### Saving and resetting settings

Starting with v1.1.0, SkipSwitch saves both switches and the panel layout to `addons/skipswitch/settings.json` whenever you toggle a switch, expand or collapse the panel, or finish dragging it. All characters using the same game installation share these settings. After upgrading from v1.0.0, both switches start OFF and the panel starts collapsed.

- **To reset** — Close the game, move `settings.json` out of the folder and restart.
- **If saving fails** — Check that `addons/skipswitch/` exists and is writable. You can still change the switches during play. On the next launch, SkipSwitch loads the saved settings or starts with both switches OFF if it cannot read them.

### If dialogue stops

Only pages the game marks as “Next” advance automatically. Continue manually on the final OK prompt or any screen SkipSwitch cannot identify. Turning NPC off, ending the conversation, changing targets or switching maps cancels any pending advance.

### If the prompt is missing with BOOK off

**No Check** in New Nexus Addons also skips the card book prompt. Turn both BOOK and No Check off to see it. SkipSwitch leaves other addons' settings alone.

[FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) by menimani inspired the card book feature. rinodrops implemented SkipSwitch independently, including NPC dialogue advancement. [Contact](../../README.md#contact) · [Credits](../../NOTICE.md#skipswitch)
