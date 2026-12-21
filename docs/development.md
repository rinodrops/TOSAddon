# ビルドとテスト

リポジトリのルートで実行します。ビルドには Node.js 22.2 以降、テストには LuaJIT を含む Neovim が必要です。追加の npm パッケージは使いません。

## 配布ファイル

```powershell
node tools/build.cjs tpjoyext_rd
```

[addons.json](../addons.json) の `file` を識別子（`<id>`）として、`addons/<id>/src/` から Lua と XML を読みます。IPF を生成後に再展開し、エントリー名、サイズ、CRC、ソースとの一致を調べます。引数を省略するとカタログ全体をビルドします。

リポジトリの [addons/](../addons/) は開発用です。ゲーム側の `addons/` には設定ファイルを置きます。手動で導入する際は、配布用 ZIP 内の `data/` と `addons/` を使ってください。

手動インストール用の ZIP も作るときは PowerShell で次のコマンドを使います。IPF のビルドと ZIP 内のファイル名・ハッシュの確認も行います。

```powershell
./tools/manual.ps1 tpjoyext_rd
```

| 生成物 | 用途 |
| --- | --- |
| `_dist/tpjoyext_rd-v1.0.0.ipf` | Addon Manager が Releases から取得するファイル |
| `_dist/tpjoyext_rd-v1.0.0.ipf.sha256` | IPF のチェックサム |
| `_dist/tpjoyext_rd-v1.0.0-manual.zip` | 手動インストール用。IPF と空の設定フォルダーを収録 |
| `_dist/manual/_tpjoyext_rd-💧-v1.0.0.ipf` | ゲーム内でのファイル名を使ったローカル確認用 |

## テスト

```powershell
node addons/tpjoyext_rd/tests/test.cjs
```

再ビルドした IPF の Lua を読み込み、設定の移行、上下段の配置、5つの複合キー表示、全40枠の割り当てと点灯を検証します。入力は新旧2方式です。ほかに乗降、休憩、変身用スロットへの切り替えを確認します。実行ファイルが PATH にない場合は環境変数 `NVIM_EXE` に Neovim のパスを指定してください。

ゲーム本体と組み合わせる追加テストは、クライアント終了後にインストール先を第1引数に指定します。

```powershell
node addons/tpjoyext_rd/tests/test.cjs "C:\Program Files (x86)\Steam\steamapps\common\Tree of Savior (Japanese Ver.)"
```

手元の `patch/417421_001001.ipf` の XML と `patch/417723_001001.ipf` の Lua を読み取り、非表示中に保留された更新がパッド表示時に一度だけ実行されることを確認します。このテストは対象パッチを保持する環境向けです。ゲームの操作やインストールは行いません。

実機では再ログイン、キーボードからパッドへの切り替え、マップ移動の後に上下段のアイコンとキー名を確認し、両段のスキルを実際に使ってください。

## CloverFinder RD のビルドとテスト

```powershell
node addons/cloverfinder_rd/tests/test.cjs
node addons/cloverfinder_rd/tests/test.cjs "C:\Program Files (x86)\Steam\steamapps\common\Tree of Savior (Japanese Ver.)"
./tools/manual.ps1 cloverfinder_rd
```

1行目は生成した IPF から Lua を取り出し、6種類の表示、敵の消滅、バフの遅延、通知の重複防止、設定移行を検証します。2行目では追加で手元のパッチ 380473、417421、417551 の表示部品と位置決め関数を使います。ゲームへの入力やチャット送信はありません。

実機では旧版の IPF を外してから `/clover test` と `/clover status` を確認します。実際の検出は対象のいるフィールドで別途確認します。ZIP の `source/` 直下から `node tools/build.cjs cloverfinder_rd` で IPF を再作成できます。

## Popup Quest Warp RD のビルドとテスト

```powershell
node addons/popupquestwarp_rd/tests/test.cjs
node addons/popupquestwarp_rd/tests/test.cjs "C:\Program Files (x86)\Steam\steamapps\common\Tree of Savior (Japanese Ver.)"
./tools/manual.ps1 popupquestwarp_rd
```

生成済み IPF の Lua に模擬セッションを接続し、残数の変化、複数の束、ロック・期限切れ、マップ移動、行き先の変更、操作の重複、旧設定の読み込みを検証します。ゲームのパスを付けるとパッチ 417421 と 417723 のクエスト判定、確認画面、アイテム使用処理もテストします。移動と消費の要求は模擬環境内で記録します。

実機では矢印にカーソルを合わせ、標準のクエスト表示と一覧、所持品と残数を照合します。星、街の展開、右クリック、再起動後の設定も確認します。手動導入用 ZIP の `source/` には対象アドオンだけのカタログを収録し、その直下で `node tools/build.cjs popupquestwarp_rd` を実行すると IPF を再作成できます。

## SkipSwitch のビルドとテスト

