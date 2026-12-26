# tpJoyExt RD 💧

日本語 · [English](#english)

TP＠黒猫亭さんの [tpJoyExt](https://github.com/kuronekotei/ToSAddon/tree/master/tpJoyExt) を、2026年12月の Tree of Savior クライアント更新に合わせて改修した非公式の派生版です。

英語・韓国語環境での動作報告も歓迎します。

RD 版に関するお問い合わせは [rinodrops の連絡先](../../README.md#連絡先) をご覧ください。

## インストール

**tpUtil は自動でインストールされません。** 手動で RD 版を導入する場合も必要です。v1.1.1 は日本語クライアントと tpUtil v1.6.0 で動作を確認しました。

すでに tpJoyExt RD をお使いの方は「[RD 版の更新](#rd-版の更新)」をご覧ください。

1. ゲームを終了し、先に Addon Manager で `tpUtil` を検索して別途インストールしてください。導入済みの場合はそのまま使えます。
2. 原作の tpJoyExt を使っていた場合は「[旧版からの移行](#旧版からの移行)」を確認します。hotkeyabilityforjoy は無効にしてください。
3. Addon Manager で `tpJoyExt RD` を検索してインストールします。手動で導入する場合は、下記の ZIP を使います。
4. ゲームを起動してパッドに切り替え、画面下部に2段のスロットが表示されることを確認します。

手動で導入する場合は、[Releases](https://github.com/rinodrops/TOSAddon/releases) から `tpjoyext_rd-v…-manual.zip` をダウンロードして展開します。中の `data` と `addons` をゲームの同名フォルダーに**統合**し、既存のファイルは残してください。

v1.1.1 の配置例です。

```text
Tree of Savior (Japanese Ver.)/
├── data/
│   ├── __tputil-🐈-v1.6.0.ipf
│   └── _tpjoyext_rd-💧-v1.1.1.ipf
└── addons/
    └── tpjoyext_rd/
        └── stg_tpjoyext_rd.lua   （初回起動時に生成）
```

ZIP の展開時に 💧 を含むファイル名が読めない場合は、7-Zip または PowerShell の `Expand-Archive` をお使いください。

Releases の `tpjoyext_rd-v1.1.1.ipf` は Addon Manager が取得し、上記の名前に変更して配置するためのファイルです。

## RD 版の更新

ゲームを終了し、tpUtil と `addons/tpjoyext_rd/` を残します。このフォルダーには設定とキャラクター別の登録が入ります。

- **Addon Manager** では、インストール済みの `tpJoyExt RD` を更新します。
- **手動** の場合は、以前の `_tpjoyext_rd-💧-*.ipf` を `data/` の外に退避し、新しい手動 ZIP の `data/` から IPF をコピーします。RD 版の IPF は1本だけにしてください。

旧 hotkeyabilityforjoy は無効にし、使いたいポーズやマクロを空き枠に登録し直してください。割り当ては自動移行されません。**本文のあるマクロは実行時に発言します。** F8 で同じ行を編集すると、次回から新しい内容で実行されます。

## 旧版からの移行

旧 tpJoyExt と RD 版は同じゲーム内の操作を変更するため、どちらか一方だけを有効にしてください。別のパッド用スロット拡張とも競合する可能性があります。

1. `addons/tpjoyext/` をゲーム外にバックアップします。マネージャーからの削除で設定フォルダーも消えることがあります。
2. `data` から旧版の `_tpjoyext-🐈-*.ipf` を退避します。日本版向け試作版も対象です。**tpUtil は残します。**
3. `addons/tpjoyext/stg_tpjoyext.lua` を元の場所に残した状態で RD 版を起動します。
4. 新しい設定ファイルがないときだけ、旧設定に記録された3項目の `true` / `false` を読み取ります。既存の RD 設定がある場合はそちらを優先します。旧設定への書き込みはありません。

元に戻す場合は、ゲームを終了して RD 版の IPF をゲーム外に退避し、以前使っていた IPF を戻します。標準表示に戻す場合は、どちらの IPF も外します。

## 操作

肩ボタンを押したまま、使いたい枠に対応する正面ボタンを押します。表は画面上の左から右への順です。

| 段 | 左端 | 左から2番目 | 中央 | 右から2番目 | 右端 |
| --- | --- | --- | --- | --- | --- |
| 上段 | L1＋L2 | L2＋R1 | L2＋R2 | L1＋R2 | R1＋R2 |
| 枠番号 | 21–24 | 25–28 | 29–32 | 37–40 | 33–36 |
| 下段 | L1 | L2 | L1＋R1 | R2 | R1 |
| 枠番号 | 1–4 | 5–8 | 9–12 | 17–20 | 13–16 |

R1＋R2 は休憩、L1＋L2 はコンパニオン操作と重なることがあります。ゲーム側のホットキー設定を確認してください。RD 版は `hotkey_joystick.xml` を変更しません。

## ポーズとチャットマクロ

1. パッド表示でスロットのロックを解除し、空き枠を右クリックします。見出しに `L1+L2 A（枠22）` のように操作ボタンと枠番号が表示されます。
2. 「ポーズ」で正方形のアイコンを選ぶか、「チャットマクロ」で F8 の一覧から行を選びます。アイコンにカーソルを合わせるとポーズ名が、マクロの行に合わせると省略された本文の続きが読めます。「登録」でこのキャラクターに保存します。登録操作では発言しません。
3. 通常のスキルと同じように、肩ボタンと正面ボタンを組み合わせて使います。変更や解除は登録した枠を右クリックします。

登録した枠にはポーズの画像か、F8 と同じ数字キーが表示されます。**0 キーは10番のマクロです。**

**本文のあるマクロは実行時に発言します。** F8 で本文やポーズを編集すると、次回の実行に反映されます。空の行は何もせず、ポーズだけの行は発言しません。ポーズ単独を登録するとマクロの行を使わずに済みます。

たとえば、上段左端の下の枠（22番）にマクロ3番を登録すると、L1＋L2＋× / A で実行できます。標準のクイックアクションボードを使う場合、L1＋L2 の長押しでボードの操作に入ると、このマクロは実行されません。

マップ移動後や再ログイン後は、標準枠の読み込みを待って登録を復元します。アイコンが戻るまでは実行できません。標準スキルやアイテムと枠が重なると、標準の登録が優先されます。後で空き枠になっても、停止した登録を再び使うには右クリックで内容を確認し、「登録」を押してください。

登録は `addons/tpjoyext_rd/bindings_<CID>.txt` に保存します。マクロ本文は記録しません。旧 hotkeyabilityforjoy の割り当ては自動移行しません。併用は避けてください。

## 特性の表示

標準の方法で登録した特性は、ゲームから切り替えの通知が届くと ON で明るく、OFF で暗くなります。同じ特性を複数の枠に置いても同時に反映します。ゲームの連打制限は変わりません。

## 設定

ゲーム終了中に `addons/tpjoyext_rd/stg_tpjoyext_rd.lua` の各行の値を変更します。初回の設定ファイルが作られない場合は、tpUtil と `addons/tpjoyext_rd/` フォルダーの有無を確認してください。

| 項目 | 新規導入時 | 有効時の動作 |
| --- | --- | --- |
| `RideOverRide` | `true` | 肩ボタン4個と △ / Y で騎乗、× / A で下乗 |
| `MsgBoxOK1` | `false` | R1＋R2 と正面ボタンの組み合わせで一部の確認ダイアログに応答 |
| `AutoDisOma` | `false` | ディスペラーまたはお守りを自動で有効化。ディスペラーを優先 |

旧版で起動時に無効化されていた `MsgBoxOK2` は引き継ぎません。確認ダイアログの自動応答やアイテムの自動使用を希望しない場合は、旧版から移した設定でも後ろの2項目を `false` にしてください。

---

## English

tpJoyExt RD puts all 40 gamepad quickslots on screen in two rows. It’s an unofficial fork of [tpJoyExt](https://github.com/kuronekotei/ToSAddon/tree/master/tpJoyExt) by TP＠黒猫亭, adapted for the December 2026 update to the Tree of Savior client.

Feedback from players using English or Korean is welcome.

For questions or bug reports about the RD version, [contact rinodrops](../../README.md#contact).

### Installation

**[tpUtil](https://github.com/kuronekotei/ToSAddon/tree/master/tpUtil) is not installed automatically.** It is required even if you use the manual ZIP. The Japanese client was tested with tpJoyExt RD v1.1.1 and tpUtil v1.6.0.

If you already use tpJoyExt RD, see [Updating RD](#updating-rd).

1. Close the game, then search for `tpUtil` in Addon Manager and install it separately before installing tpJoyExt RD. Skip this step if you already have tpUtil.
2. If you use the original tpJoyExt, follow the [migration steps](#switching-from-tpjoyext) below before installing RD. Disable hotkeyabilityforjoy.
3. Search for `tpJoyExt RD` in Addon Manager and install it. For manual installation, use the ZIP described below.
4. Start the game and switch to gamepad mode. You should see two rows of quickslots at the bottom of the screen.

For manual installation, download `tpjoyext_rd-v…-manual.zip` from [Releases](https://github.com/rinodrops/TOSAddon/releases) and extract it. **Merge** the `data` and `addons` folders into the matching folders in your game directory. Keep the existing folders and their contents.

After you launch the game with v1.1.1 for the first time, the files should look like this.

```text
Tree of Savior (Japanese Ver.)/
├── data/
│   ├── __tputil-🐈-v1.6.0.ipf
│   └── _tpjoyext_rd-💧-v1.1.1.ipf
└── addons/
    └── tpjoyext_rd/
        └── stg_tpjoyext_rd.lua   (created on first launch)
```

If the 💧 in the filename appears garbled, extract the ZIP with 7-Zip or PowerShell’s `Expand-Archive`.

Addon Manager downloads `tpjoyext_rd-v1.1.1.ipf` from Releases and renames it to the filename shown above.

### Updating RD

Close the game. Keep tpUtil installed and leave `addons/tpjoyext_rd/` in place. It holds your settings and per-character shortcuts.

- **Addon Manager** — Update the existing `tpJoyExt RD` entry.
- **Manual ZIP** — Move the previous `_tpjoyext_rd-💧-*.ipf` out of `data/`, then copy the new IPF from the ZIP’s `data/` folder. Keep only one RD IPF in the game.

If you used hotkeyabilityforjoy, disable it and assign your shortcuts again. RD does not import those bindings. **A macro with text sends a message when used.** Editing the same row in F8 changes what the shortcut does the next time you use it.

### Switching from tpJoyExt

**Enable only one version at a time.** Both versions change the same gamepad controls. Other addons that extend gamepad quickslots may also conflict with RD.

1. Back up `addons/tpjoyext/` outside the game directory. Uninstalling through Addon Manager may also remove this settings folder.
2. Move the old `_tpjoyext-🐈-*.ipf` out of `data`, including any test build for the Japanese client. **Keep tpUtil installed.**
3. Leave `addons/tpjoyext/stg_tpjoyext.lua` in its original location. If the manager removed it, restore it from your backup before starting RD.
4. [Finish the installation](#installation) and start the game. If no RD settings file exists, RD imports the three `true` or `false` values listed under [Settings](#settings). Existing RD settings take priority. RD leaves the original file untouched.

To switch back, close the game, move the RD IPF outside the game directory and restore the old IPF. To return to the default gamepad layout, move both versions’ IPFs out of the game directory.

### Controls

Hold the shoulder button or combination for the group you want, then press the face button for the slot. The columns follow the on-screen layout from left to right.

| Row | Far left | Left | Center | Right | Far right |
| --- | --- | --- | --- | --- | --- |
| Top | L1+L2 | L2+R1 | L2+R2 | L1+R2 | R1+R2 |
| Slot numbers | 21–24 | 25–28 | 29–32 | 37–40 | 33–36 |
| Bottom | L1 | L2 | L1+R1 | R2 | R1 |
| Slot numbers | 1–4 | 5–8 | 9–12 | 17–20 | 13–16 |

R1+R2 may also trigger Rest, and L1+L2 may trigger companion actions. Check your in-game hotkey settings if these shortcuts overlap. RD leaves `hotkey_joystick.xml` unchanged.

### Poses and chat macros

1. Unlock the quickslots in gamepad mode and right-click an empty slot. The title shows the buttons and slot number, such as `L1+L2 A (Slot 22)`.
2. Choose a square pose icon or select a row from the F8 chat macro list. Hover over an icon to see the pose name or over a row to read the full message. Select **Assign** to save the shortcut for this character. Assigning a shortcut never sends a message.
3. Use the usual combination of shoulder and face buttons. Right-click the slot to change or clear the shortcut.

The slot shows the pose icon or the same number key you see in F8. **The 0 key represents macro 10.**

**A macro with text sends a message when used.** Editing that row in F8 changes the next use. Empty rows do nothing. Pose-only rows play the pose silently. You can also assign a pose directly without using a macro row.

For example, assign macro 3 to slot 22, the bottom button of the top-left group. Press L1+L2 with A (× on PlayStation) to run it. If you hold L1+L2 until the Quick Action Board takes focus, the board takes priority.

After a map change or login, wait for the icons to return before using shortcuts. Native skills and items take priority and suspend conflicting shortcuts. If you later empty the slot, right-click it, review the suspended shortcut and select **Assign** to enable it again.

Bindings are saved in `addons/tpjoyext_rd/bindings_<CID>.txt`. The file contains no chat text. Disable hotkeyabilityforjoy before using these shortcuts. Its bindings are not imported automatically.

### Ability icons

Assign toggleable abilities through the standard game UI. When the game confirms a change, every matching gamepad icon brightens for ON or dims for OFF. The game's input delay between toggles stays in effect.

### Settings

Close the game before editing `addons/tpjoyext_rd/stg_tpjoyext_rd.lua`. If the game hasn’t created the file after the first launch, check that tpUtil is installed and that the `addons/tpjoyext_rd/` folder exists.

| Setting | Default on a fresh install | When enabled |
| --- | --- | --- |
| `RideOverRide` | `true` | Hold all four shoulder buttons and press △ / Y to mount or × / A to dismount. |
| `MsgBoxOK1` | `false` | Hold R1+R2 and press a face button to accept certain confirmation dialogs. |
| `AutoDisOma` | `false` | Automatically activates a Dispeller or a charm (お守り), preferring the Dispeller. |

The original addon disabled `MsgBoxOK2` at startup, so RD skips it during migration. To avoid confirming dialogs with the shortcut or using items automatically, set both `MsgBoxOK1` and `AutoDisOma` to `false`. Check these values after importing your old settings.
