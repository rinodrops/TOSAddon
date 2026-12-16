# SkipSwitch 💧

日本語 · [English](#english)

画面左の **SS** を押してパネルを開きます。起動時は **両方 OFF** です。もう一度押すと設定を保ったまま折りたためます。タブに **N** が出ていれば NPC が、**B** が出ていれば BOOK が有効です。左端のつまみをドラッグするとパネルを移動できます。

| ボタン | ON にすると | 手動のままの操作 |
| --- | --- | --- |
| **NPC** | 文字を高速表示し、通常の台詞を自動で送ります。挨拶の後に選択肢があるときは、一覧を表示したところで止まります。 | OK、選択肢、文字・数量の入力、報酬選択、クエスト受諾、購入や消費の確認 |
| **BOOK** | 自分でカードブックを使ったとき、召喚の確認を省略します。 | レジェンドカードの解放など、ほかのアイテムの確認 |

**BOOK が ON のときは、カードブックを使うと確認なしで消費されます。** ボタンの切り替えだけでアイテムを使うことはありません。ロックやクールダウンなどのゲーム側の判定は有効です。

## 導入

1. ゲームを終了します。旧 FastRead が入っていれば、`_fastread-…ipf` を `data` の外へ退避します。旧設定の移行は不要です。
2. Addon Manager で `SkipSwitch` を検索してインストールします。手動の場合は [Releases](https://github.com/rinodrops/TOSAddon/releases) の `skipswitch-v…-manual.zip` を展開し、`data/_skipswitch-💧-v…ipf` をゲームの `data` に入れます。
3. ゲームを起動し、画面左の **SS** を押して使いたい機能を ON にします。会話中でも切り替えられ、ログアウトは不要です。

必要なファイルは IPF 1本です。m2util、tpUtil、Nexus などの前提アドオンはありません。設定は保存しません。

## 会話が止まったとき

自動で次に進むのは、ゲームが「次へ」として通知した台詞だけです。倉庫の種類などは自分で選んでください。最後の OK や、種類を判別できない画面も手動です。NPC を OFF にしたときや、会話終了、相手の変更、マップ移動があったときには、保留中の台詞送りを取り消します。

## BOOK が OFF でも確認が出ないとき

New Nexus Addons の **No Check** もカードブックの確認を省略します。確認を表示したい場合は、BOOK と No Check を両方 OFF にしてください。SkipSwitch はほかのアドオンの設定を変更しません。

カードブックの機能は menimani さんの [FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) に着想を得ました。NPC 会話送りを含めて rinodrops が独自に実装しています。[連絡先](../../README.md#連絡先) · [出典](../../NOTICE.md#skipswitch)

---

## English

Click **SS** on the left to open the panel. **Both switches start OFF** when you launch the game. Click **SS** again to collapse it without changing either switch. **N** and **B** on the tab show when NPC and BOOK are on. Drag the handle on the left edge to move the panel.

| Button | When ON | You still handle |
| --- | --- | --- |
| **NPC** | Reveals text quickly, advances ordinary dialogue automatically and stops when the choice menu appears. | OK prompts, choices, text and quantity input, reward selection, quest acceptance, purchases and confirmation prompts |
| **BOOK** | Skips the summoning prompt when you use a card book. | Other item prompts, including legend card unlocks |

**With BOOK on, using a card book consumes it without confirmation.** Toggling the button alone never uses an item. The game still checks item locks and cooldowns.

### Installation

1. Close the game. If you use FastRead, move `_fastread-…ipf` out of `data`. No settings migration is needed.
2. Search for `SkipSwitch` in Addon Manager and install it. To install manually, extract `skipswitch-v…-manual.zip` from [Releases](https://github.com/rinodrops/TOSAddon/releases) and copy `data/_skipswitch-💧-v…ipf` into your game's `data` folder.
3. Launch the game, click **SS** and turn on the features you want. You can toggle NPC during a conversation without logging out.

The single IPF includes everything you need. SkipSwitch has no addon dependencies and saves no settings.

### If dialogue stops

Only pages the game marks as “Next” advance automatically. Continue manually on the final OK prompt or any screen SkipSwitch cannot identify. Turning NPC off, ending the conversation, changing targets or switching maps cancels any pending advance.

### If the prompt is missing with BOOK off

**No Check** in New Nexus Addons also skips the card book prompt. Turn both BOOK and No Check off to see it. SkipSwitch leaves other addons' settings alone.

[FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) by menimani inspired the card book feature. rinodrops implemented SkipSwitch independently, including NPC dialogue advancement. [Contact](../../README.md#contact) · [Credits](../../NOTICE.md#skipswitch)