```powershell
node tools/test_catalog.cjs
node tools/build.cjs skipswitch
node addons/skipswitch/tests/test.cjs
node addons/skipswitch/tests/test.cjs "C:\Program Files (x86)\Steam\steamapps\common\Tree of Savior (Japanese Ver.)"
./tools/manual.ps1 skipswitch
```

カタログのテストでは独自名と派生版名の混在、接尾辞の不一致、空名、不正な識別子、重複、配布情報の誤りを検査します。

SkipSwitch のテストでは IPF 内の Lua を使い、ボタンの全4通り、会話中の切り替え、重複イベント、選択画面やマップ移動での停止、カードブックの使用判定を検証します。No Check の動作を模擬し、読み込み順も入れ替えます。ゲームのパスを渡すと、追加でパッチ 402785 と 417723 の会話・アイテム処理を読み込みます。どちらもゲームへの入力やアイテム消費はありません。

設定のテストでは一時フォルダーに JSON を書き込み、新しい Lua 環境でスイッチの全4通りとパネルの表示状態・位置を復元します。解像度変更、破損ファイル、書き込み失敗も検査します。ゲームのパスを渡すと `release/lua/json_imc.lua` でも同じ検査を行います。

実機では旧 FastRead を外し、SS タブを開いて NPC の ON / OFF を切り替えます。通常の会話で文字表示とページ送りが速くなること、倉庫番の挨拶後はプレイヤーが選ぶまで止まることを確認します。タブを折りたたんでも設定が変わらず、背後の UI を操作できることも確認します。NPC を ON、BOOK を OFF にしてパネルを動かし、ゲーム再起動とキャラクター変更の後も同じ状態であることを確認します。実物のカードブックは不要です。

## VakarineSwitch のビルドとテスト

```powershell
node addons/vakarineswitch/tests/test.cjs
node addons/vakarineswitch/tests/test.cjs "C:\Program Files (x86)\Steam\steamapps\common\Tree of Savior (Japanese Ver.)"
./tools/manual.ps1 vakarineswitch
```

IPF の Lua に模擬セッションを接続し、スイッチ8通り、13枠の装備順、ネックレスの現物確認、戦闘中の中断、遅延、復元、バフの識別、設定保存を検査します。武器は装備画面の選択先と戦闘用のセットを分け、2番セットの同時解除と個別解除、所持品の反映遅延、主武器2で停止した旧版の復元記録、一部を手動で戻した場合も検査します。

チーム配布済みの ZIP と IPF は保持します。VakarineSwitch は修正版を配布するたびにパッチ番号を1つ上げ、`addons.json` のバージョンとタグ、日英の案内、テストのファイル名を合わせます。

ゲームのパスを渡すとパッチ 417421、417551、417723 の画面範囲取得・武器セット選択・装備・復讐計算の関数とゲーム付属の JSON 処理でも検査します。旧位置の移行、キャラクター変更、固定中の解像度変更、同一マップでの再初期化と自動着脱の重複防止も検査します。サーバーの応答は模擬しており、実際の装備やバフは変更しません。実機での確認項目は[テスト版の案内](../addons/vakarineswitch/README.md)を参照してください。

マップ移動テストでは `GAME_START_3SEC` を遅らせ、通知前の HP・装備取得、自動着脱の重複、準備確認の回数と期限、戦闘や手動操作による取り消しを検査します。例外と書き込み失敗も模擬し、診断ログの内容と復元記録の保持を確認します。テスト用のログはメモリ内に保存します。

バラックに戻ると Lua の状態が残っていても吹き出しや設定画面が破棄されることがあります。テストでは古い画面へのアクセスを例外にして、次のキャラクターの設定読み込み、登録したネックレスでの再装着、未復帰警告の再表示を検査します。

手動の鎧ボタンは、自動スイッチと小瓶の全8通りで通常のネックレスからアニマスへ直接替わることを検査します。ネックレスの除外、候補不足・重複、着脱中の候補消失、戦闘、タイムアウト時の復元も検査します。レイド入場時の自動着脱は別にテストします。

右クリック設定では、表示と実際の着脱で通常のネックレスの選択が一致することを検査します。装備の必要レベルは `UseLv` で比較し、手動登録、同率、レベル不明、所持品変更、装備不可を区別します。折りたたみ、ページ切り替え、画面端の配置、試聴の再生要求と保存失敗時の動作も検査します。ゲーム内の表示と実際の音は実機で確認してください。

## Mini Addons RD のビルドとテスト

```powershell
node addons/mini_addons_rd/tests/test.cjs
node addons/mini_addons_rd/tests/test.cjs "C:\Program Files (x86)\Steam\steamapps\common\Tree of Savior (Japanese Ver.)"
./tools/manual.ps1 mini_addons_rd
```

通常の試験では生成した IPF から Lua を読み戻し、Nexus がない状態で 17 項目を確認します。スイッチは標準のスキル特性用チェックボックスを使います。共通設定の歯車（`option_icon`）、タブの下線と選択表示（`fullwhite`）、差分一覧のスクロールバーもクライアントの定義と照合します。全タブと取り込み画面の操作領域、画面端での座標補正、別窓と商店のサイズ、ツールチップを検証します。

