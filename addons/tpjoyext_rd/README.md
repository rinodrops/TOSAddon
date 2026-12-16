# tpJoyExt RD 💧

日本語 · [English](#english)

TP＠黒猫亭さんの [tpJoyExt](https://github.com/kuronekotei/ToSAddon/tree/master/tpJoyExt) を、2026年12月の Tree of Savior クライアント更新に合わせて改修した非公式の派生版です。

日本語環境で動作確認を行っています。英語・韓国語環境での動作報告も歓迎します。

RD 版に関するお問い合わせは [rinodrops の連絡先](../../README.md#連絡先) をご覧ください。

## インストール

**tpUtil は自動でインストールされません。** 手動で RD 版を導入する場合も必要です。動作確認には v1.6.0 を使用しました。

1. ゲームを終了し、先に Addon Manager で `tpUtil` を検索して別途インストールしてください。導入済みの場合はそのまま使えます。
2. 旧版を使っていた場合は次の「旧版からの移行」を確認します。
3. Addon Manager で `tpJoyExt RD` を検索してインストールします。手動で導入する場合は、下記の ZIP を使います。
4. ゲームを起動してパッドに切り替え、画面下部に2段のスロットが表示されることを確認します。

手動で導入する場合は、[Releases](https://github.com/rinodrops/TOSAddon/releases) から `tpjoyext_rd-v…-manual.zip` をダウンロードして展開します。中の `data` と `addons` をゲームの同名フォルダーに**統合**し、既存のファイルは残してください。

v1.0.0 の配置例です。

```text
Tree of Savior (Japanese Ver.)/
├── data/
│   ├── __tputil-🐈-v1.6.0.ipf
│   └── _tpjoyext_rd-💧-v1.0.0.ipf
└── addons/
    └── tpjoyext_rd/
        └── stg_tpjoyext_rd.lua   （初回起動時に生成）
```

ZIP の展開時に 💧 を含むファイル名が読めない場合は、7-Zip または PowerShell の `Expand-Archive` をお使いください。

Releases の `tpjoyext_rd-v1.0.0.ipf` は Addon Manager が取得し、上記の名前に変更して配置するためのファイルです。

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

I test tpJoyExt RD with the game’s display language set to Japanese. Feedback from players using English or Korean is welcome.

For questions or bug reports about the RD version, [contact rinodrops](../../README.md#contact).

### Installation

**[tpUtil](https://github.com/kuronekotei/ToSAddon/tree/master/tpUtil) is not installed automatically.** It is required even if you use the manual ZIP. This release was tested with tpUtil v1.6.0.

1. Close the game, then search for `tpUtil` in Addon Manager and install it separately before installing tpJoyExt RD. Skip this step if you already have tpUtil.
2. If you already use tpJoyExt, follow the [migration steps](#switching-from-tpjoyext) below before installing RD.
3. Search for `tpJoyExt RD` in Addon Manager and install it. For manual installation, use the ZIP described below.
4. Start the game and switch to gamepad mode. You should see two rows of quickslots at the bottom of the screen.

For manual installation, download `tpjoyext_rd-v…-manual.zip` from [Releases](https://github.com/rinodrops/TOSAddon/releases) and extract it. **Merge** the `data` and `addons` folders into the matching folders in your game directory. Keep the existing folders and their contents.

After you launch the game with v1.0.0 for the first time, the files should look like this.

```text
Tree of Savior (Japanese Ver.)/
├── data/
│   ├── __tputil-🐈-v1.6.0.ipf
│   └── _tpjoyext_rd-💧-v1.0.0.ipf
└── addons/
    └── tpjoyext_rd/
        └── stg_tpjoyext_rd.lua   (created on first launch)
```

If the 💧 in the filename appears garbled, extract the ZIP with 7-Zip or PowerShell’s `Expand-Archive`.

Addon Manager downloads `tpjoyext_rd-v1.0.0.ipf` from Releases and renames it to the filename shown above.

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

### Settings

Close the game before editing `addons/tpjoyext_rd/stg_tpjoyext_rd.lua`. If the game hasn’t created the file after the first launch, check that tpUtil is installed and that the `addons/tpjoyext_rd/` folder exists.

| Setting | Default on a fresh install | When enabled |
| --- | --- | --- |
| `RideOverRide` | `true` | Hold all four shoulder buttons and press △ / Y to mount or × / A to dismount. |
| `MsgBoxOK1` | `false` | Hold R1+R2 and press a face button to accept certain confirmation dialogs. |
| `AutoDisOma` | `false` | Automatically activates a Dispeller or a charm (お守り), preferring the Dispeller. |

The original addon disabled `MsgBoxOK2` at startup, so RD skips it during migration. To avoid confirming dialogs with the shortcut or using items automatically, set both `MsgBoxOK1` and `AutoDisOma` to `false`. Check these values after importing your old settings.
