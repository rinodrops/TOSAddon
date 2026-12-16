# Tree of Savior Addons 💧

日本語 · [English](#english)

艶姫 (rinodrops)が Tree of Savior 向けに保守する非公式アドオンです。日本語環境で動作確認を行っています。英語・韓国語環境での動作報告も歓迎します。

すべてのアドオンのインストール時のファイル名に **💧** が入ります。原作を引き継いだ派生版には名前の末尾に **RD** を付けています。

## tpJoyExt RD

ゲームパッドのクイックスロットを上下2段に並べ、合計40枠を同時に使えます。L2＋R2 でページを切り替える代わりに、肩ボタンの組み合わせで使う枠を選びます。

| 画面上の位置 | 左端 | 左から2番目 | 中央 | 右から2番目 | 右端 |
| --- | --- | --- | --- | --- | --- |
| 上段 | L1＋L2 | L2＋R1 | L2＋R2 | L1＋R2 | R1＋R2 |
| 下段 | L1 | L2 | L1＋R1 | R2 | R1 |

**tpUtil は自動でインストールされません。** ゲームを終了し、先に Addon Manager で `tpUtil` を検索して別途インストールしてください。導入済みの場合はそのまま使えます。

旧 tpJoyExt をお使いの場合は設定をバックアップし、旧版の IPF だけを `data` の外に退避します。旧版との同時使用はできません。

- **Addon Manager**　`tpJoyExt RD` を検索してインストールします。
- **手動導入**　[Releases](https://github.com/rinodrops/TOSAddon/releases) の `tpjoyext_rd-v…-manual.zip` を展開し、`data` と `addons` をゲームの同名フォルダーにまとめます。

[使い方・設定の引き継ぎ](addons/tpjoyext_rd/README.md) ・ [変更履歴](addons/tpjoyext_rd/CHANGELOG.md) ・ [ビルドとテスト](docs/development.md)

原作は TP＠黒猫亭さんの [tpJoyExt v0.2.5](https://github.com/kuronekotei/ToSAddon/tree/9b8abc939df81cd533926727d7a2ac408087559d/tpJoyExt) です。[原作と参考資料](NOTICE.md)

## CloverFinder RD

金・銀・青・赤・エリート・チャレンジの対象を頭上のマークと音で知らせます。旧版の IPF を外し、設定フォルダーを残して切り替えます。`/clover test` で自分の頭上に4秒間マークを表示できます。

[導入とコマンド](addons/cloverfinder_rd/README.md) ・ [原作とライセンス](NOTICE.md#cloverfinder-rd)

## SkipSwitch

画面左の **SS** を押すと、2つのスイッチが開きます。**NPC** は文字を高速表示し、通常の台詞を自動で送ります。選択肢と確認は手動です。**BOOK** はカードブック使用時の確認を省略します。初期値はどちらも OFF。前提アドオンはありません。

カードブックの機能は menimani さんの [FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) に着想を得ました。SkipSwitch は rinodrops の独自実装です。

[導入とボタンの使い方・No Check との併用](addons/skipswitch/README.md)

## 連絡先

各アドオンの開発・保守は [rinodrops](https://github.com/rinodrops) が担当しています。

- ゲーム内チーム名　**艶姫**
- Discord　**Rino/艶姫**（ID `rinodrops`）

不具合のご連絡には、アドオン名、バージョン、発生したときの操作を添えていただけると助かります。

## リポジトリの構成

各アドオンのソースとテストは [addons/](addons/) にまとめています。フォルダー名は [addons.json](addons.json) の `file` と同じです。

| 場所 | 内容 |
| --- | --- |
| [addons/tpjoyext_rd/](addons/tpjoyext_rd/) | tpJoyExt RD の使い方と変更履歴。`src/` に Lua・XML、`tests/` にテストを収録 |
| [addons/cloverfinder_rd/](addons/cloverfinder_rd/) | CloverFinder RD の使い方、ソース、テスト、ライセンス |
| [addons/skipswitch/](addons/skipswitch/) | SkipSwitch の使い方、ソース、会話とアイテム使用のテスト |
| [tools/](tools/) | 各アドオンに共通の IPF・ZIP 作成ツール |
| [docs/](docs/development.md) | ビルド、テスト、新しいアドオンの追加手順 |

ビルドした IPF と ZIP は `_dist/` に出力し、配布時に [Releases](https://github.com/rinodrops/TOSAddon/releases) に掲載します。

---

## English

I’m 艶姫 (rinodrops). I maintain these unofficial addons for Tree of Savior. I test them with the game’s display language set to Japanese. Feedback from players using English or Korean is welcome.

Every installed filename includes **💧**. The **RD** suffix identifies forks.

### tpJoyExt RD for gamepads

tpJoyExt RD displays all 40 quickslots in two rows. Hold the shoulder buttons shown below and press a face button to use a slot. L2+R2 selects the middle group in the top row, so you can use both rows without switching pages.

| Row | Far left | Left | Center | Right | Far right |
| --- | --- | --- | --- | --- | --- |
| Top | L1+L2 | L2+R1 | L2+R2 | L1+R2 | R1+R2 |
| Bottom | L1 | L2 | L1+R1 | R2 | R1 |

**[tpUtil](https://github.com/kuronekotei/ToSAddon/tree/master/tpUtil) is not installed automatically.** Close the game, then search for `tpUtil` in Addon Manager and install it separately before installing tpJoyExt RD. Skip this step if you already have tpUtil.

If you already use tpJoyExt, [back up your settings and move the old IPF out of `data`](addons/tpjoyext_rd/README.md#switching-from-tpjoyext). The two versions cannot run together.

- **Addon Manager** — Search for `tpJoyExt RD` and install it.
- **Manual installation** — Download `tpjoyext_rd-v…-manual.zip` from [Releases](https://github.com/rinodrops/TOSAddon/releases). Extract it and merge the `data` and `addons` folders into the matching folders in your game directory.

[Installation, controls and settings](addons/tpjoyext_rd/README.md#english) · [Changelog (Japanese)](addons/tpjoyext_rd/CHANGELOG.md) · [Build and test guide (Japanese)](docs/development.md)

This fork is based on [tpJoyExt v0.2.5](https://github.com/kuronekotei/ToSAddon/tree/9b8abc939df81cd533926727d7a2ac408087559d/tpJoyExt) by TP＠黒猫亭. See [Credits and references (Japanese)](NOTICE.md).

### CloverFinder RD for special enemies

Get a marker and sound for gold, silver, blue, red, elite and challenge targets. Remove the old IPF and keep the original settings folder when switching. Use `/clover test` for a four-second preview on your character.

[Installation and commands](addons/cloverfinder_rd/README.md#english) · [Credits and license](addons/cloverfinder_rd/README.md#license)

### SkipSwitch

Click **SS** on the left to open the switches. **NPC** reveals text quickly and advances ordinary dialogue automatically. You make all choices and confirm decisions yourself. **BOOK** skips the card book confirmation. Both switches start OFF. No other addons are required.

I built SkipSwitch independently. The card book feature takes inspiration from [FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) by menimani.

[Installation, controls and using No Check](addons/skipswitch/README.md#english)

### Contact

[rinodrops](https://github.com/rinodrops) develops and maintains these addons.

- **In-game team name** — 艶姫
- **Discord** — Rino/艶姫 (username `rinodrops`)

When reporting a bug, please include the addon name, its version and what you were doing when the problem occurred.

### Repository layout

Each addon has a folder under [addons/](addons/) that matches its `file` value in [addons.json](addons.json).

| Path | Contents |
| --- | --- |
| [addons/tpjoyext_rd/](addons/tpjoyext_rd/) | User guide, changelog, Lua and XML files in `src/`, and tests in `tests/` |
| [addons/cloverfinder_rd/](addons/cloverfinder_rd/) | CloverFinder RD guide, source, tests and license |
| [addons/skipswitch/](addons/skipswitch/) | SkipSwitch guide, source and tests for dialogue and item use |
| [tools/](tools/) | Shared tools for building IPF and ZIP files |
| [docs/](docs/development.md) | Instructions for building, testing and adding addons (Japanese) |

The build tools save IPF and ZIP files to `_dist/`. You can find published versions on the [Releases page](https://github.com/rinodrops/TOSAddon/releases).