表示サイズは小・標準・大の順に `ui_scale` に 100・115・130 を保存します。新規アカウントは標準で開始します。更新時やバックアップからの復旧時は保存値を使い、旧 RD の値が欠落または無効なら従来の小を維持します。日本語・英語・韓国語で設定名、選択肢と選択状態を照合し、サイズの切り替えと再読み込みを試験します。

単体版と P 版の選択、全 17 機能とズーム値と PT バフ一覧の一括取り込み、取消、壊れた設定の保護、保存失敗後の再試行、別アカウント、マップ移動、一括停止、他のスキンの維持、任意の 1 機能が失敗した場合の分離も検証します。

PT バフは単体版の `buffs.json` と P 版の `mini_addons_buffs.lua` を読み取り、後者がない場合は P 版の `mini_addons_buffs.json` を確認します。数値 ID と 0・1 の対応だけを解析し、Lua は実行しません。バフのみの移行、検索、選択と解除、空の選択、破損した一覧からの保護を試験します。既存の設定形式に `party_buff` と選択 ID を数値順に連結した `party_ids` を追加しました。両方とも省略可能です。

選択ウィンドウは 3 言語・3 サイズで試験します。選択 68 件の 3 ページ、全 2,418 件の 101 ページ、長い名前の末尾とツールチップ、同名の ID、検索の解除、画面サイズ変更時の列数・行数、元画面への復帰を検証します。「PT で見た」の候補は通常バフの ID だけをメモリーに保持し、一覧更新時に反映します。フィルター OFF、一括停止、キャラクター変更、バラック移動による履歴の違いを確認します。模擬試験の文字幅は概算です。ゲーム内では検索欄の日本語入力、文字の省略位置、スイッチの見え方と Esc の動作も確認してください。

クライアントを指定した試験では標準の PT バフ描画と配置処理を読み出し、バフが表示枠を超える場合、重複数・残り時間・ツールチップ、デバフとの位置関係、別マップ、離脱、一括停止、幅の復元を検証します。実機では PT 加入後、表示したいバフを一つ外して戻し、スイッチ OFF と一括停止で標準表示に戻ることを確認してください。

ゲーム終了中はインストール先を第 1 引数に指定すると、パッチ 367699、378067、389073、417421、417551、417723、417731 の標準部品・関数とクライアントの JSON 処理を追加で照合します。新しい商店メニューの 3 つの表示名と標準関数の対応、復活ボタン、レイド記録の寸法とリボン・タイム欄の位置、ペットメニューの種別も照合します。レイド記録は標準の記録通知と描画関数を模擬環境で呼び、個人記録、新記録の表示、遅れて届くフレンド記録と位置復元を確認します。標準のエフェクト濃度 3 種類のキャラクター別保存、CH 名と混雑度の表示、コロニーの復活タイマーは標準 Lua の一部を模擬環境で実行して調べます。New Nexus があれば Indun Panel と Separate Buff Custom の対象関数を抽出して、前後両方の読み込み順を確認します。プレイ中は事前に退避した `client.json.gz` と `addons.json.gz` が入ったフォルダーも指定できます。どちらも展開後はエントリー名をキー、`src` にテキストを持つオブジェクトを値とする JSON です。ゲーム資産はコミットしません。

レリックの表示は、名前、称号、ギルド、MiniGaugeText の SP 数値、表示領域不足と復帰を模擬します。実機では、各サイズのスイッチの状態、文字の見切れとクリック範囲、クエスト開始・完了、PT メンバーの移動・離脱、レリックの有無、分離バフの背景復元、ズーム変更後のマップ移動、キャラクターごとのオートキャスト、街の商店ボタンを閉じた後の動作、パッド時の復活窓と Indun Panel の設定維持を確認します。自動試験は描画位置やゲーム内のマウス操作を検証しません。

## アドオンを追加するとき

1. 派生版は `CloverFinder RD` と `cloverfinder_rd` のように表示名と識別子の両方に接尾辞を付け、原作の配布条件を確認して出典を記載します。独自開発は `SkipSwitch` と `skipswitch` のように両方の接尾辞を省きます。識別子は英小文字で始め、英小文字・数字・アンダースコアだけを使います。`unicode` は共通で 💧 です。
2. `addons/<id>/src/<id>.lua` と `addons/<id>/src/<id>.xml` を配置します。フレーム名、初期化関数名、設定フォルダーは識別子に合わせます。
3. [addons.json](../addons.json) に項目を追加します。バージョンはアドオンごとに管理し、タグを `<id>-vX.Y.Z` とします。
4. [Addon Manager の実装](https://github.com/MizukiBelhi/Addon-Manager/blob/master/Source/AddonManager/DownloadManager.cs)は表示名を小文字にしたフォルダーの README を優先し、取得できない場合はルートの README を表示します。ルートから各アドオンの導入手順にたどれるようにします。
