# 原作と参考資料

## tpJoyExt RD

- 原作は TP＠黒猫亭さん（kuronekotei）の [tpJoyExt v0.2.5](https://github.com/kuronekotei/ToSAddon/tree/9b8abc939df81cd533926727d7a2ac408087559d/tpJoyExt) です。
- 原作者は[リポジトリの利用条件](https://github.com/kuronekotei/ToSAddon#ライセンス)で、同リポジトリのソースとリリースの使用、改変、頒布を認めています。
- RD 版の開発と保守を rinodrops が担当します。原作者やゲーム運営元による公式配布ではありません。
- [tpUtil](https://github.com/kuronekotei/ToSAddon/tree/master/tpUtil) は別途入手してください。

## ビルドツール

`tools/ipf.cjs` は [treeofsavior-ipf-tools](https://github.com/coronen/treeofsavior-ipf-tools) のファイル構造と [IPFUnpacker](https://github.com/r1emu/IPFUnpacker) のバイト変換処理を参考にした Node.js 用の実装です。

配布する IPF には RD 版の Lua と初期化用 XML だけが入ります。テストで参照するゲーム本体の Lua・XML、旧版の IPF、利用者の設定は同梱しません。
