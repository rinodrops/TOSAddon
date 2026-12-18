# 原作と参考資料

## tpJoyExt RD

- 原作は TP＠黒猫亭さん（kuronekotei）の [tpJoyExt v0.2.5](https://github.com/kuronekotei/ToSAddon/tree/9b8abc939df81cd533926727d7a2ac408087559d/tpJoyExt) です。
- 原作者は[リポジトリの利用条件](https://github.com/kuronekotei/ToSAddon#ライセンス)で、同リポジトリのソースとリリースの使用、改変、頒布を認めています。
- RD 版の開発と保守を rinodrops が担当します。原作者やゲーム運営元による公式配布ではありません。
- [tpUtil](https://github.com/kuronekotei/ToSAddon/tree/master/tpUtil) は別途入手してください。

## CloverFinder RD

- 原作は Toukibi さんの [Clover Finder v2.0.1](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/Do-It-Yourself/With_ipf/CloverFinder) です。
- 2026年12月16日、rinodrops が検出処理、表示の後始末、設定移行、動作確認コマンドを改修しました。CloverFinder RD には原作と同じ [GNU GPL v3](addons/cloverfinder_rd/LICENSE) を適用します。
- [対応ソース](addons/cloverfinder_rd/src/) とビルドツールを公開し、手動導入用 ZIP の `source/` にも収録します。

## Popup Quest Warp RD

- 原作は Toukibi さんの [Popup Quest Warp v1.0.1](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/PopupQuestWarp) です。
- 2026年12月19日、rinodrops がワープ条件、所持品更新、設定移行と表示処理を改修しました。[GNU GPL v3](addons/popupquestwarp_rd/LICENSE) を適用し、[対応ソース](addons/popupquestwarp_rd/src/) とビルド手段を手動導入用 ZIP にも収録します。

## SkipSwitch

カードブックの使用確認を省略する機能は、menimani さんの [FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) に着想を得ました。NPC 会話送りと個別の切り替えボタンを含め、rinodrops が独自に実装しました。FastRead のコードや素材は使用していません。

[FastRead](https://github.com/menimani/TOSAddon/tree/main/fastread) by menimani inspired the card book feature. rinodrops implemented SkipSwitch independently, including NPC dialogue advancement and the two toggle buttons. SkipSwitch uses no FastRead code or assets.

## ビルドツール

`tools/ipf.cjs` は [treeofsavior-ipf-tools](https://github.com/coronen/treeofsavior-ipf-tools) のファイル構造と [IPFUnpacker](https://github.com/r1emu/IPFUnpacker) のバイト変換処理を参考にした Node.js 用の実装です。

配布する IPF には各アドオンの Lua と初期化用 XML だけが入ります。テストで参照するゲーム本体の Lua・XML、旧版の IPF、利用者の設定は同梱しません。
