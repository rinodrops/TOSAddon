# ObjectFinder 💧

日本語 · [English](#english) · [한국어](#한국어) · [License](#license)

**ObjectFinder v2.1.0（旧 CloverFinder RD）** は、希少な特殊モンスター（クローバーモンスター）を地図に表示し、近づくと頭上のマークと音で知らせます。通常モンスターや NPC、ドロップ品なども地図に追加し、名前で探せます。

右下の書類アイコンで **Addons → ObjectFinder** を選びます。`/finder` と `/clover` でも開けます。 たとえば「検出対象」で通常モンスターの地図表示を ON にして `/finder ポポ` と入力すると、地図上の「ポポリオン」などに水色の枠が付きます。

Toukibi さんの [Clover Finder v2.0.1](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/Do-It-Yourself/With_ipf/CloverFinder) をもとにした非公式の派生版です。

## 導入と移行

1. ゲームを終了し、更新前の IPF と設定をバックアップします。旧 Clover Finder と Object Detector は通知やマークが重複するため、各 IPF を `data/` の外に退避してください。重複を検知すると注意を表示します。ファイルは自動で削除しません。
2. **Addon Manager** で ObjectFinder を導入します。CloverFinder RD v1 をお使いの場合は既存の登録を更新してください。識別名は `cloverfinder_rd` のままです。
3. **手動導入** の場合は ZIP の `data/` と `addons/` をゲームの同名フォルダーに統合します。更新時は本アドオンの旧 IPF を退避し、`_cloverfinder_rd-💧-v2.1.0.ipf` に入れ替えます。`source/` のコピーは不要です。どちらの方法でも、Addon Manager が提供する `release/lua/acutil.lua` と `release/lua/json.lua` が必要です。

**設定の引き継ぎ**　`addons/cloverfinder_rd/setting.json` はそのまま残します。v1 の検出状態、言語、PT 通知を維持し、初回の設定変更時に旧形式のファイルを `setting.json.v1.bak` に退避します。新規導入時は検出 ON、PT 通知 OFF です。ObjectFinder の設定がない場合は原作の `addons/cloverfinder/setting.json` から上記の3項目を読み込みます。**以前の PT 通知が ON なら引き継ぎ後も ON です。**

**復旧・削除**　設定が読み取れないときは保存と PT 通知を停止します。ゲームを終了し、現ファイルを退避して正常な `setting.json.bak` を `setting.json` に戻してください。v1 に戻す場合は v2 の IPF を退避し、v1 の IPF と更新前の設定を戻します。削除する場合は Manager でアンインストールするか、手動導入した本アドオンの IPF を退避します。Manager は設定フォルダーも削除する場合があります。再導入用の設定は削除前に別の場所にコピーしてください。

## 表示と通知

- 「特殊モンスター」では、種類ごとに「接近時の通知」と「地図への表示」を切り替えます。初期設定では6種すべてで両方が有効です。地図上で見つけても、接近するまで音や PT 通知は出ません。
- 「検出対象」では、通常モンスター、ボス、NPC、ルーツクリスタル、宝箱、ドロップ品、他プレイヤーの地図表示と点滅を個別に切り替えます。初期設定はすべて OFF です。点滅だけを ON にしても表示は始まりません。特殊モンスターは「特殊モンスター」タブの指定を優先します。
- 新しい7種はいずれも地図専用です。マークにカーソルを合わせると種類と取得できた名前が表示されます。自分、ペット、随伴する人形・クポルと識別できた NPC、隠密中と判定したプレイヤーや判定できないプレイヤーは除外します。宝箱やドロップ品など、マップやクライアントの情報によっては表示できない対象があります。
- 「表示」ではミニマップとエリアマップへの表示、頭上マークを切り替えます。「通知」では効果音と PT 通知を切り替え、マークと音をテストできます。歯車から検出全体の開始・停止、表示サイズ、言語を変更できます。
- 地図にはクライアントが取得できる範囲の対象だけを表示します。PvP・コロニー戦では検出を停止します。

| 対象 | マーク |
| --- | --- |
| 金色・銀色 | 宝石箱。背景の色で区別します |
| 青色 | 経験値 |
| 赤色 | 仲間の呼び出し |
| エリート | フィールドボス |
| チャレンジモード | ダンジョン入口 |

### マーカーの色を変える

1. `/finder` で「検出対象」または「特殊モンスター」を開き、変更したい種類の左端の色見本をクリックします。ボスや宝箱はアイコンの上からでも選べます。
2. 60 色から選ぶか、「カラーコード」に `#B52238` のような 6 桁の 16 進数を入力します。先頭の `#` は省略できます。入力途中は最後に選んだ有効な色を表示します。
3. ミニマップで、左の「変更前」と右の「変更後」を比べます。見本は点滅せず、対象が近くにいないときや、その種類の地図表示が OFF のときも出ます。実際に表示中のマーカーにも両方の地図で候補色が反映されます。
4. 「決定」または入力欄で Enter を押すと、その種類の色を保存します。「初期色に戻す」で元の配色を試してから決定することもできます。「キャンセル」、窓を閉じる操作、マップ移動で未保存の変更を取り消します。

見本が出ないときは「表示」の「ミニマップ」と検出が ON か確認してください。ミニマップを閉じているとき、検出が制限される場所、見本を置く余白がないときは設定窓の中で比較できます。

### 名前で探す

1. 「検出対象」または「特殊モンスター」で、探す種類の「地図への表示」を ON にします。
2. 「検索」で、地図のマークにカーソルを合わせたときに表示される名前の一部を入力し、Enter を押すか「検索」を選びます。設定画面を開かずに `/finder ポポ` でも検索できます。
3. `ポポ` なら「ポポリオン」と「赤いポポリオン」の両方が対象です。完全一致で探すときは `"ポポリオン"` のように半角の二重引用符で囲みます。英字の大文字と小文字を区別し、記号は文字どおりに扱います。
4. 一致したマークには水色の枠が付き、ほかのマークはそのまま残ります。「解除」、空欄での検索、または `/finder clear` で枠を消します。

「検索」からも各地図の表示を切り替えられます。「地図上の一致数」は表示中の両地図を合わせた件数です。同じ対象は1件として数えます。エリアマップを閉じている間はミニマップに映っている分だけを数えます。`/finder status` の `Matches` でも件数を確認できます。設定を閉じても検索は続きます。検索欄とコマンドの検索語は共通で、アドオンはファイルに保存しません。

`/finder status` など既存のコマンドを優先します。同名の対象は `/finder "status"` で探せます。コマンド内の連続した半角空白は1つになります。チャット欄からのコマンドはゲームのチャット処理にも渡ります。履歴や他の人への表示を避けたい場合は「検索」タブを使ってください。

## コマンド

| 入力 | 動作 |
| --- | --- |
| `/finder` ・ `/clover` | 設定を開きます |
| `/finder ポポ` | 表示名に「ポポ」を含む対象を強調します |
| `/finder "ポポリオン"` | 表示名が「ポポリオン」と完全に一致する対象を強調します |
| `/finder clear` | 検索を解除します |
| `/finder status` | メニューの登録、通知のずれ、広域の取得回数、地図上のマーク数と処理時間を確認します |
| `/finder inspect` | 周囲の内部クラス名と除外理由を手元に表示します |
| `/finder test` | 自分の頭上と表示中の地図でマークを確認します |
| `/clover on` ・ `/clover off` | 検出を開始・停止します。停止時にマークを消します |
| `/clover party on` ・ `/clover party off` | 検出をパーティーチャットに通知するか切り替えます |
| `/clover jp` ・ `/clover ja` ・ `/clover en` ・ `/clover kr` | 表示と通知を日本語・英語・韓国語に切り替えます |
| `/clover test` | 自分のキャラクターで表示と音を確認します |
| `/clover status` | 検出状態、走査回数、周囲の敵の数、検出数、エラー数を表示します |
| `/clover reset` | 初期設定に戻します。パーティー通知も無効になります |
| `/clover ?` | コマンド一覧を表示します |

## 動作確認とトラブルシューティング

ログイン直後やマップ移動後に `/finder status` を実行してください。正常なら `Addons OK` と通知マーク3件のずれ `0,0 / 0,0 / 0,0` が表示されます。次に `/finder test` を実行し、4秒以内に M を押すと、初期設定では自分の位置に金色のマークがあるか両地図で確認できます。テストで PT 発言は行いません。

走査の確認には、ミニマップを表示して10秒ほど待ち、`/finder status` を実行します。接近判定は `near 4.0 Hz`、広域取得は `wide 2.0 Hz` が目安です。`Timer ticks` はタイマーの呼び出し回数、`FPS scans` は画面更新イベントから実行した走査回数です。地図の表示先や対象をすべて無効にすると広域取得は止まります。新しい分類を ON にすると、その分類で拾った対象数も表示されます。画面外の対象も件数に含まれます。

自分についてくる点が残る場合は、周囲に NPC が少ない場所で `/finder inspect` を実行してください。装着中の人形・クポルの内部名と、周囲の対象の距離・内部名・陣営・判定を最大6件表示します。`excluded doll` と `excluded kupole` は除外済み、`npc` は NPC 判定です。結果は手元のチャット欄にだけ表示し、PT への送信やファイルへの保存は行いません。

ドロップ品の確認時は「検出対象」でドロップ品を ON にして、地面に品がある間に `/finder status` を実行します。`Source base` はドロップ品を含む取得方法が使えたことを示します。実際に検出できたかは `item` の件数と地図上の白い点を確認してください。

日本語クライアントでは、通常モンスター、NPC、ドロップ品、人形・クポルの除外、名前検索とテストマークを確認しました。**特殊モンスター6種の接近通知は模擬試験で確認しました。** テストマークで確認できるのは表示と音です。ボス、ルーツクリスタル、宝箱、他プレイヤーの隠密時の非表示、PvP・コロニー戦での休止も実機での確認が限られています。

敵が現れた直後は0.25秒ごとに確認し、判定できなかった敵もその後2秒ごとに再確認します。範囲外に出た敵が戻ると、再び通知することがあります。問題の報告には、マップ名と `/finder status` の結果を添えて[ご連絡ください](https://github.com/rinodrops/TOSAddon#連絡先)。

---

## English

**ObjectFinder v2.1.0 (formerly CloverFinder RD)** marks rare special monsters on the minimap and area map. When you get close, it plays a sound and displays a marker above the monster. You can also add objects to the maps and search by name.

Open **Addons → ObjectFinder** from the document icon at the bottom right, or enter `/finder` or `/clover`. To try a search, enable **Monsters** under **Objects**, then type `/finder Kepa`.

This unofficial fork of [Clover Finder v2.0.1 by Toukibi](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/Do-It-Yourself/With_ipf/CloverFinder) detects gold, silver, blue, red, elite and challenge targets. Gold and silver share a jewel box icon with different backgrounds.

### Installation and migration

1. Close the game and back up your current IPF and settings. Move the original Clover Finder and Object Detector IPFs out of `data/` to prevent duplicate alerts or markers. ObjectFinder warns when it detects these addons but leaves their files alone.
2. In **Addon Manager**, install ObjectFinder or update the existing CloverFinder RD entry. The ID remains `cloverfinder_rd`.
3. For a **manual installation**, merge the ZIP’s `data/` and `addons/` folders into the matching game folders. When upgrading, move the previous ObjectFinder or CloverFinder RD IPF out of `data/` and use `_cloverfinder_rd-💧-v2.1.0.ipf`. Keep `source/` outside the game directory. Both methods require `release/lua/acutil.lua` and `release/lua/json.lua` from Addon Manager.

**Settings** — Keep `addons/cloverfinder_rd/setting.json`. ObjectFinder retains your v1 detection, language and party chat settings. It backs up the v1 file as `setting.json.v1.bak` on the first change. Detection starts on and party chat starts off for new users. If ObjectFinder has no settings, it imports these three preferences from the original `addons/cloverfinder/setting.json`. **Previously enabled party chat stays on.**

**Recovery and removal** — Unreadable settings disable saving and party alerts. Close the game, set the damaged file aside and restore a valid `setting.json.bak` as `setting.json`. To roll back, move the v2 IPF out of `data/` and restore both your v1 IPF and your previous settings. To uninstall, use Addon Manager or move the manually installed IPF out of `data/`. Addon Manager may also remove the settings folder. Back it up elsewhere before uninstalling if you plan to use it again.

### Display and alerts

Under **Special monsters**, nearby alerts and map markers start on for all six types. You can change each option independently. Distant sightings are silent. Use **Display** for the minimap, area map (M) and overhead markers. Use **Alerts** for sound and party chat. The gear opens detection, UI size and language settings. Only objects available to the client can appear. Detection pauses in PvP and Colony Wars.

In **Objects**, enable map markers and blinking separately for monsters, bosses, NPCs, root crystals, chests, drops and other players. All start off. These categories never send alerts. Special monster settings take precedence. Hover over a marker for details. Some objects may be unavailable on certain maps. The addon excludes your character, pets and players identified as hidden or whose visibility cannot be determined.

### Change marker colors

1. Enter `/finder`, open **Objects** or **Special monsters**, and click the color swatch beside a type. You can also click the icon on the swatch.
2. Choose one of 60 colors or enter a six-digit hex code such as `#B52238` in **Color code**. The leading `#` is optional. The last valid color stays visible while you type.
3. Compare **Before** on the left with **After** on the right of the minimap preview. Both samples stay steady even if the type blinks, is turned off, or has no objects nearby. Matching markers on both maps also preview the new color.
4. Click **Apply** or press Enter in the field to save the color for that type. **Default color** previews the original color. Click **Cancel**, close the window, or change maps to discard unsaved changes.

If the samples are missing, check **Display → Minimap** and **Detection**. You can still compare colors in the settings window when the minimap is closed, detection is restricted, or there is too little space for both samples.

### Name search

Under **Objects** or **Special monsters**, enable map markers for the categories you want to search. In **Search**, enter part of the name shown when you hover over a marker. Press Enter or select **Search**. You can also type `/finder Kepa` without opening settings. For an exact match, enter `"Blue Kepa"` in the search field or type `/finder "Blue Kepa"` in chat. Both modes are case-sensitive and treat punctuation literally. Matches get a turquoise outline. Other markers stay visible. Select **Clear**, submit an empty field or type `/finder clear` to remove the outlines.

You can switch either map on or off from **Search**. The total counts each matching object once across the visible maps. See `Matches` in `/finder status` for the same breakdown. Closing settings keeps the search active. The search field and command share the same query. The addon does not save it to disk.

Existing commands take priority. To search for a name such as `status`, use `/finder "status"`. Commands collapse repeated spaces into one. Commands also pass through the game's chat handler. Use the **Search** tab to keep your query out of chat and its history.

### Commands

| Command | Action |
| --- | --- |
| `/finder` or `/clover` | Open settings. |
| `/finder Kepa` or `/finder "Blue Kepa"` | Highlight partial or exact name matches. |
| `/finder clear` | Clear the search. |
| `/finder status` | Check registration, badge offsets, scans, map counts and errors. |
| `/finder inspect` | Inspect nearby objects and exclusions locally. |
| `/finder test` | Preview the overhead marker, sound and markers on open maps. |
| `/clover on` or `/clover off` | Start or stop detection. Stopping clears the markers. |
| `/clover party on` or `/clover party off` | Enable or disable party chat notifications. |
| `/clover jp`, `/clover ja`, `/clover en` or `/clover kr` | Switch the interface and notifications to Japanese, English or Korean. |
| `/clover test` | Preview the marker and sound on your character. |
| `/clover status` | Show the current state, scan count, nearby enemy count, detections and errors. |
| `/clover reset` | Restore defaults, including turning off party chat. |
| `/clover ?` | Show the available commands. |

### Verification and troubleshooting

After logging in or changing zones, run `/finder status` before opening settings. Look for `Addons OK` and `0,0 / 0,0 / 0,0`. Run `/finder test` and press M within four seconds to check the gold marker at your position on both maps. The test never sends a party message.

With the minimap visible, wait about ten seconds and run `/finder status`. Expect about 4 Hz for nearby checks and 2 Hz for wide scans. The report also shows timer callbacks, scans initiated by the FPS event and counts for enabled categories.

The NPC filter excludes recognized follower dolls and Kupoles. If a point follows you, run `/finder inspect` away from other NPCs. It lists equipment classes and up to six nearby non-player objects with their distance, internal class, faction and classification. Results stay in local chat. To test drops, check `Source base` and the `item` count in `/finder status` while an item is on the ground.

Live checks on the Japanese client covered regular monsters, NPCs, drops, doll and Kupole filtering, search and preview markers. **Nearby alerts for the six rare monster types were tested with simulated encounters.** The preview checks the display and sound only. Live coverage of bosses, root crystals, chests, hidden players, PvP and Colony Wars is limited.

New enemies are checked every 0.25 seconds, then every two seconds if detection is delayed. Enemies that leave the area and return may trigger another alert. Please include the map name and the output of `/finder status` when [reporting a problem](https://github.com/rinodrops/TOSAddon#contact).

---

## 한국어

**ObjectFinder v2.1.0**(이전 이름 CloverFinder RD)은 희귀한 특수 몬스터를 미니맵과 지역 지도에 표시합니다. 가까이 다가가면 몬스터 머리 위에 표시가 나타나고 알림음이 울립니다. 일반 몬스터, NPC, 드롭 아이템 등도 지도에 표시하고 이름으로 찾을 수 있습니다.

오른쪽 아래 문서 아이콘에서 **Addons → ObjectFinder**를 선택하거나 `/finder` 또는 `/clover`를 입력하세요. **탐지 대상**에서 일반 몬스터의 지도 표시를 켜고 `/finder 케파`를 입력하면 이름에 ‘케파’가 들어가는 몬스터를 찾을 수 있습니다.

Toukibi 님의 [Clover Finder v2.0.1](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/Do-It-Yourself/With_ipf/CloverFinder)을 바탕으로 만든 비공식 파생 버전입니다.

### 설치 및 업데이트

1. 게임을 종료하고 기존 IPF와 설정 파일을 백업하세요. 알림이나 표시가 중복되지 않도록 원본 Clover Finder와 Object Detector의 IPF는 `data/` 밖으로 옮기세요. 기존 애드온이 하나라도 감지되면 경고만 표시하며 파일을 자동으로 삭제하지 않습니다.
2. **Addon Manager**에서 ObjectFinder를 설치하세요. CloverFinder RD 사용자는 기존 항목을 업데이트하면 됩니다. 식별자는 `cloverfinder_rd`로 유지됩니다.
3. **수동 설치** 시 ZIP의 `data/`와 `addons/`를 게임의 같은 이름의 폴더에 합치세요. 업데이트할 때는 이 애드온의 이전 IPF를 `data/` 밖으로 옮기고 `_cloverfinder_rd-💧-v2.1.0.ipf`로 교체하세요. `source/`는 복사할 필요가 없습니다. 두 설치 방법 모두 Addon Manager가 제공하는 `release/lua/acutil.lua`와 `release/lua/json.lua`가 필요합니다.

**설정 유지**　`addons/cloverfinder_rd/setting.json`을 그대로 두세요. v1의 탐지 상태, 언어, 파티 알림을 유지하며 처음 설정을 변경할 때 기존 파일을 `setting.json.v1.bak`으로 백업합니다. 새로 설치하면 탐지는 켜지고 파티 알림은 꺼집니다. ObjectFinder 설정이 없으면 원본 `addons/cloverfinder/setting.json`에서 위 세 항목을 가져옵니다. **기존에 켜 둔 파티 알림은 계속 켜져 있습니다.**

**복구 및 삭제**　설정을 읽을 수 없으면 저장과 파티 알림이 중지됩니다. 게임을 종료하고 손상된 파일을 옮긴 뒤 정상적인 `setting.json.bak`을 `setting.json`으로 복원하세요. v1으로 돌아가려면 v2 IPF를 `data/` 밖으로 옮기고 기존 IPF와 설정을 함께 복원하세요. 삭제하려면 Addon Manager에서 제거하거나 수동으로 설치한 IPF를 `data/` 밖으로 옮기세요. Addon Manager에서 설정 폴더도 삭제할 수 있으므로 다시 사용할 설정은 제거 전에 다른 곳에 백업하세요.

### 표시 및 알림

**특수 몬스터**에서 금색, 은색, 파란색, 빨간색, 엘리트, 챌린지의 접근 시 알림과 지도 표시를 각각 선택할 수 있습니다. 기본값은 모두 켜짐입니다. 멀리 있는 몬스터는 지도에만 표시됩니다. **표시**에서 미니맵, 지역 지도(M), 머리 위 표시를 선택하고 **알림**에서 알림음과 파티 알림을 설정하세요. 톱니바퀴에서 탐지, UI 크기, 언어를 변경할 수 있습니다. PvP와 콜로니전에서는 탐지가 중지됩니다.

**탐지 대상**에서 일반 몬스터, 보스, NPC, 나무뿌리 수정, 보물 상자, 드롭 아이템, 다른 플레이어의 지도 표시와 깜박임을 각각 선택할 수 있습니다. 기본값은 모두 꺼짐이며 지도에만 표시됩니다. 특수 몬스터 설정이 우선합니다. 지도나 클라이언트에 따라 일부 대상은 표시되지 않을 수 있습니다. 본인, 동행하는 펫, 은신 상태이거나 표시 여부를 확인할 수 없는 플레이어는 제외합니다.

### 마커 색상 변경

1. `/finder`로 **탐지 대상** 또는 **특수 몬스터**를 열고 종류 왼쪽의 색상 견본을 클릭하세요. 견본 위의 아이콘을 클릭해도 됩니다.
2. 60가지 색상 중 하나를 선택하거나 **색상 코드**에 `#B52238`처럼 6자리 16진수를 입력하세요. 앞의 `#`은 생략할 수 있습니다. 입력이 끝날 때까지 마지막으로 유효했던 색상이 표시됩니다.
3. 미니맵에서 왼쪽의 **변경 전**과 오른쪽의 **변경 후**를 비교하세요. 두 견본은 깜박이지 않으며 근처에 대상이 없거나 해당 종류의 지도 표시가 꺼져 있어도 나타납니다. 두 지도에 표시 중인 해당 마커에도 선택한 색상이 바로 반영됩니다.
4. **확인**을 클릭하거나 입력란에서 Enter를 누르면 해당 종류의 색상이 저장됩니다. **기본 색상**을 눌러 원래 색상을 미리 볼 수 있습니다. **취소**를 누르거나 창을 닫거나 맵을 이동하면 저장하지 않은 변경 사항은 취소됩니다.

견본이 보이지 않으면 **표시 → 미니맵**과 **탐지**가 켜져 있는지 확인하세요. 미니맵을 닫았거나 탐지가 제한되거나 공간이 부족해도 설정 창에서 색상을 비교할 수 있습니다.

### 이름 검색

**탐지 대상** 또는 **특수 몬스터**에서 찾을 종류의 지도 표시를 켜세요. **검색**에서 지도 표시 위에 마우스를 올렸을 때 보이는 이름의 일부를 입력하고 Enter 키를 누르거나 **검색**을 선택하세요. 설정 창을 열지 않고 `/finder 케파`로 검색할 수도 있습니다. 이름 전체가 일치하는 대상만 찾으려면 검색창에 `"푸른 케파"`를 입력하거나 채팅창에 `/finder "푸른 케파"`를 입력하세요. 영문 대소문자를 구분하며 기호는 그대로 검색합니다. 일치하는 대상에 청록색 테두리가 생기고 다른 표시도 그대로 남습니다. **해제**를 선택하거나 빈칸으로 검색하거나 `/finder clear`를 입력하면 테두리가 사라집니다.

검색 탭에서도 미니맵과 지역 지도를 각각 켜고 끌 수 있습니다. 현재 표시된 두 지도에 같은 대상이 있으면 한 번만 셉니다. `/finder status`의 `Matches`에서도 일치한 수를 확인할 수 있습니다. 설정 창을 닫아도 검색은 유지됩니다. 검색창과 명령어는 검색어를 공유합니다. 애드온은 검색어를 파일에 저장하지 않습니다.

기존 명령어가 우선하므로 이름이 `status`라면 `/finder "status"`로 검색하세요. 명령어에서 연속된 공백은 하나로 처리됩니다. 명령어는 게임의 채팅 처리 과정도 거칩니다. 채팅이나 채팅 기록에 검색어가 남는 것을 피하려면 **검색** 탭을 사용하세요.

### 명령어

| 명령어 | 동작 |
| --- | --- |
| `/finder` 또는 `/clover` | 설정을 엽니다. |
| `/finder 케파` 또는 `/finder "푸른 케파"` | 이름 일부 또는 전체가 일치하는 대상을 강조합니다. |
| `/finder clear` | 검색을 해제합니다. |
| `/finder status` | 메뉴 등록, 알림 위치, 탐지 횟수, 지도 표시 수와 오류를 확인합니다. |
| `/finder inspect` | 주변 대상과 제외 사유를 확인합니다. |
| `/finder test` | 머리 위 표시, 지도 표시와 소리를 테스트합니다. |
| `/clover on` 또는 `/clover off` | 탐지를 시작하거나 중지합니다. 중지하면 표시가 사라집니다. |
| `/clover party on` 또는 `/clover party off` | 파티 채팅 알림을 켜거나 끕니다. |
| `/clover jp`, `/clover ja`, `/clover en`, `/clover kr` | 일본어, 영어, 한국어로 전환합니다. |
| `/clover test` | 내 캐릭터의 머리 위 표시와 소리를 테스트합니다. |
| `/clover status` | 탐지 상태와 횟수, 주변 적 수, 오류 수를 확인합니다. |
| `/clover reset` | 기본값을 복원하고 파티 알림을 끕니다. |
| `/clover ?` | 명령어 목록을 표시합니다. |

### 동작 확인 및 문제 해결

로그인 또는 지역 이동 직후 설정을 열기 전에 `/finder status`로 `Addons OK`와 `0,0 / 0,0 / 0,0`을 확인하세요. `/finder test`를 입력하고 4초 안에 M을 누르면 두 지도에서 내 위치의 금색 표시를 확인할 수 있습니다. 테스트 메시지는 파티 채팅으로 전송되지 않습니다. 미니맵을 켜고 약 10초 후 `/finder status`에서 근거리 약 4 Hz, 광역 약 2 Hz를 확인할 수 있습니다.

동행하는 인형과 큐폴로 식별된 NPC는 지도에서 제외합니다. 따라오는 점이 남아 있다면 다른 NPC가 적은 곳에서 `/finder inspect`를 입력하세요. 장착한 인형과 큐폴의 내부 이름, 주변 대상 최대 6개의 거리, 내부 이름, 진영 및 판정 결과를 내 채팅창에만 표시합니다. 바닥에 아이템이 있을 때 `/finder status`에서 `Source base`와 `item` 수를 확인할 수 있습니다.

일본어 클라이언트에서 일반 몬스터, NPC, 드롭 아이템, 인형과 큐폴 제외, 이름 검색과 테스트 표시를 확인했습니다. **희귀 특수 몬스터 6종의 접근 알림은 모의 환경에서 검사했습니다.** 미리보기에서는 표시와 소리만 확인할 수 있습니다. 대상이 탐지 범위를 벗어났다가 돌아오면 알림이 다시 울릴 수 있습니다. 보스, 나무뿌리 수정, 보물 상자, 은신 플레이어, PvP와 콜로니전은 실제 게임에서 충분히 확인하지 못했습니다. 문제가 생기면 지도 이름과 `/finder status` 결과를 첨부해 [알려 주세요](https://github.com/rinodrops/TOSAddon#contact).

## License

On 2027-01-02, rinodrops added per-type marker colors, a palette, and a side-by-side minimap preview.

Clover Finder v2.0.1 by Toukibi. On 2026-12-16, rinodrops modified detection, marker cleanup and settings migration for CloverFinder RD. On 2026-12-26, rinodrops renamed the addon to ObjectFinder, added independent map markers and nearby alerts, an Addons settings panel, seven optional map categories, follower filters, drop detection, inspection and name search. The same update isolated scan failures and added warnings for overlapping addons.

Object Detector by weizlogy inspired the map features. ObjectFinder implements them independently and includes no code, settings or assets from Object Detector.

ObjectFinder is distributed under the [GNU General Public License v3](LICENSE) only, without warranty. The manual ZIP includes the corresponding source and build tools. From its `source/` directory, run `node tools/build.cjs cloverfinder_rd` with Node.js 22.2 or later.
