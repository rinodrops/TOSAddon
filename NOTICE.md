# 原作と参考資料

## RD Mini Addons

- 原作は ajinorisan（norisan）さんの [Mini Addons v1.8.1](https://github.com/ajinorisan/TOSAddon-public/blob/758465233c9de97b41d7292fade02aba5ddb31c7/mini_addons/mini_addons/mini_addons.lua#L92-L95) です。[原作者の利用条件](https://github.com/ajinorisan/TOSAddon-public/blob/758465233c9de97b41d7292fade02aba5ddb31c7/README.md#L5-L10) は、作者名が norisan のアドオンの改変・再配布を認めています。
- pinnkoro さんの [Nexus Addons P v2.28.0](https://github.com/pinnkoro/TOSAddon/releases/tag/nexus_addons_p) の初期化の分離、PT 表示、[バフ一覧の抽出条件と保存形式](https://github.com/pinnkoro/TOSAddon/blob/65a887e996557bb78e1ee82ba4058f061b552341/nexus_addons_p/src/addons/mini_addons/buff_list/buff_list.lua)、ハードレイドの対象一覧、スキル錬成の補助、[所持品の等級判定](https://github.com/pinnkoro/TOSAddon/blob/65a887e996557bb78e1ee82ba4058f061b552341/nexus_addons_p/src/addons/mini_addons/inventory/inventory_open.lua#L211-L355)、グループと CH の切替、システム行とボス通知の識別、無効化時の復元を参考にしました。P 版の [MIT ライセンス全文](addons/mini_addons_rd/LICENSE) は、元の著作権表示を含めて配布 IPF 内の Lua にも収録しています。
- [Nexus Addons P v2.33.2](https://github.com/pinnkoro/TOSAddon/releases/tag/nexus_addons_p-v2.33.2) の[設定定義](https://github.com/pinnkoro/TOSAddon/blob/2dbcdf0c08fca9cfeb88397ef581f62e1b2af1e2/nexus_addons_p/src/addons/mini_addons/settings/definitions.lua)と[表示を戻す処理](https://github.com/pinnkoro/TOSAddon/pull/328)に合わせ、クポルポーション欄、PT 欄の幅、分離バフの背景を項目ごとに切り替えられるようにしました。
- rinodrops が独立した設定画面、読み取り専用の旧設定取り込み、現行 UI 向けの 50 項目と日本語・英語・韓国語の表示切り替えを実装・保守します。New Nexus Addons は併用確認の対象です。配布物に含めていません。

## RD tpJoyExt

- 原作は TP＠黒猫亭さん（kuronekotei）の [tpJoyExt v0.2.5](https://github.com/kuronekotei/ToSAddon/tree/9b8abc939df81cd533926727d7a2ac408087559d/tpJoyExt) です。
- 原作者は[リポジトリの利用条件](https://github.com/kuronekotei/ToSAddon#ライセンス)で、同リポジトリのソースとリリースの使用、改変、頒布を認めています。
- RD 版の開発と保守を rinodrops が担当します。原作者やゲーム運営元による公式配布ではありません。
- [tpUtil](https://github.com/kuronekotei/ToSAddon/tree/master/tpUtil) は別途入手してください。

## ObjectFinder

- 原作は Toukibi さんの [Clover Finder v2.0.1](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/Do-It-Yourself/With_ipf/CloverFinder) です。
- 2026年12月16日、rinodrops が検出処理、表示の後始末、設定移行、動作確認コマンドを改修しました。CloverFinder RD には原作と同じ [GNU GPL v3](addons/cloverfinder_rd/LICENSE) を適用します。
- 2026年12月26日、rinodrops が CloverFinder RD を ObjectFinder に改称し、地図への表示、種類別の接近時の通知、Addons メニューから開く設定画面を追加しました。同日、地図専用の7分類を追加し、走査タイマーを調整しました。さらに随伴する人形・クポルの除外、ドロップ品の取得修正、内部クラス名の診断、表示名の検索と地図上での強調表示を追加しました。部分一致と完全一致の両方を設定画面と `/finder` から利用できます。接近判定に失敗したときも地図を更新し、旧版との重複読み込みを知らせるようにしました。ライセンスは引き続き GNU GPL v3 です。
- 地図表示の着想は weizlogy さんの [Object Detector](https://github.com/weizlogy/tos/tree/7d7779e7b1307dc6c1a28faa922829241076bf0f/objectdetector) から得ました。現行クライアントの機能を使って独自に実装し、Object Detector のコード、設定、素材は配布物に含めていません。旧 Clover Finder や Object Detector との併用は避けてください。
- [対応ソース](addons/cloverfinder_rd/src/) とビルドツールを公開し、手動導入用 ZIP の `source/` にも収録します。

## RD Popup Quest Warp

- 原作は Toukibi さんの [Popup Quest Warp v1.0.1](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/PopupQuestWarp) です。
- 2026年12月19日、rinodrops がワープ条件、所持品更新、設定移行と表示処理を改修しました。[GNU GPL v3](addons/popupquestwarp_rd/LICENSE) を適用し、[対応ソース](addons/popupquestwarp_rd/src/) とビルド手段を手動導入用 ZIP にも収録します。

## SkipSwitch

カードブックの使用確認を省略する機能は、menimani さんの [FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) に着想を得ました。NPC 会話送りと個別の切り替えボタンを含め、rinodrops が独自に実装しました。FastRead のコードや素材は使用していません。

[FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) by menimani inspired the card book feature. rinodrops implemented SkipSwitch independently, including NPC dialogue advancement and the two toggle buttons. SkipSwitch uses no FastRead code or assets.

## ビルドツール

`tools/ipf.cjs` は [treeofsavior-ipf-tools](https://github.com/coronen/treeofsavior-ipf-tools) のファイル構造と [IPFUnpacker](https://github.com/r1emu/IPFUnpacker) のバイト変換処理を参考にした Node.js 用の実装です。

配布する IPF には各アドオンの Lua と初期化用 XML だけが入ります。テストで参照するゲーム本体の Lua・XML、旧版の IPF、利用者の設定は同梱しません。
