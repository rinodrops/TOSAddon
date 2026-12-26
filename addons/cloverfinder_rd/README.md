# ObjectFinder RD 💧

日本語 · [English](#english) · [한국어](#한국어)

**v1.9.5 はローカル試用版です。** CloverFinder RD の設定を引き継ぎ、特殊モンスター6種をミニマップとエリアマップ（M）に表示します。近づくと頭上のマークと効果音で知らせます。「検出対象」タブで通常モンスターや NPC なども地図に追加できます。「検索」タブまたは `/finder ポポ` のようなコマンドで、名前の一部が一致する対象を水色の枠で強調できます。

Toukibi さんの [Clover Finder v2.0.1](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/Do-It-Yourself/With_ipf/CloverFinder) をもとにした非公式の派生版です。

| 対象 | マーク |
| --- | --- |
| 金色・銀色 | 宝石箱。背景の色で区別します |
| 青色 | 経験値 |
| 赤色 | 仲間の呼び出し |
| エリート | フィールドボス |
| チャレンジモード | ダンジョン入口 |

## 設定と動作確認

右下の書類アイコンで **Addons → ObjectFinder RD** を選びます。`/finder` と `/clover` でも開けます。

- 「特殊モンスター」では、種類ごとに「接近時の通知」と「地図への表示」を切り替えます。初期設定では6種すべてで両方が有効です。地図上で見つけても、接近するまで音や PT 通知は出ません。
- 「検出対象」では、通常モンスター、ボス、NPC、ルーツクリスタル、宝箱、ドロップ品、他プレイヤーの地図表示と点滅を個別に切り替えます。初期設定はすべて OFF です。点滅だけを ON にしても表示は始まりません。特殊モンスターは「特殊モンスター」タブの指定を優先します。
- 新しい7種はいずれも地図専用です。マークにカーソルを合わせると種類と取得できた名前が表示されます。自分、ペット、随伴する人形・クポルと識別できた NPC、隠密中と判定したプレイヤーや判定できないプレイヤーは除外します。宝箱やドロップ品など、マップやクライアントの情報によっては表示できない対象があります。
- 「表示」ではミニマップとエリアマップへの表示、頭上マークを切り替えます。「通知」では効果音と PT 通知を切り替え、マークと音をテストできます。歯車から検出全体の開始・停止、表示サイズ、言語を変更できます。
- 地図にはクライアントが取得できる範囲の対象だけを表示します。PvP・コロニー戦では検出を停止します。

### 名前で探す

1. 「検出対象」または「特殊モンスター」で、探す種類の「地図への表示」を ON にします。
2. 「検索」で、地図のマークにカーソルを合わせたときに表示される名前の一部を入力し、Enter を押すか「検索」を選びます。設定画面を開かずに `/finder ポポ` でも検索できます。
3. `ポポ` なら「ポポリオン」と「赤いポポリオン」の両方が対象です。完全一致で探すときは `"ポポリオン"` のように半角の二重引用符で囲みます。英字の大文字と小文字を区別し、記号は文字どおりに扱います。
4. 一致したマークには水色の枠が付き、ほかのマークはそのまま残ります。「解除」、空欄での検索、または `/finder clear` で枠を消します。

「検索」からも各地図の表示を切り替えられます。「地図上の一致数」は表示中の両地図を合わせた件数です。同じ対象は1件として数えます。エリアマップを閉じている間はミニマップに映っている分だけを数えます。`/finder status` の `Matches` でも件数を確認できます。設定を閉じても検索は続きます。検索欄とコマンドの検索語は共通で、アドオンはファイルに保存しません。

`/finder status` など既存のコマンドを優先します。同名の対象は `/finder "status"` で探せます。コマンド内の連続した半角空白は1つになります。チャット欄からのコマンドはゲームのチャット処理にも渡ります。履歴や他の人への表示を避けたい場合は「検索」タブを使ってください。

### 動作確認

試用時はログイン直後とマップ移動後に、設定を開く前に `/finder status` を実行してください。正常なら `Addons OK` と通知マーク3件のずれ `0,0 / 0,0 / 0,0` が表示されます。次に `/finder test` を実行し、4秒以内に M を押すと、初期設定では自分の位置に金色のマークがあるか両地図で確認できます。テストで PT 発言は行いません。

走査の確認には、ミニマップを表示して10秒ほど待ち、`/finder status` を実行します。接近判定は `near 4.0 Hz`、広域取得は `wide 2.0 Hz` が目安です。`Timer ticks` はタイマーの呼び出し回数、`FPS scans` は画面更新イベントから実行した走査回数です。地図の表示先や対象をすべて無効にすると広域取得は止まります。新しい分類を ON にすると、その分類で拾った対象数も表示されます。画面外の対象も件数に含まれます。

自分についてくる点が残る場合は、周囲に NPC が少ない場所で `/finder inspect` を実行してください。装着中の人形・クポルの内部名と、周囲の対象の距離・内部名・陣営・判定を最大6件表示します。`excluded doll` と `excluded kupole` は除外済み、`npc` は NPC 判定です。結果は手元のチャット欄にだけ表示し、PT への送信やファイルへの保存は行いません。

ドロップ品の確認時は「検出対象」でドロップ品を ON にして、地面に品がある間に `/finder status` を実行します。`Source base` はドロップ品を含む取得方法が使えたことを示します。実際に検出できたかは `item` の件数と地図上の白い点を確認してください。

## 導入と移行

CloverFinder RD v1 から更新するときは、IPF を1本だけ入れ替え、`addons/cloverfinder_rd/setting.json` をそのまま残します。初回の設定変更時に旧ファイルを `setting.json.v1.bak` に退避します。以下の「旧版」は Toukibi さんのオリジナル版です。


1. ゲームを終了してください。旧版を使っていた場合は `addons/cloverfinder/` をバックアップし、`_cloverfinder-⛄-*.ipf` を `data/` の外に退避します。**旧版とは併用できません。**
2. 旧版の `addons/cloverfinder/setting.json` を元の場所に残します。RD 版の設定がないときにだけ、有効状態、言語、パーティー通知の設定を引き継ぎます。旧設定は書き換えません。
3. 配布用 ZIP を使う場合は、`data/` と `addons/` をゲームの同名フォルダーに統合します。`source/` はソース一式です。ゲームへのコピーは不要です。
4. Addon Manager が導入する `acutil.lua` と `json.lua` が `release/lua/` に必要です。起動後、チャット欄で `/clover test` を実行します。自分の頭上に4秒間マークが現れ、効果音が鳴ります。テストでパーティーへの発言は行いません。

新規導入時は検出が有効で、パーティー通知は無効です。**旧設定でパーティー通知が有効だった場合は引き継がれます。** 設定の保存先は `addons/cloverfinder_rd/setting.json` です。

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

敵が現れた直後は0.25秒ごとに確認し、判定できなかった敵もその後2秒ごとに再確認します。範囲外に出た敵が戻ると、再び通知することがあります。問題の報告には、マップ名と `/clover status` の結果を添えて[ご連絡ください](../../README.md#連絡先)。

---

## English

**Local trial v1.9.5.** ObjectFinder RD retains your CloverFinder RD settings. The trial covers six special monster types and seven optional map categories. Search by part of a name or by a quoted full name to highlight matches on the map.

In **Objects**, enable map markers and blinking separately for monsters, bosses, NPCs, root crystals, chests, drops and other players. All start off. These categories never send alerts. Special monster settings take precedence. Hover over a marker for details. Some objects may be unavailable on certain maps. The addon excludes your character, pets and players identified as hidden or whose visibility cannot be determined.

The NPC filter excludes recognized follower dolls and Kupoles. If a point follows you, run `/finder inspect` away from other NPCs. It lists equipment classes and up to six nearby non-player objects with their distance, internal class, faction and classification. Results stay in local chat. To test drops, check `Source base` and the `item` count in `/finder status` while an item is on the ground.

Under **Objects** or **Special monsters**, enable map markers for the categories you want to search. In **Search**, enter part of the name shown when you hover over a marker. Press Enter or select **Search**. You can also type `/finder Kepa` without opening settings. For an exact match, enter `"Blue Kepa"` in the search field or type `/finder "Blue Kepa"` in chat. Both modes are case-sensitive and treat punctuation literally. Matches get a turquoise outline. Other markers stay visible. Select **Clear**, submit an empty field or type `/finder clear` to remove the outlines.

You can switch either map on or off from **Search**. The total counts each matching object once across the visible maps. See `Matches` in `/finder status` for the same breakdown. Closing settings keeps the search active. The search field and command share the same query. The addon does not save it to disk.

Existing commands take priority. To search for a name such as `status`, use `/finder "status"`. Commands collapse repeated spaces into one. Commands also pass through the game's chat handler. Use the **Search** tab to keep your query out of chat and its history.

With the minimap visible, wait about ten seconds and run `/finder status`. Expect about 4 Hz for nearby checks and 2 Hz for wide scans. The report also shows timer callbacks, scans initiated by the FPS event and counts for enabled categories.

Open **Addons → ObjectFinder RD** from the bottom-right menu, or enter `/finder` or `/clover`. Nearby alerts and map markers start enabled for each type. Distant sightings are silent. Select the minimap and area map (M) separately under **Display**. **Alerts** controls sound and party chat. The gear opens general settings. Detection pauses in PvP and Colony Wars.

After logging in or changing zones, run `/finder status` before opening settings. Look for `Addons OK` and `0,0 / 0,0 / 0,0`. Run `/finder test` and press M within four seconds to check the gold marker at your position on both maps. The test never sends a party message.

When upgrading from CloverFinder RD, replace its IPF and keep `addons/cloverfinder_rd/setting.json`. The first settings change backs up the v1 file as `setting.json.v1.bak`.

This unofficial fork of [Clover Finder v2.0.1 by Toukibi](https://github.com/Toukibi/ToSAddon/tree/454bce3e221003410f1a11ca96e9776bc1e72419/Do-It-Yourself/With_ipf/CloverFinder) detects gold, silver, blue, red, elite and challenge targets. Gold and silver share a jewel box icon with different backgrounds.

### Installation and migration

1. Close the game. Back up `addons/cloverfinder/` and move the old `_cloverfinder-⛄-*.ipf` out of `data/` if installed. **Do not run both versions together.**
2. Leave `addons/cloverfinder/setting.json` in place. RD imports the enabled state, language and party chat preference only when its own settings file is missing. The original file stays unchanged.
3. For manual installation, merge the ZIP’s `data/` and `addons/` folders into the matching game folders. Keep `source/` outside the game directory.
4. This addon requires `acutil.lua` and `json.lua` in `release/lua/`. Addon Manager supplies both files. Start the game and enter `/clover test` in chat to see a four-second marker above your character and hear the sound. The preview sends no party message.

A fresh installation enables detection and disables party chat. **An imported setting can enable party chat.** RD saves settings in `addons/cloverfinder_rd/setting.json`.

### Commands

| Command | Action |
| --- | --- |
| `/clover on` or `/clover off` | Start or stop detection. Stopping clears the markers. |
| `/clover party on` or `/clover party off` | Enable or disable party chat notifications. |
| `/clover jp`, `/clover ja`, `/clover en` or `/clover kr` | Switch the interface and notifications to Japanese, English or Korean. |
| `/clover test` | Preview the marker and sound on your character. |
| `/clover status` | Show the current state, scan count, nearby enemy count, detections and errors. |
| `/clover reset` | Restore defaults, including turning off party chat. |
| `/clover ?` | Show the available commands. |

New enemies are checked every 0.25 seconds, then every two seconds if detection is delayed. Enemies that leave the area and return may trigger another alert. Please include the map name and the output of `/clover status` when [reporting a problem](../../README.md#contact).

## 한국어

**v1.9.5는 로컬 테스트 버전입니다.** CloverFinder RD에서 업데이트할 때는 IPF 파일만 교체하고 `addons/cloverfinder_rd/setting.json`은 그대로 두세요. 기존 설정을 유지합니다.

오른쪽 아래 문서 아이콘에서 **Addons → ObjectFinder RD**를 선택하거나 `/finder` 또는 `/clover`를 입력하세요. `/clover kr`로 한국어를 선택할 수 있습니다. 특수 몬스터 6종은 기본적으로 접근 시 알림과 지도 표시가 모두 켜져 있습니다. 멀리 있는 몬스터는 지도에만 표시됩니다. 미니맵과 지역 지도(M)를 각각 켜고 끌 수 있습니다. PvP와 콜로니전에서는 탐지를 중지합니다.

**탐지 대상**에서 일반 몬스터, 보스, NPC, 나무뿌리 수정, 보물 상자, 드롭 아이템, 다른 플레이어의 지도 표시와 깜박임을 각각 선택할 수 있습니다. 기본값은 모두 꺼짐이며 지도에만 표시됩니다. 특수 몬스터 설정이 우선합니다. 지도나 클라이언트에 따라 일부 대상은 표시되지 않을 수 있습니다. 미니맵을 켜고 약 10초 후 `/finder status`를 입력하면 근거리 약 4 Hz, 광역 약 2 Hz를 확인할 수 있습니다.

**표시**에서 지도와 머리 위 표시를, **알림**에서 효과음과 파티 알림을 설정합니다. **탐지 대상** 또는 **특수 몬스터**에서 찾을 종류의 지도 표시를 켜세요. **검색**에서 지도 표시 위에 마우스를 올렸을 때 보이는 이름의 일부를 입력하고 Enter 키를 누르거나 **검색**을 선택하세요. 설정 창을 열지 않고 `/finder 케파`로 검색할 수도 있습니다. 이름 전체가 일치하는 대상만 찾으려면 검색창에 `"푸른 케파"`를 입력하거나 채팅창에 `/finder "푸른 케파"`를 입력하세요. 영문 대소문자를 구분하며 기호는 그대로 검색합니다. 일치하는 대상에 청록색 테두리가 생기고 다른 표시도 그대로 남습니다. **해제**를 선택하거나 빈칸으로 검색하거나 `/finder clear`를 입력하면 테두리가 사라집니다.

검색 탭에서도 미니맵과 지역 지도를 각각 켜고 끌 수 있습니다. 현재 표시된 두 지도에 같은 대상이 있으면 한 번만 셉니다. `/finder status`의 `Matches`에서도 일치한 수를 확인할 수 있습니다. 설정 창을 닫아도 검색은 유지됩니다. 검색창과 명령어는 검색어를 공유합니다. 애드온은 검색어를 파일에 저장하지 않습니다.

기존 명령어가 우선하므로 이름이 `status`라면 `/finder "status"`로 검색하세요. 명령어에서 연속된 공백은 하나로 처리됩니다. 명령어는 게임의 채팅 처리 과정도 거칩니다. 채팅이나 채팅 기록에 검색어가 남는 것을 피하려면 **검색** 탭을 사용하세요.

동행하는 인형과 큐폴로 식별된 NPC는 지도에서 제외합니다. 따라오는 점이 남아 있다면 다른 NPC가 적은 곳에서 `/finder inspect`를 입력하세요. 장착한 인형과 큐폴의 내부 이름, 주변 대상 최대 6개의 거리, 내부 이름, 진영 및 판정 결과를 내 채팅창에만 표시합니다. 바닥에 아이템이 있을 때 `/finder status`에서 `Source base`와 `item` 수를 확인할 수 있습니다.

로그인 또는 지역 이동 직후 설정을 열기 전에 `/finder status`로 `Addons OK`와 `0,0 / 0,0 / 0,0`을 확인하세요. `/finder test`를 입력하고 4초 안에 M을 누르면 두 지도에서 내 위치의 금색 표시를 확인할 수 있습니다. 테스트 메시지는 파티 채팅으로 전송되지 않습니다.

## License

Clover Finder v2.0.1 by Toukibi. Modified by rinodrops on 2026-12-16 to handle delayed buffs, disappearing actors, settings migration and marker cleanup. On 2026-12-26, rinodrops renamed CloverFinder RD to ObjectFinder RD and added independent map markers, nearby alerts and Addons menu settings. The same day, rinodrops added seven optional map categories and revised the scan timer. Version 1.9.2 filters known doll and Kupole followers, corrects drop scanning and adds local class inspection. Version 1.9.3 also matches numbered doll equipment to its unnumbered follower class. On 2026-12-26, rinodrops added exact display name search, map highlights and match counts in version 1.9.4. On the same day, version 1.9.5 added partial matches, quoted exact names and the /finder search command. ObjectFinder RD is distributed under the [GNU General Public License v3](LICENSE), without warranty. The manual ZIP includes source and build tools. From its `source/` directory, run `node tools/build.cjs cloverfinder_rd` with Node.js 22.2 or later.
