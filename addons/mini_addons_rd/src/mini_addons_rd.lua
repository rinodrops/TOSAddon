-- RD Mini Addons by rinodrops. Derived from norisan's Mini Addons v1.8.1.
-- Includes adaptations from Nexus Addons P v2.28.0 and v2.33.2. See NOTICE.md for provenance.
--[[
MIT License

Copyright (c) 2024 norisan (original work: Nexus Addons)
Copyright (c) 2026 pinnkoro (derivative work: Nexus Addons P)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
]]

local id = "mini_addons_rd"
local daily_id = id .. "_daily"
local pages = {
    {"display", "daily_quest", "pt_info", "relic_gauge", "separated_buff", "party_buff"},
    {"hud", "auto_zoom", "pc_name", "quest_hide", "party_info", "automatch_layer", "auto_gacha", "goodbye_ragana", "channel_info"},
    {"buttons", "mini_btn", "market_display", "cupole_portion", "pet_ring", "bgm", "boss_entry"},
    {"content", "multiple_item", "raid_record", "restart_move", "auto_cast", "chat_recv", "velnice", "boss_rank", "under_staff", "rp_charge", "solodun_reward"},
    {"equipment", "equip_info", "vakarine", "enchant_tooltip", "skill_enchant", "inventory_mod", "icor_status_search", "reroll_option", "auto_craft", "status_upgrade", "hair_enchant"},
    {"social", "chat_frame", "memberinfo", "chat_new_btn", "group_chat", "chat_system", "event_shout", "baubas_call", "dialog_ctrl"}
}
local keys, max_rows = {}, 0
for _, page in ipairs(pages) do
    max_rows = math.max(max_rows, #page - 1)
    for i = 2, #page do keys[#keys + 1] = page[i] end
end
local messages = {
    boss_entry = {"ボス入場", "Boss entry", "보스 입장"},
    boss_show = {"お気に入りに入場ボタンを表示", "Show buttons on Favorites", "즐겨찾기에 입장 버튼 표시"},
    boss_skip = {"通常時は確認しない", "Skip normal confirmation", "일반 입장 확인 생략"},
    boss_skip_quest = {"クエスト未受注時も確認しない", "Skip with a quest reminder", "퀘스트 미수락 시에도 확인 생략"},
    boss_hint = {"RD の入場ボタンにのみ適用", "Applies only to RD entry buttons", "RD 입장 버튼에만 적용됩니다"},
    boss_quest_hint = {"受注できる週間クエストがあるときは下の設定を使用", "The last switch applies when a weekly quest is available.", "수락 가능한 주간 퀘스트가 있으면 마지막 설정을 사용합니다"},
    boss_weekly = {"週間ボスレイドに入場", "Enter Weekly Boss Raid", "주간 보스 레이드 입장"},
    boss_joint = {"ボス協同戦に入場", "Enter Joint Strike Raid", "보스 협동전 입장"},
    boss_left = {"残り%d回", "%d remaining", "%d회 남음"},
    boss_open = {"受付中", "Open", "입장 가능"},
    boss_closed = {"受付時間外", "Closed", "입장 시간 아님"},
    boss_unknown = {"情報未取得", "Unavailable", "정보 없음"},
    coins = {"コインの自動使用", "Auto-use coins", "코인 자동 사용"},
    coin_use = {"街で自動使用", "Auto-use in town", "마을에서 자동 사용"},
    coin_scope = {"対象範囲", "Scope", "사용 범위"},
    coin_new = {"新規取得分", "New only", "새로 획득"},
    coin_all = {"所持分も含む", "Include held", "보유분 포함"},
    coin_target = {"女神の証（サウレ）の額面付き7種", "Saule certificates · 7 denominations", "여신의 증표(사울레) 7종"},
    coin_new_hint = {"街で新たに取得した分だけを使います。", "Only new coins received in town.", "마을에서 새로 얻은 코인만 사용합니다."},
    coin_mix_hint = {"所持分とまとまった場合は使いません。", "Stacks merged with old coins are skipped.", "기존 보유분과 합쳐지면 사용하지 않습니다."},
    coin_all_hint = {"街への入場時と設定変更後に所持分も使用。", "Includes coins held on arrival or setup.", "마을 입장 및 설정 변경 시 보유분도 사용합니다."},
    coin_close_hint = {"設定変更後は RD Mini を閉じると開始。", "Close RD Mini to apply changes.", "설정 변경 후 RD Mini를 닫으면 시작합니다."},
    coin_stopped = {"処理を停止しました。再開は OFF → ON。", "Stopped. Switch off and on to resume.", "중단됨. 껐다 켜면 다시 시작합니다."},
    goddess = {"女神の加護", "Goddess' Grace", "여신의 가호"},
    show_goddess = {"自動表示", "Auto-open", "자동 표시"},
    bet_enabled = {"自動奉納", "Auto-offer", "자동 봉헌"},
    bet_first = {"1段目", "First", "1단계"},
    bet_second = {"2段目", "Second", "2단계"},
    bet_multiplier = {"倍率", "Mult.", "배수"},
    bet_count = {"回数", "Count", "횟수"},
    bet_next = {"次回", "Next", "다음"},
    bet_off = {"自動奉納なし", "No auto-offers", "자동 봉헌 없음"},
    bet_only = {"表示のみ", "Display only", "표시만"},
    bet_auto = {"自動奉納 ON", "Auto-offer ON", "자동 봉헌 ON"},
    bet_save = {"数値を保存", "Save values", "수치 저장"},
    bet_base = {"1段目は単価 %s 回分", "First costs %s base units", "1단계는 단가 %s회분"},
    bet_warning = {"1倍でも所持シルバーを使い切る場合があります。", "Even 1× can spend all your silver.", "1배도 실버를 모두 소모할 수 있습니다."},
    bet_range = {"倍率 1～20　回数 1～99,999,999", "1–20×, 1–99,999,999 offers", "배수 1~20, 횟수 1~99,999,999"},
    bet_help = {"次の開催時に窓を開いて奉納します。{nl}中断すると、その回は再開しません。", "Opens the next event and spends silver.{nl}Stopping cancels both stages for that event.", "다음 행사에 창을 열고 봉헌합니다.{nl}중단하면 해당 행사에 다시 시작하지 않습니다."},
    bet_dirty = {"数値を保存するまで開始しません", "Save values before starting", "수치 저장 후 시작 가능"},
    bet_error = {"保存失敗・自動奉納停止中", "Save failed. Auto-offers blocked.", "저장 실패. 자동 봉헌 중지"},
    bet_stopped = {"今回の自動奉納は停止しました", "Stopped for this event", "이번 행사 자동 봉헌 중지"},
    bet_finished = {"今回の自動奉納は完了しました", "Finished for this event", "이번 행사 자동 봉헌 완료"},
    auto_gacha = {"女神の加護を自動表示", "Open Goddess' Grace", "여신의 가호 자동 표시"},
    goodbye_ragana = {"街のラガナを隠す", "Hide Ragana", "마을 라가나 숨기기"},
    dialog_ctrl = {"チーム倉庫にカーソル", "Focus team storage", "팀 창고에 커서 이동"},
    wait_goddess = {"開催時に対象の街で一度だけ開きます。奉納は手動です。", "Opens once per event in eligible towns. Bids are manual.", "대상 마을에서 행사마다 한 번 엽니다. 봉헌은 직접 합니다."},
    wait_ragana = {"街でラガナの幻影を見つけると姿を隠します。", "Waiting for Ragana's apparition in town.", "마을에서 라가나의 환영을 찾고 있습니다."},
    wait_storage = {"街の倉庫でチーム倉庫に合わせます。決定は手動です。", "Focuses team storage in town. Confirm manually.", "마을에서 팀 창고에 커서를 맞춥니다. 직접 확인하세요."},
    rewards = {"週ボス報酬", "Weekly boss rewards", "주간 보스 보상"},
    weekly_boss_reward = {"自動受領", "Auto-claim", "자동 수령"},
    solodun_reward = {"ヴェルニケ報酬を自動受領", "Velnice auto-claim", "베르니케 보상 자동 수령"},
    solo_hint = {"月曜9時以降、街で先週分を週1回要求します。{nl}未参加・受領済みでも要求する場合があります。{nl}未受領のときは標準の順位画面で確認してください。",
        "Request last week's reward in town once per week from Monday 09:00.{nl}A request is possible even if you skipped the week or already claimed.{nl}Check the ranking window if the reward is missing.",
        "월요일 오전 9시부터 마을에서 지난주 보상을 주 1회 요청합니다.{nl}미참여 또는 이미 수령한 경우에도 요청할 수 있습니다.{nl}미수령 시 순위 창에서 확인하세요."},
    solo_sent = {"ヴェルニケの先週分の報酬を要求しました。", "Requested last week's Velnice reward.", "지난주 베르니케 보상 수령을 요청했습니다."},
    solo_recorded = {"今週の要求を記録済みです。", "This week's request has been recorded.", "이번 주 요청을 기록했습니다."},
    solo_early = {"月曜9時の受領開始を待っています。", "Waiting for Monday 09:00 server time.", "월요일 오전 9시까지 기다립니다."},
    solo_clock = {"サーバー時刻を確認できません。", "Server time is unavailable.", "서버 시간을 확인할 수 없습니다."},
    solo_busy = {"街で操作できるようになると要求します。", "Waiting until you can act in town.", "마을에서 조작할 수 있을 때 요청합니다."},
    solo_save = {"要求の記録を保存できないため、自動受領を停止しました。",
        "Auto-claim stopped. Could not save the request record.", "요청을 저장할 수 없어 자동 수령을 중지했습니다."},
    solo_error = {"ヴェルニケ報酬の要求を確認できません。順位画面で確認してください。",
        "Velnice request unconfirmed. Check the ranking window.", "베르니케 요청을 확인할 수 없습니다. 순위 창에서 확인하세요."},
    reward_week = {"対象週", "Claim for", "대상 주차"},
    previous = {"先週", "Last week", "지난주"},
    current_week = {"今週", "This week", "이번 주"},
    keep_first = {"1段目を残す", "Keep the first tier", "첫 단계 남기기"},
    claim_later = {"2段目から受領", "Claim tiers 2+", "2단계부터 수령"},
    claim_manual = {"累積ダメージの報酬画面で使えます。", "Use on the damage rewards screen.", "누적 대미지 보상 창에서 사용하세요."},
    claim_previous = {"先週の累積ダメージと系統順位が対象です。", "Last week’s damage and base class rank.", "지난주 누적 대미지 및 계열 순위 보상"},
    claim_current = {"今週の累積ダメージだけが対象です。", "This week’s damage rewards only.", "이번 주 누적 대미지 보상만 해당됩니다."},
    claim_entry = {"次に街に入ったときに確認します。", "Checks on the next town entry.", "다음 마을 입장 시 확인합니다."},
    claim_check = {"報酬と受領状況を確認中です。", "Checking reward eligibility.", "보상 수령 여부를 확인 중입니다."},
    claim_wait = {"受領結果を確認中です。", "Waiting for the claim result.", "수령 결과를 확인 중입니다."},
    claim_stop = {"受領を保留。標準の報酬画面で確認してください。", "On hold. Check the game’s rewards screen.", "보류 중입니다. 기본 보상 창에서 확인하세요."},
    claim_done = {"今回の受領確認は終了しました。", "Finished checking this visit.", "이번 입장의 확인을 마쳤습니다."},
    claim_data = {"週・報酬が未確定です。標準画面で確認を。", "Missing data. Check the rewards screen.", "정보가 부족합니다. 기본 보상 창을 확인하세요."},
    claim_unknown = {"受領結果が不明です。標準画面で確認を。", "Result unknown. Check the rewards screen.", "결과가 불명확합니다. 기본 보상 창을 확인하세요."},
    claim_cancelled = {"操作や画面の変更で中断しました。", "Stopped after a screen or input change.", "화면 또는 조작 변경으로 중단했습니다."},
    claim_keep = {"ON で RD の手動・自動受領から除外します。", "ON skips tier 1 in both RD claim modes.", "켜면 수동 및 자동 수령 시 첫 단계를 남깁니다."},
    social = {"交流", "Chat", "소셜"},
    channel_info = {"CH 切替の常設窓", "Channel switcher", "채널 이동 창"},
    group_chat = {"グループチャット切替", "Switch group chats", "그룹 채팅 전환"},
    chat_system = {"一部のシステム通知を隠す", "Hide selected notices", "일부 시스템 알림 숨기기"},
    event_shout = {"フィールドボス通知", "Field boss alerts", "필드 보스 알림"},
    baubas_call = {"バウバス通知", "Baubas alerts", "바우바 알림"},
    channels = {"チャンネル", "Channels", "채널"},
    current = {"現在", "Now", "현재"},
    wait_channels = {"このマップの CH 情報を待っています。", "Waiting for channel data for this map.", "이 맵의 채널 정보를 기다립니다."},
    wait_move = {"現在は CH を移動できません。", "Channel changes are currently unavailable.", "현재 채널을 이동할 수 없습니다."},
    boss_up = {"%s が出現しました。", "%s appeared.", "%s 등장"},
    boss_down = {"%s が消滅しました。", "%s disappeared.", "%s 사라짐"},
    baubas = {"バウバス", "Baubas", "맹화의 바우바"},
    reroll_option = {"オプション数値表", "Option ranges", "옵션 수치표"},
    auto_craft = {"製造素材と数量をセット", "Fill crafting materials", "제작 재료 및 수량 등록"},
    hair_enchant = {"ヘアアクセの条件保存", "Hair enchant presets", "헤어 인챈트 조건 저장"},
    hair_hint = {"ヘアアクセの自動付与設定で条件を保存できます。{nl}適用すると回数欄が空になります。",
        "Save conditions in the hair enchant settings.{nl}Applying a preset clears the attempt count.",
        "헤어 인챈트 설정에서 조건을 저장합니다.{nl}적용하면 시도 횟수가 지워집니다."},
    hair_title = {"プリセット", "Presets", "프리셋"},
    hair_name = {"名前", "Name", "이름"},
    hair_save = {"新規保存", "Save new", "새로 저장"},
    hair_apply = {"適用", "Apply", "적용"},
    hair_overwrite = {"上書き", "Overwrite", "덮어쓰기"},
    hair_delete = {"削除", "Delete", "삭제"},
    hair_confirm = {"確定", "Confirm", "확인"},
    hair_rank = {"ランク上昇で停止", "Stop on rank up", "랭크 상승 시 중지"},
    hair_empty = {"現在の条件に名前を付けて保存できます。", "Name the current conditions to save them.", "현재 조건에 이름을 지정해 저장하세요."},
    hair_count = {"回数は保存されません。適用後に入力してください。", "Enter an attempt count after applying a preset.", "적용 후 시도 횟수를 입력하세요."},
    hair_bad_name = {"別の名前を入力してください。", "Enter a different name.", "다른 이름을 입력하세요."},
    hair_invalid = {"条件と最低値を確認してください。", "Check the conditions and minimums.", "조건과 최솟값을 확인하세요."},
    hair_option = {"%d 行目の候補を選べません。", "Option unavailable in row %d.", "%d번째 줄의 옵션을 선택할 수 없습니다."},
    hair_value = {"%d 行目の最低値が範囲外です。", "Minimum out of range in row %d.", "%d번째 줄의 최솟값이 범위를 벗어났습니다."},
    hair_applied = {"適用しました。今回の回数を入力してください。", "Applied. Enter the attempt count.", "적용했습니다. 시도 횟수를 입력하세요."},
    hair_saved = {"保存しました。", "Saved.", "저장했습니다."},
    hair_deleted = {"削除しました。", "Deleted.", "삭제했습니다."},
    status_upgrade = {"ステータス付与の反復", "Repeat stat upgrades", "장비 능력치 반복 부여"},
    upgrade_hint = {"装備管理のアップグレード欄に反復操作を追加します。{nl}最大消費量を確認してから開始します。",
        "Adds repeat controls to the equipment upgrade tab.{nl}Review the maximum cost before starting.",
        "장비 관리의 업그레이드 탭에 반복 기능을 추가합니다.{nl}최대 소모량을 확인한 후 시작합니다."},
    upgrade_goal = {"目標ランク", "Target rank", "목표 랭크"},
    upgrade_limit = {"最大回数", "Max attempts", "최대 횟수"},
    upgrade_start = {"反復開始", "Start repeats", "반복 시작"},
    upgrade_stop = {"停止", "Stop", "중지"},
    upgrade_review = {"ランク %d → %d　最大 %d 回{nl}必要量（1回分 / 最大）",
        "Rank %d → %d, up to %d attempts{nl}Cost (each / maximum)",
        "랭크 %d → %d, 최대 %d회{nl}소모량 (1회 / 최대)"},
    upgrade_ask = {"反復を開始しますか？{nl}停止しても送信済みの1回は取り消せません。",
        "Start repeats?{nl}Stopping cannot cancel a submitted attempt.",
        "반복을 시작하시겠습니까?{nl}중지해도 이미 요청한 시도는 취소되지 않습니다."},
    upgrade_done = {"ステータス付与を終了しました（ランク %d、%d 回）。",
        "Stat upgrades finished (rank %d, %d attempts).", "능력치 부여 완료 (랭크 %d, %d회)."},
    upgrade_changed = {"装備・素材・操作条件を確認できないため、反復を中止しました。",
        "Repeats canceled. Check the gear, materials and current screen.",
        "반복을 취소했습니다. 장비, 재료 및 현재 화면을 확인하세요."},
    upgrade_failed = {"付与に失敗したか、結果を確認できないため、反復を停止しました。",
        "Repeats stopped. The upgrade failed or could not be verified.",
        "업그레이드에 실패했거나 결과를 확인할 수 없어 반복을 중지했습니다."},
    boss_rank = {"週ボスのビルド集計", "Weekly boss builds", "주간 보스 빌드 집계"},
    under_staff = {"少人数入場の確認を省略", "Skip short-party prompt", "소수 입장 확인 생략"},
    rp_charge = {"入場前に RP を補充", "Refill RP before entry", "입장 전 RP 충전"},
    rp_hint = {"街で入場画面を開くと10 RPのエクトナイトを使います。{nl}入場を取りやめても素材は戻りません。",
        "Opening the entry window in town spends 10 RP Ectonite.{nl}Canceling entry does not return the materials.",
        "마을에서 입장 창을 열면 10 RP 엑토나이트를 사용합니다.{nl}입장을 취소해도 재료는 반환되지 않습니다."},
    rp_short = {"RP 補充に必要なエクトナイトが足りません（必要数 %d 個）。",
        "Not enough Ectonite to refill RP (%d required).", "RP 충전에 필요한 엑토나이트가 부족합니다 (%d개 필요)."},
    rp_other = {"ほかの補充処理を優先します。", "Another RP refill takes priority.", "다른 RP 충전을 우선합니다."},
    rp_result = {"RP と素材の更新を確認しています。", "Checking RP and material counts.", "RP와 재료 수량을 확인하고 있습니다."},
    rp_done = {"RP を補充しました（%d 個使用）。", "RP refilled (%d used).", "RP 충전 완료 (%d개 사용)."},
    rp_unknown = {"補充結果を確認できません。このマップでは再試行しません。",
        "Refill unconfirmed. No retry on this map.", "충전 결과를 확인할 수 없어 이 맵에서는 재시도하지 않습니다."},
    under_hint = {"自動マッチング中に「4人以下入場」を押したときだけ確認を省きます。{nl}PT 同時入場と Indun Panel の自動同意は対象外です。",
        "Skip confirmation only when you click the short-party button during auto matching.{nl}Party entry and Indun Panel auto-consent are excluded.",
        "자동 매칭 중 ‘4인 이하 입장’을 직접 누를 때만 확인을 생략합니다.{nl}파티 동시 입장 및 Indun Panel 자동 동의는 제외됩니다."},
    chat_frame = {"追加チャット窓の移動拡張", "Extend chat window drag", "추가 채팅창 이동 범위 확장"},
    memberinfo = {"メンバー情報を追加", "Member info in menus", "멤버 정보 메뉴 추가"},
    chat_new_btn = {"チャットのリンクボタン", "Chat link buttons", "채팅 링크 버튼"},
    wait_roll = {"オプション設定で対象を選択してください。", "Select a reroll target.", "옵션 재설정 대상을 선택하세요."},
    wait_week = {"週ボスのランキングを開くと使えます。", "Open the weekly boss ranking.", "주간 보스 순위를 열어 주세요."},
    chat_map = {"現在地を挿入", "Link current position", "현재 위치 링크"},
    chat_pt = {"PT 募集リンクを挿入", "Insert party invite", "파티 초대 링크"},
    chat_bag = {"所持品を開閉。Ctrl＋左クリックでリンク", "Toggle inventory. Ctrl + click an item to link it.", "인벤토리 열기/닫기. Ctrl + 클릭으로 아이템 링크"},
    chat_join = {"PT 設定でリンク参加を許可してください。", "Enable link joining in your party settings first.", "파티 설정에서 링크 가입을 허용하세요."},
    member = {"メンバー情報", "Member info", "멤버 정보"},
    limits = {"上限", "Max", "최대"},
    weekly = {"ビルド集計", "Builds", "빌드 집계"},
    week_title = {"第 %d 週 · 上位 %d チーム", "Week %d · Top %d teams", "%d주차 · 상위 %d팀"},
    week_one = {"この系統を集計", "Scan class tree", "계열 집계"},
    week_all = {"全系統を集計", "Scan all trees", "전체 집계"},
    week_stop = {"集計を中止", "Stop scan", "집계 중단"},
    week_progress = {"取得済み %d / %d 職", "%d / %d classes loaded", "%d / %d 클래스 수신"},
    week_timeout = {"応答待ち終了", "Timed out", "시간 초과"},
    week_partial = {"取得分のみ", "Partial", "일부"},
    week_done = {"取得完了", "Loaded", "수신 완료"},
    week_help = {"職別上位の記録から同一チーム・同一ダメージの職を集計します。", "Combines matching team and damage entries from class rankings.", "클래스별 같은 팀과 피해량의 기록을 집계합니다."},
    automatch_layer = {"自動マッチ画面を背面に", "Lower matching window", "매칭 창을 뒤로"},
    bgm = {"街で選択曲を再生", "Play town BGM", "마을에서 선택곡 재생"},
    chat_recv = {"PT の死亡・復活通知", "Party death and revival", "파티 사망 및 부활 알림"},
    velnice = {"ヴェルニケ階層・ラウンド", "Velnice floor and rounds", "베르니케 층과 라운드"},
    equipment = {"装備", "Gear", "장비"},
    equip_info = {"アーク・エンブレム忘れ", "Ark and seal reminder", "아크 및 인장 누락 알림"},
    vakarine = {"ヴァカリネ装備通知", "Vakarine alert", "바카리네 장비 알림"},
    enchant_tooltip = {"錬成スキルの説明", "Enchanted skill tips", "연성 스킬 설명"},
    skill_enchant = {"錬成素材をセット", "Fill skill materials", "연성 재료 등록"},
    inventory_mod = {"所持品スロットの表示加工", "Bag slot decorations", "인벤토리 슬롯 꾸미기"},
    icor_status_search = {"イコルの OR 検索", "Ichor OR search", "아이커 OR 검색"},
    wait_bag = {"所持品を開くと適用します。", "Open your inventory to apply.", "인벤토리를 열면 적용됩니다."},
    wait_tree = {"Inventory Plus の分類表示中です。バッグ表示に戻すと再開します。",
        "Return to bag view in Inventory Plus to resume.", "Inventory Plus에서 가방 보기로 돌아가면 재개합니다."},
    wait_search = {"Inventory Plus の「イコルオプション検索」を OFF にすると再開します。",
        "Disable ichor search in Inventory Plus to resume.", "Inventory Plus의 아이커 검색을 끄면 재개합니다."},
    frames_only = {"等級枠のみ。その他の加工は Inventory Plus が担当します。",
        "Grade borders only. Inventory Plus handles other decorations.", "등급 테두리만 적용합니다. 나머지는 Inventory Plus에서 표시합니다."},
    limited_plus = {"等級枠のみ。Inventory Plus の設定を確認できません。",
        "Grade borders only. Inventory Plus settings are unavailable.", "Inventory Plus 설정을 확인할 수 없어 등급 테두리만 표시합니다."},
    wait_plus = {"Inventory Plus の設定が確認できると再開します。",
        "Waiting for Inventory Plus settings.", "Inventory Plus 설정을 기다리는 중입니다."},
    party_down = {"%s が戦闘不能になりました", "%s has fallen", "%s 님이 사망했습니다"},
    party_up = {"%s が復活しました", "%s has revived", "%s 님이 부활했습니다"},
    no_ark = {"アークが未装備です", "Ark not equipped", "아크 미착용"},
    no_seal = {"エンブレムが未装備です", "Seal not equipped", "인장 미착용"},
    no_both = {"アークとエンブレムが未装備です", "Ark and seal not equipped", "아크와 인장 미착용"},
    blessing = {"ヴァカリネの加護を装備中", "Vakarine's Blessing equipped", "바카리네의 가호 착용 중"},
    round = {"ラウンド %d / %d クリア", "Round %d / %d cleared", "라운드 %d / %d 완료"},
    wait_match = {"自動マッチング中だけ背面に移します。", "Applies only while matchmaking.", "자동 매칭 중에만 적용합니다."},
    wait_vaka = {"レイドで加護付き装備が5点以上なら自分だけに通知します。", "Local alert for five blessed pieces in a raid.", "레이드에서 가호 장비 5개 이상 착용 시 본인에게만 알립니다."},
    wait_equipment = {"対象ハードレイドの入場画面で確認します。", "Checks gear at supported hard raid entrances.", "대상 하드 레이드 입장 창에서 확인합니다."},
    wait_enchant = {"スキル錬成の対象装備を選ぶと適用します。", "Select equipment in the skill enchant window.", "스킬 연성 창에서 장비를 선택하세요."},
    wait_materials = {"必要素材が揃うとセットします。錬成は実行しません。", "Fills available materials without starting a roll.", "재료가 충분할 때만 등록합니다. 연성은 실행하지 않습니다."},
    wait_song = {"街の BGM プレイヤーで再生した曲を次の街で再生します。", "Play a song in town to resume it on your next town visit.", "마을에서 곡을 재생하면 다음 마을 입장 시 재생합니다."},
    wait_floor = {"ヴェルニケの入場時に前回の入力階層を使用します。", "Remembers the last floor entered for Velnice.", "베르니케 입장 시 마지막에 입력한 층을 사용합니다."},
    party_buff = {"PT バフの絞り込み", "Filter party buffs", "파티 버프 필터"},
    party_ids = {"表示するバフ", "Selected buffs", "표시할 버프"},
    buff_search = {"検索", "Search", "검색"},
    buff_all = {"すべて", "All", "전체"},
    buff_selected = {"選択中", "Selected", "선택됨"},
    buff_seen = {"PT で見た", "Seen in party", "파티에서 본 버프"},
    buff_unseen = {"PT で見たバフはありません", "No party buffs seen yet", "확인한 파티 버프가 없습니다"},
    buff_unsaved = {"保存失敗", "Save failed", "저장 실패"},
    buff_hint = {"バフ名・ID", "Buff name or ID", "버프 이름 또는 ID"},
    buff_clear = {"検索を解除", "Clear search", "검색 지우기"},
    buff_empty = {"該当するバフがありません", "No matching buffs", "일치하는 버프가 없습니다"},
    apply_buffs = {"バフのみ適用", "Apply buffs", "버프만 적용"},
    buff_scope = {"PT バフのみ", "Party buffs only", "파티 버프만"},
    buff_everything = {"全項目", "All settings", "전체 설정"},
    buff_counts = {"表示 %d 件 ・ 対象外 %d 件", "Show %d · Skipped %d", "표시 %d개 · 제외 %d개"},
    buff_note = {"ON 時は未選択の通常バフを隠します。", "When on, hide unselected buffs.", "활성화 시 선택 외 일반 버프는 숨깁니다."},
    buff_none = {"対象のバフがないため変更しません。", "No eligible buffs. No changes.", "대상 버프가 없어 유지합니다."},
    buff_skip = {"PT バフの一覧を読めないため変更しません。", "Buff list unavailable. Kept current settings.", "버프 목록 오류로 기존 설정을 유지합니다."},
    wait_buffs = {"項目名を押して表示するバフを選んでください。", "Click the label to choose buffs to show.", "항목을 눌러 표시할 버프를 선택하세요."},
    wait_catalog = {"バフ情報を取得できないため標準表示を維持します。", "Buff data unavailable. Keeping the game layout.", "버프 정보가 없어 기본 표시를 유지합니다."},
    display = {"表示", "View", "표시"},
    ui_scale = {"表示サイズ", "UI size", "UI 크기"},
    ui_language = {"表示言語", "Language", "표시 언어"},
    lang_auto = {"自動", "Auto", "자동"},
    channel_scale = {"CH 窓のサイズ", "CH size", "채널 창 크기"},
    scale_100 = {"小", "Small", "작게"},
    scale_115 = {"標準", "Standard", "기본"},
    scale_130 = {"大", "Large", "크게"},
    hud = {"画面", "HUD", "화면"},
    buttons = {"ボタン", "Tools", "버튼"},
    content = {"戦闘", "Battle", "전투"},
    auto_zoom = {"入場時ズーム", "Zoom", "확대"},
    pc_name = {"左上にキャラクター名", "Character name", "캐릭터 이름"},
    quest_hide = {"クエスト欄を隠す", "Hide quest list", "퀘스트 숨기기"},
    party_info = {"PT 欄の幅を調整", "Fit party width", "파티 너비 조정"},
    mini_btn = {"インスタンスの小ボタン非表示", "Hide instance buttons", "인던 버튼 숨기기"},
    market_display = {"街で商店ボタンを表示", "Shop buttons in town", "마을 상점 버튼"},
    shop_size = {"商店アイコンの大きさ", "Shop icon size", "상점 아이콘 크기"},
    cupole_portion = {"クポルポーション欄を隠す", "Hide Kupole potions", "큐폴 포션 숨기기"},
    pet_ring = {"ペットメニューを隠す", "Hide pet menu", "펫 메뉴 숨기기"},
    multiple_item = {"追加報酬券のお知らせ", "Reward ticket alert", "추가 보상권 알림"},
    ticket = {"追加報酬券を所持しています", "Reward ticket available", "추가 보상권 보유 중"},
    raid_record = {"レイド記録をコンパクトに", "Compact raid record", "레이드 기록 축소"},
    restart_move = {"復活窓を移動・カーソル合わせ", "Move panel and cursor", "부활 창 및 커서 이동"},
    auto_cast = {"キャラ別オートキャスト", "Auto-cast per character", "캐릭터별 자동 시전"},
    daily_quest = {"デイリークエストの別窓", "Daily quest window", "일일 퀘스트 창"},
    pt_info = {"PT メンバーのマップと CH", "Party map and channel", "파티원 맵과 채널"},
    gauges = {"キャラクターゲージ", "Character gauges", "캐릭터 게이지"},
    gauge_self = {"自分", "Self", "나"},
    gauge_other = {"他の人", "Others", "다른 유저"},
    gauge_tint = {"HPバーの色分け", "HP bar colors", "HP 바 색상"},
    gauge_marks = {"HPの点", "HP markers", "HP 표시점"},
    gauge_percent = {"HPの割合", "HP percentage", "HP 비율"},
    gauge_label = {"状態名", "Label", "상태명"},
    percent_size = {"HP割合の文字サイズ", "HP % font size", "HP 비율 글자 크기"},
    gauge_off = {"なし", "Off", "없음"},
    gauge_shared = {"共通", "UI", "공통"},
    gauge_limit = {"復讐の基準", "Revenge cutoff", "복수 기준"},
    gauge_revenge = {"復讐", "Revenge", "복수"},
    gauge_perfect = {"パーフェクト", "Perfect", "퍼펙트"},
    gauge_space = {"上の空きに収まらない文字を省略中です。", "Some text does not fit above the bar.", "게이지 위 공간이 부족해 일부 문구를 생략합니다."},
    gauge_percent_tip = {"HPの割合を整数で表示します。{nl}生存中は最低1%です。", "Shows whole HP percentages, rounded down.{nl}The minimum while alive is 1%.", "HP 비율의 소수점 이하는 버립니다.{nl}생존 중에는 최소 1%로 표시합니다."},
    gauge_label_tip = {"HPの割合の上に状態名を表示します。{nl}「共通」はRDの表示言語を使います。", "Shows the state above the HP percentage.{nl}UI follows the RD display language.", "HP 비율 위에 상태명을 표시합니다.{nl}공통은 RD 표시 언어를 따릅니다."},
    gauge_values = {"現在値／最大値", "Current / max", "현재값 / 최대값"},
    relic_gauge = {"スタミナ・RPゲージ", "Stamina + RP", "스태미나·RP"},
    gauge_hint = {"HPから推定した目安です。実際の発動とは異なる場合があります。", "Estimated from HP. Actual effects may differ.", "HP 기준 추정치로 실제 발동과 다를 수 있습니다."},
    gauge_note = {"{#70FF94}パーフェクト 90%%以上{/}　{#FF8C9F}復讐 %d%%以下{/}", "{#70FF94}Perfect ≥90%%{/} · {#FF8C9F}Revenge ≤%d%%{/}", "{#70FF94}퍼펙트 90%% 이상{/} · {#FF8C9F}복수 %d%% 이하{/}"},
    gauge_ratio = {"比率しか分からない場合は現在値と最大値を省略します。", "Current and maximum values require actual totals.", "비율만 알면 현재값과 최대값을 생략합니다."},
    gauge_mgt = {"MiniGaugeTextの数値を優先します。", "MiniGaugeText already shows values.", "MiniGaugeText 수치를 우선합니다."},
    gauge_nexus = {"Vakarine Equipの表示を優先します。", "Vakarine Equip uses this space.", "Vakarine Equip 표시를 우선합니다."},
    gauge_shield = {"シールドに重なる状態名や点を省略します。", "Labels and markers that overlap the shield are hidden.", "보호막과 겹치는 상태명이나 표시점은 숨깁니다."},
    separated_buff = {"分離バフの背景を隠す", "Hide split buff background", "분리 버프 배경 숨기기"},
    pause = {"一括停止", "Pause all", "모두 중지"},
    resume = {"再開", "Resume", "다시 시작"},
    settings = {"共通設定", "General settings", "공통 설정"},
    gear = {"RD Mini の共通設定", "RD Mini settings", "RD Mini 공통 설정"},
    import = {"旧設定を引き継ぐ", "Import settings", "이전 설정 가져오기"},
    p = {"Nexus P", "Nexus P", "Nexus P"},
    original = {"単体版", "Original", "원본"},
    back = {"戻る", "Back", "뒤로"},
    cancel = {"キャンセル", "Cancel", "취소"},
    fresh = {"新規で始める", "Start fresh", "새로 시작"},
    welcome = {"以前の設定が見つかりました", "Previous settings found", "이전 설정이 있습니다"},
    welcome_detail = {"全タブの変更点を確認して引き継げます。", "Review changes across all tabs first.", "모든 탭의 변경 사항을 확인할 수 있습니다."},
    choose = {"どちらの設定を引き継ぎますか？", "Choose one source", "가져올 설정을 선택하세요"},
    choose_detail = {"選んだ移行元の変更点を確認できます。", "Review the changes before applying.", "적용 전에 변경 사항을 확인하세요."},
    apply = {"まとめて適用", "Apply all", "모두 적용"},
    preview = {"現在 → 引き継ぎ後", "Current → New", "현재 → 적용 후"},
    same = {"変更はありません", "No changes", "변경 사항 없음"},
    zoom_value = {"入場時ズーム値", "Zoom level", "확대 값"},
    confirm_reset = {"表示位置を初期位置に戻しますか？", "Reset window positions?", "창 위치를 초기화할까요?"},
    reset_targets = {"設定・商店・デイリー・レイド記録・CH", "Panel, shops, quests, raid record, CH", "설정, 상점, 일일 퀘스트, 레이드 기록, 채널"},
    retry = {"保存失敗。再試行できます", "Save failed. Please retry.", "저장 실패. 다시 시도하세요."},
    invalid = {"設定を読めません。保存を停止中", "Invalid settings. Saving disabled.", "설정 오류. 저장 중지"},
    unsaved = {"保存失敗。このセッションのみ有効", "Save failed. Session only.", "저장 실패. 현재 세션만 적용"},
    missing = {"取込可能な設定がありません", "No compatible settings found", "가져올 설정 없음"},
    duplicate = {"旧 Mini Addons と重複のため停止", "Original Mini Addons detected", "기존 Mini Addons와 중복되어 중지"},
    badge_p = {"P待機", "P wait", "P대기"},
    badge_control = {"P制御", "P only", "P제어"},
    badge_part = {"一部", "Part", "일부"},
    badge_partial = {"一部待機", "Partial", "일부 대기"},
    badge_check = {"確認中", "Check", "확인중"},
    badge_unknown = {"不明", "P ?", "미확인"},
    badge_restart = {"再起動", "Restart", "재시작"},
    badge_window = {"窓待ち", "Close", "창대기"},
    badge_next = {"次回", "Next", "다음"},
    p_legend = {"P待機＝P版が担当　P制御＝個別OFFでも待機", "P wait = P active    P only = P in control", "P대기 = P에서 사용 중   P제어 = 꺼도 P가 제어"},
    p_loading = {"P版を確認中", "Checking Nexus Addons P", "P 버전 확인 중"},
    p_unknown = {"P版の状態不明のため待機中", "Waiting for valid P settings", "P 버전 상태 불명으로 대기 중"},
    p_on = {"P版で有効なため待機中", "Waiting because this is enabled in P", "P 버전에서 사용 중이므로 대기 중"},
    p_control = {"P版が制御するため待機中", "Waiting while P controls this feature", "P 버전이 제어하므로 대기 중"},
    p_buff = {"P版の分離バフ専用機能が有効なため待機中", "Waiting while P's separate buff module is enabled", "P 버전의 분리 버프 전용 기능이 켜져 있어 대기 중"},
    p_window = {"P版の処理待ち・対象の窓を閉じてください", "Waiting · Close the affected window", "P 버전 처리 대기 · 해당 창을 닫으세요"},
    p_visible = {"P版の窓が閉じるまで待機中", "Waiting for P's window to close", "P 버전 창이 닫힐 때까지 대기 중"},
    p_restart = {"P版の処理が残るため再起動待ち", "Restart the game to clear P hooks", "P 버전 처리 해제를 위해 재시작 필요"},
    p_gauge = {"一部待機・自分のRPはP版で表示", "Partial · P handles your RP gauge", "일부 대기 · 내 RP는 P 버전에서 표시"},
    p_rp = {"P版のRP補充と重なるため待機中", "Waiting for P's RP charger or entry", "P 버전 RP 충전과 겹쳐 대기 중"},
    p_inventory = {"P版の所持品表示を優先して待機中", "Waiting for P's inventory display", "P 버전 인벤토리 표시로 대기 중"},
    p_party = {"P版でPT欄が折りたたまれたため待機中", "Waiting for P's party list to expand", "P 버전 파티 목록이 접혀 대기 중"},
    p_width = {"P版がチャット欄の幅を調整中", "P controls the chat input width", "P 버전에서 채팅창 너비 조정 중"},
    p_reroll = {"P版の錬成処理を優先して待機中", "Waiting for P's skill reroll", "P 버전 스킬 재설정으로 대기 중"},
    p_all = {"P版が全受領・1段目は残せません", "P claims all tiers, including the first", "P 버전 전체 수령으로 첫 단계 유지 불가"},
    p_keep = {"P版の1段目保持を優先して待機中", "Waiting while P keeps the first tier", "P 버전 첫 단계 유지로 대기 중"},
    p_off_tip = {"P版の該当機能をOFFにしてください。", "Disable the matching feature in P.", "P 버전에서 해당 기능을 끄세요."},
    p_control_tip = {"P版のMini AddonsをOFFにして{nl}ゲームを再起動してください。", "Disable Mini Addons in P and restart the game.", "P 버전의 Mini Addons를 끄고 게임을 재시작하세요."},
    p_next = {"次の機会から実行します", "Resumes at the next opportunity", "다음 기회부터 실행합니다"},
    p_overlap = {"一部待機・通常のボス通知はP版で表示", "Partial · P handles regular boss notices", "일부 대기 · 일반 보스 알림은 P 버전에서 표시"},
    waiting = {"待機", "Waiting", "대기"},
    wait_chat_space = {"宛先が長いときは入力欄を優先します。", "Link buttons are hidden when the input area is too narrow.", "입력 공간이 부족하면 링크 버튼을 숨깁니다."},
    wait_ui = {"必要な画面部品の準備を待っています。", "Waiting for the required UI controls.", "필요한 UI가 준비될 때까지 기다립니다."},
    wait_entry = {"マップ入場後、約3秒で適用します。", "Applies about three seconds after entering the map.", "맵 입장 약 3초 후에 적용됩니다."},
    wait_quest = {"クエスト欄に対象デイリーの名前と地域が揃うと表示します。", "The daily quest needs a title and an area in the tracker.", "퀘스트 목록에 일일 퀘스트 이름과 지역이 필요합니다."},
    wait_party = {"PT欄にメンバーが表示されると適用します。", "Waiting for a party member to appear in the party panel.", "파티 창에 파티원이 표시되면 적용됩니다."},
    wait_location = {"表示できるPTメンバーのマップとCH情報がありません。", "No party member location and channel are available to display.", "표시할 파티원의 맵과 채널 정보가 없습니다."},
    wait_colony = {"コロニーでは標準表示を使います。", "Colony maps use the original gauges.", "콜로니에서는 기본 게이지를 사용합니다."},
    wait_relic = {"レリックを装備すると表示します。", "Equip a relic to show the gauge.", "렐릭을 장착하면 표시됩니다."},
    wait_rp = {"レリックの現在RPと上限値を取得中です。", "Waiting for current and maximum RP.", "현재 RP와 최대 RP를 불러오는 중입니다."},
    wait_rp_space = {"SPの下にRPと名前を表示する空きがありません。", "There is no room for RP and the nameplate below SP.", "SP 아래에 RP와 이름을 표시할 공간이 없습니다."},
    wait_instance = {"インスタンスマップに入ると適用します。", "Applies on instance maps.", "인스턴스 맵에서 적용됩니다."},
    wait_shops = {"商店を利用できる街に入ると表示します。", "Enter a town where shop shortcuts are available.", "상점을 이용할 수 있는 마을에서 표시됩니다."},
    wait_raid = {"対象のハードレイドに入ると追加報酬券を確認します。", "Tickets are checked when you enter a supported hard raid.", "대상 하드 레이드에 입장하면 추가 보상권을 확인합니다."},
    wait_record = {"レイド記録のウィンドウが開くと適用します。", "Applies when the raid record window opens.", "레이드 기록 창이 열리면 적용됩니다."},
    wait_revive = {"復活の選択肢が表示されると適用します。", "Applies when the revive window opens.", "부활 창이 열리면 적용됩니다."},
    wait_character = {"キャラクター情報の取得を待っています。", "Waiting for character information.", "캐릭터 정보를 기다리고 있습니다."},
    wait_cast = {"標準のオートキャスト設定を取得中です。", "Waiting for the game's auto-cast setting.", "게임의 자동 시전 설정을 불러오는 중입니다."},
    held = {"競合回避のため既存の表示を優先しています。", "The existing layout takes priority.", "충돌 방지를 위해 기존 표시를 유지합니다."},
    failed = {"利用不可。OFF → ON で再試行できます。", "Unavailable. Turn off and on to retry.", "사용 불가. 껐다가 다시 켜서 재시도하세요."},
    loading = {"起動待ち", "Starting", "시작 중"},
    paused = {"一括停止中", "Paused", "중지됨"},
    drag = {"左端をドラッグして移動", "Drag the left edge to move", "왼쪽 끝을 드래그하여 이동"},
    close_panel = {"設定を閉じる", "Close settings", "설정 닫기"},
    reset = {"位置を戻す", "Reset position", "위치 초기화"}
}
local language = 2
local function tr(key) return messages[key][language] end
local languages = {ja = 1, en = 2, ko = 3}
local language_names = {"日本語", "English", "한국어"}
local function select_language(code)
    local country = option.GetCurrentCountry()
    language = languages[code] or (country == "Japanese" and 1 or country == "kr" and 3 or 2)
end
local scales = {100, 115, 130}
local shop_sizes = {
    [44] = {shop_larger = 56},
    [56] = {shop_smaller = 44, shop_larger = 64},
    [64] = {shop_smaller = 56}
}
local function valid_scale(value)
    for _, percent in ipairs(scales) do
        if percent == value then return true end
    end
    return false
end

local state = {}
local bet = {}
bet.fields = {"bet_rate1", "bet_count1", "bet_rate2", "bet_count2"}
local function bet_number(n, i)
    return type(n) == "number" and n % 1 == 0 and n >= 1 and n <= (i % 2 == 1 and 20 or 99999999)
end
local function valid_stamp(s)
    return type(s) == "string" and #s == 14 and s:match("^%d+$") ~= nil
end


-- Store only selected IDs in the flat account settings. A missing selection
-- in an existing v2 file must never change any of its original switches.
local function pack_ids(set)
    local ids = {}
    for n in pairs(set) do ids[#ids + 1] = n end
    table.sort(ids)
    return table.concat(ids, ","), #ids
end

local function unpack_ids(text)
    local set = {}
    if type(text) ~= "string" or #text > 262144 then return set end
    for digits in text:gmatch("%d+") do
        if #digits > 9 or digits:sub(1, 1) == "0" then return {} end
        set[tonumber(digits)] = true
    end
    if pack_ids(set) ~= text then return {} end
    return set
end

local function regular(cls)
    if not cls or cls.Group1 ~= "Buff" or not cls.ClassName then return false end
    -- Older party windows use ShowIcon. Newer ones use a list keyed by
    -- class name, which can both include and exclude different buffs.
    if type(IS_PARTY_INFO_SHOWICON) == "function" then
        return cls.ClassName ~= "TeamLevel" and IS_PARTY_INFO_SHOWICON(cls.ShowIcon) == true
    end
    return type(GetClass) == "function" and GetClass("party_buff_display", cls.ClassName) ~= nil
end

local function buff_image(cls)
    local image = GET_BUFF_ICON_NAME and GET_BUFF_ICON_NAME(cls) or "icon_" .. (cls.Icon or "None")
    if image and image ~= "icon_None" and image ~= "None" and image ~= "" then return image end
end

local function choice_image(cls)
    return cls.Name and cls.Name ~= "None" and buff_image(cls)
end

local function selectable(cls)
    return regular(cls) and choice_image(cls)
end

-- Accept only the numeric map written by the two add-ons. No Lua execution,
-- duplicate IDs, trailing statements, nested values or implicit conversions.
local function read_buff_map(path, lua)
    local f, _, code = io.open(path, "rb")
    if not f then return nil, code == 2 end
    local raw = f:read(1048577)
    f:close()
    if not raw or #raw > 1048576 then return end
    raw = raw:gsub("^\239\187\191", "")
    local start = lua and "^%s*return%s*{%s*()" or "^%s*{%s*()"
    local entry = lua and '^%[%s*"([1-9]%d*)"%s*%]%s*=%s*([01])%s*()'
        or '^"([1-9]%d*)"%s*:%s*([01])%s*()'
    local pos = raw:match(start)
    if not pos then return end
    local map = {}
    while not raw:match("^}%s*$", pos) do
        local digits, v, after = raw:match(entry, pos)
        if not digits or #digits > 9 or map[digits] ~= nil then return end
        map[digits] = v == "1"
        if raw:match("^}%s*$", after) then break end
        pos = raw:match("^,%s*()", after)
        if not pos or (not lua and raw:sub(pos, pos) == "}") then return end
    end
    return map
end

local function buff_preview(source, saved)
    local map
    if source == "original" then
        map = read_buff_map("../addons/mini_addons/buffs.json", false)
    else
        local prefix = "../addons/_nexus_addons_p/" .. state.aid .. "/mini_addons_buffs"
        local missing
        map, missing = read_buff_map(prefix .. ".lua", true)
        if missing then map = read_buff_map(prefix .. ".json", false) end
    end
    if not map then return end
    local chosen, skipped, count, previous = {}, 0, 0, 0
    for digits, show in pairs(map) do
        if show then
            local n = tonumber(digits)
            if selectable(GetClassByType("Buff", n)) then chosen[n], count = true, count + 1
            else skipped = skipped + 1 end
        end
    end
    -- Replace only choices the player can review on this client. Hidden
    -- IDs remain in the account file and do not inflate the visible counts.
    for n in pairs(unpack_ids(saved)) do
        if selectable(GetClassByType("Buff", n)) then previous = previous + 1
        else chosen[n] = true end
    end
    return {ids = pack_ids(chosen), count = count, previous = previous, skipped = skipped}
end

local gauges = {
    min_size = 13, max_size = 36,
    rows = {
        {"gauge_tint", "self_tint", "other_tint"},
        {"gauge_marks", "self_marks", "other_marks"},
        {"gauge_values", "self_values", "other_values"},
        {"gauge_percent", "self_percent", "other_percent"},
        {"relic_gauge", "relic_gauge"}
    },
    fields = {},
    labels = {"off", "shared", "ja", "en", "ko"}
}
for _, row in ipairs(gauges.rows) do
    if row[3] then
        gauges.fields[#gauges.fields + 1] = row[2]
        gauges.fields[#gauges.fields + 1] = row[3]
    end
end

local function defaults()
    local options = {version = 2, paused = false, zoom = 336, ui_scale = 115, channel_scale = 115,
        shop_size = 56, ui_language = "auto", party_ids = "", gauge_label = "off", revenge_limit = 44}
    options.percent_size = gauges.min_size
    options.weekly_boss_reward, options.keep_first, options.reward_week = false, false, "previous"
    options.coin_use, options.coin_scope = false, "new"
    options.boss_skip, options.boss_skip_quest = true, false
    options.bet_enabled, options.bet_first, options.bet_second = false, true, true
    options.bet_rate1, options.bet_count1 = 20, 10
    options.bet_rate2, options.bet_count2 = 1, 99999998
    for _, key in ipairs(gauges.fields) do options[key] = false end
    for _, key in ipairs(keys) do options[key] = false end
    return options
end
local prefs = defaults()
local function auto_bet()
    return prefs.bet_enabled and (prefs.bet_first or prefs.bet_second)
end

-- Keep the original RP key for imports. Explicitly switching the pair off
-- selects two bars, while an untouched installation keeps the client's HUD.
function gauges.own_rows()
    return prefs.relic_gauge or prefs.gauge_layout or prefs.self_tint or prefs.self_marks or prefs.self_values
end

function gauges.own()
    return gauges.own_rows() or prefs.self_percent
end

function gauges.others()
    return prefs.other_tint or prefs.other_marks or prefs.other_values or prefs.other_percent
end

local function requested(key)
    if key == "relic_gauge" then return gauges.own() or gauges.others() end
    return prefs[key] or key == "auto_gacha" and auto_bet()
end
local status = {}

-- P owns its settings and hooks. Keep transient decisions out of the RD preferences.
local coexist = {}
do
    local nested = {auto_zoom=true, cupole_portion=true, velnice=true, event_shout=true, baubas_call=true}
    -- P still writes to these controls or handles the event with the individual switch off.
    local exclusive = {quest_hide=true, under_staff=true, chat_frame=true, event_shout=true}
    coexist.handoff = {separated_buff=true, party_info=true, cupole_portion=true}
    -- P keeps its version local. Use each loaded definition's update stamp,
    -- never the account's last viewed version. Index the list once per load.
    local definitions, rows
    local function supports_handoff(core, key)
        local list = core.badge_children and core.badge_children.mini_addons
        if type(list) ~= "table" then return false end
        if list ~= definitions then
            definitions, rows = list, {}
            for i, def in ipairs(list) do
                if type(def) == "table" and coexist.handoff[def.name] then rows[def.name] = i end
            end
        end
        local def = list[rows[key]]
        if type(def) ~= "table" or def.name ~= key or type(def.updated) ~= "string" then return false end
        local major, minor, patch = def.updated:match("^(%d+)%.(%d+)%.(%d+)$")
        if not major then return false end
        major, minor, patch = tonumber(major), tonumber(minor), tonumber(patch)
        if major ~= 2 then return major > 2 end
        if minor ~= 33 then return minor > 33 end
        return patch >= 2
    end
    -- These jobs or hooks can outlive their switch. Keep this evidence across GAME_START.
    local persistent = {rp_charge=true, goodbye_ragana=true, group_chat=true}
    local residual = {}
    local delayed = {skill_enchant="common_skill_enchant", auto_craft="itemcraft"}
    local windows = {daily_quest="mini_addons_p_q7quest", channel_info="mini_addons_p_channel"}
    local seen_mini = false
    local all = {"weekly_boss_reward", "keep_first", "coin_use"}
    -- RD's separate Favorites buttons do not share a control or entry handler with P.
    for _, key in ipairs(keys) do
        if key ~= "boss_entry" then all[#all + 1] = key end
    end

    local function switch(settings, key)
        local value = settings[key]
        if nested[key] then value = type(value) == "table" and value.use end
        if value == 0 or value == 1 then return value end
    end

    local function context()
        if type(_G.MINI_ADDONS_ON_INIT) == "function" then return "duplicate" end
        if type(_G._NEXUS_ADDONS_P_ON_INIT) ~= "function" then
            if state.p_detected then return "p_unknown" end
            return
        end
        state.p_detected = true
        local author = _G.ADDONS and _G.ADDONS.norisan
        local core = author and author._NEXUS_ADDONS_P
        if not core then return "p_loading" end
        if core.origin_conflict or tostring(session.loginInfo.GetAID()) ~= state.aid then return "p_unknown" end
        if not state.p_map_ready or not core.loaded or not core.settings then return "p_loading" end
        if core.loaded ~= true or tostring(core.active_id) ~= state.aid or type(core.settings) ~= "table"
            or not core.map_id or core.map_id ~= session.GetMapID() then return "p_unknown" end
        local player = session.GetMySession()
        if not player or not core.cid or tostring(player:GetCID()) ~= tostring(core.cid) then return "p_unknown" end
        local mini, entry = author.MINI_ADDONS_P, core.settings.mini_addons
        if type(entry) ~= "table" then return "p_unknown" end
        if entry.use == 0 then
            if mini and (mini.initialized or mini.game_start_catch_up) then return "p_loading" end
            if mini and (mini.frame or mini.hook_installed and next(mini.hook_installed)) then seen_mini = true end
            return nil, core
        end
        if entry.use ~= 1 then return "p_unknown" end
        seen_mini = true
        if not mini or not mini.initialized then return "p_loading" end
        if mini.initialized ~= true or mini.game_start_catch_up ~= true or type(mini.settings) ~= "table"
            or tostring(mini.active_id) ~= state.aid or tostring(mini.cid) ~= tostring(core.cid) then
            return "p_unknown"
        end
        return nil, core, mini
    end

    local function independent(key, core)
        local cfg = core.settings
        if key == "rp_charge" then
            local charger = cfg.dungeon_rp_charger
            if core.dungeon_rp_charger_running or core.ip_entry then return "p_rp" end
            if type(charger) ~= "table" or (charger.use ~= 0 and charger.use ~= 1) then return "p_unknown" end
            if charger.use == 1 and (not core.MAP_SANCTUARY_3F or core.map_id == core.MAP_SANCTUARY_3F) then
                return "p_rp"
            end
        elseif key == "pt_info" or key == "party_buff" or key == "party_info" then
            local icons = cfg.party_icon_only
            if icons and icons.use == 1 and icons.expanded ~= 1 then return "p_party" end
        elseif key == "separated_buff" and cfg.separate_buff_custom and cfg.separate_buff_custom.use == 1 then
            return "p_buff"
        elseif key == "inventory_mod" and cfg.another_inventory and cfg.another_inventory.use == 1 then
            return "p_inventory"
        end
    end

    local function decision(key, reason, core, mini)
        if reason or not core then return reason end
        -- P can leave a delayed material fill or crafting callback in the current window.
        local name = delayed[key]
        local window = name and ui.GetFrame(name)
        local shown = window and window:IsVisible() == 1
        if name and not shown then residual[name] = nil end
        if mini then
            local cfg = mini.settings
            local flag = switch(cfg, key)
            if not flag then return "p_unknown" end
            if flag == 1 then
                if persistent[key] then residual[key] = true end
                if shown then residual[name] = true end
                if key == "relic_gauge" then return "p_gauge" end
                -- P sets this flag only when delegating modern inventory search to the client.
                if key == "icor_status_search" and mini.ikor_search_unsupported_logged == true
                    and INV_FIXED_SLOTSET_OF_TAB and INV_REFRESH_SLOT_FILTER_ALPHA and INV_FIXED_SLOT_BY_GUID then
                    return independent(key, core)
                end
                return "p_on"
            end
            if key == "weekly_boss_reward" or key == "keep_first" then
                local other = switch(cfg, key == "keep_first" and "weekly_boss_reward" or "keep_first")
                if not other then return "p_unknown" end
                if other == 1 then return key == "keep_first" and "p_all" or "p_keep" end
            elseif key == "chat_new_btn" and cfg.chat_width and cfg.chat_width.use == 1 then
                return "p_width"
            elseif key == "skill_enchant" and cfg.skill_reroll == 1 then
                return "p_reroll"
            end
        end
        if seen_mini and (exclusive[key] or (coexist.handoff[key] and not supports_handoff(core, key))) then
            return mini and "p_control" or "p_restart"
        end
        if residual[key] then return "p_restart" end
        if shown and (residual[name] or (key == "auto_craft" and window.HaveUpdateScript
            and window:HaveUpdateScript("CREATE_CRAFT_ARTICLE") == true)) then return "p_window" end
        if windows[key] and seen_mini then
            local f = ui.GetFrame(windows[key])
            if f and f:IsVisible() == 1 then return "p_visible" end
        end
        return independent(key, core)
    end

    local function read(key)
        return decision(key, context())
    end

    function coexist.live(key)
        if key == "boss_entry" then return end
        if not state.p_detected and type(_G._NEXUS_ADDONS_P_ON_INIT) ~= "function"
            and type(_G.MINI_ADDONS_ON_INIT) ~= "function" then return end
        local ok, value = pcall(read, key)
        if not ok then return "p_unknown" end
        return value
    end

    function coexist.blocked(key)
        local reason = state.holds and state.holds[key]
        if not reason or reason == "p_gauge" then reason = coexist.live(key) end
        return reason and reason ~= "p_gauge"
    end

    function coexist.sync()
        if not state.p_detected and type(_G._NEXUS_ADDONS_P_ON_INIT) ~= "function"
            and type(_G.MINI_ADDONS_ON_INIT) ~= "function" then
            state.holds = state.holds or {}
            return
        end
        local ok, reason, core, mini = pcall(context)
        if not ok then reason = "p_unknown" end
        if reason == "p_loading" and (state.ticks or 0) >= 6 then
            state.p_delays = (state.p_delays or 0) + 1
            if state.p_delays > 24 then reason = "p_unknown" end
        else
            state.p_delays = nil
        end
        local holds = state.holds or {}
        state.holds, state.p_mini = holds, mini ~= nil
        if state.p_reason ~= reason then state.p_reason, state.redraw = reason, true end
        for _, key in ipairs(all) do
            local valid, next_reason = pcall(decision, key, reason, core, mini)
            if not valid then next_reason = "p_unknown" end
            if next_reason ~= holds[key] then
                holds[key], state.redraw = next_reason, true
            end
        end
    end
end

local function child(parent, name)
    return parent and GET_CHILD_RECURSIVELY(parent, name)
end

local function control(parent, kind, name, x, y, w, h)
    local c = parent:CreateOrGetControl(kind, name, x, y, w, h)
    AUTO_CAST(c)
    return c
end

local function label(parent, name, x, y, w, h, caption)
    local c = parent:GetChild(name)
    if not c then
        c = control(parent, "richtext", name, x, y, w, h)
        c:EnableHitTest(0)
        c:EnableTextOmitByWidth(1)
    end
    if c:GetText() ~= caption then c:SetText(caption) end
    if c:IsVisible() == 0 then c:ShowWindow(1) end
    return c
end

-- Only RD-owned windows use these helpers. Recalculate from the original
-- coordinates, including controls that CreateOrGetControl has already created.
local function px(value, scale)
    return math.floor((value * (scale or prefs.ui_scale) + 50) / 100)
end

local function font(size, scale)
    return "{ol}{s" .. px(size, scale) .. "}"
end

local function fit(c, x, y, w, h)
    if c:GetWidth() ~= w or c:GetHeight() ~= h then c:Resize(w, h) end
    if c:GetX() ~= x or c:GetY() ~= y then c:SetOffset(x, y) end
    return c
end

local function rd_control(parent, kind, name, x, y, w, h, scale)
    x, y, w, h = px(x, scale), px(y, scale), px(w, scale), px(h, scale)
    return fit(control(parent, kind, name, x, y, w, h), x, y, w, h)
end

local function rd_label(parent, name, x, y, w, h, size, text)
    x, y, w, h = px(x), px(y), px(w), px(h)
    return fit(label(parent, name, x, y, w, h, font(size) .. text), x, y, w, h)
end

local function clamp(x, max)
    return math.max(0, math.min(math.floor(x), max))
end

local function place(frame, x, y)
    local w, h = ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
    frame:SetPos(clamp(x, w - frame:GetWidth()), clamp(y, h - frame:GetHeight()))
end

-- Clamping a larger window near a screen edge must not overwrite the
-- preferred position when a child button sends a mouse-up to its parent.
local function place_window(frame, x, y, prefix)
    place(frame, x, y)
    state[prefix .. "x"], state[prefix .. "y"] = frame:GetX(), frame:GetY()
end

-- The stock codec accepts trailing input. Reject a damaged root object before loading.
local function read_json(path, flat)
    local f, _, code = io.open(path, "rb")
    if not f then return nil, code ~= 2 end
    local raw = f:read(1048577)
    f:close()
    if not raw or #raw > 1048576 then return nil, true end
    raw = raw:gsub("^\239\187\191", "")
    if not raw:match("^%s*{.*}%s*$") then return nil, true end
    if flat and (not raw:match("^%s*{[^{}%[%]]*}%s*$") or raw:find(",%s*}")) then
        return nil, true
    end
    -- A trailing sentinel also catches concatenated objects in nested legacy files.
    local ok, parsed = pcall(require("json_imc").decode, "[" .. raw .. ",true]")
    if not ok or type(parsed) ~= "table" or type(parsed[1]) ~= "table"
        or parsed[2] ~= true or parsed[3] ~= nil then return nil, true end
    return parsed[1], false
end

-- New switches are optional in existing v2 files. Keep the original checks
-- for the required v2 keys so incomplete or damaged files are not rewritten.
local optional = {
    auto_gacha = true, goodbye_ragana = true, dialog_ctrl = true,
    automatch_layer = true, bgm = true, chat_recv = true, velnice = true,
    equip_info = true, vakarine = true, enchant_tooltip = true, skill_enchant = true,
    inventory_mod = true, icor_status_search = true,
    reroll_option = true, auto_craft = true, boss_rank = true, under_staff = true, rp_charge = true, status_upgrade = true,
    hair_enchant = true, solodun_reward = true, boss_entry = true,
    chat_frame = true, memberinfo = true, chat_new_btn = true,
    channel_info = true, group_chat = true, chat_system = true, event_shout = true, baubas_call = true
}
local function load_prefs()
    local data, bad = read_json(state.path, true)
    if bad then return false end
    if not data then
        -- Windows may have stopped between the two renames of the previous save.
        local backup, backup_bad = read_json(state.path .. ".bak", true)
        if backup_bad then return false end
        if not backup then
            state.new_account = true
            return true
        end
        data = backup
        state.recovered = true
    end
    if (data.version ~= 1 and data.version ~= 2) or type(data.paused) ~= "boolean" then return false end
    local valid = defaults()
    if data.version == 2 and languages[data.ui_language] then valid.ui_language = data.ui_language end
    -- Older RD settings without a valid size used the small layout.
    valid.ui_scale = valid_scale(data.ui_scale) and data.ui_scale or 100
    -- Inherit the old window size once, before either setting can change.
    valid.channel_scale = valid_scale(data.channel_scale) and data.channel_scale or valid.ui_scale
    if shop_sizes[data.shop_size] then valid.shop_size = data.shop_size end
    for i, key in ipairs(keys) do
        if key == "party_buff" then
            valid.party_buff = data.party_buff == true
            valid.party_ids = pack_ids(unpack_ids(data.party_ids))
        elseif optional[key] then
            if data[key] ~= nil and type(data[key]) ~= "boolean" then return false end
            local opt_in = key == "under_staff" or key == "rp_charge" or key == "status_upgrade" or key == "hair_enchant"
                or key == "solodun_reward" or key == "boss_entry"
            valid[key] = data.version == 2 and data[key] == true and not (opt_in and state.recovered)
        elseif i <= 4 or data.version == 2 then
            if type(data[key]) ~= "boolean" then return false end
            valid[key] = data[key]
        end
    end
    if data.version == 2 then
        for _, key in ipairs({"boss_skip", "boss_skip_quest"}) do
            if data[key] ~= nil then
                if type(data[key]) ~= "boolean" then return false end
                if not state.recovered then valid[key] = data[key] end
            end
        end
        for _, key in ipairs(gauges.fields) do valid[key] = data[key] == true end
        if data.revenge_limit == 34 then valid.revenge_limit = 34 end
        local size = data.percent_size
        if type(size) == "number" and size >= gauges.min_size and size <= gauges.max_size and size % 1 == 0 then
            valid.percent_size = size
        end
        if data.gauge_label == "shared" or languages[data.gauge_label] then valid.gauge_label = data.gauge_label end
        valid.gauge_layout = data.gauge_layout == true or nil
        if data.hair_presets ~= nil and type(data.hair_presets) ~= "string" then return false end
        valid.hair_presets = data.hair_presets
        if data.solodun_week ~= nil then
            if type(data.solodun_week) ~= "string" or not data.solodun_week:match("^%d%d%d%d%d%d%d%d$") then return false end
            valid.solodun_week = data.solodun_week
        end
        if not state.recovered and (data.coin_scope == "all" or data.coin_scope == "new") then
            valid.coin_scope = data.coin_scope
            valid.coin_use = data.coin_use == true
        end
        -- Only RD can opt in. Incomplete or recovered settings cannot authorize a claim.
        if data.reward_week == "previous" or data.reward_week == "current" then
            valid.reward_week = data.reward_week
            valid.keep_first = data.keep_first == true
            valid.weekly_boss_reward = not state.recovered and data.weekly_boss_reward == true
                and type(data.keep_first) == "boolean"
        end
        if data.reward_pending ~= nil then
            if type(data.reward_pending) ~= "string"
                or not (data.reward_pending:match("^%d+:Damage:%d+$") or data.reward_pending:match("^%d+:Ranking:%d+$")) then
                return false
            end
            valid.reward_pending = data.reward_pending
        end
        if type(data.zoom) ~= "number" or data.zoom % 1 ~= 0 or data.zoom < 1 or data.zoom > 700 then
            return false
        end
        valid.zoom = data.zoom
        if valid_stamp(data.goddess_end) then valid.goddess_end = data.goddess_end end
        if valid_stamp(data.bet_event) then valid.bet_event = data.bet_event end
        -- Never infer permission to spend silver from partial or recovered settings.
        local complete = type(data.bet_first) == "boolean" and type(data.bet_second) == "boolean"
        for i, key in ipairs(bet.fields) do
            if not bet_number(data[key], i) then complete = false end
        end
        if complete then
            valid.bet_first, valid.bet_second = data.bet_first, data.bet_second
            for _, key in ipairs(bet.fields) do valid[key] = data[key] end
            valid.bet_enabled = data.bet_enabled == true and not state.recovered
                and (data.bet_event == nil or valid_stamp(data.bet_event))
                and (data.goddess_end == nil or valid_stamp(data.goddess_end))
        end
        local floor = data.velnice_floor
        if type(floor) == "number" and floor % 1 == 0 and floor >= 1 and floor <= 99999 then
            valid.velnice_floor = floor
        end
        if type(data.bgm_row) == "string" and data.bgm_row:match("^MUSICINFO_%d+$")
            and type(data.bgm_title) == "string" and #data.bgm_title <= 512 then
            valid.bgm_row, valid.bgm_title = data.bgm_row, data.bgm_title
        end
        for key, v in pairs(data) do
            if key:match("^cast_%d+$") and (v == 0 or v == 1) then valid[key] = v end
        end
    end
    for _, key in ipairs({"x", "y", "shop_x", "shop_y", "daily_x", "daily_y", "record_x", "record_y", "channel_x", "channel_y"}) do
        if data[key] ~= nil then
            if type(data[key]) ~= "number" or data[key] % 1 ~= 0 then return false end
            valid[key] = data[key]
        end
    end
    valid.paused = data.paused
    prefs = valid
    return true
end

-- Keep a previous copy on Windows, where rename cannot replace an existing file.
local function write_prefs(options)
    local path = state.path
    local tmp, backup = path .. ".tmp", path .. ".bak"
    local raw = require("json_imc").encode(options)
    if #raw > 1048576 then return false end -- Never write a file read_json would reject.
    local file = assert(io.open(tmp, "wb"))
    local wrote = file:write(raw)
    local closed = file:close()
    if not wrote or not closed then return false end
    local original, _, code = io.open(path, "rb")
    if original then
        original:close()
        os.remove(backup)
        if not os.rename(path, backup) then return false end
    elseif code ~= 2 then
        return false
    end
    if os.rename(tmp, path) then return true end
    if original then os.rename(backup, path) end
    return false
end

local function save()
    if not state.path or state.read_only or state.duplicate then return end
    local ok, result = pcall(write_prefs, prefs)
    state.unsaved = not (ok and result)
end

-- Keep this allowlist independent of future tabs with actions requiring opt-in.
local import_keys = {
    "daily_quest", "pt_info", "relic_gauge", "separated_buff",
    "auto_zoom", "pc_name", "quest_hide", "party_info",
    "mini_btn", "market_display", "cupole_portion", "pet_ring",
    "multiple_item", "raid_record", "restart_move", "auto_cast", "party_buff",
    "automatch_layer", "bgm", "chat_recv", "velnice", "equip_info", "vakarine", "enchant_tooltip", "skill_enchant",
    "inventory_mod", "icor_status_search",
    "reroll_option", "auto_craft", "boss_rank", "chat_frame", "memberinfo", "chat_new_btn",
    "channel_info", "group_chat", "chat_system", "event_shout", "baubas_call"
}

local function read_source(path)
    local ok, data = pcall(read_json, path)
    if not ok or not data then return end
    local result = {}
    for _, key in ipairs(import_keys) do
        local value = data[key]
        if type(value) == "table" then value = value.use end
        if value == 0 or value == 1 or type(value) == "boolean" then
            result[key] = value == 1 or value == true
        end
    end
    local zoom = type(data.auto_zoom) == "table" and data.auto_zoom.zoom
    local n = (type(zoom) == "number" or type(zoom) == "string") and tonumber(zoom)
    if n and n >= 1 and n <= 700 and n % 1 == 0 then result.zoom = n end
    if next(result) then return result end
end

local function sources()
    if state.read_only then return {} end
    return {
        original = read_source("../addons/mini_addons/" .. state.aid .. "_1.json"),
        p = read_source("../addons/_nexus_addons_p/" .. state.aid .. "/mini_addons.json")
    }
end

local function review(source, only)
    local values = state.sources[source]
    if not values then return end
    local changes = {}
    local function compare(key)
        if values[key] ~= nil and values[key] ~= prefs[key] then
            changes[#changes + 1] = {key = key, before = prefs[key], after = values[key]}
        end
    end
    if only == nil then
        state.buff_preview = nil
        if values.party_buff ~= nil then
            local ok, preview = pcall(buff_preview, source, prefs.party_ids)
            state.buff_preview = ok and preview or {}
        end
    end
    local preview = state.buff_preview
    local ready = preview and preview.count and preview.count > 0
    state.buff_scope = preview ~= nil and state.origin == "settings"
    if only == nil then only = state.buff_scope and prefs.party_ids == "" end
    state.buff_only = only and state.buff_scope
    if not state.buff_only then
        for _, key in ipairs(import_keys) do
            if key ~= "party_buff" then compare(key) end
            if key == "auto_zoom" then compare("zoom") end
        end
    end
    if ready then
        values.party_ids = preview.ids
        compare("party_buff")
        compare("party_ids")
    end
    state.source, state.changes, state.view = source, changes, "review"
end

-- Persist the exact reviewed changes before any of the new features can run.
local function commit_changes(changes)
    if state.read_only or state.duplicate then return false end
    local candidate = {}
    for k, v in pairs(prefs) do candidate[k] = v end
    for _, change in ipairs(changes) do candidate[change.key] = change.after end
    if prefs.relic_gauge and not candidate.relic_gauge then candidate.gauge_layout = true end
    local ok, written = pcall(write_prefs, candidate)
    state.retry = not (ok and written)
    if state.retry then return false end
    prefs = candidate
    state.unsaved = false
    return true
end

local features = {}
local rewards = {}
local coins = {}
local function hide(frame, name)
    local c = child(frame, name)
    if c then c:ShowWindow(0) end
end

local function plain_text(c)
    if not c then return "" end
    local text = c:GetText()
    if not text or text == "None" then return "" end
    return (text:gsub("{nl}", "\n"):gsub("{[^}]*}", ""):match("^%s*(.-)%s*$"))
end

-- The quest tracker can be rebuilt in stages. Never infer a completed objective.
local function hide_daily()
    local f = ui.GetFrame(daily_id)
    if f then f:ShowWindow(0) end
end

local function save_drag(frame, prefix)
    local xkey, ykey = prefix .. "x", prefix .. "y"
    local old_x, old_y = state[xkey], state[ykey]
    place_window(frame, frame:GetX(), frame:GetY(), prefix)
    if old_x == state[xkey] and old_y == state[ykey] then return end
    if old_x ~= state[xkey] then prefs[xkey] = state[xkey] end
    if old_y ~= state[ykey] then prefs[ykey] = state[ykey] end
    save()
end

function MINI_ADDONS_RD_DAILY_MOVED(frame)
    if not state.active or not prefs.daily_quest or coexist.blocked("daily_quest") then return end
    save_drag(frame, "daily_")
end

local function show_daily()
    local quest = child(ui.GetFrame("questinfoset_2"), "_Q_7")
    local map = plain_text(child(quest, "QUESTINFOMAP")):match("([^\n]+)$")
    local title = plain_text(child(quest, "groupQuest_title"))
    local progress = plain_text(child(quest, "MON_1")):match("(%d+%s*/%s*%d+)")
    if not map or title == "" then
        hide_daily()
        return "wait_quest"
    end
    local frame = ui.GetFrame(daily_id)
    if not frame then
        frame = ui.CreateNewFrame("notice_on_pc", daily_id, 0, 0, 0, 0)
        if not frame then return "wait_ui" end
        AUTO_CAST(frame)
        frame:SetSkinName("chat_window")
        frame:SetLayerLevel(92)
        frame:EnableMove(1)
        frame:EnableHittestFrame(1)
        frame:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_DAILY_MOVED")
        state.daily_placed = false
    end
    if not state.daily_placed or state.daily_scale ~= prefs.ui_scale then
        local w, h = ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
        frame:Resize(px(258), px(62))
        place_window(frame, prefs.daily_x or w - px(276), prefs.daily_y or h * 0.39, "daily_")
        state.daily_scale = prefs.ui_scale
        state.daily_placed = true
    end
    rd_label(frame, "rd_title", 10, 7, 238, 22, 15, "{#ffe599}" .. title)
    rd_label(frame, "rd_area", 10, 32, 162, 22, 14, map)
    rd_label(frame, "rd_count", 174, 32, 80, 22, 14, "{#90e4d1}" .. (progress or "—"))
    frame:ShowWindow(1)
end
features.daily_quest = {update = show_daily, stop = hide_daily}

-- Keep only names across map changes. Client controls are not valid across a barrack trip.
local party_rows = {}
local function clear_party(keep)
    local frame = ui.GetFrame("partyinfo")
    for name in pairs(party_rows) do
        if not keep or not keep[name] then
            hide(frame and frame:GetChild(name), "rd_location")
            party_rows[name] = nil
        end
    end
end

local function show_party()
    local frame = ui.GetFrame("partyinfo")
    local list = session.party.GetPartyMemberList(PARTY_NORMAL)
    if not frame or not list then
        clear_party()
        return "wait_party"
    end
    local current = {}
    for i = 0, list:Count() - 1 do
        local member = list:Element(i)
        if member and tostring(member:GetAID()) ~= state.aid then
            local name = "PTINFO_" .. member:GetAID()
            local row = frame:GetChild(name)
            local map_id, ch = member:GetMapID(), member:GetChannel()
            local map = row and map_id and map_id > 0 and GetClassByType("Map", map_id)
            local location = row and row:GetChild("mini_addons_location")
            if map and map.Name and ch and ch >= 0 and not (state.p_mini and location and location:IsVisible() == 1) then
                local level, buffs = row:GetChild("lvbox"), row:GetChild("buffList")
                local x = level and level:GetX() or 76
                local width = math.min(row:GetWidth(), buffs and buffs:GetX() or 224) - x - 4
                local sp, offline = row:GetChild("sp"), row:GetChild("offline")
                local y = math.max(row:GetHeight() - 16, sp and sp:GetY() + sp:GetHeight() or 0)
                local h = row:GetHeight() - y
                if width >= 60 and y >= 52 and h >= 13 and (not offline or offline:IsVisible() == 0) then
                    current[name], party_rows[name] = true, true
                    local loc = label(row, "rd_location", x, y, width, h,
                        "{ol}{s11}{#bce9ff}CH " .. (ch + 1) .. "  " .. map.Name)
                    loc:Resize(width, h)
                    loc:SetOffset(x, y)
                end
            end
        end
    end
    clear_party(current)
    if not next(current) then return list:Count() == 0 and "wait_party" or "wait_location" end
end
features.pt_info = {update = show_party, stop = clear_party}

do
    local name_rows = {"name", "givenName", "familyName", "guildName", "achieveName",
        "achieveImg", "guildEmblem", "guildEmblem_edge", "rankEmblem"}
    local side_badges = {guildEmblem = true, guildEmblem_edge = true, rankEmblem = true}

    -- Keep the original Y on the control itself. A replacement control, or a Y
    -- changed by the client, starts a new layout instead of inheriting our shift.
    local function nameplate_shift(c)
        local shift = c:GetUserIValue("MINI_RD_NAME_SHIFT")
        if shift > 0 and c:GetY() == c:GetUserIValue("MINI_RD_NAME_Y") + shift then return shift end
        return 0
    end

    local function place_nameplate(frame, lower_edge)
        local rows, shift, bottom = {}, 0, 0
        local emblem = frame:GetChild("guildEmblem")
        local linked = emblem and type(MINIGAUGETEXT_ON_UPDATE_GUILDINFO) == "function"
        local emblem_shift = linked and nameplate_shift(emblem) or 0
        local guild = linked and frame:GetChild("guildName")
        local anchor = guild and guild:IsVisible() == 1
        for _, key in ipairs(name_rows) do
            local c = frame:GetChild(key)
            if c then
                local y = c:GetY()
                local base = y - nameplate_shift(c)
                -- MiniGaugeText may have just aligned these controls to the
                -- already shifted emblem, including on its first refresh.
                if emblem_shift > 0 and ((key == "guildName" and y == emblem:GetY() + emblem:GetHeight() - 20)
                    or (key == "guildEmblem_edge" and y == emblem:GetY() - 1)) then
                    base = y - emblem_shift
                end
                local visible = c:IsVisible() == 1 and c:GetHeight() > 0
                if lower_edge and visible then
                    -- Side badges follow the text but do not occupy the center.
                    if not side_badges[key] then shift = math.max(shift, lower_edge + 4 - base) end
                    bottom = math.max(bottom, base + c:GetHeight())
                end
                -- The callback reads the emblem even with the icon turned off.
                local follow = visible or (anchor and (key == "guildEmblem" or key == "guildEmblem_edge"))
                rows[#rows + 1] = {ctrl = c, base = base, follow = follow}
            end
        end
        if lower_edge and math.max(lower_edge + 2, bottom + shift) > frame:GetHeight() then return false end
        for _, row in ipairs(rows) do
            local c = row.ctrl
            local delta = row.follow and shift or 0
            local target = row.base + delta
            if c:GetUserIValue("MINI_RD_NAME_SHIFT") ~= delta
                or (delta > 0 and c:GetUserIValue("MINI_RD_NAME_Y") ~= row.base) then
                c:SetUserValue("MINI_RD_NAME_Y", row.base)
                c:SetUserValue("MINI_RD_NAME_SHIFT", delta)
            end
            if c:GetY() ~= target then
                local margin = c:GetMargin()
                c:SetMargin(margin.left, target, margin.right, margin.bottom)
            end
        end
        return true
    end

    -- Keep only handle numbers between scans. Fetch the actual frame and all
    -- combat data again, even when the client reuses a handle or a nameplate.
    local function visible(c)
        return c and c:IsVisible() == 1
    end

    local function amount(current, max)
        if type(current) == "number" and type(max) == "number" and max > 0 and current >= 0 then
            return {math.min(current, max), max}
        end
    end

    local function fraction(c)
        if c then
            AUTO_CAST(c)
            if c.GetCurPoint and c.GetMaxPoint then
                local pair = amount(c:GetCurPoint(), c:GetMaxPoint())
                if pair then pair.ratio = true end
                return pair
            end
        end
    end

    local function stats(handle, member, mine, hp, sp)
        local inst = member and member:GetInst()
        local s
        if not inst and handle and info and info.GetStat then
            local ok, result = pcall(info.GetStat, handle)
            if ok then s = result end
        end
        local h = inst and amount(inst.hp, inst.maxhp) or s and amount(s.HP, s.maxHP)
        local m = inst and amount(inst.sp, inst.maxsp) or s and amount(s.SP, s.maxSP)
        -- Uninspected PCs can expose a normalized gauge instead of real totals.
        if not mine and not inst then
            if h and h[2] <= 100 then h.ratio = true end
            if m and m[2] <= 100 then m.ratio = true end
        end
        local sta
        if mine and s and s.Stamina and s.MaxStamina then
            sta = amount(math.floor(s.Stamina / 1000), math.floor(s.MaxStamina / 1000))
        end
        return h or fraction(hp), m or fraction(sp), sta
    end

    local function blessing(key)
        local s = tostring(key):lower()
        if s:find("vakarine_bless", 1, true) or s:find("ヴァカリネの恩恵", 1, true)
            or s:find("vakarine's grace", 1, true) or s:find("바카리네의 은총", 1, true) then
            return "revenge"
        end
        if s:find("aure%a*_bless") or s:find("アウレルスの恩恵", 1, true)
            or s:find("aurellius' grace", 1, true) or s:find("아우뢸루스의 은총", 1, true) then
            return "perfect"
        end
    end

    local function inspect_gear(list, mine)
        if not list then return end
        local ids = mine and list:GetGuidList()
        local count = ids and ids:Count() or list:Count()
        if count == 0 then return end
        local counts, seen = {perfect = 0, revenge = 0}, {}
        local max_options = shared_item_goddess_icor and shared_item_goddess_icor.get_max_option_count
        local limit = max_options and max_options() or MAX_OPTION_EXTRACT_COUNT or 10
        for i = 0, count - 1 do
            local entry = not ids and list:GetEquipItemByIndex(i)
            local guid = ids and ids:Get(i) or entry and entry:GetIESID()
            if guid and tostring(guid) ~= "0" and not seen[guid] then
                seen[guid] = true
                if ids then entry = list:GetItemByGuid(guid) end
                local object = entry and entry:GetObject()
                if not object then return end
                local gear = GetIES(object)
                for j = 1, limit do
                    local key = TryGetProp(gear, "RandomOption_" .. j, "None")
                    if key and key ~= "" and key ~= "None" then
                        local kind = blessing(key) or ScpArgMsg and blessing(ScpArgMsg(key))
                        if kind then
                            counts[kind] = counts[kind] + 1
                            break
                        end
                    end
                end
            end
        end
        if counts.revenge >= 4 and counts.perfect < 4 then return "revenge" end
        if counts.perfect >= 4 and counts.revenge < 4 then return "perfect" end
        if not mine then return end
        local pc = GetMyPCObject()
        if pc and GET_SPECIAL_OPTION_VALUE then
            local p = tonumber((GET_SPECIAL_OPTION_VALUE(pc, "perfection"))) or 0
            local r = tonumber((GET_SPECIAL_OPTION_VALUE(pc, "revenge"))) or 0
            if p > 0 and r == 0 then return "perfect" end
            if r > 0 and p == 0 then return "revenge" end
        end
        return "both"
    end

    local function effect(name)
        if not name then return end
        local n = name:lower()
        if n == "revengestate_buff" then return "revenge" end
        if n == "perfectionstate_buff" or n == "perfectstate_buff" then return "perfect" end
    end

    local function profile(handle, member, mine)
        -- Party slots are only a filtered view. Read the original member data.
        if member then
            for i = 0, member:GetBuffCount() - 1 do
                local cls = GetClassByType("Buff", member:GetBuffIDByIndex(i))
                local kind = cls and effect(cls.ClassName)
                if kind then return kind end
            end
        end
        if handle and info and info.GetBuff and GetClass then
            if not state.gauge_buffs then
                local ids = {}
                for _, name in ipairs({"RevengeState_buff", "PerfectionState_buff", "PerfectState_buff"}) do
                    local cls = GetClass("Buff", name)
                    if cls and cls.ClassID and cls.ClassName == name then ids[cls.ClassID] = effect(name) end
                end
                state.gauge_buffs = ids
            end
            for id, kind in pairs(state.gauge_buffs) do
                if info.GetBuff(handle, id) then return kind end
            end
        end
        if mine then
            if not state.gauge_gear and session.GetEquipItemList then
                state.gauge_gear = inspect_gear(session.GetEquipItemList(), true)
            end
            return state.gauge_gear
        end
        -- Only use character details the user is currently viewing. A
        -- cached account alone can refer to another character or map.
        local compare = ui.GetFrame("compare")
        if visible(compare) and session.otherPC and session.otherPC.GetByStrAID then
            local aid = compare:GetUserValue("VIEWAID")
            if aid:match("^%d+$") and (not member or tostring(member:GetAID()) == aid) then
                local pc = session.otherPC.GetByStrAID(aid)
                if pc and pc:GetHandleVal() == handle and tostring(pc:GetAID()) == aid then
                    return inspect_gear(pc:GetEquipList(), false)
                end
            end
        end
    end

    local function resolve(pair, handle, member, mine)
        local ok, kind = pcall(profile, handle, member, mine)
        local perfect = not ok or kind ~= "revenge"
        local revenge = not ok or kind ~= "perfect"
        local mode
        if pair and pair[1] > 0 then
            local hp, max = pair[1] * 100, pair[2]
            mode = perfect and hp >= 90 * max and "perfect"
                or revenge and hp < (prefs.revenge_limit + 1) * max and "revenge" or "normal"
        end
        return mode, perfect, revenge
    end

    -- All painted pieces belong to a click-through group. Neither the live
    -- HP/SP controls nor their point values are replaced or resized.
    local colors = {
        normal = {"FFFFC16A", "FFFF8C14", "FFE35D06"},
        perfect = {"FF5EE693", "FF23C572", "FF17804A"},
        revenge = {"FFFF8998", "FFFF0035", "FF79001B"},
        hp = {"FFEF5A14", "FFC14827", "FF8A2B1C"},
        sp = {"FF46B6EC", "FF277EC1", "FF224690"},
        sta = {"FFFFE56F", "FFF5B427", "FFDF7027"},
        rp = {"FFA560CB", "FF8040A5", "FF60247E"}
    }

    local function piece(box, key, x, y, w, h, tone)
        if w <= 0 or h <= 0 then return end
        local pic = box:GetChild(key)
        if not pic then
            pic = control(box, "picture", key, x, y, w, h)
            pic:EnableHitTest(0)
            pic:SetImage("fullwhite")
            pic:SetEnableStretch(1)
        else
            AUTO_CAST(pic)
            fit(pic, x, y, w, h)
        end
        pic:SetColorTone(tone)
        pic:ShowWindow(1)
    end

    local function strip(box, key, pair, y, w, h, color)
        local n = math.max(1, math.floor(w * pair[1] / pair[2] + 0.5))
        -- Allocate even an empty fill below its label so refills cannot
        -- obscure text created while a character was dead or out of SP.
        local c = colors[color]
        piece(box, key .. "_light", 0, y, n, 1, c[1])
        piece(box, key, 0, y + 1, n, h - 2, c[2])
        piece(box, key .. "_base", 0, y + h - 1, n, 1, c[3])
        if pair[1] == 0 then
            for _, suffix in ipairs({"_light", "", "_base"}) do hide(box, key .. suffix) end
        elseif color == "revenge" then
            piece(box, "spark", n - 1, y, 1, h, "FFFFDED1")
        end
    end

    local function number(box, key, pair, y, w, color)
        if not pair or pair.ratio then return end
        local text = string.format("{ol}{s11}{#%s}%d/%d", color or "FFFFFF", pair[1], pair[2])
        local c = label(box, key .. "_value", 0, y - 7, w, 14, text)
        AUTO_CAST(c)
        c:EnableResizeByText(0)
        c:SetTextFixWidth(1)
        c:SetTextMaxWidth(w)
        c:EnableTextOmitByWidth(0)
        fit(c, 0, y - 7, w, 14)
        c:SetTextAlign("center", "center")
        c:SetText(text)
    end

    local function dot(box, key, pct, w, y, lit)
        local x = math.floor(w * pct / 100 + 0.5)
        local tone = key == "perfect" and "FF70FF94" or "FFFF4261"
        if lit then
            piece(box, key .. "_halo", x - 5, y - 3, 10, 6, key == "perfect" and "5070FF94" or "70FF0035")
        end
        -- A small octagon remains legible even with fonts lacking circle glyphs.
        piece(box, key .. "_edge", x - 4, y - 2, 8, 4, "FF180E0B")
        piece(box, key .. "_rim", x - 2, y - 4, 4, 8, "FF180E0B")
        piece(box, key .. "_dot", x - 3, y - 2, 6, 4, tone)
        piece(box, key .. "_dot_y", x - 2, y - 3, 4, 6, tone)
        piece(box, key .. "_core", x - 2, y - 2, 4, 4, lit and tone or "FF152226")
        if lit then piece(box, key .. "_shine", x - 1, y - 1, 2, 2, "FFFFF5D9") end
    end

    local function native_rows(frame, count)
        -- The compact stack supplies its own stamina fill. The native one
        -- would otherwise peek out beneath the new RP row.
        local sta = frame:GetChild("pcStaGauge")
        if sta then
            if count and visible(sta) then
                sta:SetUserValue("MINI_RD_STA", 1)
                sta:ShowWindow(0)
            elseif not count and sta:GetUserIValue("MINI_RD_STA") == 1 then
                sta:SetUserValue("MINI_RD_STA", 0)
                sta:ShowWindow(1)
            end
        end
        -- Only swap the stock three-row end caps. Never overwrite a new HUD skin.
        for _, side in ipairs({"L", "R"}) do
            local cap = frame:GetChild("pcinfo_bg_" .. side)
            if cap then
                AUTO_CAST(cap)
                local image = cap:GetImageName()
                if count == 2 and image == "pcinfo3_bg_" .. side then
                    cap:SetUserValue("MINI_RD_CAP", 1)
                    cap:SetImage("pcinfo_bg_" .. side)
                elseif cap:GetUserIValue("MINI_RD_CAP") == 1 and (count ~= 2 or image ~= "pcinfo_bg_" .. side) then
                    cap:SetUserValue("MINI_RD_CAP", 0)
                    if image == "pcinfo_bg_" .. side then cap:SetImage("pcinfo3_bg_" .. side) end
                end
            end
        end
    end

    local function restore_rows(frame)
        if frame:GetUserIValue("MINI_RD_LAYOUT_ACTIVE") == 1 then
            native_rows(frame, nil)
            place_nameplate(frame, nil)
            frame:SetUserValue("MINI_RD_LAYOUT_ACTIVE", 0)
        end
    end

    local function conceal(frame, name)
        local c = frame:GetChild(name)
        if visible(c) then c:ShowWindow(0) end
    end

    local function clear(frame, mine)
        if not frame then return end
        conceal(frame, "rd_gauges")
        conceal(frame, "rd_hp_percent")
        conceal(frame, "rd_hp_state")
        if mine then restore_rows(frame) end
    end

    -- These lines extend left of the HP fill. Keep them on the nameplate
    -- itself so the narrow gauge group cannot clip or offset them.
    local function caption(frame, key, x, y, width, height, size, color, value)
        local c = frame:GetChild(key)
        if not c then
            c = control(frame, "richtext", key, x, y, width, height)
            c:EnableHitTest(0)
            c:EnableResizeByText(0)
            c:SetTextFixWidth(1)
            c:EnableTextOmitByWidth(0)
            c:SetTextAlign("left", "center")
        else
            AUTO_CAST(c)
            fit(c, x, y, width, height)
        end
        local token = color .. "/" .. value .. "/" .. width .. "/" .. size
        local cached = c:GetUserValue("MINI_RD_CAPTION")
        if cached ~= token then
            -- A long label may stay too wide for the entire shield duration.
            if cached == "omit/" .. token then return false end
            c:SetTextMaxWidth(width)
            for n = size, 11, -1 do
                c:SetText("{ol}{s" .. n .. "}{#" .. color .. "}" .. value)
                if c:GetTextWidth() <= width then break end
                if n == 11 then
                    c:ShowWindow(0)
                    c:SetUserValue("MINI_RD_CAPTION", "omit/" .. token)
                    return false
                end
            end
            c:SetUserValue("MINI_RD_CAPTION", token)
        end
        if not visible(c) then c:ShowWindow(1) end
        return true
    end

    local function overlaps(c, bottom, height)
        return c and c:GetY() < bottom and c:GetY() + c:GetHeight() > bottom - height
    end

    -- Keep an outline gap even when only the label row crosses the shield.
    local shield_gap = 3
    local function room(c, left, bottom, width, height)
        if not overlaps(c, bottom, height) or left >= c:GetX() + c:GetWidth() + shield_gap then return width end
        return math.min(width, c:GetX() - left - shield_gap)
    end

    local function beside_bar(frame, hp, shield, external, bottom, height, minimum)
        local preferred = math.max(48, minimum)
        local left, right = hp:GetX(), hp:GetX() + hp:GetWidth()
        if overlaps(shield, bottom, height) then
            left = math.min(left, shield:GetX())
            right = math.max(right, shield:GetX() + shield:GetWidth())
        end
        if overlaps(external, bottom, height) then
            left = math.min(left, external:GetX())
            right = math.max(right, external:GetX() + external:GetWidth())
        end
        local cap = frame:GetChild("pcinfo_bg_L")
        if visible(cap) and overlaps(cap, bottom, height) then left = math.min(left, cap:GetX()) end
        local width = math.min(preferred, left - shield_gap - 1)
        if width >= minimum then return left - shield_gap - width, width end

        cap = frame:GetChild("pcinfo_bg_R")
        if visible(cap) and overlaps(cap, bottom, height) then right = math.max(right, cap:GetX() + cap:GetWidth()) end
        width = math.min(preferred, frame:GetWidth() - right - shield_gap - 1)
        if width >= minimum then return right + shield_gap, width end
    end

    local function percent_bounds(frame, hp, fill, base, external, shield, size)
        local x = hp:GetX()
        local left = math.max(0, x - 9)
        -- Size 13 keeps the original layout. Larger sizes reserve a full
        -- three-digit percentage and its outline even when HP drops to 1%.
        local small = size == gauges.min_size
        local height = small and 14 or size + 4
        local minimum = small and 36 or size * 3 + 3
        local bottom = base
        if overlaps(external, bottom, height) then bottom = external:GetY() - 1 end
        -- Reserve the marker's full halo and a gap even at 100% HP.
        local width = x - left + math.floor(fill * prefs.revenge_limit / 100 + 0.5) - 6
        local fits = (small or width >= minimum) and left + width <= frame:GetWidth()
        local blocked = room(shield, left, bottom, width, height) < width
        if fits and bottom >= height and not blocked then return left, bottom - height, width, height end
        local edge = math.max(bottom, height + 1)
        local side, space = beside_bar(frame, hp, shield, external, edge, height, minimum)
        if side and edge <= frame:GetHeight() then return side, edge - height, space, height end
        if fits and blocked then
            bottom = shield:GetY() - 1
            if bottom >= height and not overlaps(external, bottom, height) then
                return left, bottom - height, width, height
            end
        end
    end

    local function annotate(frame, health, mode, color, hp, fill, bottom, external, shield)
        local size = state.percent_preview or prefs.percent_size
        local left, top, width, height = percent_bounds(frame, hp, fill, bottom, external, shield, size)
        if not left and size > gauges.min_size then
            -- A custom nameplate may have room only for the original layout.
            size = gauges.min_size
            left, top, width, height = percent_bounds(frame, hp, fill, bottom, external, shield, size)
        end
        if not left or width < 1 then
            conceal(frame, "rd_hp_percent")
            conceal(frame, "rd_hp_state")
            return external and "gauge_mgt" or "gauge_space"
        end
        local percent = math.floor(health[1] * 100 / health[2])
        if health[1] > 0 then percent = math.max(1, percent) end
        if not caption(frame, "rd_hp_percent", left, top, width, height, size, color, percent .. "%") then
            conceal(frame, "rd_hp_state")
            return "gauge_space"
        end
        if prefs.gauge_label == "off" or not mode or mode == "normal" then
            conceal(frame, "rd_hp_state")
            return
        end
        local text = messages["gauge_" .. mode][languages[prefs.gauge_label] or language]
        -- A shield may cover just the upper line. Keep the percentage in place.
        local full = math.min(fill + 9, frame:GetWidth() - left)
        local space = room(shield, left, top, full, 14)
        local blocked = room(external, left, top, space, 14) < space
        if top < 14 or blocked or space < 1 or not caption(frame, "rd_hp_state", left, top - 14, space, 14, 12, color, text) then
            conceal(frame, "rd_hp_state")
            return blocked and "gauge_mgt" or space < full and "gauge_shield" or "gauge_space"
        end
    end

    local function extra(frame, sta)
        if not prefs.relic_gauge then return end
        sta = sta or fraction(frame:GetChild("pcStaGauge"))
        if not sta then return nil, nil, "wait_ui" end
        if not HEADSUPDISPLAY_OPTION or HEADSUPDISPLAY_OPTION.relic_equip ~= 1 then
            return sta, nil, "wait_relic"
        end
        if coexist.live("relic_gauge") or visible(frame:GetChild("pcRelicGauge")) then return sta, nil, "held" end
        local rp = amount(shared_item_relic.get_rp(GetMyPCObject()))
        return sta, rp, not rp and "wait_rp" or nil
    end

    local function paint(frame, handle, member, mine)
        local hp, sp = frame:GetChild("pcHpGauge"), frame:GetChild("pcSpGauge")
        if not visible(frame) or not visible(hp) or not visible(sp) or hp:GetWidth() < 8 then
            clear(frame, mine)
            return "wait_ui"
        end
        local prefix = mine and "self_" or "other_"
        local tint, marks, numbers = prefs[prefix .. "tint"], prefs[prefix .. "marks"], prefs[prefix .. "values"]
        local percent = prefs[prefix .. "percent"]
        local hp_text, sp_text = frame:GetChild("hptext"), frame:GetChild("sptext")
        local external = visible(hp_text) or visible(sp_text)
        local effect_text = visible(frame:GetChild("effecttext"))
        local values_held
        if numbers and (external or effect_text) then
            numbers = false
            values_held = effect_text and "gauge_nexus" or "gauge_mgt"
        end
        local health, mana, energy = stats(handle, member, mine, hp, sp)
        if not health then
            clear(frame, mine)
            return "wait_ui"
        end
        local mode, high, low
        if tint or marks or numbers or percent then mode, high, low = resolve(health, handle, member, mine) end
        local color = mode == "perfect" and "70FF94" or mode == "revenge" and "FF8C9F" or "FFFFFF"
        local sta, rp, reason
        if mine then
            sta, rp, reason = extra(frame, energy)
            if prefs.relic_gauge and not sta then
                clear(frame, true)
                return reason
            end
        end
        local count = rp and 4 or sta and 3 or 2
        local tall = count > 2 and numbers
        -- The native 104/103 px controls have different transparent margins.
        -- Their 101 px fills start at the left edge, 4/6 px below the top.
        -- Keep two pixels above HP for the frame. Tall rows own their track.
        local x, w = hp:GetX(), hp:GetWidth()
        local fill = w - (mine and 3 or 2)
        local top = hp:GetY() + (tall and 0 or mine and 2 or 4)
        local height = tall and (count * 12 + 2) or count > 2 and 25 or 18
        local offset = numbers and (tall and 5 or 6) or 4
        if visible(hp_text) then offset = math.max(offset, top - hp_text:GetY() + 4) end
        local shield = frame:GetChild("pcShieldGauge")
        local has_shield = (marks or percent) and visible(shield)
        if has_shield then
            AUTO_CAST(shield)
            if shield.GetCurPoint and shield:GetCurPoint() == 0 then has_shield = false end
        end
        local shield_overlap = has_shield and shield:GetY() + shield:GetHeight() > top - offset - 4
        local blocked = marks and (effect_text or top < offset + 4 or shield_overlap)
        if mine and gauges.own_rows() then
            local bottom = top + height
            if visible(sp_text) then
                local size = tonumber((sp_text:GetText() or ""):match("{s(%d+)}")) or 11
                bottom = math.max(bottom, sp_text:GetY() + math.max(16, sp_text:GetHeight(), size + 5))
            end
            if frame:GetUserIValue("MINI_RD_LAYOUT_ACTIVE") ~= 1 then
                frame:SetUserValue("MINI_RD_LAYOUT_ACTIVE", 1)
            end
            if not place_nameplate(frame, bottom) then
                clear(frame, true)
                return "wait_rp_space"
            end
            native_rows(frame, count)
        elseif mine then
            restore_rows(frame)
        end
        local text_hint
        if percent and not effect_text then
            local bottom = top - (numbers and not tall and 2 or 1)
            text_hint = annotate(frame, health, mode, color, hp, fill, bottom,
                visible(hp_text) and hp_text, has_shield and shield)
        else
            conceal(frame, "rd_hp_percent")
            conceal(frame, "rd_hp_state")
            if percent then text_hint = "gauge_nexus" end
        end
        if numbers and (health.ratio or not mana or mana.ratio) then values_held = "gauge_ratio" end
        local note = values_held or blocked and (effect_text and "gauge_nexus" or "gauge_shield") or reason
        local draw_marks = marks and not blocked
        if not (tint or numbers or draw_marks or sta) then
            conceal(frame, "rd_gauges")
            return note, text_hint
        end

        -- Cache only a description of what was painted on this specific frame.
        -- The game may discard it and create another with the same handle.
        local pad = draw_marks and offset + 4 or 4
        local sp_y = sp:GetY() - top
        local token = table.concat({w, height, pad, sp_y, prefs.revenge_limit, tint and 1 or 0, numbers and 1 or 0,
            draw_marks and 1 or 0, high and 1 or 0, low and 1 or 0, mode or "dead",
            health[1], health[2], health.ratio and 1 or 0, mana and mana[1] or -1, mana and mana[2] or -1,
            mana and mana.ratio and 1 or 0, sta and sta[1] or -1, sta and sta[2] or -1, sta and sta.ratio and 1 or 0,
            rp and rp[1] or -1, rp and rp[2] or -1}, "/")
        local box = frame:GetChild("rd_gauges")
        if not box then
            box = control(frame, "groupbox", "rd_gauges", x, top - pad, w, height + pad + 5)
            box:SetSkinName("None")
            box:EnableScrollBar(0)
            box:EnableHitTest(0)
        end
        fit(box, x, top - pad, w, height + pad + 5)
        if not visible(box) then box:ShowWindow(1) end
        if box:GetUserValue("MINI_RD_PAINT") == token then return note, text_hint end
        -- Make sure a newly enabled background never covers older labels.
        local layout = table.concat({count, tint and 1 or 0, numbers and 1 or 0}, "/")
        if box:GetUserValue("MINI_RD_LAYOUT") ~= layout then
            box:RemoveAllChild()
            box:SetUserValue("MINI_RD_LAYOUT", layout)
        else
            for i = 0, box:GetChildCount() - 1 do box:GetChildByIndex(i):ShowWindow(0) end
        end
        local rows = tall and {11, 11, 11, 11} or rp and {6, 4, 4, 4} or {6, 6, 6}
        local y = pad + (tall and 1 or 2)
        -- Preserve the stock two-pixel HP/SP divider unless fitting four
        -- compact rows or drawing the taller rows with embedded numbers.
        local sp_top = count == 2 and pad + sp_y + 2 or y + rows[1] + ((tall or rp) and 1 or 2)
        local sta_top, rp_top = sp_top + rows[2] + 1, sp_top + rows[2] + rows[3] + 2
        if sta then
            local stack_top = tall and pad or y + rows[1]
            piece(box, "stack", 0, stack_top, fill, pad + height - stack_top, "FF100A08")
            if mana then strip(box, "sp", mana, sp_top, fill, rows[2], "sp") end
            strip(box, "sta", sta, sta_top, fill, rows[3], "sta")
            if rp then strip(box, "rp", rp, rp_top, fill, rows[4], "rp") end
        end
        if tint or tall then
            if tall then piece(box, "hp_track", 0, y, fill, rows[1], "FF250F0A") end
            strip(box, "hp", health, y, fill, rows[1], tint and mode or "hp")
        end
        if draw_marks then
            if high then dot(box, "perfect", 90, fill, pad - offset, mode == "perfect") end
            if low then dot(box, "revenge", prefs.revenge_limit, fill, pad - offset, mode == "revenge") end
        end
        if numbers then
            number(box, "hp", health, y + math.floor(rows[1] / 2), fill, tint and "FFFFFF" or color)
            number(box, "sp", mana, sp_top + math.floor(rows[2] / 2), fill)
            if sta then number(box, "sta", sta, sta_top + 5, fill) end
            if rp then number(box, "rp", rp, rp_top + 5, fill) end
        end
        box:SetUserValue("MINI_RD_PAINT", token)
        return note, text_hint
    end

    local function nearby(my_handle)
        local current = {}
        if not SelectObject or not GetHandle or not info or not info.IsPC then return current end
        local pc = GetMyPCObject()
        if not pc then return current end
        local objects, count = SelectObject(pc, 600, "ALL")
        for i = 1, count or 0 do
            local handle = GetHandle(objects[i])
            if handle and handle > 0 and handle ~= my_handle and info.IsPC(handle) == 1 then
                local target = info.GetTargetInfo and info.GetTargetInfo(handle)
                if not target or target.IsDummyPC ~= 1 then current[handle] = true end
            end
        end
        return current
    end

    local function others(my_handle, party_only)
        -- Never rescan the area on each combat message. Party data takes
        -- precedence over nearby PCs, including when a member changes maps.
        local current = {}
        if not party_only then
            local ok, found = pcall(nearby, my_handle)
            if ok then current = found end
        end
        local party = session.party
        local me = party and party.GetMyPartyObj and party.GetMyPartyObj()
        local list = me and party.GetPartyMemberList(PARTY_NORMAL)
        for i = 0, (list and list:Count() or 0) - 1 do
            local member = list:Element(i)
            if member and tostring(member:GetAID()) ~= state.aid and member:GetMapID() == me:GetMapID()
                and member:GetChannel() == me:GetChannel() then
                local handle = member:GetHandle()
                if handle and handle > 0 and handle ~= my_handle then current[handle] = member end
            end
        end
        return current
    end

    local function clear_others(keep)
        for handle in pairs(state.gauge_handles or {}) do
            if not keep or not keep[handle] then clear(ui.GetFrame("charbaseinfo1_" .. handle), false) end
        end
        state.gauge_handles = {}
    end

    local function stop()
        clear(ui.GetFrame("charbaseinfo1_my"), true)
        clear_others()
        state.gauge_gear, state.gauge_buffs, state.gauge_other_hint = nil, nil, nil
        state.self_percent_hint, state.other_percent_hint = nil, nil
        state.gauge_pending, state.gauge_party = nil, nil
    end

    local function update(event, party_only, preview)
        local map = session.GetMapName()
        if not map or map:find("GuildColony_", 1, true) then
            stop()
            return map and "wait_colony" or "wait_ui"
        end
        local frame = ui.GetFrame("charbaseinfo1_my")
        local handle = session.GetMyHandle and session.GetMyHandle()
        local reason, text_hint
        if gauges.own() and frame then
            reason, text_hint = paint(frame, handle, nil, true)
        elseif gauges.own() then
            reason = "wait_ui"
        else
            clear(frame, true)
        end
        if state.self_percent_hint ~= text_hint and state.view == "gauges" then state.redraw = true end
        state.self_percent_hint = text_hint
        if not event or party_only then
            local previous, previous_text = state.gauge_other_hint, state.other_percent_hint
            local targets = {}
            if gauges.others() then
                local ok, found = pcall(others, handle, party_only)
                if ok then targets = found end
                -- Dragging must not start a proximity scan on every slider step.
                if preview then
                    for h, nearby_pc in pairs(state.gauge_handles or {}) do
                        if nearby_pc and not targets[h] then targets[h] = true end
                    end
                end
            end
            if not event then
                state.gauge_other_hint, state.other_percent_hint = nil, nil
                clear_others(targets)
            end
            for h, member in pairs(targets) do
                local target = ui.GetFrame("charbaseinfo1_" .. h)
                if target then
                    state.gauge_handles[h] = member == true
                    local ok, hint, held = pcall(paint, target, h, member ~= true and member or nil, false)
                    if not ok then
                        clear(target, false)
                        hint = "wait_ui"
                    end
                    if hint and hint ~= "wait_ui" then state.gauge_other_hint = hint end
                    if held then state.other_percent_hint = held end
                end
            end
            if state.view == "gauges" and (previous ~= state.gauge_other_hint
                or previous_text ~= state.other_percent_hint) then state.redraw = true end
        end
        return reason
    end

    features.relic_gauge = {update = update, stop = stop}

    function gauges.preview_size(value)
        state.percent_preview = value
        if state.active and not state.left_map and state.running.relic_gauge
            and (prefs.self_percent or prefs.other_percent) and not coexist.blocked("relic_gauge") then
            pcall(update, true, true, true)
        end
    end

    function MINI_ADDONS_RD_GAUGE_EVENT(_, msg)
        if not state.active or state.left_map or not state.running.relic_gauge
            or coexist.blocked("relic_gauge")
            or status.relic_gauge == "failed" then return end
        if msg == "party" and gauges.others() then state.gauge_party = true end
        if state.gauge_pending or not (gauges.own() or state.gauge_party) then return end
        -- Coalesce hits and let the native HUD finish its own layout first.
        local frame = ui.GetFrame(id)
        if frame and frame.RunUpdateScript then
            state.gauge_pending = true
            frame:RunUpdateScript("MINI_ADDONS_RD_GAUGE_DRAW", 0.01)
        end
    end

    function MINI_ADDONS_RD_GAUGE_DRAW()
        local pending, party = state.gauge_pending, state.gauge_party
        state.gauge_pending, state.gauge_party = nil, nil
        if pending and state.active and not state.left_map and state.running.relic_gauge and not coexist.blocked("relic_gauge") then
            local ok, reason = pcall(update, true, party)
            if ok and reason ~= status.relic_gauge then
                status.relic_gauge = reason
                state.redraw = true
            end
        end
        return 0
    end
end

-- Record ownership on the control. A recreated box must get its own baseline.
local skin_key = "MINI_ADDONS_RD_PREVIOUS_SKIN"
local function buff_box()
    return child(ui.GetFrame("buff_separatedlist"), "gbox")
end

local function restore_buff()
    local box = buff_box()
    if not box then return end
    local previous = box:GetUserValue(skin_key)
    if previous and previous ~= "None" and previous ~= "" then
        if string.lower(box:GetSkinName() or "") == "none" and not coexist.blocked("separated_buff") then
            box:SetSkinName(previous)
        end
        box:SetUserValue(skin_key, "None")
    end
end

local function hide_background()
    local box = buff_box()
    if not box then return "wait_ui" end
    local skin, previous = box:GetSkinName(), box:GetUserValue(skin_key)
    if string.lower(skin or "") == "none" then return end
    if previous and previous ~= "None" and previous ~= "" then return "held" end
    if skin ~= "blackbox_op_80" and skin ~= "chat_window" then return "held" end
    box:SetUserValue(skin_key, skin)
    box:SetSkinName("None")
end
features.separated_buff = {update = hide_background, stop = restore_buff}

-- Only restore a control that RD still owns. Re-fetch it on each map.
local function map_type()
    local map = GetClass("Map", session.GetMapName())
    return map and map.MapType
end

local function zone_ready()
    return (state.ticks or 0) >= 6
end

features.auto_zoom = {
    update = function()
        if not zone_ready() then return "wait_entry" end
        if state.zoom ~= prefs.zoom then
            camera.CustomZoom(prefs.zoom)
            state.zoom = prefs.zoom
        end
    end,
    stop = function() state.zoom = nil end
}

features.pc_name = {
    update = function()
        local c = child(ui.GetFrame("headsupdisplay"), "name_text")
        local player = session.GetMySession()
        local pc = player and player:GetPCApc()
        if not c then return "wait_ui" end
        if not pc then return "wait_character" end
        local original = c:GetText()
        local name = "{@st41}" .. pc:GetName()
        if original ~= name then
            if original ~= "{@st41}" .. info.GetFamilyName(session.GetMyHandle()) then return "held" end
            state.name_before, state.name_after = original, name
            c:SetText(name)
        end
    end,
    stop = function()
        local c = child(ui.GetFrame("headsupdisplay"), "name_text")
        if c and state.name_before and c:GetText() == state.name_after and not coexist.blocked("pc_name") then
            c:SetText(state.name_before)
        end
        state.name_before, state.name_after = nil, nil
    end
}

local function hide_frames(names, allowed, key, can_restore)
    local function restore()
        for _, name in ipairs(names) do
            local f = ui.GetFrame(name)
            if f and f:GetUserValue("MINI_RD_HIDDEN") == "yes" then
                f:SetUserValue("MINI_RD_HIDDEN", "no")
                if f:IsVisible() == 0 and not coexist.blocked(key) then
                    if can_restore then
                        local ok, show = pcall(can_restore)
                        if not ok or not show then return end
                    end
                    f:ShowWindow(1)
                end
            end
        end
    end
    return {
        update = function()
            if allowed and not allowed() then return zone_ready() and "wait_instance" or "wait_entry" end
            local found = false
            for _, name in ipairs(names) do
                local f = ui.GetFrame(name)
                if f then
                    found = true
                    if f:IsVisible() == 1 then
                        f:SetUserValue("MINI_RD_HIDDEN", "yes")
                        f:ShowWindow(0)
                    end
                end
            end
            if not found then return "wait_ui" end
        end,
        stop = restore
    }
end
features.quest_hide = hide_frames({"questinfoset_2"}, nil, "quest_hide")
features.cupole_portion = hide_frames({"cupole_external_addon"}, nil, "cupole_portion", function()
    -- The main Kupole may have changed while hidden. Zero is a valid empty
    -- slot, but the client also returns zero before the account is ready.
    local pc = GetMyPCObject()
    if not pc or not GetMyAccountObj(pc) then return false end
    local equipped = GET_CUPOLE_EQUIP_INFO(pc)
    local index = type(equipped) == "table" and tonumber(equipped[1])
    if not index or index < 0 or index % 1 ~= 0 or not GET_CUPOLE_CLASS_BY_INDEX(index) then return false end
    local item = GET_CUPOLE_SPECIAL_ITEMS(nil, index)
    return type(item) == "number" and item >= 0
end)
features.mini_btn = hide_frames({
    "openingameshopbtn", "minimized_pilgrim_mode", "minimized_total_shop_button",
    "minimized_total_party_button", "minimized_tp_button", "minimized_total_board_button",
    "minimized_guidequest_button", "minimized_fullscreen_navigation_menu_button"
}, function() return zone_ready() and map_type() == "Instance" end, "mini_btn")

features.pet_ring = {
    update = function()
        local f = ui.GetFrame("petcommand")
        if not f then return "wait_ui" end
        if f:IsVisible() == 1 and f:GetUserValue("RINGCMD_TYPE") == "COMPANION" then f:ShowWindow(0) end
    end,
    -- A previously closed pet menu may no longer have a valid target.
    stop = function() end
}

-- The new HUD locks the old shop frames. Reuse its localized labels and actions
-- without opening a context menu, taking focus or sending a request on map entry.
local shops = {
    {"market", "MINIMIZED_MARKET_BUTTON_CLICK"},
    {"pvpShop", "MINIMIZED_PVPMINE_SHOP_BUTTON_CLICK"},
    {"certificateShop", "MINIMIZED_CERTIFICATE_SHOP_BUTTON_CLICK"}
}

local function shop_menu()
    local menu = ui.GetFrame("sysmenu")
    if menu and menu:GetChild("hudMenuDock") then return menu end
end

-- AC-Util owns the shared Addons button. A standalone IPF can still open settings.
local launcher = {}
do
    local callback = "MINI_ADDONS_RD_OPEN"
    local function registered(dock)
        local entry = ACUTIL_sysmenuAddons and ACUTIL_sysmenuAddons[id]
        return entry and entry.functionString == callback and dock:GetChild("acutiladdon") ~= nil
    end

    -- Only correct the stock one-slot shift. ObjectFinder may have fixed it already.
    local function align_badge(dock, key)
        local group = dock:GetChild("hudGroup_" .. key)
        local badge = dock:GetChild("hudNotice_" .. key)
        if not group or not badge then return end
        local x, y = group:GetX() + 33, group:GetY() + 2
        if badge:GetX() ~= x - 50 or badge:GetY() ~= y then return end
        local origin, margin = group:GetOriginalMargin(), badge:GetOriginalMargin()
        if group:GetX() == origin.left + 50 and group:GetY() == origin.top
            and badge:GetX() == margin.left and badge:GetY() == margin.top then
            badge:SetMargin(x, y, margin.right, margin.bottom)
        end
    end

    local function register()
        local lib = require("acutil")
        if lib.slashCommand and (not lib.slashCommands or lib.slashCommands["/minird"] ~= MINI_ADDONS_RD_OPEN) then
            pcall(lib.slashCommand, "/minird", MINI_ADDONS_RD_OPEN)
        end
        local menu = shop_menu()
        if not menu then return false end
        local dock = menu:GetChild("hudMenuDock")
        if not registered(dock) then
            lib.addSysIcon(id, "option_icon", "RD Mini Addons", callback)
            if not registered(dock) then return false end
        end
        for _, key in ipairs({"character", "content", "community"}) do
            pcall(align_badge, dock, key)
        end
        return true
    end

    function launcher.register()
        local ok, available = pcall(register)
        state.menu = ok and available
    end
end

local function shops_allowed()
    local prop = session.GetCurrentMapProp()
    local map = prop and GetClassByType("Map", prop.type)
    return map and map.MapType == "City" and not GetClass("Housing_Place", map.ClassName)
        and not session.world.IsIntegrateServer()
end

local function clear_shops()
    if state.shop_icons then
        local strip = ui.GetFrame(id .. "_shops")
        if strip then
            strip:EnableHitTest(0)
            strip:EnableHittestFrame(0)
            strip:ShowWindow(0)
        end
        state.shop_icons, state.shop_layout = nil, nil
    end
end

local function modern_shops(menu)
    if not shops_allowed() then
        clear_shops()
        return "wait_shops"
    end
    if not state.shop_icons then
        local icons = {}
        for i, shop in ipairs(shops) do
            local c = child(menu, "hudLabel_" .. shop[1])
            local text = c and c:GetText()
            local icon = text and text:match("{img%s+([%w_]+)%s+")
            if not icon or type(_G[shop[2]]) ~= "function" then return "wait_ui" end
            icons[i] = {icon = icon, tooltip = text}
            for key, suffix in pairs({over = "_cursoron", down = "_clicked"}) do
                local image = icon .. suffix
                local exists = not ui.IsImageExist or ui.IsImageExist(image)
                if exists and exists ~= 0 then icons[i][key] = image end
            end
        end
        state.shop_icons = icons
    end
    return launcher.shops()
end

features.market_display = {
    update = function()
        if not zone_ready() then return "wait_entry" end
        local menu = shop_menu()
        if menu then return modern_shops(menu) end
        clear_shops()
        if type(UI_CHECK_LEGACY_HUD_SHORTCUT) == "function" and UI_CHECK_LEGACY_HUD_SHORTCUT() == 0 then
            return "wait_ui"
        end
        if state.shops_checked and not state.opened_shops then return end
        if map_type() ~= "City" then return "wait_shops" end
        local fold = ui.GetFrame("minimized_folding_button")
        if state.shops_checked then
            if not fold or fold:IsVisible() == 0 then state.opened_shops = nil end
            return
        end
        local market = ui.GetFrame("minimized_market_button")
        local button = ui.GetFrame("minimized_total_shop_button")
        if not fold or not market or not button or button:IsVisible() == 0 or
            not ui.GetFrame("minimized_pvpmine_shop_button") or
            not ui.GetFrame("minimized_certificate_shop_button") then return "wait_ui" end
        state.shops_checked = true
        if fold:IsVisible() == 0 and market:IsVisible() == 0 then
            MINIMIZED_TOTAL_SHOP_BUTTON_CLICK()
            state.opened_shops = true
        end
    end,
    stop = function()
        clear_shops()
        local fold = ui.GetFrame("minimized_folding_button")
        if state.opened_shops and not coexist.blocked("market_display") and fold and fold:IsVisible() == 1 and map_type() == "City" then
            MINIMIZED_TOTAL_SHOP_BUTTON_CLICK()
        end
        state.shops_checked, state.opened_shops = nil, nil
    end
}

-- Keep the client's slot contents and debuff geometry intact. The stock list
-- remains current under the RD controls, including while a member changes maps.
local function restore_buffs(row, empty)
    if not row then return end
    local box = row:GetChild("rd_party_buffs")
    if box then box:ShowWindow(0) end
    local base = row:GetChild("buffList")
    if base and base:GetUserValue("MINI_RD_FILTER") == "yes" then
        local hp = row:GetChild("hp")
        if not empty and hp and hp:IsVisible() == 1 and not coexist.blocked("party_buff") then base:ShowWindow(1) end
        base:SetUserValue("MINI_RD_FILTER", "no")
    end
end

local function clear_buffs(keep)
    if not keep and state.buff_pending then
        local rd = ui.GetFrame(id)
        if rd then rd:StopUpdateScript("MINI_ADDONS_RD_PARTY_DRAW") end
        state.buff_pending = nil
    end
    local frame = ui.GetFrame("partyinfo")
    for name in pairs(state.buff_rows or {}) do
        if not keep or not keep[name] then
            restore_buffs(frame and frame:GetChild(name))
            state.buff_rows[name] = nil
        end
    end
end

local function draw_buff(box, slot_index, x, y, size, member, index, handle)
    local name = "rd_buff_" .. slot_index
    local slot = fit(control(box, "slot", name, x, y, size, size), x, y, size, size)
    slot:SetSkinName("slot_empty")
    slot:EnableDrop(0)
    slot:EnablePop(0)
    slot:SetKeyboardSelectable(false)
    local n = member:GetBuffIDByIndex(index)
    local icon = slot:GetIcon() or CreateIcon(slot)
    icon:Set(buff_image(GetClassByType("Buff", n)), "BUFF", n, 0)
    icon:SetDrawCoolTimeText(math.floor(member:GetBuffTimeByIndex(index) / 1000))
    icon:SetTooltipType("buff")
    icon:SetTooltipArg(handle, n, "")
    local stack = slot:GetChild("partyStack")
    local count = member:GetBuffOverByIndex(index)
    if count > 1 then
        stack = stack or slot:CreateOrGetControlSet("partyinfo_buff_stack", "partyStack", 0, 0)
        stack:Resize(size, size)
        local number = GET_CHILD(stack, "stack", "ui::CRichText")
        number:Resize(size, math.min(18, size))
        number:SetTextByKey("count", count)
        stack:ShowWindow(1)
    elseif stack then
        stack:ShowWindow(0)
    end
    slot:ShowWindow(1)
end

local function filter_row(row, member, me, selected)
    local base = GET_CHILD(row, "buffList", "ui::CSlotSet")
    local hp = row:GetChild("hp")
    if not base or not hp or hp:IsVisible() == 0 then return end
    if base:IsVisible() == 0 and base:GetUserValue("MINI_RD_FILTER") ~= "yes" then return end
    local keep, total = {}, 0
    local limit = base:GetSlotCount()
    -- Read the member list, not just the first page of native slots. A selected
    -- buff can be beyond the last icon the client had room to draw.
    for i = 0, member:GetBuffCount() - 1 do
        local n = member:GetBuffIDByIndex(i)
        local cls = GetClassByType("Buff", n)
        if regular(cls) then
            total = total + 1
            if selected[n] and #keep < limit and choice_image(cls) then keep[#keep + 1] = i end
        end
    end
    if total == 0 then
        restore_buffs(row, true)
        return
    end
    if total == #keep then return end
    local cols, size = base:GetCol(), base:GetSlotWidth()
    if cols <= 0 or size <= 0 or limit <= 0 then return "held" end
    local dx, dy = size + base:GetSpcX(), size + base:GetSpcY()
    local x, y = base:GetX(), base:GetY()
    local w = math.max(0, math.min(cols, #keep) * dx - base:GetSpcX())
    local h = math.max(0, math.ceil(#keep / cols) * dy - base:GetSpcY())
    if w > base:GetWidth() or h > base:GetHeight() then return "held" end
    local box = row:GetChild("rd_party_buffs")
    if #keep > 0 then
        box = fit(control(row, "groupbox", "rd_party_buffs", x, y, w, h), x, y, w, h)
        box:SetSkinName("None")
        box:EnableScrollBar(0)
        local handle = "0"
        if me and me:GetMapID() == member:GetMapID() and me:GetChannel() == member:GetChannel() then
            handle = tostring(member:GetHandle())
        end
        for j, index in ipairs(keep) do
            draw_buff(box, j, ((j - 1) % cols) * dx, math.floor((j - 1) / cols) * dy, size, member, index, handle)
        end
        for j = #keep + 1, box:GetChildCount() do hide(box, "rd_buff_" .. j) end
    end
    if box then box:ShowWindow(#keep > 0 and 1 or 0) end
    if base:IsVisible() == 1 then
        base:SetUserValue("MINI_RD_FILTER", "yes")
        base:ShowWindow(0)
    end
    return "filtered"
end

local function filter_party()
    if state.buff_key ~= prefs.party_ids then
        state.buff_key, state.selected, state.buff_sample = prefs.party_ids, unpack_ids(prefs.party_ids), nil
    end
    -- Keep all saved IDs. Require at least one usable choice before hiding
    -- anything, even when the client loads its class data after login.
    if not state.buff_sample or not selectable(GetClassByType("Buff", state.buff_sample)) then
        state.buff_sample = nil
        for n in pairs(state.selected) do
            if selectable(GetClassByType("Buff", n)) then
                state.buff_sample = n
                break
            end
        end
    end
    if not state.buff_sample then
        clear_buffs()
        return prefs.party_ids == "" and "wait_buffs" or "wait_catalog"
    end
    local frame = ui.GetFrame("partyinfo")
    local list = session.party.GetPartyMemberList(PARTY_NORMAL)
    if not frame or not list or list:Count() == 0 or frame:IsVisible() == 0 then
        clear_buffs()
        return "wait_party"
    end
    local me = session.party.GetMyPartyObj()
    local current, reason = {}, "wait_party"
    state.buff_rows = state.buff_rows or {}
    for i = 0, list:Count() - 1 do
        local member = list:Element(i)
        if member and tostring(member:GetAID()) ~= state.aid then
            local name = "PTINFO_" .. member:GetAID()
            local row = frame:GetChild(name)
            if row and row:IsVisible() == 1 then
                state.buff_rows[name] = true
                local result = filter_row(row, member, me, state.selected)
                if result == "filtered" then current[name] = true end
                if reason == "wait_party" then reason = nil end
                if result == "held" then reason = "held" end
            end
        end
    end
    clear_buffs(current)
    return reason
end
features.party_buff = {update = filter_party, stop = clear_buffs}

-- Respect the client's variable row heights. Only shrink the empty right margin.
-- P can borrow RD's width and return it one timer tick after its switch changes.
local function party_width_pending(frame)
    local applied = tonumber(frame:GetUserValue("MINI_ADDONS_P_APPLIED_WIDTH"))
    return applied and frame:GetWidth() == applied
end

local function fit_party()
    local frame = ui.GetFrame("partyinfo")
    if not frame then return "wait_ui" end
    if party_width_pending(frame) then return end
    local full = frame:GetOriginalWidth()
    local applied = tonumber(frame:GetUserValue("MINI_ADDONS_RD_APPLIED_WIDTH"))
    if frame:GetWidth() ~= full and frame:GetWidth() ~= applied then return "held" end
    local required, found = 248, false
    for i = 0, frame:GetChildCount() - 1 do
        local row = frame:GetChildByIndex(i)
        if row:GetName():sub(1, 7) == "PTINFO_" and row:IsVisible() == 1 then
            found = true
            for _, name in ipairs({"buffList", "debuffList", "rd_party_buffs"}) do
                local slots = row:GetChild(name)
                if slots and slots:IsVisible() == 1 then
                    required = math.max(required, row:GetX() + slots:GetX() + slots:GetWidth() + 12)
                end
            end
        end
    end
    local width = found and math.min(full, required) or full
    if frame:GetWidth() ~= width then
        frame:Resize(width, frame:GetHeight())
        frame:SetUserValue("MINI_ADDONS_RD_APPLIED_WIDTH", width)
    end
    if not found then return "wait_party" end
end

features.party_info = {
    update = fit_party,
    stop = function()
        local frame = ui.GetFrame("partyinfo")
        local applied = frame and tonumber(frame:GetUserValue("MINI_ADDONS_RD_APPLIED_WIDTH"))
        if not applied then return end
        if party_width_pending(frame) then return "pending" end
        frame:SetUserValue("MINI_ADDONS_RD_APPLIED_WIDTH", "None")
        if frame:GetWidth() == applied and not coexist.blocked("party_info") then
            frame:Resize(frame:GetOriginalWidth(), frame:GetHeight())
        end
    end
}


-- A notification never opens the inventory or selects a ticket.
local tickets = {
    Goddess_Raid_DespairIsland_Party = {11200361, 11200362},
    Goddess_Raid_BlackRevelation_Party = {11200387, 11200388},
    Goddess_Raid_CollapsingMine_Party = {11200395, 11200396},
    Goddess_Raid_Redania_Party = {11200403, 11200404},
    Goddess_Raid_Laimara_Party = {11200434, 11200435},
    Goddess_Raid_Veliora_Party = {11200438, 11200439}
}
local function ticket_notice()
    if state.ticket_shown then return end
    if not zone_ready() then return "wait_entry" end
    local raid = session.mgame.GetCurrentMGameName()
    local pair = tickets[raid]
    if not pair then return "wait_raid" end
    if state.ticket_checked and not state.check_ticket then return end
    state.ticket_checked, state.check_ticket = true, false
    for _, class_id in ipairs(pair) do
        local item = session.GetInvItemByType(class_id)
        if item and item.count > 0 then
            state.ticket_shown = true
            ui.SysMsg(tr("ticket"))
            break
        end
    end
end

function MINI_ADDONS_RD_RECORD()
    if not coexist.blocked("multiple_item") then state.check_ticket = true end
end
features.multiple_item = {update = ticket_notice, stop = function() state.ticket_checked = nil end}

-- Preserve the stock header, ribbon and result callbacks. The original Mini layout
-- leaves the first 170 pixels for the header and the next 90 for the personal best.
local function record_fonts(frame, font)
    for _, name in ipairs({"myInfo", "friendInfo1", "friendInfo2", "friendInfo3"}) do
        local row = child(frame, name)
        for _, key in ipairs({"name", "time"}) do
            local c = child(row, key)
            if c then c:SetFontName(font) end
        end
    end
end

local function position_record(f, old)
    place(f, prefs.record_x or 960, prefs.record_y or 144)
    old.x, old.y = f:GetX(), f:GetY()
end

-- Some frame bindings expose the control skin only, not the XML frame skin.
local function record_skin(f)
    local skin = f.GetSkinName and f:GetSkinName()
    if skin and skin ~= "None" and skin ~= "" then return skin end
end

-- Observe completed drags without replacing the client's mouse handlers.
local function remember_record(f, old)
    local x, y = f:GetX(), f:GetY()
    if x == old.x and y == old.y then return end
    if mouse.IsLBtnPressed() == 1 then return end
    place(f, x, y)
    old.x, old.y = f:GetX(), f:GetY()
    if old.x ~= prefs.record_x or old.y ~= prefs.record_y then
        prefs.record_x, prefs.record_y = old.x, old.y
        save()
    end
end

local function restore_record()
    local f, old = ui.GetFrame("raid_record"), state.record
    state.record = nil
    if not old or not f or f:GetUserValue("MINI_RD_RECORD") ~= "yes" then return end
    f:SetUserValue("MINI_RD_RECORD", "no")
    if coexist.blocked("raid_record") then return end
    if f:GetWidth() == 550 and f:GetHeight() == old.height then
        if old.x then remember_record(f, old) end
        f:Resize(old.w, old.h)
        f:SetPos(old.left, old.top)
    end
    local skin = record_skin(f)
    if not skin or skin == "shadow_box" then f:SetSkinName(old.skin) end
    if f:GetLayerLevel() == 5 then f:SetLayerLevel(old.layer) end
    local friends = f:GetChild("gboxRecordList2")
    if friends and old.hidden then friends:ShowWindow(1) end
    record_fonts(f, "black_16")
end

local function has_friend_record(group)
    for i = 1, 3 do
        local row = group:GetChild("friendInfo" .. i)
        if row and row:IsVisible() == 1 then return true end
    end
    return false
end

local function compact_record()
    local f = ui.GetFrame("raid_record")
    if not f or f:IsVisible() == 0 then
        if state.record then restore_record() end
        return "wait_record"
    end
    local mine, friends = f:GetChild("gboxRecordList"), f:GetChild("gboxRecordList2")
    if not mine or not friends then return "wait_ui" end
    local old = state.record
    if old and f:GetUserValue("MINI_RD_RECORD") ~= "yes" then
        old, state.record = nil, nil
    end
    if not old then
        local skin = record_skin(f) or "test_pvp_skin"
        if f:GetWidth() ~= 700 or f:GetHeight() ~= 500 or skin ~= "test_pvp_skin"
            or mine:GetY() < 170 or friends:GetY() < mine:GetY() + mine:GetHeight() then
            return "held"
        end
        old = {w = f:GetWidth(), h = f:GetHeight(), left = f:GetX(), top = f:GetY(),
            skin = skin, layer = f:GetLayerLevel()}
        state.record = old
        f:SetUserValue("MINI_RD_RECORD", "yes")
        f:SetSkinName("shadow_box")
        record_fonts(f, "white_16_ol")
    else
        local skin = record_skin(f)
        if f:GetWidth() ~= 550 or f:GetHeight() ~= old.height or (skin and skin ~= "shadow_box") then
            restore_record()
            return "held"
        end
        remember_record(f, old)
    end

    -- The in-dungeon history viewer uses the same frame above its selection panel.
    local title = f:GetChild("indunRecordTitle")
    local layer = title and title:IsVisible() == 1 and old.layer or 5
    if layer ~= old.applied_layer then
        f:SetLayerLevel(layer)
        old.applied_layer = layer
    end

    -- Friend rows arrive asynchronously. Only change the outer height and visibility.
    local present = has_friend_record(friends)
    if not present and friends:IsVisible() == 1 then
        friends:ShowWindow(0)
        old.hidden = true
    elseif present and old.hidden then
        friends:ShowWindow(1)
        old.hidden = false
    end
    local last = present and friends or mine
    local height = last:GetY() + last:GetHeight() + 10
    if old.height ~= height then
        old.height = height
        f:Resize(550, height)
        position_record(f, old)
    end
end
features.raid_record = {update = compact_record, stop = restore_record}

local function reset_restart()
    for _, name in ipairs({"restart", "restart_contents"}) do
        local frame = ui.GetFrame(name)
        if frame and frame:GetUserValue("MINI_RD_MOVABLE") == "yes" then
            if not coexist.blocked("restart_move") then frame:EnableMove(0) end
            frame:SetUserValue("MINI_RD_MOVABLE", "no")
        end
    end
    state.cursor_moved = nil
end
local function move_restart()
    local shown, content = false, false
    for _, name in ipairs({"restart", "restart_contents"}) do
        local frame = ui.GetFrame(name)
        if frame and frame:IsVisible() == 1 then
            shown = true
            local movable = frame:IsMoveable()
            if movable == 0 or movable == false then
                frame:SetUserValue("MINI_RD_MOVABLE", "yes")
                frame:EnableMove(1)
            end
            if name == "restart_contents" then
                content = true
                local c = child(frame, "btn_restart_1")
                if not state.cursor_moved and c and c:IsVisible() == 1 then
                    state.cursor_moved = true
                    if type(IsJoyStickMode) == "function" and IsJoyStickMode() == 0 then
                        -- GET_SCREEN_XY already adds both half dimensions before conversion.
                        local x, y = GET_SCREEN_XY(c)
                        mouse.SetPos(x, y)
                    end
                end
            end
        end
    end
    if not content then state.cursor_moved = nil end
    if not shown then return "wait_revive" end
end
features.restart_move = {update = move_restart, stop = reset_restart}

-- Capture the user's normal setting on first use. A new character has no forced default.
local function character_cast()
    if not zone_ready() then return "wait_entry" end
    local player = session.GetMySession()
    local cid = player and tostring(player:GetCID())
    if not cid or not cid:match("^%d+$") or cid == "0" then return "wait_character" end
    local key = "cast_" .. cid
    local value = config.GetEnableAutoCasting()
    if value ~= 0 and value ~= 1 then return "wait_cast" end
    if state.cast_key ~= key then
        state.cast_key, state.cast_base, state.cast_applied = key, value, nil
        local saved = prefs[key]
        if saved ~= nil and saved ~= value then
            config.SetEnableAutoCasting(saved)
            local check = child(ui.GetFrame("systemoption"), "Check_EnableAutoCasting")
            if check then check:SetCheck(saved) end
            state.cast_applied = saved
            return
        end
    end
    if prefs[key] ~= value then
        prefs[key] = value
        state.cast_applied = nil
        save()
    end
end
features.auto_cast = {
    update = character_cast,
    stop = function()
        local player = state.cast_applied ~= nil and session.GetMySession()
        if not coexist.blocked("auto_cast") and player and state.cast_key == "cast_" .. tostring(player:GetCID())
            and config.GetEnableAutoCasting() == state.cast_applied then
            config.SetEnableAutoCasting(state.cast_base)
            local check = child(ui.GetFrame("systemoption"), "Check_EnableAutoCasting")
            if check then check:SetCheck(state.cast_base) end
        end
        state.cast_applied, state.cast_base, state.cast_key = nil, nil, nil
    end
}

-- Use the same HP data as the party gauges. Do not hook the chat renderer
-- or change the user's battle log filters. Treat a new location as a baseline.
local function party_alerts()
    local list = session.party.GetPartyMemberList(PARTY_NORMAL)
    local previous, current = state.party_health or {}, {}
    state.party_health = current
    if not list then return "wait_party" end
    for i = 0, list:Count() - 1 do
        local member = list:Element(i)
        local aid = member and tostring(member:GetAID())
        if aid and aid ~= state.aid and member.GetInst then
            local map, ch, stat = member:GetMapID(), member:GetChannel(), member:GetInst()
            if map and map > 0 and ch and ch >= 0 and stat and stat.maxhp and stat.maxhp > 0
                and stat.hp and stat.hp >= 0 then
                local old, down = previous[aid], stat.hp == 0
                current[aid] = {map = map, channel = ch, down = down}
                if old and old.map == map and old.channel == ch and old.down ~= down then
                    local name = member:GetName()
                    if name and name ~= "None" and name ~= "" then
                        ui.SysMsg(string.format(tr(down and "party_down" or "party_up"), name))
                    end
                end
            end
        end
    end
    if not next(current) then return "wait_party" end
end
features.chat_recv = {update = party_alerts, stop = function() state.party_health = nil end}

-- Indun Panel handles entry approvals. Observe only the client's matching
-- flag and release our layer if another add-on takes over the same window.
do
    local function reset()
        local f = ui.GetFrame("indunenter")
        if f and state.match_layer and f:GetLayerLevel() == 97 and not coexist.blocked("automatch_layer") then
            f:SetLayerLevel(state.match_layer)
        end
        state.match_layer, state.match_held = nil, nil
    end
    local function lower()
        local f = ui.GetFrame("indunenter")
        if not f or f:IsVisible() == 0 or f:GetUserValue("AUTOMATCH_MODE") ~= "YES" then
            reset()
            return "wait_match"
        end
        local level = f:GetLayerLevel()
        if state.match_layer and level ~= 97 then state.match_layer, state.match_held = nil, true end
        if state.match_held or (not state.match_layer and level ~= 100) then return "held" end
        if not state.match_layer then
            state.match_layer = level
            f:SetLayerLevel(97)
        end
    end
    features.automatch_layer = {update = lower, stop = reset}
end

do
    -- Original raid list plus the hard party entries covered by Nexus P.
    local targets = {}
    for _, n in ipairs({628, 665, 670, 675, 678, 681, 687, 690, 697, 709, 712, 718, 724, 727, 731, 735, 738}) do
        targets[n] = true
    end
    local function check_gear()
        local f = ui.GetFrame("indunenter")
        local n = f and f:IsVisible() == 1 and tonumber(f:GetUserValue("INDUN_TYPE"))
        if not targets[n] then
            state.gear_entry = nil
            return "wait_equipment"
        end
        if state.gear_entry == n then return end
        if not session.GetEquipItemList or not item or not item.GetEquipSpotName then return "wait_ui" end
        local list = session.GetEquipItemList()
        if not list then return "wait_ui" end
        local missing = {}
        for i = 0, list:Count() - 1 do
            local entry = list:GetEquipItemByIndex(i)
            local spot = entry and item.GetEquipSpotName(entry.equipSpot)
            if spot == "ARK" or spot == "SEAL" then
                local guid = tostring(entry:GetIESID())
                if guid:match("^%d+$") then missing[spot] = guid == "0" end
            end
        end
        if missing.ARK == nil or missing.SEAL == nil then return "wait_ui" end
        state.gear_entry = n
        if missing.ARK or missing.SEAL then
            ui.SysMsg(tr(missing.ARK and (missing.SEAL and "no_both" or "no_ark") or "no_seal"))
        end
    end
    features.equip_info = {update = check_gear, stop = function() state.gear_entry = nil end}

    local function blessed(obj)
        for j = 1, MAX_OPTION_EXTRACT_COUNT or 6 do
            local key = TryGetProp(obj, "RandomOption_" .. j, "None")
            if key and key ~= "None" and key ~= "" then
                if tostring(key):lower():find("vakarine_bless", 1, true)
                    or (ScpArgMsg and tostring(ScpArgMsg(key)):lower():find("vakarine_bless", 1, true)) then
                    return true
                end
            end
        end
    end

    local function check_blessing()
        if not zone_ready() then return "wait_entry" end
        if state.blessing_shown then return end
        local map = GetClass("Map", session.GetMapName())
        if not map or not (";" .. (map.Keyword or "") .. ";"):find(";IsRaidField;", 1, true) then
            return "wait_vaka"
        end
        if state.checked_blessing then return "wait_vaka" end
        local list = session.GetEquipItemList and session.GetEquipItemList()
        local ids = list and list:GetGuidList()
        if not ids or ids:Count() == 0 then return "wait_ui" end
        local count, checked = 0, {}
        for i = 0, ids:Count() - 1 do
            local guid = ids:Get(i)
            if guid and tostring(guid) ~= "0" and not checked[guid] then
                checked[guid] = true
                local gear = list:GetItemByGuid(guid)
                local obj = gear and gear:GetObject()
                if not obj then return "wait_ui" end
                if blessed(GetIES(obj)) then count = count + 1 end
            end
        end
        state.checked_blessing = true
        if count < 5 then return "wait_vaka" end
        state.blessing_shown = true
        ui.SysMsg(tr("blessing"))
    end
    features.vakarine = {update = check_blessing, stop = function() state.checked_blessing = nil end}
end

function MINI_ADDONS_RD_EQUIP_CHANGED()
    state.gauge_gear = nil
    state.checked_blessing, state.bag_dirty = nil, true
    MINI_ADDONS_RD_GAUGE_EVENT()
end

-- Only the Velnice dialog uses this callback and dungeon ID. Keep stock
-- validation, the confirmation box and the entry request entirely intact.
do
    local open_name = "INDUN_EDITMSGBOX_FRAME_OPEN"
    local confirm_name = "INDUNINFO_MOVE_TO_SOLO_DUNGEON_PRECHECK"
    local hooks = {}

    local function attach(name, make)
        local current = _G[name]
        if hooks[name] then return current == hooks[name].fn end
        local h = {original = current, enabled = false}
        h.fn = make(h)
        hooks[name], _G[name] = h, h.fn
        return true
    end

    local function detach()
        for name, h in pairs(hooks) do
            h.enabled = false
            if _G[name] == h.fn then
                _G[name], hooks[name] = h.original, nil
            end
        end
        state.last_wave, state.floor_bounds = nil, nil
    end

    local function is_velnice(n)
        if tonumber(n) ~= 201 then return false end
        local cls = GetClassByType("Indun", 201)
        return cls and cls.DungeonType == "Solo_dungeon"
    end

    local function prepare(n, yes, lo, hi, initial)
        state.floor_bounds = nil
        if yes ~= confirm_name or not is_velnice(n) then return initial end
        lo, hi = tonumber(lo), tonumber(hi)
        if not lo or not hi or lo < 1 or hi < lo then return initial end
        state.floor_bounds = {lo, hi}
        local floor = prefs.velnice_floor
        if floor and floor >= lo and floor <= hi then return floor end
        return initial
    end

    local function remember(n, text)
        local bounds, floor = state.floor_bounds, tonumber(text)
        state.floor_bounds = nil
        if bounds and is_velnice(n) and floor and floor % 1 == 0 and floor >= bounds[1]
            and floor <= bounds[2] and floor ~= prefs.velnice_floor then
            prefs.velnice_floor = floor
            save()
        end
    end

    local function connect()
        for _, name in ipairs({open_name, confirm_name}) do
            if hooks[name] and hooks[name].fn ~= _G[name] then
                detach()
                return "held"
            end
            if type(_G[name]) ~= "function" then return "wait_ui" end
        end
        attach(open_name, function(h)
            return function(n, title, note, yes, no, lo, hi, initial, ...)
                if h.enabled and state.active and prefs.velnice and not coexist.blocked("velnice") then
                    local ok, value = pcall(prepare, n, yes, lo, hi, initial)
                    if ok then initial = value end
                end
                return h.original(n, title, note, yes, no, lo, hi, initial, ...)
            end
        end)
        attach(confirm_name, function(h)
            return function(n, text, ...)
                if h.enabled and state.active and prefs.velnice and not coexist.blocked("velnice") then pcall(remember, n, text) end
                return h.original(n, text, ...)
            end
        end)
        hooks[open_name].enabled, hooks[confirm_name].enabled = true, true
        if not state.floor_bounds and not state.last_wave then return "wait_floor" end
    end
    features.velnice = {update = connect, stop = detach}
end

local function wave_notice(data)
    if session.mgame.GetCurrentMGameName() ~= "SOLO_DUNGEON_MINI" then return end
    local wave, limit = data:match("^[^;]*;[^;]*;(%d+);(%d+)")
    wave, limit = tonumber(wave), tonumber(limit)
    if not wave or not limit or wave < 1 or wave > limit + 1 or limit < 1 then return end
    if state.last_wave and wave <= state.last_wave then return end
    state.last_wave = wave
    if wave == 1 then return end
    local clock = child(ui.GetFrame("solo_d_timer"), "remaintimeValue")
    local min = clock and tonumber(clock:GetTextByKey("min"))
    local sec = clock and tonumber(clock:GetTextByKey("sec"))
    local time = min and sec and string.format("  %02d:%02d", min, sec) or ""
    ui.SysMsg(string.format(tr("round"), wave - 1, limit) .. time)
end

function MINI_ADDONS_RD_WAVE(_, msg, data)
    if not state.active or not prefs.velnice or coexist.blocked("velnice") then return end
    if msg == "SOLO_D_TIMER_TEXT_GAUGE_UPDATE" then
        if type(data) == "string" then pcall(wave_notice, data) end
    else
        state.last_wave = nil
    end
end

-- Limit skill helpers to the dedicated window. Its material controls are
-- shared with other workshops, which must not inherit the same behavior.
do
    local function target(f)
        if not f or f:IsVisible() ~= 1 or ui.CheckHoldedUI() then return end
        local box = child(f, "middle_Bg")
        local slot = child(f, "slot")
        if not box or box:IsVisible() ~= 1 or not slot then return end
        local guid = slot:GetUserValue("SET_ID")
        if not guid or guid == "None" or guid == "0" or guid == "" then return end
        local entry = session.GetInvItemByGuid(guid)
        local obj = entry and entry:GetObject()
        if obj then return GetIES(obj), entry, guid end
    end

    local function clear_tips()
        local f = ui.GetFrame("common_skill_enchant")
        for i = 1, 2 do hide(f, "rd_skill_tip_" .. i) end
    end

    -- A separate non-draggable slot keeps the client's icon and hit tests
    -- unchanged. Revalidate both the visible label and skill on every reuse.
    local function tips()
        local f = ui.GetFrame("common_skill_enchant")
        local obj = target(f)
        if not obj then
            clear_tips()
            return "wait_enchant"
        end
        local amount = COMMON_SKILL_ENCHANT_CHECK_EQUIP_STATE(obj)
        local shown = false
        for i = 1, 2 do
            local box, key = child(f, "enchant_slot_gb_" .. i), "rd_skill_tip_" .. i
            local slot, label = child(box, "mat_slot" .. i), child(box, "mat_name" .. i)
            local skill, level
            if amount >= i and slot and slot:GetIcon() and label and label:IsVisible() == 1 then
                if i == 1 then
                    skill, level = shared_common_skill_enchant.get_enchanted_skill(obj, 1)
                else
                    skill, level = shared_common_skill_enchant.get_canidate_skill(obj)
                end
            end
            local cls = skill and skill ~= "None" and GetClass("Skill", skill)
            local value = cls and cls.Name and tonumber(level) and "[Lv." .. level .. "] " .. cls.Name
            if value and cls.ClassID and tonumber(level) and label:GetTextByKey("value") == value then
                local x, y, w, h = slot:GetX(), slot:GetY(), slot:GetWidth(), slot:GetHeight()
                local tip = fit(control(box, "slot", key, x, y, w, h), x, y, w, h)
                local token = tostring(cls.ClassID) .. "/" .. level
                if tip:GetUserValue("RD_SKILL") ~= token then
                    tip:SetSkinName("None")
                    tip:EnableDrag(0)
                    tip:EnableDrop(0)
                    tip:EnablePop(0)
                    SET_SLOT_SKILL_BY_LEVEL(tip, cls.ClassID, tonumber(level))
                    tip:SetUserValue("RD_SKILL", token)
                end
                tip:ShowWindow(1)
                shown = true
            else
                hide(box, key)
            end
        end
        if not shown then return "wait_enchant" end
    end
    features.enchant_tooltip = {update = tips, stop = clear_tips}

    local function quantity(text)
        return tonumber((tostring(text):gsub(",", "")))
    end

    local function ready(f, box, obj, guid)
        local cost = shared_common_skill_enchant.get_cost(obj)
        if not cost or not next(cost) then return false end
        local required, n = {}, 0
        for key, value in pairs(cost) do
            local currency = IS_STRING_COIN(key)
            local cls = GetClass("Item", currency and "dummy_" .. key or key)
            if not cls or not cls.Name or required[cls.Name] then return false end
            if not tonumber(value) or tonumber(value) < 1 then return false end
            required[cls.Name], n = tonumber(value), n + 1
        end
        -- The native handler starts at index 1, after the scrollbar.
        if box:GetChildCount() ~= n + 1 then return false end
        for i = 1, n do
            local row = box:GetChildByIndex(i)
            local slot, name = child(row, "mat_slot"), child(row, "mat_name")
            local count, plus = child(row, "cnt_in_my_bag"), child(row, "plus")
            if not name or not count or not slot or not slot:GetIcon() or not plus
                or slot:GetEventScript(ui.LBUTTONUP) ~= "COMMON_SKILL_ENCHANT_ADD_MAT" then return false end
            local title = name:GetTextByKey("value")
            local need, have = quantity(name:GetTextByKey("value2")), quantity(count:GetTextByKey("value"))
            if not need or need < 1 or need ~= required[title] or not have or have < need then return false end
            required[title] = nil
        end
        if next(required) or not child(f, "do_enchant") then return false end
        -- Do not rescan the inventory on every UI tick when counts disagree.
        -- A target change or an inventory update invalidates this check.
        if state.material_checked == guid then return false end
        state.material_checked = guid
        for key, value in pairs(cost) do
            local have
            if IS_STRING_COIN(key) then
                have = TryGetProp(GetMyAccountObj(), key, 0)
            else
                have = GET_INV_ITEM_COUNT_BY_PROPERTY({{Name = "ClassName", Value = key}}, false)
            end
            if not tonumber(have) or tonumber(have) < tonumber(value) then return false end
        end
        return true
    end

    function MINI_ADDONS_RD_MATERIAL_CHANGED(_, msg)
        if state.coins and msg and msg:match("^INV_ITEM_") then
            state.coins.dirty = true
            if msg == "INV_ITEM_LIST_GET" then state.coins.reload = true end
        end
        state.material_checked = nil
        if msg and msg ~= "ACCOUNT_UPDATE" then state.bag_dirty = true end
    end

    local function fill()
        local f = ui.GetFrame("common_skill_enchant")
        local obj, entry, guid = target(f)
        if not obj or COMMON_SKILL_ENCHANT_CHECK_EQUIP_STATE(obj) == 2 then
            state.material_checked = nil
            return "wait_enchant"
        end
        if f:GetUserValue("IS_READY") == "TRUE" then return end
        local box = child(f, "bottom_Bg")
        local inventory = ui.GetFrame("inventory")
        if not box or box:IsVisible() ~= 1 or not inventory or entry.isLockState
            or IS_TEMP_LOCK(inventory, entry) or not shared_common_skill_enchant.is_valid_item(obj)
            or not ready(f, box, obj, guid) then return "wait_materials" end
        -- This sets the standard ready flag. Only the user can start the roll.
        COMMON_SKILL_ENCHANT_ADD_MAT(f)
        if f:GetUserValue("IS_READY") ~= "TRUE" then return "held" end
    end
    features.skill_enchant = {update = fill, stop = MINI_ADDONS_RD_MATERIAL_CHANGED}
end

-- Remember a song only after the stock player actually plays it. A row
-- number alone can point to a different track after the playlist changes.
do
    local function song(f, row)
        if not row or not row:match("^MUSICINFO_%d+$") then return end
        local ctrl = child(f, row)
        local name = child(ctrl, "musictitle_text")
        local label = name and name:GetTextByKey("value")
        if label and label ~= "" then
            -- Keep punctuation in titles out of the flat settings format.
            return (label:gsub("[^%w ]", function(ch) return string.format("%%%02X", ch:byte()) end))
        end
    end

    local function player()
        if map_type() ~= "City" then return "wait_song" end
        local f = ui.GetFrame("bgmplayer")
        local btn = child(f, "playStart_btn")
        if not btn or not IsNotPlayArea or IsNotPlayArea() then return "wait_ui" end
        local playing = btn:GetImageName() == f:GetUserConfig("PLAY_HALT_BTN_IMAGE_NAME")
        local paused = IsBgmPause() == 1
        local visible = f:IsVisible() == 1 or IsBgmPlayerReductionFrameVisible() == 1
        if visible or paused or playing then state.bgm_checked = true end
        if playing and not paused then
            state.bgm_played = true
            local row = f:GetUserValue("CTRLSET_NAME_SELECTED")
            if row ~= state.bgm_observed then
                local title = song(f, row)
                if title and #title <= 512 then
                    state.bgm_observed = row
                    if row ~= prefs.bgm_row or prefs.bgm_title ~= title then
                        prefs.bgm_row, prefs.bgm_title = row, title
                        save()
                    end
                end
            end
            return
        end
        if state.bgm_played and (paused or visible) then
            state.bgm_played, state.bgm_observed = nil, nil
            prefs.bgm_row, prefs.bgm_title = nil, nil
            save()
        end
        if state.bgm_checked or not prefs.bgm_row then return "wait_song" end
        if not zone_ready() then return "wait_entry" end
        -- One attempt per town visit. Never toggle an active or paused player.
        state.bgm_checked = true
        if btn:GetImageName() ~= f:GetUserConfig("PLAY_START_BTN_IMAGE_NAME")
            or not BGMPLAYER_PRE_CHECK_CTRL or not BGMPLAYER_PLAY then return "wait_ui" end
        BGMPLAYER_PRE_CHECK_CTRL(f)
        if song(f, prefs.bgm_row) ~= prefs.bgm_title then return "wait_song" end
        if btn:GetImageName() ~= f:GetUserConfig("PLAY_START_BTN_IMAGE_NAME") then return "held" end
        f:SetUserValue("CTRLSET_NAME_SELECTED", prefs.bgm_row)
        BGMPLAYER_PLAY(f, btn)
    end
    features.bgm = {update = player, stop = function()
        state.bgm_checked, state.bgm_played, state.bgm_observed = true, nil, nil
    end}
end

local function nexus()
    local author = _G.ADDONS and _G.ADDONS.yomae
    return author and author._NEXUS_ADDONS
end

local function category_view(frame)
    local nx = nexus()
    local body = frame and frame:GetChild("inventoryGbox")
    body = body and body:GetChild("nx_tree_body")
    return (nx and nx.invtree and nx.invtree.shown) or (body and body:IsVisible() == 1), nx
end

-- The fixed bags belong to the client. Inventory Plus has separate switches
-- for decorations and search, and a separate set of slots in category view.
do
    local dim = 35
    local rare = "FF64B8FF"
    local gem_colors = {[480] = rare, [500] = "FFCA88FF", [520] = "FFFFB247",
        [540] = "FFFF657E", [560] = "FFFF657E"}

    local function plus(frame)
        local tree, nx = category_view(frame)
        if tree then
            return "wait_tree", "wait_tree"
        end
        local settings = nx and nx.settings and nx.settings.inventory_plus
        if not Inventory_plus_on and not (settings and settings.use == 1) then return end
        local ok, active = pcall(Inventory_plus_on)
        if not ok or type(active) ~= "boolean" then return "limited_plus", "wait_plus" end
        if not active then return end
        local function option(key, reason)
            local read, value = pcall(Inventory_plus_opt, key)
            if not read or type(value) ~= "boolean" then
                return key == "slot_mod" and "limited_plus" or "wait_plus"
            end
            if value then return reason end
        end
        return option("slot_mod", "frames_only"), option("icor_search", "wait_search"),
            option("merge", "merge"), nx and nx.inv_plus_merge_map
    end

    local function prop(obj, name)
        local value = TryGetProp(obj, name, "None")
        if value and value ~= "None" and value ~= "" then return value end
    end

    local function grade(kind, group, category, name)
        if category == "Gem_High_Color" or group == "Gem_High_Color" then
            for level in name:gmatch("%d+") do
                if #level == 3 then return gem_colors[tonumber(level)] end
            end
            return
        end
        -- Only known older generations get the blue border. Keep EP17,
        -- EP18, special variants and future generations in their native skin.
        local episode = tonumber(name:match("EP(%d+)"))
        if not episode or episode >= 17 then return end
        if group == "Icor" then
            if not name:find("Weapon2") and not name:find("Armor2") then return rare end
        elseif kind == "Equip" and (name:lower():find("belt") or name:lower():find("shoulder")) then
            if episode == 16 and name:find("high") or episode == 13 and name:find("high2") then return end
            return rare
        end
    end

    local function decoration(cls, kind, sub)
        local group = prop(cls, "GroupName")
        local category = prop(cls, "MarketCategory") or ""
        local name = cls.ClassName
        local rec = {color = grade(kind, group, category, name)}
        if group == "Icor" then
            rec.trade = prop(cls, "MarketTrade") == "NO"
        elseif category == "Gem_GemSkill" or group == "Gem" and prop(cls, "SkillName") then
            local skill = prop(cls, "SkillName") and GetClass("Skill", cls.SkillName)
            local icon = skill and prop(skill, "Icon")
            if icon then rec.art, rec.pic = "icon_" .. icon, GET_ITEM_ICON_IMAGE(cls) end
        elseif name:match("^Ancient_Card_") then
            local monster = GetClass("Monster", (name:gsub("^Ancient_Card_", "Ancient_")))
            rec.pic = monster and prop(monster, "Icon")
        elseif kind == "Card" and not category:find("Summon", 1, true) then
            rec.art = prop(cls, "TooltipImage")
        elseif kind == "Craft" and sub == "Recipe" then
            local recipe = GetClass("Recipe", name)
            local target = recipe and prop(recipe, "TargetItem") and GetClass("Item", recipe.TargetItem)
            if target then rec.pic = GET_ITEM_ICON_IMAGE(target) end
        end
        if rec.art then rec.base = GET_ITEM_ICON_IMAGE(cls) end
        return rec
    end

    local function matches(value, words)
        if not value then return false end
        local text = string.lower(dictionary.ReplaceDicIDInCompStr(value))
        for _, word in ipairs(words) do
            if text:find(word, 1, true) then return true end
        end
        return false
    end

    local function extra_match(obj, words)
        local group = prop(obj, "GroupName")
        if group == "Icor" then
            for i = 1, 5 do
                local option = prop(obj, "RandomOption_" .. i)
                if option and matches(ClMsg(option), words) then return true end
            end
        end
        -- The client already checks a single term against these fields.
        if #words < 2 then return false end
        if matches(obj.Name, words) then return true end
        local prefix = prop(obj, "LegendPrefix")
        local set = prefix and GetClass("LegendSetItem", prefix)
        if set and matches(set.Name, words) then return true end
        if group == "Earring" and shared_item_earring then
            local count = shared_item_earring.get_max_special_option_count(TryGetProp(obj, "UseLv", 1))
            for i = 1, count do
                local job = prop(obj, "EarringSpecialOption_" .. i)
                local cls = job and GetClass("Job", job)
                if cls and matches(cls.Name, words) then return true end
            end
        end
        return false
    end

    -- Slot alpha does not propagate. Limit changes to stock labels, edges
    -- and the lifetime gauge. Leave other addons' controls alone.
    local labels = {invSlotState = true, invSlotCount = true, invSlotLevel = true,
        invSlotScore = true, invSlotLifetime = true}
    local edges = {invSlotNewGlow = true, invSlotNewEdge = true, invSlotUnequipEdge = true}
    local function highlight(slot)
        slot:SetAlpha(100)
        slot:SetUserValue("INV_SLOT_ALPHA", 100)
        for i = 0, slot:GetChildCount() - 1 do
            local c = slot:GetChildByIndex(i)
            local name = c:GetName()
            if labels[name] or labels[name:match("^(invSlot%a+)Bg$")] or edges[name:match("^(invSlot%a+)[1-4]$")] then
                c:SetAlpha(100)
                for j = 0, c:GetChildCount() - 1 do c:GetChildByIndex(j):SetAlpha(100) end
            elseif name == "lifetimegauge" then
                local gauge = c:GetChild("gauge")
                if gauge then gauge:SetAlpha(100) end
            end
        end
    end

    local function set_art(icon, info, image)
        icon:Set(image, "Item", info.type, info.ext, info:GetIESID(), info.count)
    end

    local function picture(slot, name, image, x, y, w, h, tone, alpha)
        local pic = control(slot, "picture", name, x, y, w, h)
        pic:EnableHitTest(0)
        pic:SetEnableStretch(1)
        pic:SetImage(image)
        fit(pic, x, y, w, h)
        if tone then pic:SetColorTone(tone) end
        pic:SetAlpha(alpha)
    end

    local function decorate(slot, icon, info, edit, rec, borders, alpha)
        local w, h = slot:GetWidth(), slot:GetHeight()
        if rec.color then
            edit.border = true
            local function edge(i, x, y, width, height)
                picture(slot, "rd_edge_" .. i, "fullwhite", x, y, width, height, rec.color, alpha)
            end
            edge(1, 4, 4, w - 8, 1)
            edge(2, 4, h - 5, w - 8, 1)
            edge(3, 4, 5, 1, h - 10)
            edge(4, w - 5, 5, 1, h - 10)
        end
        if borders then return end
        if rec.art and rec.base and rec.art ~= rec.base and info:GetImageName() == rec.base then
            edit.art, edit.base = rec.art, rec.base
            set_art(icon, info, rec.art)
        end
        if rec.pic and rec.pic ~= "None" then
            edit.badge = "rd_item_pic"
            local size = math.floor(math.min(w, h) * 0.4)
            picture(slot, edit.badge, rec.pic, w - size - 3, 3, size, size, nil, alpha)
        elseif rec.trade then
            edit.badge = "rd_trade"
            local badge = slot:GetChild("invSlotState")
            local y = math.floor(h / 2) - 4
            if badge and badge:IsVisible() == 1 then y = math.max(y, badge:GetY() + badge:GetHeight()) end
            local c = control(slot, "richtext", edit.badge, 5, y, w - 8, 13)
            c:EnableHitTest(0)
            c:SetText("{ol}{s10}NoTrade")
            c:SetAlpha(alpha)
        end
    end

    function MINI_ADDONS_RD_BAG_CHANGED(_, msg)
        if state.coins and msg == "INV_REARRANGE_RESULT" then state.coins.reload = true end
        state.bag_dirty = true
    end

    local function merged(slot)
        local mark = slot:GetUserValue("NX_INV_DUP")
        return mark and mark:sub(1, 1) == "D"
    end

    -- Keep coordinates and IDs, never UI objects. A slot can be cleared,
    -- recycled or moved while the bag is open.
    local function lookup(frame, edit, sets)
        local t = edit.tab
        local set = sets[t] or INV_FIXED_SLOTSET_OF_TAB(frame, t)
        sets[t] = set
        if not set or edit.index >= set:GetSlotCount() then return end
        local slot = set:GetSlotByIndex(edit.index)
        local icon = slot and slot:GetIcon()
        local info = icon and icon:GetInfo()
        if info and info:GetIESID() == edit.guid and info.type == edit.type then
            return slot, icon, info
        end
        return slot
    end

    local function undo(frame, bag, takeover)
        if not frame or not bag or not INV_FIXED_SLOTSET_OF_TAB then return end
        local sets = {}
        for _, edit in ipairs(bag.edits) do
            local slot, icon, info = lookup(frame, edit, sets)
            if slot then
                if edit.badge then slot:RemoveChild(edit.badge) end
                if edit.border then
                    for i = 1, 4 do slot:RemoveChild("rd_edge_" .. i) end
                end
            end
            if info then
                if edit.art and not takeover and info:GetImageName() == edit.art then
                    set_art(icon, info, edit.base)
                end
                if edit.hit and slot:GetUserIValue("INV_SLOT_ALPHA") == 100 and not merged(slot)
                    and INV_REFRESH_SLOT_FILTER_ALPHA and INV_FIXED_SLOT_BY_GUID then
                    local current = INV_FIXED_SLOT_BY_GUID(frame, edit.guid)
                    local current_icon = current and current:GetIcon()
                    if current_icon and current_icon:GetInfo():GetIESID() == edit.guid
                        and current:GetUserIValue("INV_SLOT_ALPHA") == 100 and not merged(current) then
                        INV_REFRESH_SLOT_FILTER_ALPHA(frame, 0, edit.guid)
                    end
                end
            end
        end
    end

    -- Local drag/drop and reapplying the same query need not send a message.
    -- Probe a bounded number of affected slots rather than polling all bags.
    local function changed(frame, bag)
        local sets = {}
        for i = 1, math.min(12, #bag.edits) do
            bag.cursor = bag.cursor % #bag.edits + 1
            local edit = bag.edits[bag.cursor]
            local slot, _, info = lookup(frame, edit, sets)
            if not info or slot:GetUserIValue("INV_SLOT_ALPHA") ~= edit.alpha
                or (edit.art and info:GetImageName() == edit.base)
                or (edit.badge and not slot:GetChild(edit.badge))
                or (edit.border and not slot:GetChild("rd_edge_1")) then return true end
        end
        return false
    end

    local function apply(bag, slot, t, i)
        local icon = slot and slot:GetIcon()
        local info = icon and icon:GetInfo()
        if not info or merged(slot) then return end
        local alpha = slot:GetUserIValue("INV_SLOT_ALPHA")
        if alpha ~= 100 and alpha ~= dim then return end
        local search = alpha == dim and #bag.words > 0
        if not search and not bag.paint then return end
        local guid = info:GetIESID()
        local item = session.GetInvItemByGuid(guid)
        if not item or item.type ~= info.type or item:GetIESID() ~= guid then return end
        local obj = GetIES(item:GetObject())
        if not obj or not obj.ClassName then return end
        local kind, sub = INV_GET_ITEM_TAG(obj)
        local pass = bag.filter == "All" or kind == bag.filter and
            (bag.detail == "None" or bag.detail == "All" or sub == bag.detail)
        local hit = search and pass and extra_match(obj, bag.words)
        local rec
        if bag.paint then
            rec = bag.classes[info.type]
            if not rec then
                local cls = GetClassByType("Item", info.type)
                rec = cls and decoration(cls, kind, sub) or {}
                bag.classes[info.type] = rec
            end
        end
        if not hit and not (rec and (rec.color or not bag.borders and (rec.pic or rec.art or rec.trade))) then
            return
        end
        local edit = {tab = t, index = i, type = info.type, guid = guid, alpha = hit and 100 or alpha, hit = hit}
        bag.edits[#bag.edits + 1] = edit
        if hit then
            bag.hit = true
            highlight(slot)
        end
        if rec then decorate(slot, icon, info, edit, rec, bag.borders, edit.alpha) end
    end

    local function update_bag()
        local frame = ui.GetFrame("inventory")
        local old = state.bag
        local visible = frame and frame:IsVisible() == 1
        local mod, search, merge, merge_map = plus(frame)
        local reason
        if state.left_map or not visible then reason = "wait_bag"
        elseif not (INV_FIXED_SLOTSET_OF_TAB and INV_GET_ITEM_TAG and type(INV_TAB_COUNT) == "number") then
            reason = "wait_ui"
        end
        if not INV_REFRESH_SLOT_FILTER_ALPHA or not INV_FIXED_SLOT_BY_GUID then search = search or "wait_ui" end
        local paint = prefs.inventory_mod and status.inventory_mod ~= "failed" and not coexist.blocked("inventory_mod")
            and (not mod or mod == "frames_only" or mod == "limited_plus")
        local find = prefs.icor_status_search and status.icor_status_search ~= "failed" and not search and not coexist.blocked("icor_status_search")
        local handoff = prefs.icor_status_search and search == "wait_search" and not coexist.blocked("icor_status_search")
        if reason or not (paint or find or handoff) then
            undo(frame, old, mod == "frames_only")
            state.bag = nil
            return reason or mod, reason or search
        end
        if ui.GetLiftIcon and ui.GetLiftIcon() then
            state.bag_dirty = true
            return mod, search
        end
        local cap = frame:GetUserValue("SEARCH_CAP")
        local filter, detail = frame:GetUserValue("INV_QUICK_FILTER"), frame:GetUserValue("INV_FILTER_DETAIL")
        local tab = child(frame, "inventype_Tab")
        local selected = tab and tab:GetSelectItemIndex() or 0
        local signature = table.concat({tostring(paint), tostring(find), mod or "", search or "", merge or "",
            selected, frame:GetUserValue("SLOT_APPLY_FUNC"),
            frame:GetUserValue("CUSTOM_RBTN_SCP"), filter, detail, cap}, "\n")
        if old and not state.bag_dirty and old.signature == signature and old.merge_map == merge_map
            and not changed(frame, old) then
            return mod, search
        end
        state.bag_dirty = nil
        undo(frame, old, mod == "frames_only")
        local bag = {signature = signature, words = {}, edits = {}, classes = {}, cursor = 0,
            filter = filter == "None" and "All" or filter, detail = detail, paint = paint,
            borders = mod ~= nil, plus_search = search == "wait_search", merge_map = merge_map}
        state.bag = bag
        if cap ~= "None" and cap ~= "" then
            -- A Plus option change alone need not reset the last query.
            -- Use the normal filter path once on handoff, without jumping tabs.
            if old and old.plus_search ~= bag.plus_search and (old.hit or find) and INV_FIXED_APPLY_FILTER then
                INV_FIXED_APPLY_FILTER(frame, false)
            end
            if find then
                for word in cap:lower():gsub("　", " "):gmatch("%S+") do bag.words[#bag.words + 1] = word end
            end
        end
        if paint or #bag.words > 0 then
            for t = 0, INV_TAB_COUNT do
                local slots = INV_FIXED_SLOTSET_OF_TAB(frame, t)
                if slots then
                    for i = 0, slots:GetSlotCount() - 1 do
                        apply(bag, slots:GetSlotByIndex(i), t, i)
                    end
                elseif t == selected then
                    -- The frame may be shown before the client builds its bags.
                    state.bag_dirty = true
                end
            end
        end
        bag.classes = nil
        if #bag.edits > 0 or old and #old.edits > 0 then frame:Invalidate() end
        return mod, search
    end

    local function update(key)
        if not state.bag_checked then
            state.bag_mod, state.bag_search = update_bag()
            state.bag_checked = true
        end
        if key == "inventory_mod" then return state.bag_mod end
        return state.bag_search
    end

    local function clear()
        -- An earlier enabled switch may already have reconciled both settings
        -- during this refresh. Do not clear its freshly rebuilt decorations.
        if not state.bag or state.active and state.bag_checked then return end
        local frame = ui.GetFrame("inventory")
        undo(frame, state.bag, plus(frame) == "frames_only")
        state.bag, state.bag_checked = nil, nil
        if frame then frame:Invalidate() end
    end

    features.inventory_mod = {update = function() return update("inventory_mod") end, stop = clear}
    features.icor_status_search = {update = function() return update("icor_status_search") end, stop = clear}
end

local function stop(key)
    if state.running and state.running[key] then
        -- Wait for P to finish before releasing RD's changes, even when
        -- the user has turned RD off or paused it in the meantime.
        if coexist.handoff[key] and state.holds and state.holds[key] and not state.duplicate then
            status[key] = nil
            return
        end
        local ok, result = pcall(features[key].stop)
        if not ok then status[key] = "failed" return end
        if result == "pending" then return end
        state.running[key] = nil
    end
    status[key] = nil
end

local function stop_all(restarting)
    state.active = false
    state.coins, state.coin_entry = nil, nil
    -- Only the original controls carry RD's markers. A new frame has none.
    local pending = {}
    for _, key in ipairs(keys) do
        if restarting and coexist.handoff[key] and state.running then
            pending[key] = state.running[key]
        else
            stop(key)
        end
    end
    return pending
end

local function refresh(selection)
    coexist.sync()
    if state.holds.coin_use then
        if state.coins and state.coins.pending then state.coin_error = true end
        state.coins = nil
        if state.holds.coin_use ~= "p_loading" or zone_ready() then state.coin_entry = nil end
    end
    if (state.holds.weekly_boss_reward or state.holds.keep_first) and (state.reward_run or state.reward_entry
        or prefs.keep_first or state.reward_native) then
        if state.holds.weekly_boss_reward ~= "p_loading" or zone_ready() or state.reward_run then
            rewards.cancel()
            state.reward_native = nil
        end
    end
    state.bag_checked = nil
    local changed = false
    state.active = state.ready and not state.duplicate and not prefs.paused
    for _, key in ipairs(selection or keys) do
        local old = status[key]
        local reason = state.holds[key]
        if not state.active or not requested(key) or (reason and reason ~= "p_gauge") then
            stop(key)
            if reason and reason ~= "p_gauge" and (reason ~= "p_loading" or zone_ready()) then
                if key == "auto_zoom" and zone_ready() then state.zoom = prefs.zoom end
                if key == "solodun_reward" then state.solo_skipped = true end
                if key == "auto_gacha" then state.goddess_done = true end
                if key == "multiple_item" then state.ticket_checked, state.check_ticket = true, nil end
            end
        elseif old ~= "failed" then
            state.running[key] = true
            local ok, result = pcall(features[key].update)
            if ok then
                status[key] = result
            else
                stop(key)
                status[key] = "failed"
                print("[RD Mini Addons] Display update failed: " .. key .. " (" .. tostring(result) .. ")")
            end
        end
        if old ~= status[key] then changed = true end
    end
    return changed
end

local function button(box, name, x, y, w, caption, action, arg, h)
    local c = rd_control(box, "button", name, x, y, w, h or 28)
    c:SetSkinName("test_gray_button")
    c:SetText(font(14) .. caption)
    c:SetEventScript(ui.LBUTTONUP, action)
    c:SetEventScriptArgString(ui.LBUTTONUP, arg or "")
    c:ShowWindow(1)
    return c
end

local function on_off(enabled)
    if enabled then return "{#99edb4}ON{/}" end
    return "{#d6dde1}OFF{/}"
end

-- The thumb tracks the RD preference. Only the caption reflects a hold.
function coexist.notice(key)
    if prefs.paused or not state.holds then return end
    local check = key == "bet_enabled" and "auto_gacha" or key
    if key == "bet_enabled" then
        if not prefs.bet_enabled then return end
    elseif not requested(key) then
        return
    end
    if check == "relic_gauge" and not prefs.relic_gauge and state.holds[check] == "p_gauge" then return end
    if state.holds[check] then return state.holds[check] end
    if check == "baubas_call" and state.p_mini then return "p_overlap" end
    if check == "solodun_reward" and state.solo_skipped then return "p_next" end
end

function coexist.tip(reason)
    local hint = tr(reason)
    if reason == "p_control" then return hint .. "{nl}" .. tr("p_control_tip") end
    if reason == "p_on" or reason == "p_gauge" or reason == "p_all" or reason == "p_keep" then
        return hint .. "{nl}" .. tr("p_off_tip")
    end
    return hint
end

do
    local badges = {
        p_loading="badge_check", p_unknown="badge_unknown", p_restart="badge_restart",
        p_control="badge_control", p_buff="badge_control", p_window="badge_window", p_visible="badge_window",
        p_gauge="badge_part", p_overlap="badge_part", p_next="badge_next"
    }

    function coexist.caption(reason, summary)
        local key = badges[reason] or "badge_p"
        if summary and key == "badge_part" then key = "badge_partial" end
        return "{#ffce87}" .. tr(key) .. "{/}"
    end
end

local function switch_tip(key)
    if not prefs[key] then return "" end
    if prefs.paused then return tr("paused") end
    local reason = status[key]
    if not reason then return "" end
    if reason == "frames_only" or reason == "limited_plus" or reason == "held" or reason == "failed"
        or reason == "solo_save" or reason == "solo_error" then
        return tr(reason)
    end
    return tr("waiting") .. "  " .. tr(key) .. "{nl}" .. tr(reason)
end

local function render_switch(panel, row, y, key, mutable, left, hint)
    left = left or 234
    local active
    for _, scale in ipairs(scales) do
        local c = child(panel, "toggle_" .. scale .. "_" .. row)
        if c then
            if scale == prefs.ui_scale then
                active = c
            else
                c:ShowWindow(0)
            end
        end
    end
    local fallback = "plain_" .. row
    local value = on_off(prefs[key])
    local reason = prefs[key] and coexist.notice(key)
    local tip = reason and coexist.tip(reason) or hint or switch_tip(key)
    -- Keep the thumb and row fixed. Use the right margin for the longer captions.
    local width, size = 74, 14
    if reason then
        value = coexist.caption(reason)
        width = 81
        size = language == 2 and (reason == "p_restart" and 10 or 11) or 12
    elseif tip ~= "" then
        value = "{#ffce87}ON{/}"
    end
    if key == "under_staff" and tip == "" then tip = tr("under_hint") end
    if key == "rp_charge" then tip = (tip ~= "" and tip .. "{nl}" or "") .. tr("rp_hint") end
    if key == "status_upgrade" then tip = (tip ~= "" and tip .. "{nl}" or "") .. tr("upgrade_hint") end
    if key == "hair_enchant" then tip = (tip ~= "" and tip .. "{nl}" or "") .. tr("hair_hint") end
    if key == "solodun_reward" then
        if tip == "" and prefs[key] and state.solo_recorded then tip = tr("solo_recorded") end
        tip = (tip ~= "" and tip .. "{nl}" or "") .. tr("solo_hint")
    end
    if active then
        hide(panel, fallback)
        fit(active, px(left), px(y), px(width), px(23))
        active:SetCheck(prefs[key] and 1 or 0)
        active:SetText(font(size) .. value)
        active:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_ACTION")
        active:SetEventScriptArgString(ui.LBUTTONUP, key)
        active:ShowWindow(1)
    else
        -- Keep the controls usable if an older frame lacks the checkboxes.
        active = button(panel, fallback, left, y, width, value, "MINI_ADDONS_RD_ACTION", key, 23)
    end
    active:SetTextTooltip(tip ~= "" and font(14) .. tip or "")
    active:SetEnable(mutable and 1 or 0)
    return active
end

local function action(box, name, x, y, w, h, caption, arg, flat)
    local c = button(box, name, x, y, w, caption, "MINI_ADDONS_RD_ACTION", arg, h)
    if flat then
        c:SetSkinName("None")
        c:EnableTextColorTone(false)
    end
    return c
end

-- Non-interactive marks leave the whole button, including its edges, clickable.
local function mark(parent, name, x, y, w, h, tone)
    local pic = fit(control(parent, "picture", name, x, y, w, h), x, y, w, h)
    pic:EnableHitTest(0)
    pic:SetImage("fullwhite")
    pic:SetEnableStretch(1)
    pic:SetColorTone(tone)
    pic:ShowWindow(1)
end

-- Leave the drag row clear. Use the resized frame edges to avoid rounding gaps.
local function panel_body(frame, header, scale)
    local y = px(header, scale)
    local w, h = frame:GetWidth(), frame:GetHeight() - y
    frame:SetSkinName("None")
    local bg = fit(control(frame, "groupbox", "rd_body", 0, y, w, h), 0, y, w, h)
    bg:EnableDrawFrame(1)
    bg:EnableScrollBar(0)
    bg:EnableHitTest(0)
    bg:SetSkinName("blackbox_op_80")
    bg:ShowWindow(1)
end

local function choice(panel, name, x, y, w, caption, active)
    mark(panel, name .. "_fill", px(x), px(y), px(w) - 1, px(25), active and "FFC6D6DF" or "FF232B32")
    local b = action(panel, name, x, y, w, 25, "", name, true)
    b:SetText("{s" .. px(13) .. "}{b}" .. (active and "{#15232c}" or "{#e3e9ed}") .. caption)
end

-- Set the final bounds before assigning text, including on recycled rows.
local function fixed_text(c, size, value, align, scale)
    c:EnableHitTest(0)
    c:EnableResizeByText(0)
    c:SetTextFixWidth(1)
    c:SetTextMaxWidth(c:GetWidth())
    c:EnableTextOmitByWidth(0)
    c:SetTextAlign(align or "left", "center")
    c:SetText(font(size, scale) .. value)
    c:ShowWindow(1)
    return c
end

local function fixed_label(parent, name, x, y, w, h, size, value, align, scale)
    return fixed_text(rd_control(parent, "richtext", name, x, y, w, h, scale), size, value, align, scale)
end

-- Leave the stock TP and event column untouched. The HUD uses logical
-- coordinates, which can be wider than the initial resolution.
function launcher.bounds()
    if FRAME_HUD_SCREEN_BOUNDS then
        local _, w, h = FRAME_HUD_SCREEN_BOUNDS()
        if w and h and w > 0 and h > 0 then return w, h end
    end
    return ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
end

function launcher.place(strip, w, h, x, y)
    strip:SetPos(clamp(x, w - strip:GetWidth()), clamp(y, h - strip:GetHeight()))
    state.shop_x, state.shop_y = strip:GetX(), strip:GetY()
end

function MINI_ADDONS_RD_SHOP_FACE(_, picture, face)
    local index = tonumber(picture:GetName():match("^shop_(%d+)$"))
    local entry = state.shop_icons and state.shop_icons[index]
    if not entry or not state.active or state.left_map or coexist.blocked("market_display") then return end
    AUTO_CAST(picture)
    local side = prefs.shop_size
    local y = (index - 1) * (side + 8)
    picture:SetImage(entry[face] or entry.icon)
    -- Loading a texture can restore its original dimensions and offset.
    picture:SetGravity(ui.LEFT, ui.TOP)
    picture:Resize(side, side)
    picture:SetMargin(14, y, 0, 0)
    picture:SetOffset(14, y)
end

function launcher.shops()
    local name = id .. "_shops"
    local strip = ui.GetFrame(name)
    if not strip then
        strip = ui.CreateNewFrame("notice_on_pc", name, 0, 0, 0, 0)
        if not strip then return "wait_ui" end
        AUTO_CAST(strip)
        hide(strip, "icon")
        strip:SetSkinName("None")
        strip:SetLayerLevel(92)
        strip:EnableMove(1)
        strip:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_SHOPS_MOVED")
        state.shop_layout = nil
    end
    local w, h = launcher.bounds()
    local side = prefs.shop_size
    local layout = table.concat({side, w, h}, "/")
    if layout ~= state.shop_layout then
        strip:EnableHitTest(1)
        strip:EnableHittestFrame(1)
        strip:Resize(14 + side, #shops * (side + 8) - 8)
        -- The native event frame occupies the band 332..432 from the right.
        -- Even the largest icon leaves a 12-unit gap.
        launcher.place(strip, w, h, prefs.shop_x or w - 476 - side / 2 - 14,
            prefs.shop_y or 60 - side / 2)
        fixed_label(strip, "grip", 0, 0, 14, side, 13, "{#9adffd}||", "center", 100)
        for i, entry in ipairs(state.shop_icons) do
            local pic = control(strip, "picture", "shop_" .. i, 0, 0, side, side)
            pic:SetEnableStretch(1)
            pic:EnableHitTest(1)
            pic:SetTextTooltip(font(14, 100) .. entry.tooltip)
            for event, face in pairs({[ui.MOUSEON] = "over", [ui.MOUSEOFF] = "icon", [ui.LBUTTONDOWN] = "down"}) do
                pic:SetEventScript(event, "MINI_ADDONS_RD_SHOP_FACE")
                pic:SetEventScriptArgString(event, face)
            end
            pic:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_SHOP")
            pic:SetEventScriptArgString(ui.LBUTTONUP, tostring(i))
            MINI_ADDONS_RD_SHOP_FACE(strip, pic, "icon")
            pic:ShowWindow(1)
        end
        state.shop_layout = layout
    end
    if strip:IsVisible() == 0 then strip:ShowWindow(1) end
end

function MINI_ADDONS_RD_SHOPS_MOVED(frame)
    if not state.active or not state.shop_layout or state.left_map or coexist.blocked("market_display") then return end
    local w, h = launcher.bounds()
    local x, y = state.shop_x, state.shop_y
    launcher.place(frame, w, h, frame:GetX(), frame:GetY())
    if x == state.shop_x and y == state.shop_y then return end
    prefs.shop_x, prefs.shop_y = state.shop_x, state.shop_y
    save()
end

-- Use pixel edges after scaling. A native button can recenter its own
-- caption on hover or press. Keep the caption outside the hit target.
local function underline_tab(panel, name, x, y, right, h, text, arg, active, line, line_y, inset)
    local width = right - x
    local tab = fit(control(panel, "button", name, x, y, width, h), x, y, width, h)
    tab:SetSkinName("None")
    tab:SetText("")
    tab:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_ACTION")
    tab:SetEventScriptArgString(ui.LBUTTONUP, arg)
    tab:ShowWindow(1)
    local label = control(panel, "richtext", "caption_" .. name, x, y, width, h)
    local tone = active and "{#ffe198}" or "{#ccd4db}"
    fixed_text(fit(label, x, y, width, h), 14, tone .. text, "center")
    if active then
        mark(panel, line, x + inset, line_y, width - 2 * inset, 2, "FFF4CE7D")
    end
    return tab
end

-- Preserve the distinguishing suffix as well as the prefix. Measure actual
-- glyphs in the current font, never split a UTF-8 character.
local function short_title(frame, entry, width)
    if entry.width == width then return entry.caption end
    local probe = control(frame, "richtext", "measure", 0, 0, 2048, 32)
    probe:ShowWindow(0)
    probe:EnableHitTest(0)
    probe:SetTextFixWidth(0)
    probe:EnableTextOmitByWidth(0)
    local function fits(text)
        probe:SetText(font(14) .. text)
        local measured = probe:GetTextWidth()
        if not measured or measured <= 0 then
            -- A hidden control may not have produced its first layout yet.
            measured = 0
            for ch in text:gmatch("[^\128-\191][\128-\191]*") do
                measured = measured + (#ch == 1 and 0.7 or 1) * px(14)
            end
        end
        return measured <= px(width) - 4
    end
    local text = entry.name
    if not fits(text) then
        local letters = {}
        for ch in text:gmatch("[^\128-\191][\128-\191]*") do letters[#letters + 1] = ch end
        local low, high = 0, #letters - 1
        text = "…"
        while low <= high do
            local n = math.floor((low + high) / 2)
            local left = math.floor(n / 2)
            local trial = table.concat(letters, "", 1, left) .. "…"
                .. table.concat(letters, "", #letters - n + left + 1)
            if fits(trial) then
                text, low = trial, n + 1
            else
                high = n - 1
            end
        end
    end
    entry.width, entry.caption = width, text
    return text
end

-- Bind only while the feature is enabled. Later wrappers may retain our
-- callback, so an inactive link in the chain must remain a pass-through.
do
    local hooks = {}
    local function pack(...)
        return {n = select("#", ...), ...}
    end

    local function enabled(key)
        if key == "chat_layout" then return enabled("chat_new_btn") or enabled("group_chat") end
        return state.active and not state.left_map and requested(key) and status[key] ~= "failed"
            and not coexist.blocked(key)
    end

    local function bind(key, name, handler)
        local before = _G[name]
        if hooks[name] then
            local h = hooks[name]
            h.active = before == h.callback
            return h.active
        end
        if type(before) ~= "function" then return false end
        local h = {key = key, original = before, active = true}
        h.callback = function(...)
            if not h.active or not enabled(key) then return before(...) end
            return handler(before, ...)
        end
        hooks[name], _G[name] = h, h.callback
        return true
    end

    local function unbind(key)
        for name, h in pairs(hooks) do
            if h.key == key then
                h.active = false
                if _G[name] == h.callback then _G[name], hooks[name] = h.original, nil end
            end
        end
    end

    -- The board owns the rows, selection, counters and cleanup overlay. Reserve
    -- space in the shared scroll viewport before the stock tab draws its rows.
    do
        local key, gap = "boss_entry", 58
        local names = {weekly = "mini_rd_weekly", joint = "mini_rd_joint"}
        local quests = {weekly = "P_W_EP13_12", joint = "P_W_EP13_13"}
        local function whole(n, low, high)
            return type(n) == "number" and n % 1 == 0 and n >= low and (not high or n <= high)
        end

        local function weekly()
            local week, category = session.weeklyboss.GetNowWeekNum(), g_weeklyBossCategory
            if not whole(week, 1) or not whole(category, 1) then return end
            local cls = GetClassByNumProp("Indun", "PlayPerResetType", category)
            local acc = GetMyAccountObj()
            if not cls or not acc then return end
            local used = TryGetProp(acc, "IndunWeeklyEnteredCount_" .. category)
            local limit = TryGetProp(cls, "PlayPerReset")
            if not whole(used, 0) or not whole(limit, 1) then return end
            local left = math.max(0, limit - used)
            -- The stock normal-entry handler makes exceptions for weeks 1 and 2.
            local token = (left > 0 or week <= 2) and table.concat({week, used, limit}, "/") or nil
            return string.format(tr("boss_left"), left), token, used, limit
        end

        local function joint()
            -- Use today's sessions on the connected server. The hidden tab may
            -- point at another day or at a round eligible only for re-entry.
            local hours, duration = INDUNINFO_V3_FIELDBOSS_HOURS()
            local now = geTime.GetServerSystemTime()
            if not hours or #hours == 0 or not whole(duration, 1, 86400) or not now
                or not whole(now.wHour, 0, 23) or not whole(now.wMinute, 0, 59)
                or not whole(now.wSecond, 0, 59) or not whole(now.wDay, 1, 31)
                or not whole(now.wMonth, 1, 12) or not whole(now.wYear, 1) then return end
            local sec = now.wHour * 3600 + now.wMinute * 60 + now.wSecond
            local round
            for _, hour in ipairs(hours) do
                if not whole(hour, 0, 23) then return end
                local elapsed = sec - hour * 3600
                if elapsed >= 0 and elapsed < duration then round = hour end
            end
            if not round then return tr("boss_closed") end
            return tr("boss_open"), table.concat({now.wYear, now.wMonth, now.wDay, round, duration}, "/")
        end

        local function snapshot(kind)
            local ok, text, token, used, limit = pcall(kind == "weekly" and weekly or joint)
            if not ok or not text then return tr("boss_unknown") end
            return text, token, used, limit
        end

        local function draw(box, kind, x, y, width)
            local name = names[kind]
            local b = box:GetChild(name)
            if not b then
                b = control(box, "button", name, x, y, width, gap - 8)
                b:EnableTextColorTone(false)
                b:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_BOSS_ENTER")
                b:SetEventScriptArgString(ui.LBUTTONUP, kind)
            end
            fit(b, x, y, width, gap - 8)
            local text, token = snapshot(kind)
            local title = tr(kind == "weekly" and "boss_weekly" or "boss_joint")
            local caption = "{ol}{s16}{b}" .. title .. "{/}{/}{nl}{s14}"
                .. (token and "{#FFE6A1}" or "{#DDDDDD}") .. text .. "{/}{/}{/}"
            local stamp = token or text
            if b:GetUserValue("RD_SESSION") ~= stamp or b:GetUserIValue("RD_LANGUAGE") ~= language then
                b:SetSkinName(token and "stf0_btn_legacy_primary" or "stf0_btn_blocked")
                b:SetText(caption)
                b:SetEnable(token and 1 or 0)
                b:SetUserValue("RD_SESSION", stamp)
                b:SetUserValue("RD_LANGUAGE", language)
            end
            if b:IsVisible() == 0 then b:ShowWindow(1) end
        end

        local function favorites(frame)
            local tab = frame and frame:GetChild("tab")
            if not tab or frame:IsVisible() ~= 1 then return false end
            AUTO_CAST(tab)
            return tab:GetSelectItemIndex() == 0
        end

        local function layout(frame, show)
            local box = frame and frame:GetChild("v3ListBox")
            if not box then return end
            local rows = box:GetChild("v3ListRows")
            if not rows then return end
            local y = tonumber(rows:GetUserValue("MINI_RD_TOP"))
            if not show and not y then return end
            AUTO_CAST(box)
            AUTO_CAST(rows)
            local margin, w, h = rows:GetMargin(), rows:GetWidth(), rows:GetHeight()
            local height = tonumber(rows:GetUserValue("MINI_RD_HEIGHT"))
            local moved, shrunk = y and margin.top == y + gap, height and h == height - gap
            if not show or w < 440 or (height or h) < gap + 120 or (y and not (moved and shrunk)) then
                for _, name in pairs(names) do hide(box, name) end
                -- A rebuild may already have reset one of these dimensions.
                if moved then rows:SetMargin(margin.left, y, margin.right, margin.bottom) end
                if shrunk then rows:Resize(w, height) end
                if moved or shrunk then rows:Update() end
                if y then
                    rows:SetUserValue("MINI_RD_TOP", "None")
                    rows:SetUserValue("MINI_RD_HEIGHT", "None")
                end
                return
            end
            if not y then
                y = margin.top
                rows:SetUserValue("MINI_RD_TOP", y)
                rows:SetUserValue("MINI_RD_HEIGHT", h)
                rows:SetMargin(margin.left, y + gap, margin.right, margin.bottom)
                rows:Resize(w, h - gap)
                rows:Update()
            end
            local width = math.floor((w - 24) / 2)
            draw(box, "weekly", 8, y + 4, width)
            draw(box, "joint", width + 16, y + 4, width)
        end

        local function toggle(before, frame, index, ...)
            pcall(layout, frame, index == 0)
            return before(frame, index, ...)
        end

        features.boss_entry = {
            update = function()
                if state.left_map then return end
                bind(key, "INDUNINFO_V3_ON_TOGGLE", toggle)
                local frame = ui.GetFrame("induninfo")
                if frame then layout(frame, favorites(frame)) end
            end,
            stop = function()
                unbind(key)
                layout(ui.GetFrame("induninfo"), false)
            end
        }

        local function skip_prompt(kind)
            local pc = GetMyPCObject()
            if not pc then return false end
            -- Match SCR_REPUTAION_WEEKQUEST_POSSIBLECHECK. An unknown status
            -- must not silently opt the player out of a reminder.
            local result = SCR_QUEST_CHECK(pc, quests[kind])
            if result == "POSSIBLE" then return prefs.boss_skip_quest end
            if result == "PROGRESS" or result == "SUCCESS" or result == "IMPOSSIBLE"
                or result == "COMPLETE" then return prefs.boss_skip end
            return false
        end

        local function enter(ctrl, kind)
            if not names[kind] or not enabled(key) or not state.running[key] or state.read_only
                or tostring(session.loginInfo.GetAID()) ~= state.aid then return end
            local frame = ui.GetFrame("induninfo")
            if not favorites(frame) or ui.CheckHoldedUI() ~= false or ui.GetFirstMsgBox() then return end
            local overlay, box = frame:GetChild("v3FavOverlay"), frame:GetChild("v3ListBox")
            if not box or box:IsVisible() ~= 1 or (overlay and overlay:IsVisible() == 1) then return end
            local b = box:GetChild(names[kind])
            if not b or b:IsVisible() ~= 1 or b:IsEnable() ~= 1 or ctrl:GetName() ~= b:GetName() then return end
            local now = imcTime.GetAppTime()
            if state.boss_until and now < state.boss_until then return end
            local _, token, used, limit = snapshot(kind)
            if not token or b:GetUserValue("RD_SESSION") ~= token or ctrl:GetUserValue("RD_SESSION") ~= token then
                layout(frame, true)
                return
            end
            local is_weekly = kind == "weekly"
            local stock = child(frame, is_weekly and "joinenter" or "field_boss_joinenter")
            if not stock then return end
            if is_weekly then
                -- The native callback reads these even when the Weekly tab has
                -- never been opened and the hidden button still says 0/0.
                SET_WEEKLYBOSS_INDUN_COUNT(frame)
                if tonumber(stock:GetTextByKey("cur")) ~= used or tonumber(stock:GetTextByKey("max")) ~= limit then return end
            end
            local known, skip = pcall(skip_prompt, kind)
            state.boss_until = now + 2
            if known and skip then
                if is_weekly then WEEKLY_BOSS_JOIN_ENTER_CLICK_MSG(0)
                else FIELD_BOSS_JOIN_ENTER_CLICK_MSG() end
            elseif is_weekly then
                WEEKLY_BOSS_JOIN_ENTER_CLICK(stock:GetParent(), stock)
            else
                FIELD_BOSS_JOIN_ENTER_CLICK(stock:GetParent(), stock)
            end
        end

        function MINI_ADDONS_RD_BOSS_ENTER(_, ctrl, kind)
            local ok, err = pcall(enter, ctrl, kind)
            if not ok then print("[RD Mini Addons] Boss entry failed: " .. tostring(err)) end
        end
    end

    -- Observe the stock button initialization, never start or accept a match here.
    -- Indun Panel consumes its marker as soon as the stock start handler returns.
    do
        local click = "INDUNENTER_REQ_UNDERSTAFF_ENTER_ALLOW"
        local buttons = "INDUNENTER_UNDERSTAFF_BTN_ENABLE"
        local overlap = {[2001] = true, [2003] = true, [1007] = true}
        local match

        local function observe(frame)
            if frame:GetUserValue("AUTOMATCH_MODE") ~= "YES" or frame:GetUserValue("WITHMATCH_MODE") ~= "NO" then return end
            local id, nx = frame:GetUserIValue("INDUN_TYPE"), nexus()
            local req = nx and nx.indun_panel_understaff_req
            local m = {id = id, owner = nx}
            if req and req.indun_type == id then
                m.reserved = true
                -- Even a stale marker excludes the shortcut. Only absorb a click
                -- during a verified handoff, leaving stock controls as recovery.
                if type(req.time) == "number" and type(_G.Indun_panel_understaff_allow) == "function" then
                    local now = os.time()
                    if now - req.time <= 15 then m.handoff = now end
                end
            end
            return m
        end

        local function on_enable(before, frame, enable, ...)
            if enable == 1 then
                local ok, m = pcall(observe, frame)
                match = ok and m or nil
            end
            return before(frame, enable, ...)
        end

        local function decision(parent, ctrl)
            if _G[click] ~= hooks[click].callback or _G[buttons] ~= hooks[buttons].callback then return end
            local f = parent:GetTopParentFrame()
            if f:GetName() ~= "indunenter" or f:GetUserValue("AUTOMATCH_MODE") ~= "YES"
                or f:GetUserValue("WITHMATCH_MODE") ~= "NO" or f:GetUserValue("AUTOMATCH_FIND") ~= "NO"
                or tonumber(f:GetUserValue("ENABLE_REENTER")) ~= 0 or child(f, "reEnterBtn"):IsVisible() ~= 0 then return end
            local mode, name = f:GetUserValue("FRAME_MODE"), ctrl:GetName()
            if mode ~= "BIG" and mode ~= "SMALL" or ctrl:GetEventScript(ui.LBUTTONUP) ~= click
                or name ~= "understaffEnterAllowBtn" and name ~= "smallUnderstaffEnterAllowBtn" then return end
            local id = f:GetUserIValue("INDUN_TYPE")
            if id <= 0 then return end
            local m = match and match.id == id and match
            if (mode == "BIG") ~= (name == "understaffEnterAllowBtn") or f:IsVisible() ~= 1
                or ctrl:IsVisible() ~= 1 or ctrl:IsEnable() ~= 1 or m and m.sent then return "ignore" end
            local info = f:GetUserValue("MEMBER_INFO")
            local aid, allowed = info:match("^([^/]+)/[^/]+/[^/]+/[^/]+/([^/]+)")
            if aid ~= tostring(session.loginInfo.GetAID()) then return end
            if allowed == "YES" then return "ignore" end
            if allowed ~= "NO" then return end
            local cls = GetClassByType("Indun", id)
            if not cls or TryGetProp(cls, "EnableUnderStaffEnter") ~= "YES" then return end
            local minimum = tonumber(TryGetProp(cls, "UnderstaffEnterAllowMinMember"))
            if not minimum or minimum <= 0 then return end
            local count = tonumber(f:GetUserValue("multipleCount"))
            if not count or count < 0 then return end
            if count > 0 then
                local items = GET_INDUN_MULTIPLE_ITEM_LIST()
                if #items == 0 then return end
                for i = 1, #items do
                    local item = session.GetInvItemByName(items[i])
                    if item and item.isLockState then return end
                end
            end
            if m and m.reserved then
                if m.handoff and os.time() - m.handoff <= 1 then return "ignore" end
                return
            end
            -- Mid-match activation or a different hook owner cannot establish
            -- who started a possible Panel match. Keep the original prompt.
            local nx = nexus()
            local req = nx and nx.indun_panel_understaff_req
            if req and req.indun_type == id then return end
            if overlap[id] and (nx or _G._NEXUS_ADDONS_ON_INIT) and (not nx or not m or m.owner ~= nx) then return end
            if type(_G._INDUNENTER_REQ_UNDERSTAFF_ENTER_ALLOW) == "function" then return "accept", id end
        end

        local function on_click(before, ...)
            local ok, action, id = pcall(decision, ...)
            if not ok or not action then return before(...) end
            if action == "ignore" then return end
        if coexist.blocked("under_staff") then return before(...) end
            -- The stock Yes callback sends first. Never fall through or retry
            -- if the client fails while updating its own controls afterwards.
            match = {id = id, sent = true}
            if not pcall(_INDUNENTER_REQ_UNDERSTAFF_ENTER_ALLOW) then
                print("[RD Mini Addons] Could not finish the entry confirmation")
            end
        end

        local function release()
            unbind("under_staff")
            match = nil
        end
        features.under_staff = {stop = release, update = function()
            if not bind("under_staff", buttons, on_enable) or not bind("under_staff", click, on_click) then
                release()
                return "held"
            end
            local f = ui.GetFrame("indunenter")
            if not f or f:GetUserValue("AUTOMATCH_MODE") ~= "YES" then match = nil end
        end}
    end

    -- Observe a genuine opening, after the client and any existing Quickslot
    -- handler have finished. Never call or postpone an entry function.
    do
        local show = "SHOW_INDUNENTER_DIALOG"
        local script = "MINI_ADDONS_RD_RP_CHECK"
        local limits = {"Colony_Limit_Relic_Release_Buff", "GuildRaid_Limit_Relic_Release_Buff",
            "Colony_Limit_Relic_Release_Buff2", "GoddessRaid_Limit_Relic_Release_Buff"}
        local busy = {"relicmanager", "warehouse", "accountwarehouse", "exchange", "exchangeagreebox",
            "market", "market_sell", "market_cabinet", "shop", "earthtowershop", "personal_shop_target",
            "personal_shop_register", "godprotection", "silver_gacha", "itemcraft", "common_skill_enchant",
            "goddess_equip_manager", "common_equip_upgrade", "reroll_item"}

        local function unknown()
            state.rp_open, state.rp_pending, state.rp_uncertain = nil, nil, true
        end

        local function owner()
            local player = session.GetMySession()
            local cid = player and tostring(player:GetCID())
            if cid and cid:match("^%d+$") and cid ~= "0" and tostring(session.loginInfo.GetAID()) == state.aid then
                return cid .. "/" .. session.GetMapName()
            end
        end

        local function relic()
            local gear = session.GetEquipItemBySpot(item.GetEquipSpotNum("RELIC"))
            local obj = gear and GetIES(gear:GetObject())
            if not obj or IS_NO_EQUIPITEM(obj) ~= 0 then return end
            local guid = gear:GetIESID()
            if guid and guid ~= "None" and guid ~= "0" and guid ~= "" then return guid end
        end

        local function points()
            local pc = GetMyPCObject()
            local account = GetMyAccountObj()
            if not pc or not account then return end
            local rp, cap = shared_item_relic.get_rp(pc)
            -- The stock helper supplies zero if the account property is missing.
            if type(rp) == "number" and type(cap) == "number" and rp >= 0 and rp <= cap and cap > 0
                and rp % 1 == 0 and cap % 1 == 0 and tonumber(TryGetProp(account, "RP")) == rp then
                return rp, cap, pc
            end
        end

        local function reserved(id, rp)
            local nx = nexus()
            if not nx then return _G._NEXUS_ADDONS_ON_INIT ~= nil end
            local entry = nx.ip_entry
            if entry and (entry.indun_type ~= id or entry.step ~= "ui" or entry.wait_send) then return true end
            if rp >= 200 then return false end
            local setting = nx.settings and nx.settings.dungeon_rp_charger
            if setting and setting.use == 0 then return false end
            local frame = ui.GetFrame("_nexus_addons")
            -- The timer can outlive the Sanctuary map. Do not stop or replace it.
            return not frame or not setting or setting.use ~= 1 or frame:GetChild("dungeon_rp_charger_timer") ~= nil
        end

        local function entry(id)
            if not enabled("rp_charge") or state.rp_save_failed or state.read_only or state.unsaved
                or state.rp_pending or state.rp_native or state.rp_uncertain or not zone_ready()
                or state.bet or state.bet_start or state.bet_opening or state.reward_run
                or state.coins and state.coins.pending or not shops_allowed() or map_type() ~= "City"
                or not hooks[show] or _G[show] ~= hooks[show].callback or ui.CheckHoldedUI() ~= false then return end
            local f = ui.GetFrame("indunenter")
            if not f or f:IsVisible() ~= 1 or not id or id <= 0 or f:GetUserIValue("INDUN_TYPE") ~= id
                or f:GetUserValue("FRAME_MODE") ~= "BIG" or f:GetUserValue("AUTOMATCH_MODE") ~= "NO"
                or f:GetUserValue("WITHMATCH_MODE") ~= "NO" or f:GetUserValue("AUTOMATCH_FIND") ~= "NO"
                or tonumber(f:GetUserValue("ENABLE_REENTER")) ~= 0 or child(f, "reEnterBtn"):IsVisible() ~= 0 then return end
            local can_enter = false
            for _, name in ipairs({"enterBtn", "autoMatchBtn", "withBtn"}) do
                local button = child(f, name)
                if button and button:IsVisible() == 1 and button:IsEnable() == 1 then can_enter = true end
            end
            if not can_enter then return end
            for _, name in ipairs(busy) do
                local window = ui.GetFrame(name)
                if window and window:IsVisible() ~= 0 then return end
            end
            local rp, cap, pc = points()
            if not rp or rp == cap or reserved(id, rp) then return end
            for _, buff in ipairs(limits) do
                if IsBuffApplied(pc, buff) ~= "NO" then return end
            end
            local who, gear = owner(), relic()
            if not who or not gear or session.GetItemIDList():Count() ~= 0 then return end
            return {owner = who, gear = gear, id = id, rp = rp, cap = cap, need = math.ceil((cap - rp) / 10)}
        end

        local function materials(run)
            local names = shared_item_relic.get_rp_material_name_list()
            local values = shared_item_relic.get_rp_material_value_list()
            local inventory = ui.GetFrame("inventory")
            if not inventory then return end
            local valid = {}
            for i, name in ipairs(names) do valid[name] = values[i] end
            local remaining, parts = run.need, {}
            for _, name in ipairs({"misc_Ectonite_Care", "misc_Ectonite"}) do
                if valid[name] ~= 10 then return end
                local inv = session.GetInvItemByName(name)
                if inv and inv.isLockState == false and IS_TEMP_LOCK(inventory, inv) == false and inv.count > 0 then
                    local guid, obj = inv:GetIESID(), GetIES(inv:GetObject())
                    if not guid or guid == "" or guid == "None" or guid == "0" or not obj
                        or obj.ClassName ~= name or inv.count % 1 ~= 0 then return end
                    local take = math.min(remaining, inv.count)
                    parts[#parts + 1] = {guid = guid, name = name, count = inv.count, take = take}
                    remaining = remaining - take
                    if remaining == 0 then return parts end
                end
            end
            return false
        end

        local function own_list(list, parts)
            local expected = {}
            for _, part in ipairs(parts) do expected[part.guid] = true end
            for i = 0, list:Count() - 1 do
                local guid = list:PtrAt(i).ItemID
                if not expected[guid] then return false end
                expected[guid] = nil
            end
            return true
        end

        local function dispatch(parts)
        if coexist.blocked("rp_charge") then return false end
            session.ResetItemList()
            for _, part in ipairs(parts) do session.AddItemID(part.guid, part.take) end
            local list = session.GetItemIDList()
            if list:Count() ~= #parts or not own_list(list, parts) then return false end
        if coexist.blocked("rp_charge") then return false end
            return item.DialogTransaction("RELIC_CHARGE_RP", list)
        end

        local function send(run)
            local now = imcTime.GetAppTime()
            if now > run.expires then return end
            local current = entry(run.id)
            if not current or current.owner ~= run.owner or current.gear ~= run.gear
                or current.rp ~= run.rp or current.cap ~= run.cap then return end
            local parts = materials(run)
            if parts == false then return ui.SysMsg(string.format(tr("rp_short"), run.need)) end
            if not parts or session.GetItemIDList():Count() ~= 0 then return end
            for _, part in ipairs(parts) do
                local inv = session.GetInvItemByGuid(part.guid)
                if not inv or inv:GetIESID() ~= part.guid or inv.count ~= part.count or inv.isLockState ~= false
                    or GetIES(inv:GetObject()).ClassName ~= part.name or IS_TEMP_LOCK(ui.GetFrame("inventory"), inv) ~= false then return end
            end
            run.parts, run.deadline = parts, now + 8
            state.rp_pending = run
            -- Touch only an empty transaction list. Do not clear a replacement
            -- installed by another callback while the request was dispatched.
            local ok, result = pcall(dispatch, parts)
            local list = session.GetItemIDList()
            if list:Count() > 0 and own_list(list, parts) then session.ResetItemList() end
            if not ok or result == false then unknown() end
        end

        function MINI_ADDONS_RD_RP_CHECK()
            local run = state.rp_open
            state.rp_open = nil
            if run and not pcall(send, run) then unknown() end
            return 0
        end

        local function prepare(id)
            state.rp_open = nil
            local run = entry(tonumber(id))
            if not run then return end
            run.expires = imcTime.GetAppTime() + 0.25
            state.rp_open = run
            ui.GetFrame("mini_addons_rd"):RunUpdateScript(script, 0.01)
        end

        local function hidden()
            local f = ui.GetFrame("indunenter")
            return f and f:IsVisible() == 0
        end

        local function opened(before, ...)
            local ok, closed = pcall(hidden)
            local result = pack(before(...))
            if ok and closed and not pcall(prepare, ...) then state.rp_open = nil end
            return unpack(result, 1, result.n)
        end

        local function notice(msg)
            if msg == "RELIC_AUTO_CHARGE" then
                if config.GetRelicAutoCharge() == 0 then return end
                state.rp_open = nil
                if state.rp_pending then return unknown() end
                local rp, cap = points()
                if rp and rp < cap and relic() then state.rp_native = {rp = rp} end
            elseif msg == "MSG_SUCCESS_RELIC_CHARGE" then
                state.rp_open = nil
                local waiting = state.rp_pending or state.rp_native
                if waiting then waiting.ack = true end
            end
        end

        function MINI_ADDONS_RD_RP_EVENT(_, msg)
            if (enabled("rp_charge") or state.rp_native) and not pcall(notice, msg) then unknown() end
        end

        local function progress()
            local native, run = state.rp_native, state.rp_pending
            if native then
                if native.ack and (points() or 0) > native.rp then state.rp_native = nil
                else return "rp_other" end
            end
            if not run then return end
            if imcTime.GetAppTime() > run.deadline or owner() ~= run.owner or relic() ~= run.gear then
                unknown()
                return "rp_unknown"
            end
            local rp, cap = points()
            if not run.ack or rp ~= run.cap or cap ~= run.cap then return "rp_result" end
            for _, part in ipairs(run.parts) do
                local inv = session.GetInvItemByGuid(part.guid)
                if (inv and inv.count or 0) ~= part.count - part.take then return "rp_result" end
            end
            state.rp_pending = nil
            ui.SysMsg(string.format(tr("rp_done"), run.need))
        end

        local function release()
            unbind("rp_charge")
            if state.rp_open then ui.GetFrame(id):StopUpdateScript(script) end
            state.rp_open = nil
            if state.rp_pending then unknown() end
        end

        features.rp_charge = {stop = release, update = function()
            if state.rp_save_failed or state.read_only or state.unsaved then release() return "unsaved" end
            if state.rp_uncertain then release() return "rp_unknown" end
            if not zone_ready() then return "wait_ui" end
            if not bind("rp_charge", show, opened) then release() return "held" end
            return progress()
        end}
    end

    -- Keep the standard one-shot button and use its original handler for each
    -- authorized attempt. Only the integrated equipment tab owns these controls.
    do
        local key, exec = "status_upgrade", "GODDESS_MGR_UPG_EXEC"
        local watched = {exec, "GODDESS_EQUIP_MANAGER_CLOSE", "GODDESS_MGR_TAB_CHANGE",
            "GODDESS_MGR_UPG_CLEAR", "GODDESS_MGR_UPG_UPDATE"}
        local busy = {"common_equip_upgrade", "common_acc_upgrade", "common_skill_enchant", "itemcraft",
            "warehouse", "accountwarehouse", "exchange", "exchangeagreebox", "market", "market_sell",
            "shop", "godprotection", "silver_gacha", "reroll_item"}
        local goal, limit, serial = 20, 5, 0
        local function settling()
            return state.upgrade_until and imcTime.GetAppTime() < state.upgrade_until
        end

        local function cancel(reason)
            local run = state.upgrade
            -- A stopped request still owns its result. Do not let a fresh
            -- confirmation reuse the previous rank until the response settles.
            if run and run.phase == "waiting" then state.upgrade_until = run.deadline end
            if run and run.phase == "success" then state.upgrade_until = run.resume end
            state.upgrade = nil
            if run and reason then ui.SysMsg(tr(reason)) end
        end

        local function manual(before, ...)
            cancel()
            if before == hooks[exec].original then state.upgrade_until = imcTime.GetAppTime() + 10 end
            return before(...)
        end

        local function screen()
            local f = ui.GetFrame("goddess_equip_manager")
            if not f or f:IsVisible() ~= 1 then return end
            local main, tab = child(f, "main_tab"), child(f, "reforge_tab")
            local bg = child(f, "ref_upgrade_bg")
            if main and main:GetSelectItemIndex() == 0 and tab and tab:GetSelectItemIndex() == 1
                and bg and bg:IsVisible() == 1 then return f, bg end
        end

        local function selection(f)
            local slot = child(f, "ref_slot")
            local guid = slot and slot:GetUserValue("ITEM_GUID")
            local icon = slot and slot:GetIcon()
            if not icon or not guid or guid == "None" or guid == "" or guid == "0"
                or icon:GetInfo():GetIESID() ~= guid then return end
            local inv = session.GetInvItemByGuid(guid)
            local bag = ui.GetFrame("inventory")
            if not inv or inv:GetIESID() ~= guid or inv.isLockState ~= false
                or not bag or IS_TEMP_LOCK(bag, inv) ~= false then return end
            local obj = GetIES(inv:GetObject())
            if not obj or GODDESS_MGR_UPG_GET_MODE(obj) ~= "EQUIP" then return end
            local rank = tonumber(TryGetProp(obj, "UpgradeRank"))
            if not rank or rank < 0 or rank > 20 or rank % 1 ~= 0 then return end
            return obj, rank, guid
        end

        local function context(run)
            if not enabled(key) or state.duplicate or state.read_only or state.unsaved or state.upgrade_save_failed
                or not zone_ready() or state.bet or state.bet_start or state.bet_opening or state.reward_run
                or state.rp_pending or state.rp_native or state.coins and state.coins.pending then return end
            for _, name in ipairs(watched) do
                if not hooks[name] or _G[name] ~= hooks[name].callback then return end
            end
            local f, bg = screen()
            if not f then return end
            for _, name in ipairs(busy) do
                local other = ui.GetFrame(name)
                if other and other:IsVisible() ~= 0 then return end
            end
            local player, map = session.GetMySession(), session.GetMapName()
            local cid = player and tostring(player:GetCID())
            if not cid or not cid:match("^%d+$") or cid == "0" or not map or map == "" or map == "None"
                or tostring(session.loginInfo.GetAID()) ~= state.aid then return end
            local obj, rank, guid = selection(f)
            local class = obj and TryGetProp(obj, "ClassName")
            local btn = child(bg, "upg_do_btn")
            if not class or class == "None" or not btn or btn:IsVisible() ~= 1
                or btn:GetEventScript(ui.LBUTTONUP) ~= exec then return end
            if run and (run.frame ~= f or run.cid ~= cid or run.map ~= map
                or run.guid ~= guid or run.class ~= class) then return end
            return {frame=f, bg=bg, btn=btn, cid=cid, map=map, obj=obj, rank=rank, guid=guid, class=class}
        end

        -- Copy the quote, including account currencies. A shared price table
        -- can change in place. Never use the displayed text to infer a cost.
        local function quote(c, previous)
            if c.btn:IsEnable() ~= 1 or shared_upgrade_equip.is_valid_item(c.obj) ~= true then return end
            local cost = shared_upgrade_equip.get_cost(c.obj)
            if type(cost) ~= "table" or not next(cost) then return end
            local amounts, lines = {}, {}
            for name, n in pairs(cost) do
                if type(name) ~= "string" or type(n) ~= "number" or n <= 0 or n % 1 ~= 0
                    or n > 100000000 or previous and previous[name] ~= n then return end
                local coin = IS_ACCOUNT_COIN(name)
                local mat = GetClass("Item", coin and "dummy_" .. name or name)
                local text = mat and TryGetProp(mat, "Name")
                if not text or text == "None" then return end
                local have
                if coin == true then
                    have = tonumber(TryGetProp(GetMyAccountObj(), name))
                elseif coin == false then
                    have = tonumber((GET_INV_ITEM_COUNT_BY_PROPERTY({{Name="ClassName", Value=name}}, true)))
                end
                if not have or have < n then return end
                amounts[name] = n
                if not previous then
                    lines[#lines+1] = string.format("%s  %d / %d", dic.getTranslatedStr(text), n, n * limit)
                end
            end
            if previous then
                for name in pairs(previous) do if not amounts[name] then return end end
            else
                table.sort(lines)
            end
            return amounts, table.concat(lines, "{nl}")
        end

        local function available()
            local effect = ui.GetFrame("result_effect_ui")
            return ui.CheckHoldedUI() == false and ui.GetFirstMsgBox() == nil
                and (not effect or effect:IsVisible() == 0)
        end

        local function review()
            local c = context()
            if not c or c.rank >= goal or settling() or not available() then return end
            local amounts, lines = quote(c)
            local name = TryGetProp(c.obj, "Name")
            if not amounts or not name or name == "None" then return end
            local message = dic.getTranslatedStr(name) .. "{nl}" .. string.format(tr("upgrade_review"), c.rank, goal, limit)
                .. "{nl}" .. lines .. "{nl}" .. tr("upgrade_ask")
            serial = serial + 1
            state.upgrade = {frame=c.frame, cid=c.cid, map=c.map, class=c.class, guid=c.guid, rank=c.rank,
                goal=goal, limit=limit, amounts=amounts, attempts=0, phase="review", token=serial}
            local callback = "MINI_ADDONS_RD_UPGRADE_CONFIRM(" .. serial
            ui.MsgBox(message, callback .. ",1)", callback .. ",0)")
            return true
        end

        function MINI_ADDONS_RD_UPGRADE_CONFIRM(token, yes)
            local run = state.upgrade
            if not run or run.phase ~= "review" or token ~= run.token then return end
            if yes ~= 1 or not enabled(key) then return cancel() end
            -- Defer until the dialog has closed. Revalidate the quote on that tick.
            run.phase, run.deadline = "ready", imcTime.GetAppTime() + 3
        end

        function MINI_ADDONS_RD_UPGRADE_RESULT(_, msg, result, before)
            local run = state.upgrade
            if msg ~= "COMMON_EQUIP_UPGRADE_RESULT" then return end
            if not run then
                if settling() then state.upgrade_until = imcTime.GetAppTime() + 2 end
                return
            end
            if not enabled(key) or run.phase ~= "waiting" or result ~= "SUCCESS"
                or tonumber(before) ~= run.rank or imcTime.GetAppTime() >= run.deadline then
                return cancel("upgrade_failed")
            end
            -- The inventory update may arrive on either side of this message.
            run.phase, run.resume = "success", imcTime.GetAppTime() + 2
        end

        local function progress(run)
            local c = context(run)
            if not c or c.rank < run.rank then return cancel("upgrade_changed") end
            if run.phase == "review" then
                if c.rank ~= run.rank or not ui.GetFirstMsgBox() then cancel() end
                return
            end
            local now = imcTime.GetAppTime()
            if now >= run.deadline then return cancel("upgrade_failed") end
            if run.phase == "waiting" then return end
            if run.phase == "success" then
                if c.rank == run.rank then return end
                if c.rank >= run.goal or run.attempts >= run.limit then
                    cancel()
                    return ui.SysMsg(string.format(tr("upgrade_done"), c.rank, run.attempts))
                end
                run.rank, run.phase = c.rank, "ready"
            end
            if c.rank ~= run.rank or c.rank >= run.goal or run.attempts >= run.limit
                or ui.GetFirstMsgBox() then return cancel("upgrade_changed") end
            if run.resume and now < run.resume or not available() then return end
            if not quote(c, run.amounts) then return cancel("upgrade_changed") end
        if coexist.blocked(key) then return cancel() end
            run.attempts = run.attempts + 1
            run.phase, run.deadline = "waiting", now + 10
            hooks[exec].original(c.bg, c.btn)
        end

        local function draw(f, bg)
            local run = state.upgrade
            local obj, rank = selection(f)
            local native = child(bg, "upg_do_btn")
            local ready = obj and rank < goal and not settling() and shared_upgrade_equip.is_valid_item(obj) == true
                and native and native:IsEnable() == 1
            local width, height = px(554), px(30)
            local top = 523 - math.floor(height / 2)
            local box = fit(control(bg, "groupbox", "rd_upgrade", 12, top, width, height), 12, top, width, height)
            box:SetSkinName("None")
            box:EnableScrollBar(0)
            box:ShowWindow(1)
            local function action(name, x, w, caption, active)
                local b = button(box, name, x, 1, w, caption, "MINI_ADDONS_RD_UPGRADE", name, 28)
                b:SetEnable(active and 1 or 0)
            end
            local function stepper(x, name, value)
                fixed_label(box, name, x, 0, 104, 30, 14, tr("upgrade_" .. name), "center")
                action(name .. "_minus", x + 106, 30, "-", not run and value > 1)
                fixed_label(box, name .. "_value", x + 138, 0, 34, 30, 15, tostring(value), "center")
                action(name .. "_plus", x + 174, 30, "+", not run and value < 20)
            end
            stepper(0, "goal", goal)
            stepper(212, "limit", limit)
            local text = run and (tr("upgrade_stop") .. " " .. run.attempts .. "/" .. limit) or tr("upgrade_start")
            action("repeat_upgrade", 428, 126, text, run or ready)
        end

        function MINI_ADDONS_RD_UPGRADE(_, ctrl, arg)
            if not enabled(key) then return end
            local f, bg = screen()
            local box = bg and bg:GetChild("rd_upgrade")
            if not box or not ctrl or ctrl:GetName() ~= arg or not box:GetChild(arg)
                or ctrl:IsEnable() ~= 1 then return end
            if state.upgrade then
                if arg ~= "repeat_upgrade" then return end
                cancel()
            elseif arg == "repeat_upgrade" then
                local ok, opened = pcall(review)
                if not ok or not opened then cancel() ui.SysMsg(tr("upgrade_changed")) end
            elseif arg == "goal_minus" or arg == "goal_plus" then
                goal = math.max(1, math.min(20, goal + (arg == "goal_plus" and 1 or -1)))
            elseif arg == "limit_minus" or arg == "limit_plus" then
                limit = math.max(1, math.min(20, limit + (arg == "limit_plus" and 1 or -1)))
            end
            draw(f, bg)
        end

        local function release()
            cancel()
            unbind(key)
            goal, limit = 20, 5
            local bg = child(ui.GetFrame("goddess_equip_manager"), "ref_upgrade_bg")
            if bg and bg:GetChild("rd_upgrade") then bg:RemoveChild("rd_upgrade") end
        end

        features.status_upgrade = {stop = release, update = function()
            if state.read_only or state.unsaved or state.upgrade_save_failed then release() return "unsaved" end
            local f, bg = screen()
            if not f then release() return end
            for _, name in ipairs(watched) do
                if not bind(key, name, manual) then release() return "held" end
            end
            if state.upgrade then progress(state.upgrade) end
            draw(f, bg)
        end}
    end

    -- Presets only edit the standard form. Neither an attempt count nor a
    -- target GUID is part of a saved preset.
    do
        local key, window = "hair_enchant", id .. "_hair"
        local event = "MINI_ADDONS_RD_HAIR"
        local rows = 4

        -- Keep the account file flat. Each line has a name, a mode, a rank
        -- flag and three positional goals. An empty column preserves a gap.
        local function valid_name(name)
            return name:find("%S") and not name:find("[%c{}]") and #name <= 96
        end

        local function encode(p)
            local name = p.name:gsub("[%%|%[%]]", function(c) return string.format("%%%02X", string.byte(c)) end)
            local fields = {name, p.mode, p.rank and "1" or "0"}
            for i = 1, 3 do
                local g = p[i]
                fields[i+3] = g and g.name .. "=" .. g.min or ""
            end
            return table.concat(fields, "|")
        end

        local function presets()
            local items, seen = {}, {}
            for line in (prefs.hair_presets or ""):gmatch("[^\n]+") do
                local name, mode, rank, a, b, c = line:match("^([^|]+)|(%u+)|([01])|([^|]*)|([^|]*)|([^|]*)$")
                if not name or mode ~= "AND" and mode ~= "OR" then return end
                name = name:gsub("%%(%x%x)", function(hex) return string.char(tonumber(hex, 16)) end)
                if not valid_name(name) or seen[name] then return end
                local p = {name=name, mode=mode, rank=rank == "1"}
                for i, field in ipairs({a,b,c}) do
                    if field ~= "" then
                        local option, min = field:match("^([%w_]+)=(%d+)$")
                        if not option or not tonumber(min) or tonumber(min) < 1 then return end
                        p[i] = {name=option, min=tonumber(min)}
                    end
                end
                if not p.rank and not (p[1] or p[2] or p[3]) then return end
                seen[name], items[#items+1] = true, p
            end
            return items
        end

        local function context()
            if not enabled(key) or state.read_only or state.duplicate or tostring(session.loginInfo.GetAID()) ~= state.aid then return end
            local f, main = ui.GetFrame("hairenchant_option"), ui.GetFrame("high_hairenchant")
            if not f or f:IsVisible() ~= 1 or not main or main:IsVisible() ~= 1
                or not HIGH_HAIRENCHANT_IS_REPEATING or HIGH_HAIRENCHANT_IS_REPEATING() ~= false
                or main:GetUserIValue("EnchantPending") == 1 or main:GetUserIValue("ResetRepeatSettings") == 1
                or f:GetUserIValue("RepeatConfigReady") ~= 1 or f:GetUserIValue("RefreshingRepeatConfig") == 1 then return end
            local target, scroll = main:GetUserValue("itemIES"), main:GetUserValue("Enchant")
            local gear, paper = session.GetInvItemByGuid(target), session.GetInvItemByGuid(scroll)
            if not gear or not paper or not gear:GetObject() or not paper:GetObject() then return end
            local api = shared_enchant_special_option
            local grade = api.get_enchant_item_grade(GetIES(paper:GetObject()))
            local rank = api.get_item_rank(GetIES(gear:GetObject()))
            if not grade or grade == "None" or not rank or f:GetUserValue("RepeatConfigRank") ~= rank then return end
            return f, {target=target, scroll=scroll, grade=grade, rank=rank}
        end

        local function same(ctx, editor)
            return ctx and ctx.target == editor.target and ctx.scroll == editor.scroll
                and ctx.grade == editor.grade and ctx.rank == editor.rank
        end

        local function fields(f, i)
            return GET_CHILD(f, "goalOption" .. i, "ui::CDropList"), GET_CHILD(f, "goalMinimum" .. i, "ui::CEditControl")
        end

        -- Match the client's future-rank exception for ALLSKILL. The low
        -- value seeds the edit box; the native minimum threshold is 1.
        local function maximum(ctx, name, i)
            local function at(rank)
                local r = shared_enchant_special_option.get_value_range(name, ctx.grade, rank, i)
                local low, high = r and tonumber(r[1]), r and tonumber(r[2])
                if low and low > 0 and high and high >= low then return high end
            end
            local high = at(ctx.rank)
            if high or name ~= "ALLSKILL" then return high end
            local later = false
            for _, rank in ipairs({"D","C","B","A"}) do
                if later then
                    high = at(rank)
                    if high then return high end
                end
                if rank == ctx.rank then later = true end
            end
        end

        local function snapshot(f)
            local raw = {mode=GET_CHILD(f, "modeAny", "ui::CRadioButton"):IsChecked() == 1 and "OR" or "AND",
                rank=GET_CHILD(f, "rank_up", "ui::CCheckBox"):IsChecked() == 1,
                count=GET_CHILD(f, "repeatCnt", "ui::CEditControl"):GetText()}
            for i = 1, 3 do
                local list, edit = fields(f, i)
                raw[i] = {index=list:GetSelItemIndex(), value=tonumber(list:GetSelItemValue()),
                    text=edit:GetText(), visible=f:GetUserIValue("RepeatGoalVisible" .. i) == 1}
            end
            return raw
        end

        local function capture(f, ctx, name)
            local raw = snapshot(f)
            local p = {name=name, mode=raw.mode, rank=raw.rank}
            for i = 1, 3 do
                local row = raw[i]
                if row.index ~= 0 then
                    local cls = row.value and GetClassByType("enchant_special_option", row.value)
                    local min = tonumber(row.text)
                    local high = cls and maximum(ctx, cls.ClassName, i)
                    if not row.visible or not high or not cls.ClassName:match("^[%w_]+$")
                        or not min or min < 1 or min > high or min % 1 ~= 0 then return end
                    p[i] = {name=cls.ClassName, min=min}
                end
            end
            if p.rank or p[1] or p[2] or p[3] then return p end
        end

        -- The native list uses the unfiltered class index + 1 as its key.
        -- Resolve keys again for this client and verify the selected class IDs.
        local function resolve(ctx, p)
            local classes, n = GetClassList("enchant_special_option")
            local options = {}
            for j = 0, n - 1 do
                local cls = GetClassByIndexFromList(classes, j)
                if cls then options[cls.ClassName] = {key=j+1, id=cls.ClassID} end
            end
            local raw = {mode=p.mode, rank=p.rank, count=""}
            for i = 1, 3 do
                local g = p[i]
                if g then
                    local choice = options[g.name]
                    local high = choice and maximum(ctx, g.name, i)
                    if not high then return nil, string.format(tr("hair_option"), i) end
                    if g.min > high then return nil, string.format(tr("hair_value"), i) end
                    raw[i] = {key=choice.key, value=choice.id, text=tostring(g.min), visible=true}
                else
                    raw[i] = {index=0, text="", visible=i == 1 and not (p[2] or p[3])}
                end
            end
            return raw
        end

        local function set_lists(f, raw)
            f:SetUserValue("RefreshingRepeatConfig", 1)
            for i = 1, 3 do
                local list = fields(f, i)
                local row = raw[i]
                if row.key then list:SelectItemByKey(row.key) else list:SelectItem(row.index) end
                if row.index == 0 then
                    if list:GetSelItemIndex() ~= 0 then return i end
                elseif tonumber(list:GetSelItemValue()) ~= row.value then return i end
            end
            f:SetUserValue("RefreshingRepeatConfig", 0)
        end

        local function fill(f, raw)
            local count = GET_CHILD(f, "repeatCnt", "ui::CEditControl")
            count:SetText("")
            -- Let the client lay out its rows, including gaps and skill hints.
            for i = 1, 3 do
                if f:GetUserIValue("RepeatGoalVisible" .. i) == 0 then HAIRENCHANT_ADD_GOAL(f) end
            end
            for i = 1, 3 do
                local list, edit = fields(f, i)
                if raw[i].visible then
                    ENCHANT_DROPLIST_SELECT(f, list)
                    edit:SetText(raw[i].text)
                else
                    HAIRENCHANT_REMOVE_GOAL(f, nil, "", i)
                end
            end
            GET_CHILD(f, raw.mode == "OR" and "modeAny" or "modeAll", "ui::CRadioButton"):Select()
            GET_CHILD(f, "rank_up", "ui::CCheckBox"):SetCheck(raw.rank and 1 or 0)
            count:SetText(raw.count)
            HAIRENCHANT_OPTION_MODE_CHANGED(f)
        end

        local function apply(f, ctx, preset)
            local raw, reason = resolve(ctx, preset)
            if not raw then return reason end
            local old = snapshot(f)
            local ok, mismatch = pcall(set_lists, f, raw)
            local changed = ok and not mismatch
            if changed then
                ok = pcall(function()
                    fill(f, raw)
                    local actual = capture(f, ctx, preset.name)
                    assert(actual and encode(actual) == encode(preset))
                    assert(GET_CHILD(f, "repeatCnt", "ui::CEditControl"):GetText() == "")
                    assert(GET_CHILD(f, "repeatStart", "ui::CButton"):IsEnable() == 0)
                end)
                if ok then return tr("hair_applied") end
            end
            -- No edits or layout changes occur until all three lists match.
            local restored, missing = pcall(set_lists, f, old)
            f:SetUserValue("RefreshingRepeatConfig", 0)
            assert(restored and not missing)
            if changed then fill(f, old) end
            if type(mismatch) == "number" then return string.format(tr("hair_option"), mismatch) end
            return tr("hair_invalid")
        end

        local function close()
            state.hair = nil
            local panel = ui.GetFrame(window)
            if panel then panel:ShowWindow(0) end
        end

        local function summary(f, p)
            local parts = {}
            for i = 1, 3 do
                local g = p[i]
                if g then
                    local name = g.name == "ALLSKILL" and f:GetUserConfig("SKILL_GOAL") or ScpArgMsg(g.name)
                    parts[#parts+1] = (name or g.name) .. " ≥ " .. g.min
                end
            end
            local text = table.concat(parts, " " .. p.mode .. " ")
            if p.rank then text = text .. (#parts > 0 and "  /  " or "") .. tr("hair_rank") end
            return text
        end

        local function draw(f, editor, note)
            local panel = ui.GetFrame(window)
            if not panel then
                panel = assert(ui.CreateNewFrame("notice_on_pc", window, 0, 0, 0, 0))
                AUTO_CAST(panel)
                hide(panel, "icon")
                panel:EnableHittestFrame(1)
                panel:EnableMove(1)
            end
            local items = editor.items
            local pages = math.max(1, math.ceil(#items / rows))
            editor.page = math.min(editor.page, pages)
            panel:Resize(px(392), px(342))
            panel:SetLayerLevel(math.max(102, f:GetLayerLevel() + 1))
            if not editor.scale then
                local left = f:GetX() - panel:GetWidth() - 8
                if left < 0 then left = f:GetX() + f:GetWidth() + 8 end
                place(panel, left, f:GetY())
            else
                place(panel, panel:GetX(), panel:GetY())
            end
            panel_body(panel, 34)
            fixed_label(panel, "caption", 12, 3, 330, 28, 15, "{#9adffd}||{/}  RD Mini   " .. tr("hair_title"))
            button(panel, "close", 354, 3, 30, "{#ffe198}×", event, "close", 28):SetSkinName("None")
            fixed_label(panel, "name_label", 12, 41, 53, 27, 14, tr("hair_name"))
            mark(panel, "edge", px(68), px(41), px(211), px(27), "FF80989F")
            mark(panel, "field", px(68)+1, px(41)+1, px(211)-2, px(27)-2, "FF0D171B")
            local edit = rd_control(panel, "edit", "preset_name", 72, 42, 203, 25)
            edit:SetSkinName("None")
            edit:SetFontName("white_" .. px(14) .. "_ol")
            edit:SetTextAlign("left", "center")
            edit:SetMaxLen(24)
            if not editor.scale then edit:SetText("") end
            editor.scale, editor.language = prefs.ui_scale, language
            button(panel, "save", 286, 41, 94, tr("hair_save"), event, "save", 27)
            for i = 1, rows do
                local index = (editor.page - 1) * rows + i
                local p, y = items[index], 76 + (i-1) * 50
                local row = rd_control(panel, "groupbox", "row" .. i, 10, y, 372, 48)
                row:SetSkinName("None")
                row:EnableScrollBar(0)
                row:ShowWindow(p and 1 or 0)
                if p then
                    local pending = editor.pending and editor.pending.index == index and editor.pending.op
                    local title = pending and ("{#ffcf83}" .. tr("hair_" .. pending) .. "  " .. p.name .. " ?") or p.name
                    local text = summary(f, p)
                    local function line(name, top, width, size, value)
                        local c = fixed_label(row, name, 4, top, width, 21, size, value)
                        c:EnableTextOmitByWidth(1)
                        c:EnableHitTest(1)
                        c:SetTextTooltip(font(14) .. p.name .. "{nl}" .. text)
                    end
                    line("name", 2, pending and 195 or 157, 14, title)
                    line("conditions", 26, 363, 13, "{#c6dfeb}" .. text)
                    local function op(name, x, w, visible)
                        local b = button(row, name, x, 1, w, tr(name == "cancel" and "cancel" or "hair_" .. name),
                            event, name .. index, 24)
                        b:ShowWindow(visible and 1 or 0)
                    end
                    op("apply", 164, 56, not pending)
                    op("overwrite", 224, 82, not pending)
                    op("delete", 310, 60, not pending)
                    op("confirm", 201, 74, pending)
                    op("cancel", 279, 91, pending)
                end
            end
            fixed_label(panel, "info", 10, 279, 372, 23, 13,
                note or tr(#items == 0 and "hair_empty" or "hair_count"), "center")
            button(panel, "prev", 12, 307, 64, "‹", event, "prev", 26):SetEnable(editor.page > 1 and 1 or 0)
            fixed_label(panel, "page", 80, 307, 232, 26, 14, editor.page .. " / " .. pages, "center")
            button(panel, "next", 316, 307, 64, "›", event, "next", 26):SetEnable(editor.page < pages and 1 or 0)
            panel:ShowWindow(1)
        end

        local function change(f, ctx, editor, arg)
            local pending, items = editor.pending, editor.items
            editor.pending = nil
            if arg == "prev" or arg == "next" then
                editor.page = math.max(1, editor.page + (arg == "prev" and -1 or 1))
                return
            end
            local op, num = arg:match("^(%a+)(%d+)$")
            local index = tonumber(num)
            local p = items[index]
            if op and (not p or math.ceil(index / rows) ~= editor.page) then return end
            local edit = GET_CHILD(ui.GetFrame(window), "preset_name", "ui::CEditControl")
            local fresh
            if op == "apply" then
                return apply(f, ctx, p)
            elseif op == "overwrite" or op == "delete" then
                editor.pending = {op=op, index=index}
                return
            elseif arg == "save" then
                local name = edit:GetText():match("^%s*(.-)%s*$")
                if not valid_name(name) then return tr("hair_bad_name") end
                for _, old in ipairs(items) do if name == old.name then return tr("hair_bad_name") end end
                fresh = capture(f, ctx, name)
                if not fresh then return tr("hair_invalid") end
                index = #items + 1
            elseif op == "confirm" and pending and pending.index == index then
                if pending.op == "overwrite" then
                    fresh = capture(f, ctx, p.name)
                    if not fresh then return tr("hair_invalid") end
                end
            else
                return
            end
            local saved, lines = {}, {}
            for i, item in ipairs(items) do saved[i] = item end
            if fresh then saved[index] = fresh else table.remove(saved, index) end
            for i, item in ipairs(saved) do lines[i] = encode(item) end
            if not commit_changes({{key="hair_presets", after=table.concat(lines, "\n")}}) then return tr("retry") end
            editor.items = saved
            if arg == "save" then edit:SetText("") editor.page = math.ceil(index / rows) end
            return tr(fresh and "hair_saved" or "hair_deleted")
        end

        local function operate(arg)
            local f, ctx = context()
            local editor = state.hair
            if not f or arg == "close" then return close() end
            if arg == "open" then
                if editor then return close() end
                ctx.items, ctx.page = presets(), 1
                if not ctx.items then return ui.SysMsg(tr("invalid")) end
                state.hair = ctx
                return draw(f, ctx)
            end
            if not editor or not same(ctx, editor) or ui.GetFrame(window):IsVisible() ~= 1 then return close() end
            local note = change(f, ctx, editor, arg)
            draw(f, editor, note)
        end

        function MINI_ADDONS_RD_HAIR(_, _, arg)
            local ok, err = pcall(operate, arg)
            if not ok then
                close()
                ui.SysMsg(tr("hair_invalid"))
                print("[RD Mini Addons] Could not edit hair presets: " .. tostring(err))
            end
        end

        local function reopened(before, ...)
            close()
            return before(...)
        end

        local function release()
            close()
            unbind(key)
            local f = ui.GetFrame("hairenchant_option")
            if f and f:GetChild("rd_hair") then f:RemoveChild("rd_hair") end
        end

        features.hair_enchant = {stop=release, update=function()
            local f, ctx = context()
            if not f then release() return end
            if not bind(key, "HAIRENCHANT_OPTION_OPEN_FRAME", reopened) then release() return "held" end
            local back = f:GetChild("repeatBack")
            local h, w = px(26), px(126)
            if not back or back:GetX() < 30 + w then release() return "wait_ui" end
            local top = back:GetY() + math.floor((back:GetHeight() - h) / 2)
            local b = f:GetChild("rd_hair")
            if not b or b:GetWidth() ~= w or state.hair_language ~= language then
                b = button(f, "rd_hair", 0, 0, 126, tr("hair_title"), event, "open", 26)
                state.hair_language = language
            end
            fit(b, 24, top, w, h)
            local editor = state.hair
            if editor then
                if not same(ctx, editor) or ui.GetFrame(window):IsVisible() ~= 1 then close()
                elseif editor.scale ~= prefs.ui_scale or editor.language ~= language then draw(f, editor) end
            end
        end}
    end

    -- Show the cap beside each existing option. Keep native selection,
    -- help buttons and the candidate window's own open/close behavior.
    local function remove_cap(row)
        if not row then return end
        local cap = row:GetChild("rd_cap")
        if not cap then return end
        local text = row:GetChild("property_name")
        if text and text:GetWidth() == cap:GetUserIValue("RD_LIMIT") then
            text:Resize(cap:GetUserIValue("RD_WIDTH"), text:GetHeight())
        end
        row:RemoveChild("rd_cap")
    end

    local function clear_caps(box)
        if box then
            for i = 0, box:GetChildCount() - 1 do remove_cap(box:GetChildByIndex(i)) end
        end
    end

    local function close_options()
        local pane = ui.GetFrame("reroll_item_option")
        if state.own_options and pane and pane:IsVisible() == 1 then ui.CloseFrame("reroll_item_option") end
        state.own_options, state.roll_key = nil, nil
    end

    local function stop_roll()
        clear_caps(child(ui.GetFrame("reroll_item"), "currentGbox_inner"))
        close_options()
    end

    local function show_cap(row, obj, range, name, value)
        local text = row:GetChild("property_name")
        value = tonumber(value)
        if not text or not name or name == "None" or not value or not range then return remove_cap(row) end
        local ok, low, high = pcall(range, obj, name)
        if not ok or not tonumber(high) or not tonumber(low) or tonumber(high) < tonumber(low) then
            return remove_cap(row)
        end
        local width = math.min(109, math.floor(row:GetWidth() / 3))
        local limit = row:GetWidth() - width - 38
        local cap = row:GetChild("rd_cap")
        if not cap and text:GetWidth() > limit then
            cap = control(row, "richtext", "rd_cap", limit + 3, 10, width, 20)
            if text:GetEventScript(ui.LBUTTONUP) == "REROLL_ITEM_OPTION_LBTN_CLICK" then
                cap:SetEventScript(ui.LBUTTONUP, "REROLL_ITEM_OPTION_LBTN_CLICK")
                cap:SetEventScriptArgNumber(ui.LBUTTONUP, text:GetEventScriptArgNumber(ui.LBUTTONUP))
            else
                cap:EnableHitTest(0)
            end
            cap:SetUserValue("RD_WIDTH", text:GetWidth())
            cap:SetUserValue("RD_LIMIT", limit)
            text:Resize(limit, text:GetHeight())
        end
        if cap then
            local tone = value >= tonumber(high) and "{#99edb4}" or "{#ffe198}"
            local caption = "{ol}{s14}" .. tone .. tr("limits") .. " " .. GET_COMMAED_STRING(high)
            if cap:GetText() ~= caption then cap:SetText(caption) end
        end
    end

    local function roll()
        local f = ui.GetFrame("reroll_item")
        local box = f and f:IsVisible() == 1 and child(f, "currentGbox_inner")
        local slot = box and child(f, "slot")
        local item = slot and GET_SLOT_ITEM(slot)
        local obj = item and GetIES(item:GetObject())
        if not obj then
            if state.roll_key then stop_roll() end
            return "wait_roll"
        end
        local group = TryGetProp(obj, "GroupName", "None")
        local range
        if group == "Icor" and shared_item_goddess_icor then range = shared_item_goddess_icor.get_option_value_range_icor
        elseif group == "BELT" and shared_item_belt then range = shared_item_belt.get_option_value_range_equip
        elseif group == "SHOULDER" and shared_item_shoulder then range = shared_item_shoulder.get_option_value_range_equip end
        if not range then stop_roll() return "wait_ui" end
        local fixed = tonumber(TryGetProp(obj, "RerollIndex", 0)) or 0
        local result = TryGetProp(obj, "RerollStr", "None")
        local index = tonumber(f:GetUserValue("CURRENT_INDEX"))
        local key = table.concat({item:GetIESID(), fixed, index or 0, result}, ":")
        local candidates = {}
        if result ~= "None" then
            for entry in result:gmatch("[^;]+") do
                local name, value = entry:match("^([^/]+)/([^/]+)")
                candidates[#candidates + 1] = {name, value}
            end
        end
        for i = 1, math.max(MAX_RANDOM_OPTION_COUNT, 1 + #candidates) do
            local row = box:GetChild("PROPERTY_CSET_" .. i)
            if row then
                local n = fixed > 0 and fixed or i
                local name = TryGetProp(obj, "RandomOption_" .. n, "None")
                local value = TryGetProp(obj, "RandomOptionValue_" .. n, 0)
                if i > 1 and result ~= "None" then
                    local candidate = candidates[i - 1] or {}
                    name, value = candidate[1], candidate[2]
                end
                show_cap(row, obj, range, name, value)
            end
        end
        local pane = ui.GetFrame("reroll_item_option")
        if state.own_options and (not pane or pane:IsVisible() == 0) then state.own_options = nil end
        if not index or index < 1 or result ~= "None" then
            close_options()
        elseif state.roll_key ~= key and (not pane or pane:IsVisible() == 0) then
            ui.OpenFrame("reroll_item_option")
            state.own_options = true
        end
        state.roll_key = key
    end
    features.reroll_option = {update = roll, stop = stop_roll}

    -- CRAFT_RECIPE_FOCUS resets the client's working list and builds
    -- material controls synchronously. Never fill a stale or collapsed row.
    local function fill_recipe(page, row)
        local f = page:GetTopParentFrame()
        if f:GetName() ~= "itemcraft" or f:IsVisible() ~= 1 or f:GetUserValue("IDSPACE") ~= "Recipe"
            or f:GetUserValue("ITEM_CRAFT_NOW_FOCUSED_CSET_NAME") ~= row:GetName()
            or row:GetUserIValue("DETAILMODE") ~= 1 or page:GetUserIValue("minimized") ~= 0 then return end
        local up = GET_CHILD(row, "upDown", "ui::CNumUpDown")
        local recipe = GetClass("Recipe", row:GetName())
        if not up or not recipe or up:GetNumber() ~= 1 or session.GetItemIDList():Count() ~= 0 then return end
        if GET_MATERIAL_VALIDATION_SCRIPT(recipe) ~= "IS_VALID_RECIPE_MATERIAL_BY_NAME" then return end
        local valid = IS_VALID_RECIPE_MATERIAL_BY_NAME
        if type(valid) ~= "function" then return end
        local pending, used, maximum = {}, {}, nil
        for i = 1, 5 do
            if TryGetProp(recipe, "Item_" .. i .. "_1", "None") ~= "None" then
                local need, count, cls, entry, _, choices = GET_RECIPE_MATERIAL_INFO(recipe, i, GetMyPCObject())
                local set = row:GetChild("EACHMATERIALITEM_" .. i)
                need, count = tonumber(need), tonumber(count)
                -- Individual equipment and alternate ingredients need a human choice.
                if choices or not entry or not cls or not set or not need or need <= 0 or not count
                    or entry.isLockState ~= false or entry.type ~= cls.ClassID or used[entry.type]
                    or set:GetUserValue("MATERIAL_IS_SELECTED") ~= "nonselected"
                    or set:GetUserValue("ClassName") ~= cls.ClassName then return end
                local slot = GET_CHILD(set, "slot", "ui::CSlot")
                local obj = GetIES(entry:GetObject())
                local inventory = ui.GetFrame("inventory")
                if not slot or not slot:GetIcon() or not obj or not inventory or IS_TEMP_LOCK(inventory, entry)
                    or IS_EQUIP(obj) or not valid(cls.ClassName, obj)
                    or slot:GetEventScriptArgNumber(ui.DROP) ~= cls.ClassID
                    or tonumber(slot:GetEventScriptArgString(ui.DROP)) ~= need then return end
                local available = math.floor(math.min(entry.count, count) / need)
                if available < 1 then return end
                maximum = math.min(maximum or available, available)
                used[entry.type] = true
                pending[#pending + 1] = {set = set, slot = slot, entry = entry, need = need}
            end
        end
        if not maximum then return end
        for _, mat in ipairs(pending) do
            local guid = mat.entry:GetIESID()
            local icon = mat.slot:GetIcon()
            session.AddItemID(guid, mat.need)
            mat.set:SetUserValue(mat.set:GetName(), guid)
            SET_ITEM_TOOLTIP_BY_OBJ(icon, mat.entry)
            mat.slot:SetEventScript(ui.RBUTTONUP, "CRAFT_ITEM_CANCEL")
            mat.slot:SetEventScriptArgString(ui.RBUTTONUP, guid)
            icon:SetColorTone("FFFFFFFF")
            ITEMCRAFT_SET_MATERIAL_REGISTERED(mat.set, true)
            hide(mat.set, "btn")
        end
        up:SetNumberValue(maximum)
        ITMCRAFT_BUTTON_UP(up)
        INVENTORY_UPDATE_ICONS(ui.GetFrame("inventory"))
    end

    local function recipe_focus(before, page, row, ...)
        local result = pack(before(page, row, ...))
        if not enabled("auto_craft") then return unpack(result, 1, result.n) end
        local ok, err = pcall(fill_recipe, page, row)
        if not ok then
            status.auto_craft, state.redraw = "failed", true
            print("[RD Mini Addons] Could not fill recipe: " .. tostring(err))
        end
        return unpack(result, 1, result.n)
    end
    features.auto_craft = {
        update = function()
            if not bind("auto_craft", "CRAFT_RECIPE_FOCUS", recipe_focus) then return "wait_ui" end
        end,
        stop = function() unbind("auto_craft") end
    }

    -- Preserve the native drag lifecycle and saved popup positions. Convert
    -- the viewport and pointer to the same UI units on wide displays.
    local function bounds(frame)
        local sx, sy = ui.GetRatioWidth(), ui.GetRatioHeight()
        if sx <= 0 or sy <= 0 then return end
        local w, h = ui.GetSceneWidth(), ui.GetSceneHeight()
        if w <= 0 or h <= 0 then return end
        local width, height = math.floor(w / sx), math.floor(h / sy)
        return math.max(0, width - frame:GetWidth()), math.max(0, height - frame:GetHeight()), sx, sy
    end

    local function drag(before, frame, ...)
        if not frame:GetName():match("^chatpopup_%d+$") or mouse.IsLBtnPressed() == 0 then
            return before(frame, ...)
        end
        local w, h, sx, sy = bounds(frame)
        if not w then return before(frame, ...) end
        local x, y = GET_MOUSE_POS()
        x = frame:GetUserIValue("BEFORE_W") + x / sx - frame:GetUserIValue("MOUSE_X")
        y = frame:GetUserIValue("BEFORE_H") + y / sy - frame:GetUserIValue("MOUSE_Y")
        frame:SetOffset(clamp(x, w), clamp(y, h))
        return 1
    end
    features.chat_frame = {
        update = function()
            if not (ui.GetSceneWidth and ui.GetSceneHeight and ui.GetRatioWidth and ui.GetRatioHeight
                and GET_MOUSE_POS and mouse and mouse.IsLBtnPressed) then return "wait_ui" end
            if not bind("chat_frame", "_PROCESS_MOVE_MAIN_POPUPCHAT_FRAME", drag) then return "held" end
            if mouse.IsLBtnPressed() == 1 then return end
            for name in pairs(g_chatmainpopoupframename or {}) do
                local f = name:match("^chatpopup_%d+$") and ui.GetFrame(name)
                if f and f:IsVisible() == 1 then
                    local w, h = bounds(f)
                    if w and (f:GetX() < 0 or f:GetX() > w or f:GetY() < 0 or f:GetY() > h) then
                        f:SetOffset(clamp(f:GetX(), w), clamp(f:GetY(), h))
                    end
                end
            end
        end,
        stop = function() unbind("chat_frame") end
    }

    local links = {{"chat_map", "button_pos_img"}, {"chat_pt", "btn_partyshare"}, {"chat_bag", "sysmenu_inv"}}

    local function chat_edit()
        local f = ui.GetFrame("chat")
        if f and f:IsVisible() == 1 then return GET_CHILD(f, "mainchat", "ui::CEditControl") end
    end

    function MINI_ADDONS_RD_LINK(_, _, arg)
        if not enabled("chat_new_btn") or not chat_edit() then return end
        if arg == "chat_bag" then
            ui.ToggleFrame("inventory")
        elseif arg == "chat_pt" then
            local team = session.party.GetPartyInfo()
            if not team then return ui.SysMsg(ClMsg("NotBelongsToParty")) end
            local obj = GetIES(team:GetObject())
            -- LINK_PARTY_INVITE also changes the party policy when disabled.
            if not obj or obj.AllowLinkJoin ~= 1 then return ui.SysMsg(tr("chat_join")) end
            LINK_PARTY_INVITE()
        elseif arg == "chat_map" then
            -- The map picture may not have been opened on this map yet.
            if world and world.GetActorPos and session.GetMyHandle then
                local pos = world.GetActorPos(session.GetMyHandle())
                if pos and pos.x and pos.z then return LINK_MAP_POS(session.GetMapName(), pos.x, pos.z) end
            end
            local f = ui.GetFrame("map")
            local map, me = child(f, "map"), child(f, "my")
            if not me or not map or map:GetWidth() <= 0 or map:GetHeight() <= 0 then return end
            local x, y = GET_C_XY(me)
            local name = session.GetMapName()
            local prop = geMapTable.GetMapProp(name)
            if not prop then return end
            local point = prop:MinimapPosToWorldPos(x + me:GetWidth() / 2 - map:GetX(),
                y + me:GetHeight() / 2 - map:GetY(), map:GetWidth(), map:GetHeight())
            if point then LINK_MAP_POS(name, point.x, point.y) end
        end
    end

    local function link_target(frame, slot)
        local edit = chat_edit()
        if not edit or not slot or not LINK_ITEM_TEXT or not INV_FIXED_IS_FIXED_SLOT
            or not INV_FIXED_IS_FIXED_SLOT(slot) or frame:GetTopParentFrame():GetName() ~= "inventory"
            or keyboard.IsKeyPressed("LCTRL") == 1 or keyboard.IsKeyPressed("RCTRL") == 1 then return end
        local bag = ui.GetFrame("inventory")
        if not bag or bag:IsVisible() == 0 or category_view(bag)
            or bag:GetUserValue("SLOT_APPLY_FUNC") ~= "None"
            or bag:GetUserValue("CUSTOM_RBTN_SCP") ~= "None" then return end
        local icon = slot:GetIcon()
        local info = icon and icon:GetInfo()
        if info then return info:GetIESID(), edit:GetText(), edit:GetLinkCount() end
    end

    local function pop_item(before, f, slot, ...)
        local ok, guid, text, count = pcall(link_target, f, slot)
        local result = pack(before(f, slot, ...))
        if ok and guid then
            local valid, now, after, links_now = pcall(link_target, f, slot)
            if valid and now == guid and text == after and count == links_now then
                local item = session.GetInvItemByGuid(guid)
                if item then pcall(LINK_ITEM_TEXT, item) end
            end
        end
        return unpack(result, 1, result.n)
    end

    -- Resizing the 36-high chat frame enforces its XML minimum height
    -- of 150. Keep the frame intact and fit only the edit control.
    local function restore_input(f)
        local saved = state.chat_fit
        state.chat_fit = nil
        local edit = f and f:GetChild("mainchat")
        if saved and edit and edit:GetWidth() == saved.applied and edit:GetX() == saved.x then
            edit:Resize(saved.original, edit:GetHeight())
        end
    end

    local function clear_links(f)
        restore_input(f)
        if not f then return end
        for _, link in ipairs(links) do
            local name = "rd_" .. link[1]
            if f:GetChild(name) then f:RemoveChild(name) end
        end
    end

    local function stop_links()
        unbind("chat_new_btn")
        if not enabled("group_chat") then unbind("chat_layout") end
        clear_links(ui.GetFrame("chat"))
    end

    local function fit_links(f, edit, emoji)
        local step = 35
        local first = emoji:GetX() - #links * step
        local x, width = edit:GetX(), edit:GetWidth()
        local limit = first - 4 - x
        local saved = state.chat_fit
        if saved and saved.applied == width and saved.x == x then
            width = saved.original
        else
            state.chat_fit = nil
        end
        -- Leave at least four full-width characters for a long recipient.
        local title = f:GetChild("edit_to_bg")
        if math.min(width, limit) < 80 or (title and title:IsVisible() == 1
            and title:GetX() + title:GetWidth() > first - 4) then
            clear_links(f)
            return "wait_chat_space"
        end
        local target = math.min(width, limit)
        if edit:GetWidth() ~= target then edit:Resize(target, edit:GetHeight()) end
        if edit:GetWidth() ~= width then
            state.chat_fit = {original = width, applied = edit:GetWidth(), x = x}
        else
            state.chat_fit = nil
        end
        if edit:GetWidth() > limit then clear_links(f) return "wait_chat_space" end
        local y = emoji:GetY() + math.floor((emoji:GetHeight() - 34) / 2)
        for i, link in ipairs(links) do
            local name = "rd_" .. link[1]
            local left = first + step * (i - 1)
            local b = f:GetChild(name)
            local update_hint = not b or state.link_language ~= language
            if not b then
                b = control(f, "button", name, left, y, 34, 34)
                b:SetSkinName("None")
                b:SetText("{img " .. link[2] .. " 31 31}")
                b:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_LINK")
                b:SetEventScriptArgString(ui.LBUTTONUP, link[1])
            end
            if update_hint then b:SetTextTooltip(font(14) .. tr(link[1])) end
            fit(b, left, y, 34, 34)
        end
        state.link_language = language
    end

    -- Both stock callbacks can replace the input width. Refit immediately
    -- after the native layout, without rewriting the draft or the recipient.
    local function after_chat_layout(before, ...)
        local result = pack(before(...))
        state.group_menu = nil
        if refresh({"chat_new_btn", "group_chat"}) then state.redraw = true end
        return unpack(result, 1, result.n)
    end

    local function show_links()
        local f = ui.GetFrame("chat")
        local emoji = f and f:GetChild("button_emo")
        local edit = f and f:GetChild("mainchat")
        if not emoji or not edit or not LINK_MAP_POS or not LINK_PARTY_INVITE then
            stop_links()
            return "wait_ui"
        end
        if f:GetChild("party_btn") or not bind("chat_new_btn", "INVENTORY_OP_POP", pop_item)
            or not bind("chat_new_btn", "CHAT_OPEN_INIT", after_chat_layout)
            or not bind("chat_layout", "CHAT_SET_TO_TITLENAME", after_chat_layout) then
            stop_links()
            return "held"
        end
        return fit_links(f, edit, emoji)
    end
    features.chat_new_btn = {update = show_links, stop = stop_links}

    -- Keep room IDs as strings. Only locally generated integers go into menu scripts.
    do
        local open = "MINI_ADDONS_RD_GROUP_MENU"
        local serial = 0
        local function room_name(key)
            if type(key) ~= "string" or key == "" or key == "None" then return end
            local room = session.chat.GetByStringID(key)
            if not room or room:GetRoomType() ~= 3 then return end
            local text = session.chat.GetRoomConfigTitle(key)
            if type(text) == "string" and text:find("%S") and text ~= "None" then return text end
        end

        local function recipient()
            local f = ui.GetFrame("chat")
            local box = f and f:GetChild("edit_to_bg")
            local title = box and box:GetChild("title_to")
            if not title or f:IsVisible() ~= 1 or box:IsVisible() ~= 1 or ui.GetChatType() ~= CT_GROUP then
                return title
            end
            local key = ui.GetGroupChatTargetID()
            local name = room_name(key)
            if name and title:GetText() == name then return title, key, name end
            return title
        end

        local function detach()
            state.group_menu = nil
            if state.group_old == nil then return end
            local title = child(ui.GetFrame("chat"), "title_to")
            if title and title:GetEventScript(ui.LBUTTONUP) == open then
                title:SetEventScript(ui.LBUTTONUP, state.group_old or "")
            end
            state.group_old = nil
        end

        local function stop_groups()
            if not enabled("chat_new_btn") then unbind("chat_layout") end
            detach()
        end

        local function group_target()
            if not (CT_GROUP and ui.GetChatType and ui.GetGroupChatTargetID and ui.SetGroupChatTargetID
                and ui.CreateContextMenu and ui.AddContextMenuItem and ui.OpenContextMenu
                and session.chat and session.chat.GetByStringID and session.chat.GetRoomConfigTitle) then
                stop_groups()
                return "wait_ui"
            end
            if not bind("chat_layout", "CHAT_SET_TO_TITLENAME", after_chat_layout) then
                stop_groups()
                return "held"
            end
            local title, key = recipient()
            if not key then return detach() end
            if state.group_menu and state.group_menu.from ~= key then state.group_menu = nil end
            local old = title:GetEventScript(ui.LBUTTONUP)
            if old == open then return end
            if old and old ~= "None" and old ~= "" then state.group_menu = nil return "held" end
            state.group_old = old or ""
            title:SetEventScript(ui.LBUTTONUP, open)
        end
        features.group_chat = {update = group_target, stop = stop_groups}

        local function group_list()
            return child(ui.GetFrame("chat_grouplist"), "chatlist_group")
        end

        function MINI_ADDONS_RD_GROUP_MENU()
            if not enabled("group_chat") then return end
            state.group_menu = nil
            local title, from, current = recipient()
            local list = group_list()
            if not from or title:GetEventScript(ui.LBUTTONUP) ~= open or not list then return end
            local rooms, counts = {}, {[current] = 1}
            for i = 0, list:GetChildCount() - 1 do
                local key = list:GetChildByIndex(i):GetName():match("^btn_(.+)$")
                local name = key ~= from and room_name(key)
                if name then
                    rooms[#rooms + 1] = {key = key, name = name}
                    counts[name] = (counts[name] or 0) + 1
                end
            end
            if #rooms == 0 then return end
            local menu = ui.CreateContextMenu("mini_rd_groups", font(14) .. tr("group_chat"), 0, 0, 0, 0)
            if not menu then return end
            serial = serial + 1
            state.group_menu = {from = from, current = current, rooms = rooms}
            for i, room in ipairs(rooms) do
                local text = room.name:gsub("[{}%c]", " ")
                if counts[room.name] > 1 then text = text .. "  [" .. room.key:gsub("[{}%c]", "") .. "]" end
                ui.AddContextMenuItem(menu, text, string.format("MINI_ADDONS_RD_GROUP_SELECT(%d,%d)", serial, i))
            end
            ui.OpenContextMenu(menu)
        end

        function MINI_ADDONS_RD_GROUP_SELECT(seq, index)
            local menu = state.group_menu
            if not enabled("group_chat") or not menu or seq ~= serial then return end
            state.group_menu = nil
            local title, from, current = recipient()
            local room, list = menu.rooms[index], group_list()
            if from ~= menu.from or current ~= menu.current or title:GetEventScript(ui.LBUTTONUP) ~= open
                or not room or not list or not list:GetChild("btn_" .. room.key)
                or room_name(room.key) ~= room.name then return end
            local function select_room(key)
                ui.SetGroupChatTargetID(key)
                if ui.GetGroupChatTargetID() ~= key then return end
                CHAT_SET_TO_TITLENAME(CT_GROUP, key)
                local _, actual = recipient()
                return actual == key
            end
            local ok, selected = pcall(select_room, room.key)
            if not ok or not selected then pcall(select_room, from) end
        end
    end

    -- Channel numbers are one-based on screen. The list index and the
    -- zero-based channel ID can differ, especially on private channels.
    do
        local window = id .. "_channels"
        local columns, pitch, side = 5, 42, 40
        local width = 12 + (columns - 1) * pitch + side
        local function hide_channels()
            local f = ui.GetFrame(window)
            if f and f:IsVisible() == 1 then f:ShowWindow(0) end
            state.channels, state.channel_layout = nil, nil
        end

        local function allowed()
            local map = session.GetMapName()
            if not map or map == "guild_agit_1" or map == "guild_agit_extension"
                or session.colonywar.GetIsColonyWarMap() == true then return false end
            local place = GetClass("Housing_Place", map)
            if place and TryGetProp(place, "Type") == "Personal" then return false end
            local pc = GetMyPCObject()
            return pc and IS_ARCHEOLOGY_DUNGEON_BUFF_APPLIED(pc) == 0
                and IS_BOUNTY_BATTLE_BUFF_APPLIED(pc) == 0 and IS_JUMP_MAP_BUFF_APPLIED(pc) == 0
        end

        local function place_slot(f, i, entry, active)
            local x, y = 6 + (i % columns) * pitch, 25 + math.floor(i / columns) * pitch
            local b = rd_control(f, "button", "ch_" .. i, x, y, side, side, prefs.channel_scale)
            b:SetSkinName(active and "test_pvp_btn" or "test_gray_button")
            b:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_CHANNEL")
            b:SetEventScriptArgString(ui.LBUTTONUP, entry.token)
            b:ShowWindow(1)
            if active then
                local left, top, size = b:GetX(), b:GetY(), b:GetWidth()
                mark(f, "gold_top", left, top, size, 2, "FFFFDA80")
                mark(f, "gold_bottom", left, top + size - 2, size, 2, "FFFFDA80")
                mark(f, "gold_left", left, top, 2, size, "FFFFDA80")
                mark(f, "gold_right", left + size - 2, top, 2, size, "FFFFDA80")
            end
            return b
        end

        local function show_population(b, z, active)
            local suffix
            if GET_PRIVATE_CHANNEL_ACTIVE_STATE() == true then
                suffix = GET_SUFFIX_PRIVATE_CHANNEL(z.mapID, z.channel + 1)
            end
            local desc, gauge = GET_CHANNEL_STRING(z, true, suffix)
            local color = desc:match("{#%x+}") or "{#FFFFFF}"
            local top = active and "{#ffe198}" or "{#dce4ea}"
            local count = z.pcCount < 0 and "–" or tostring(z.pcCount)
            local scale = prefs.channel_scale
            b:SetText(font(12, scale) .. top .. "CH " .. (z.channel + 1) .. "{/}{nl}" .. font(16, scale) .. color .. count)
            b:SetTextTooltip(desc .. "{nl}" .. gauge)
        end

        local function draw(entries, current, stale, signature)
            local f = ui.GetFrame(window)
            if not f then
                f = ui.CreateNewFrame("notice_on_pc", window, 0, 0, 0, 0)
                if not f then return "wait_ui" end
                AUTO_CAST(f)
                f:SetLayerLevel(92)
                f:EnableMove(1)
                f:EnableHittestFrame(1)
                f:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_CHANNEL_MOVED")
                state.channel_layout, state.channels = nil, nil
            end
            local w, h = ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
            local scale = prefs.channel_scale
            local rows = math.ceil(#entries / columns)
            local layout = table.concat({scale, rows, w, h}, "/")
            if state.channel_layout ~= layout then
                f:Resize(px(width, scale), px(29 + rows * pitch, scale))
                panel_body(f, 25, scale)
                place_window(f, prefs.channel_x or w - f:GetWidth() - 16, prefs.channel_y or 342, "channel_")
                state.channel_layout = layout
            end
            local cache = state.channels
            if not cache or cache.signature ~= signature then
                cache = {signature = signature}
                fixed_label(f, "heading", 6, 0, width - 102, 25, 13, "{#9adffd}||{/} " .. tr("channels"), "left", scale)
                fixed_label(f, "current", width - 92, 0, 86, 25, 12, tr("current") .. " {#ffe198}CH " .. (current + 1), "right", scale)
                local n = #entries
                while f:GetChild("ch_" .. n) do hide(f, "ch_" .. n) n = n + 1 end
                state.channels = cache
            end
            -- Traffic updates should leave positions, skins and hover states alone.
            -- Cache scalar values only. The native zone objects can be replaced.
            for i, entry in ipairs(entries) do
                local z, prev = entry.zone, cache[i]
                local active = current == z.channel
                local enabled = not active and not stale and z.pcCount >= 0
                local changed = not prev or prev.count ~= z.pcCount or prev.limit ~= z.maxCount
                if changed or prev.enabled ~= enabled then
                    local b = prev and f:GetChild("ch_" .. (i - 1)) or place_slot(f, i - 1, entry, active)
                    AUTO_CAST(b)
                    if changed then show_population(b, z, active) end
                    if not prev or prev.enabled ~= enabled then b:SetEnable(enabled and 1 or 0) end
                    cache[i] = {count = z.pcCount, limit = z.maxCount, enabled = enabled}
                end
            end
            if f:IsVisible() == 0 then f:ShowWindow(1) end
            if stale then return "wait_channels" end
        end

        local function token(map, current, index, channel)
            return table.concat({map, current, index, channel}, "/")
        end

        local function update_channels()
            if not (session.serverState and session.serverState.GetMap and session.GetMapID
                and session.loginInfo.GetChannel and session.colonywar and session.colonywar.GetIsColonyWarMap
                and GET_PRIVATE_CHANNEL_ACTIVE_STATE and app
                and app.RequestChannelTraffics and GET_CHANNEL_STRING and SELECT_ZONE_MOVE_CHANNEL
                and IS_ARCHEOLOGY_DUNGEON_BUFF_APPLIED and IS_BOUNTY_BATTLE_BUFF_APPLIED
                and IS_JUMP_MAP_BUFF_APPLIED) then hide_channels() return "wait_ui" end
            if not allowed() then hide_channels() return "wait_move" end
            local zones = session.serverState.GetMap()
            local stale = not zones or zones:NeedToCheckUpdate()
            local now = os.time()
            if stale and now >= (state.next_traffic or 0) then
                state.next_traffic = now + 10
                app.RequestChannelTraffics()
            end
            if not zones or zones.pcCount == -1 then hide_channels() return "wait_channels" end
            local map, current = session.GetMapID(), session.loginInfo.GetChannel()
            if not map or not current then hide_channels() return "wait_channels" end
            local private = GET_PRIVATE_CHANNEL_ACTIVE_STATE() == true
            local signature = {map, current, prefs.channel_scale, language, private and 1 or 0}
            local entries, seen_ids = {}, {}
            for i = 0, zones:GetZoneInstCount() - 1 do
                local z = zones:GetZoneInstByIndex(i)
                if not z or z.mapID ~= map or not z.channel or seen_ids[z.channel] or not z.pcCount
                    or (z.pcCount >= 0 and (not z.maxCount or z.maxCount < 1)) then
                    hide_channels()
                    return "wait_channels"
                end
                seen_ids[z.channel] = true
                entries[i + 1] = {zone = z, token = token(map, current, i, z.channel)}
                signature[#signature + 1] = z.channel
            end
            if not seen_ids[current] then hide_channels() return "wait_channels" end
            return draw(entries, current, stale, table.concat(signature, ":"))
        end

        features.channel_info = {update = update_channels, stop = hide_channels}
        function MINI_ADDONS_RD_CHANNEL_MOVED(f)
            if enabled("channel_info") and state.channels then save_drag(f, "channel_") end
        end
        function MINI_ADDONS_RD_TRAFFIC()
            if enabled("channel_info") and refresh({"channel_info"}) then state.redraw = true end
        end
        function MINI_ADDONS_RD_CHANNEL(_, button, arg)
            if not enabled("channel_info") or not state.channels or status.channel_info then return end
            local index = tonumber(button:GetName():match("^ch_(%d+)$"))
            local zones = session.serverState.GetMap()
            if not index or not SELECT_ZONE_MOVE_CHANNEL or not zones or zones.pcCount == -1 or zones:NeedToCheckUpdate()
                or index >= zones:GetZoneInstCount() or not allowed() then return end
            local z = zones:GetZoneInstByIndex(index)
            local current = session.loginInfo.GetChannel()
            if not z or not current or not z.channel or z.mapID ~= session.GetMapID() or z.channel == current or not z.pcCount
                or z.pcCount < 0 or not z.maxCount or z.maxCount <= 0
                or arg ~= token(z.mapID, current, index, z.channel) then return end
            SELECT_ZONE_MOVE_CHANNEL(index, z.channel)
        end
    end

    -- Read only complete client message keys. Never interpret display text as a script.
    do
        local function translated(value)
            if not value or value == "" then return end
            local text = dictionary.ReplaceDicIDInCompStr(value)
            if text and text:find("%S") and text ~= "None" and not text:find("@dicID_", 1, true) then
                return text
            end
        end

        local function message_key(raw)
            if type(raw) ~= "string" then return end
            local key, rest = raw:match("^!@#%$([^$]+)%$%*%$(.-)#@!$")
            if key and not rest:find("#@!", 1, true) then return key, rest end
        end

        local perfect = {"@dicID_^*$ETC_20220830_069434$*^", "@dicID_^*$ETC_20220830_069435$*^"}
        local function suppressed(info)
            if info:GetMsgType() ~= "System" then return false end
            local raw = info:GetMsg()
            if type(raw) ~= "string" or raw == "" then return false end
            for _, code in ipairs(perfect) do
                if raw == code or raw == translated(code) then return true end
            end
            local key = message_key(raw)
            return raw == "@dicID_^*$ETC_20231215_074118$*^" or key == "StartBlackMarketBetween"
                or key == "StartBlackMarketBetween{Start}{End}" or key == "StartBlackMarketBetween{Start}And{End}"
        end

        -- The stock renderer uses the preceding cluster's bottom edge as
        -- the next origin. Leave that control in place, with zero height.
        -- Neither CHAT_SYSTEM nor DRAW_CHAT_MSG is replaced or replayed.
        local function filter_row(box, row)
            local group, name = box:GetName(), row:GetName()
            if not name:match("^cluster_") then return end
            local size = session.ui.GetMsgInfoSize(group)
            if size <= 0 then return end
            local function match(i)
                local info = session.ui.GetChatMsgInfo(group, i)
                if info and "cluster_" .. info:GetMsgInfoID() == name then return info end
            end
            -- A live append usually hits the last slot. During a full
            -- relayout, advance one entry at a time instead of rescanning.
            local index = state.chat_index[group] or 0
            local info = index < size and match(index)
            if not info then
                for i = size - 1, 0, -1 do
                    info = match(i)
                    if info then index = i break end
                end
            end
            state.chat_index[group] = index + 1
            if not info or not suppressed(info) then return end
            local frame = box:GetTopParentFrame():GetName()
            state.hidden_chat[frame] = state.hidden_chat[frame] or {}
            state.hidden_chat[frame][group] = true
            if row:GetHeight() > 0 then row:SetUserValue("MINI_RD_HEIGHT", row:GetHeight()) end
            row:Resize(row:GetWidth(), 0)
            row:ShowWindow(0)
        end

        local function sized(before, box, row, ...)
            local result = pack(before(box, row, ...))
            if not pcall(filter_row, box, row) then
                stop("chat_system")
                status.chat_system, state.redraw = "failed", true
            end
            return unpack(result, 1, result.n)
        end

        local function restore_rows(box, group)
            local shift = 0
            for i = 0, session.ui.GetMsgInfoSize(group) - 1 do
                local info = session.ui.GetChatMsgInfo(group, i)
                local row = info and box:GetChild("cluster_" .. info:GetMsgInfoID())
                if row then
                    if shift > 0 then row:SetOffset(row:GetX(), row:GetY() + shift) end
                    local h = row:GetUserIValue("MINI_RD_HEIGHT")
                    if h > 0 then
                        row:SetUserValue("MINI_RD_HEIGHT", 0)
                        shift = shift + math.max(0, h - row:GetHeight())
                        row:Resize(row:GetWidth(), h)
                        row:ShowWindow(1)
                    end
                end
            end
            box:UpdateData()
        end

        local function restore_chat()
            unbind("chat_system")
            for frame, groups in pairs(state.hidden_chat or {}) do
                local f = ui.GetFrame(frame)
                for group in pairs(groups) do
                    local box = f and f:GetChild(group)
                    if box then restore_rows(box, group) end
                end
            end
            state.chat_index, state.hidden_chat = nil, nil
        end
        features.chat_system = {
            update = function()
                if not (session.ui and session.ui.GetMsgInfoSize and session.ui.GetChatMsgInfo
                    and dictionary and dictionary.ReplaceDicIDInCompStr and RESIZE_CHAT_CTRL) then
                    restore_chat()
                    return "wait_ui"
                end
                if not bind("chat_system", "RESIZE_CHAT_CTRL", sized) then restore_chat() return "held" end
                if not state.chat_index then state.chat_index, state.hidden_chat = {}, {} end
            end,
            stop = restore_chat
        }

        local castle = "ep14_2_d_castle_3"
        local baubas_id = "@dicID_^*$ETC_20221117_069848$*^"
        local function field(value)
            if not value then return end
            value = value:match("^|%$#(.-)#%$|$") or value
            if value:find("%$%*%$") or value:find("[{}|%c]") then return end
            return translated(value)
        end

        local function boss_notice(raw)
            local key, args = message_key(raw)
            local special = key == "AppearFieldBoss_" .. castle .. "{name}"
            local up = special or key == "{name}AppearFieldBoss{map}"
            if not up and key ~= "{name}DisappearFieldBoss{map}" and key ~= "{name}DisappearFieldBoss" then return end
            local name, map = args:match("^name%$%*%$(.-)%$%*%$map%$%*%$(.+)$")
            if not name then name = args:match("^name%$%*%$(.+)$") end
            if not name then return end
            local boss, place = field(name), field(map)
            local local_name = translated(baubas_id)
            local baubas = name == baubas_id or name == "|$#" .. baubas_id .. "#$|"
                or (boss and (boss == local_name or boss == "맹화의 바우바"))
            if special and not baubas then return end
            if not ((baubas and enabled("baubas_call")) or (not special and enabled("event_shout"))) then return end
        if baubas and not special and state.p_mini and key:find("{map}", 1, true) then return end
            if baubas then
                boss = local_name or tr("baubas")
                if not place then
                    local cls = GetClass("Map", castle)
                    if cls then place = translated(cls.Name) end
                end
            end
            if not boss or boss:find("[{}|%c]") or (place and place:find("[{}|%c]")) then return end
            local now = os.time()
            state.notices = state.notices or {}
            for k, v in pairs(state.notices) do
                if now - v.time >= 5 then state.notices[k] = nil end
            end
            local k = boss .. "\n" .. (place or "")
            local last = state.notices[k]
            if last and last.up == up then return end
            state.notices[k] = {up = up, time = now}
            local prefix = place and ("[" .. place .. "] ") or ""
            CHAT_SYSTEM(prefix .. string.format(tr(up and "boss_up" or "boss_down"), boss))
        end

        local notices = {
            update = function()
                if not (CHAT_SYSTEM and dictionary and dictionary.ReplaceDicIDInCompStr) then return "wait_ui" end
            end,
            stop = function()
                if not enabled("baubas_call") and not enabled("event_shout") then state.notices = nil end
            end
        }
        features.event_shout, features.baubas_call = notices, notices
        function MINI_ADDONS_RD_BOSS(_, _, raw)
            if not enabled("baubas_call") and not enabled("event_shout") then return end
            if type(raw) == "string" and raw:find("FieldBoss", 1, true) then pcall(boss_notice, raw) end
        end
    end

    -- Attach a single callback to the native menu while it is being built.
    -- Never place a team name in a script string or retain it across menus.
    local function safe_team(name)
        return type(name) == "string" and #name > 0 and #name <= 128 and name ~= "None"
            and not name:gsub("[_%-]", ""):find("[%c%s%p]") and (not GETMYFAMILYNAME or GETMYFAMILYNAME() ~= name)
    end

    local function party_name(kind, aid)
        local entry = session.party.GetPartyMemberInfoByAID(kind, aid)
        return entry and entry:GetName()
    end

    local menus = {
        CHAT_RBTN_POPUP = function(_, ctrl) return ctrl:GetUserValue("TARGET_NAME") end,
        POPUP_GUILD_MEMBER = function(parent, ctrl)
            local aid = parent:GetUserValue("AID")
            if aid == "None" then aid = ctrl:GetUserValue("AID") end
            return party_name(PARTY_GUILD, aid)
        end,
        CONTEXT_PARTY = function(_, _, aid)
            if session.world.IsIntegrateServer() and not session.world.IsIntegrateIndunServer() then return end
            return party_name(PARTY_NORMAL, aid)
        end,
        SHOW_PC_CONTEXT_MENU = function(handle)
            local target = info.GetTargetInfo(handle)
            local actor = world.GetActor(handle)
            if target and target.IsDummyPC ~= 1 and actor and actor:IsMyPC() == 0 and info.IsPC(handle) == 1 then
                return actor:GetPCApc():GetFamilyName()
            end
        end,
        POPUP_DUMMY = function(_, target) return target.name end,
        POPUP_FRIEND_COMPLETE_CTRLSET = function(_, ctrl)
            local friend = session.friends.GetFriendByAID(FRIEND_LIST_COMPLETE, ctrl:GetUserValue("AID"))
            return friend and friend:GetInfo():GetFamilyName()
        end
    }

    local member_seq = 0
    function MINI_ADDONS_RD_MEMBER(seq)
        if not enabled("memberinfo") or seq ~= member_seq then return end
        local name = state.member_target
        state.member_target = nil
        if safe_team(name) then ui.Chat("/memberinfo " .. name) end
    end

    local function open_member(before, resolve, ...)
        if not state.in_menu then state.member_target = nil end
        local ok, name = pcall(resolve, ...)
        if not ok or state.in_menu or not safe_team(name) then return before(...) end
        local open = ui.OpenContextMenu
        local function intercept(context, ...)
            if state.in_menu then
                state.in_menu = nil
                member_seq = member_seq + 1
                state.member_target = name
                pcall(ui.AddContextMenuItem, context, tr("member"), "MINI_ADDONS_RD_MEMBER(" .. member_seq .. ")")
            end
            return open(context, ...)
        end
        if not pcall(function() ui.OpenContextMenu = intercept end) then return before(...) end
        state.in_menu = true
        local result = pack(pcall(before, ...))
        state.in_menu = nil
        if ui.OpenContextMenu == intercept then ui.OpenContextMenu = open end
        if not result[1] then error(result[2], 0) end
        return unpack(result, 2, result.n)
    end

    local function member_handler(resolve)
        return function(before, ...) return open_member(before, resolve, ...) end
    end
    features.memberinfo = {
        update = function()
            if not ui.AddContextMenuItem or not ui.OpenContextMenu or not ui.Chat then return "wait_ui" end
            local found = false
            for name, resolve in pairs(menus) do
                if bind("memberinfo", name, member_handler(resolve)) then found = true end
            end
            if not found then return "wait_ui" end
        end,
        stop = function()
            unbind("memberinfo")
            state.member_target = nil
        end
    }

    -- Keep the native selected ranking intact. Cache confirmed rows by class
    -- for the selected week and only collect additional classes on request.
    local builds_id = id .. "_builds"
    local function close_builds()
        local frame = ui.GetFrame(builds_id)
        if frame then frame:ShowWindow(0) end
        if state.builds then state.builds.open, state.builds.scan = false, nil end
    end

    local function stop_builds()
        close_builds()
        local f = ui.GetFrame("induninfo")
        if f and f:GetChild("rd_builds") then f:RemoveChild("rd_builds") end
        state.builds = nil
    end

    local function weekly_view()
        local f = ui.GetFrame("induninfo")
        if not f or f:IsVisible() ~= 1 or not INDUNINFO_WEEKLY_STATE or not GET_JOB_LIST
            or not WEEKLY_BOSS_RANK_WEEKNUM_NUMBER or not INDUNINFO_TRY_COMBAT_WEEKLY_RANK then return end
        local tab = GET_CHILD_RECURSIVELY(f, "tab", "ui::CTabControl")
        if not tab or tab:GetSelectItemIndex() ~= 3 then return end
        local rank, detail, snapshot, job = INDUNINFO_WEEKLY_STATE()
        local week = WEEKLY_BOSS_RANK_WEEKNUM_NUMBER()
        if week > 0 and job and rank == "ready" and detail == "ready" and snapshot and snapshot.rows then
            return f, week, job, snapshot
        end
    end

    local function jobs_for_week(week)
        local b = {week = week, page = 1, jobs = {}, names = {}, trees = {}, results = {}}
        for i = 1, 5 do
            local base = i * 1000 + 1
            for _, cls in ipairs(GET_JOB_LIST(base)) do
                local key = cls.ClassID
                if not b.names[key] then
                    b.jobs[#b.jobs + 1] = key
                    b.trees[key] = base
                    b.names[key] = dictionary.ReplaceDicIDInCompStr(cls.Name)
                end
            end
        end
        return b
    end

    -- The client can supply damage as an integer string. Avoid losing the
    -- low digits to a floating point conversion when comparing two records.
    local function greater(a, b)
        return #a > #b or (#a == #b and a > b)
    end

    local function summarize(b)
        local best, list, loaded = {}, {}, 0
        for _, job in ipairs(b.jobs) do
            local rows = b.results[job]
            if rows then
                loaded = loaded + 1
                for _, row in ipairs(rows) do
                    local name, dmg = row[1], tostring(row[2]):gsub(",", "")
                    if type(row[2]) == "number" then dmg = string.format("%.0f", row[2]) end
                    if name and name ~= "" and dmg:match("^%d+$") and dmg ~= "0" then
                        local entry = best[name]
                        if not entry or greater(dmg, entry.damage) then
                            entry = {name = name, damage = dmg, jobs = {}}
                            best[name] = entry
                        end
                        if entry.damage == dmg and entry.last ~= job then
                            entry.jobs[#entry.jobs + 1] = b.names[job]
                            entry.last = job
                        end
                    end
                end
            end
        end
        for _, row in pairs(best) do list[#list + 1] = row end
        table.sort(list, function(a, c)
            if a.damage == c.damage then return a.name < c.name end
            return greater(a.damage, c.damage)
        end)
        b.list, b.count, b.loaded = list, math.min(#list, 100), loaded
        b.pages = math.max(1, math.ceil(b.count / 10))
        b.page = math.min(b.page, b.pages)
    end

    local function build_button(frame, op, x, y, w, title)
        return button(frame, "rd_" .. op, x, y, w, title, "MINI_ADDONS_RD_BUILDS", op)
    end

    local function draw_builds(b)
        if not b.open then return end
        if b.dirty then summarize(b) end
        local f = ui.GetFrame(builds_id)
        if not f then
            f = assert(ui.CreateNewFrame("notice_on_pc", builds_id, 0, 0, 0, 0))
            AUTO_CAST(f)
            hide(f, "icon")
            f:SetLayerLevel(103)
            f:EnableMove(1)
            f:EnableHittestFrame(1)
        end
        if b.scale ~= prefs.ui_scale then
            b.scale = prefs.ui_scale
            f:Resize(px(620), px(394))
            panel_body(f, 38)
            place(f, (ui.GetClientInitialWidth() - f:GetWidth()) / 2, (ui.GetClientInitialHeight() - f:GetHeight()) / 2)
        end
        rd_label(f, "title", 14, 10, 348, 25, 16, "{#9adffd}||{/}  " .. tr("week_title"):format(b.week, b.count))
        build_button(f, "close", 574, 6, 36, "×")
        build_button(f, "tree", 12, 41, 139, tr("week_one")):ShowWindow(b.scan and 0 or 1)
        build_button(f, "all", 159, 41, 139, tr("week_all")):ShowWindow(b.scan and 0 or 1)
        build_button(f, "stop", 12, 41, 139, tr("week_stop")):ShowWindow(b.scan and 1 or 0)
        local note = b.timeout and tr("week_timeout") or tr(b.loaded == #b.jobs and "week_done" or "week_partial")
        rd_label(f, "progress", 310, 46, 304, 23, 13, tr("week_progress"):format(b.loaded, #b.jobs) .. "  " .. note)
        rd_label(f, "help", 12, 77, 596, 22, 13, "{#b9d9ef}" .. tr("week_help"))
        for i = 1, 10 do
            local pos, y = (b.page - 1) * 10 + i, 103 + (i - 1) * 25
            local row = pos <= b.count and b.list[pos]
            if row then
                local title = pos .. ".  " .. row.name:gsub("[{}]", "")
                local jobs = table.concat(row.jobs, " / ")
                local damage = row.damage:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
                local team = fixed_label(f, "team" .. i, 12, y, 170, 23, 14, short_title(f, {name = title}, 170))
                local value = fixed_label(f, "damage" .. i, 186, y, 170, 23, 14,
                    "{#ffe198}" .. short_title(f, {name = damage}, 170), "right")
                local classes = fixed_label(f, "jobs" .. i, 360, y, 248, 23, 14, short_title(f, {name = jobs}, 248))
                for _, c in ipairs({team, value, classes}) do
                    c:EnableHitTest(1)
                    c:SetTextTooltip(font(14) .. title .. "{nl}" .. damage .. "{nl}" .. jobs)
                end
            else
                hide(f, "team" .. i)
                hide(f, "damage" .. i)
                hide(f, "jobs" .. i)
            end
        end
        build_button(f, "prev", 190, 357, 66, "<")
        fixed_label(f, "page", 271, 359, 78, 23, 14, b.page .. " / " .. b.pages, "center")
        build_button(f, "next", 364, 357, 66, ">")
        f:ShowWindow(1)
        b.dirty = nil
    end

    local function same_view(b)
        if not b or not enabled("boss_rank") then return false end
        local f, week, job, snapshot = weekly_view()
        return f and b.week == week and b.job == job and b.snapshot == snapshot
    end

    function MINI_ADDONS_RD_BUILDS(_, _, op)
        local b = state.builds
        if op == "close" or not same_view(b) then return close_builds() end
        if op == "open" then b.open = true
        elseif not b.open then return
        elseif op == "prev" then b.page = math.max(1, b.page - 1)
        elseif op == "next" then b.page = math.min(b.pages, b.page + 1)
        elseif op == "stop" then b.scan = nil
        elseif not b.scan and (op == "all" or op == "tree") then
            local queue = {}
            for _, job in ipairs(b.jobs) do
                if not b.results[job] and (op == "all" or b.trees[job] == b.trees[b.job]) then
                    queue[#queue + 1] = job
                end
            end
            b.timeout = nil
            if #queue > 0 then b.scan = {queue = queue, index = 1, ticks = 0} end
        end
        draw_builds(b)
    end

    function MINI_ADDONS_RD_RANK_RECEIVED(_, _, job, week)
        rewards.rank(tonumber(job), tonumber(week))
        local b = state.builds
        local scan = b and b.scan
        job, week = tonumber(job), tonumber(week)
        if not scan or not job or job ~= scan.pending or week ~= b.week then return end
        if not same_view(b) then
            b.scan, b.dirty = nil, true
            return
        end
        local api, rows = session.weeklyboss, {}
        for i = 0, api.GetRankInfoListSize() - 1 do
            rows[#rows + 1] = {api.GetRankInfoTeamName(i), api.GetRankInfoDamage(i)}
        end
        b.results[job], b.dirty = rows, true
        scan.index, scan.pending, scan.ticks = scan.index + 1, nil, 0
        if not scan.queue[scan.index] then b.scan = nil end
    end

    local function update_builds()
        local f, week, job, snapshot = weekly_view()
        local b = state.builds
        if not f then
            if b then
                close_builds()
                hide(ui.GetFrame("induninfo"), "rd_builds")
            end
            return "wait_week"
        end
        if not b or b.week ~= week then
            close_builds()
            b = jobs_for_week(week)
            state.builds = b
        end
        if not b.names[job] then close_builds() hide(f, "rd_builds") return "wait_week" end
        if b.job ~= job or b.snapshot ~= snapshot then
            b.job, b.snapshot, b.results[job], b.dirty, b.scan = job, snapshot, snapshot.rows, true, nil
            b.page, b.timeout = 1, nil
        end
        local btn = f:GetChild("rd_builds")
        if not btn then
            btn = control(f, "button", "rd_builds", f:GetWidth() - 228, 8, 126, 28)
            btn:SetSkinName("test_gray_button")
            btn:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_BUILDS")
            btn:SetEventScriptArgString(ui.LBUTTONUP, "open")
            b.language = nil
        end
        if b.language ~= language then
            btn:SetText("{ol}{s15}" .. tr("weekly"))
            b.language, b.dirty = language, true
        end
        btn:ShowWindow(1)
        local scan = b.scan
        if scan then
            local window = ui.GetFrame(builds_id)
            if not window or window:IsVisible() == 0 then return close_builds() end
            scan.ticks = scan.ticks + 1
            if scan.ticks > 24 then
                b.scan, b.timeout, b.dirty = nil, true, true
            elseif not scan.pending then
                -- The built-in gate handles throttling and requests already in flight.
                scan.pending = scan.queue[scan.index]
                if not INDUNINFO_TRY_COMBAT_WEEKLY_RANK(week, scan.pending) then scan.pending = nil end
            end
        end
        if b.open and (b.dirty or b.scale ~= prefs.ui_scale) then draw_builds(b) end
    end
    features.boss_rank = {update = update_builds, stop = stop_builds}

-- Auto-open and spending have separate opt-ins. Only an observed transition
-- from an idle map to a new event may arm the sequence, never a visible icon.
do
    local function stamp()
        local last = session.GodProtection.GetEndTime()
        if not last or not last.wYear or not last.wMonth or not last.wDay or not last.wHour
            or not last.wMinute or not last.wSecond or last.wYear < 1
            or imcTime.GetDifSec(last, geTime.GetServerSystemTime()) <= 0 then return end
        return string.format("%04d%02d%02d%02d%02d%02d",
            last.wYear, last.wMonth, last.wDay, last.wHour, last.wMinute, last.wSecond)
    end

    local function remember_event(key)
        if not key then return false end
        state.goddess_done = true
        if prefs.goddess_end == key then return false end
        prefs.goddess_end = key
        save()
        return true
    end

    local function note(reason)
        state.bet_note = reason
        if state.view == "goddess" then state.redraw = true end
    end

    -- We use the native per-offer checks, but never start a second stock
    -- timer. Only undo the locks owned by this sequence.
    local function release(run)
        local f = ui.GetFrame("godprotection")
        if not f or f ~= run.window then return end
        f:StopUpdateScript("MINI_ADDONS_RD_BET_STEP")
        if run.locked then
            for _, name in ipairs({"auto_edit", "auto_btn", "dedication_btn"}) do
                local c = child(f, name)
                if c then c:SetEnable(1) end
            end
        end
    end

    function bet.cancel(reason)
        local run = state.bet
        if run or state.bet_start then note(reason or "bet_stopped") end
        state.bet, state.bet_start = nil, nil
        if run then pcall(release, run) end
    end

    local function permitted()
        return auto_bet() and enabled("auto_gacha") and not (state.unsaved or state.read_only
            or state.bet_error or state.bet_dirty or state.duplicate)
    end

    local function available()
        local gp = session.GodProtection
        local count = gp.GetLegendItemListCount()
        if not count or count < 1 then return false end
        for i = 0, count - 1 do
            local active = gp.GetIsLegendItembyIndex(i)
            if active == true or active == 1 then return true end
        end
        return false
    end

    local function clear_window()
        local silver = ui.GetFrame("silver_gacha")
        return silver and silver:IsVisible() == 0 and not ui.CheckHoldedUI()
            and ui.GetFirstMsgBox() == nil and IS_GODPROTECTION_MAP(GetClass("Map", session.GetMapName()))
    end

    local function balance(run, rate)
        local cost = session.GodProtection.GetSilverCost()
        local item = session.GetInvItemByName("Vis")
        local amount = item and tonumber(item:GetAmountStr())
        return cost == run.price and cost > 0 and amount and amount >= cost * rate
            and rate <= WORLD_EVENT_MAX_MULTIPLE
    end

    local function controls(f)
        return child(f, "auto_btn"), child(f, "auto_edit"), child(f, "dedication_btn"),
            child(f, "multiple_count_edit")
    end

    local function matches(run)
        local auto, edit, manual, multiplier = controls(run.window)
        return auto:IsEnable() == 0 and edit:IsEnable() == 0 and manual:IsEnable() == 0
            and tonumber(multiplier:GetText()) == run.rate and tonumber(edit:GetText()) == run.left
    end

    local function stage(run, index)
        local f = run.window
        local auto, edit, manual, multiplier = controls(f)
        local rate, count = run["rate" .. index], run["count" .. index]
        if not balance(run, rate) then return false end
        run.stage, run.rate, run.left = index, rate, count
        multiplier:SetText(rate)
        GODPROTECTION_MULTI_COUNT_TYPING(f, multiplier)
        edit:SetText(count)
        child(f, "auto_text"):ShowWindow(0)
        run.locked = true
        auto:SetEnable(0)
        edit:SetEnable(0)
        manual:SetEnable(0)
        return matches(run)
    end

    -- The stock handler calls this for normal results and the player's own
    -- legend, but only updates the prize list for another player's legend.
    local function counted(before, f)
        local run = state.bet
        if not run then return before(f) end
        local ok, value = pcall(before, f)
        if state.bet == run then
            if ok and run.waiting and f == run.window and run.left > 0 then
                run.waiting, run.left = nil, run.left - 1
                local valid, same = pcall(matches, run)
                if valid and same then return value end
            end
            bet.cancel()
        end
        if not ok then error(value) end
        return value
    end

    local function interrupted(before, ...)
        if state.bet then bet.cancel() end
        return before(...)
    end

    local function takeover(before, ...)
        -- The native start button has already disabled these controls.
        -- Transfer ownership without re-enabling them behind its timer.
        if state.bet then state.bet.locked = false end
        return interrupted(before, ...)
    end

    local function opened(before, ...)
        -- A manual open and close can both occur between two HUD ticks.
        if not state.bet_opening then
            bet.cancel()
            pcall(function() remember_event(stamp()) end)
        end
        return before(...)
    end

    local function owns(name)
        local h = hooks[name]
        return h and h.active and _G[name] == h.callback
    end

    local function ready(run)
        return permitted() and session.GetMapName() == run.map
            and tostring(session.loginInfo.GetAID()) == state.aid and run.event == stamp()
            and ui.GetFrame("godprotection") == run.window and run.window:IsVisible() == 1
            and clear_window() and matches(run)
            and owns("GODPROTECTION_AUTO_COUNT_UPDATE") and owns("GODPROTECTION_AUTO_STOP")
            and owns("GODPROTECTION_OPEN") and owns("AUTO_godproduction")
            and AUTO_GODPROTECTION_DEDICATION_CLICK == run.offer
    end

    local function step(run)
        if not ready(run) then return bet.cancel() end
        local now = imcTime.GetAppTime()
        if run.waiting then
            if now - run.waiting >= 8 then bet.cancel() end
            return
        end
        -- Only a matching stock result can reduce run.left. A button
        -- reset, a stopped timer or a balance change cannot advance it.
        if run.left == 0 then
            if run.stage == 2 or not run.second then return bet.cancel("bet_finished") end
            if not available() or not stage(run, 2) then return bet.cancel() end
            run.due = now + run.interval
            return
        end
        if now < run.due then return end
        if not available() or not balance(run, run.rate) then return bet.cancel() end
        if coexist.blocked("auto_gacha") then return bet.cancel() end
        run.waiting, run.due = now, now + run.interval
        AUTO_GODPROTECTION_DEDICATION_CLICK()
    end

    function MINI_ADDONS_RD_BET_STEP()
        local run = state.bet
        if run and not pcall(step, run) then bet.cancel() end
        return state.bet and 1 or 0
    end

    local function begin(f, key)
        local auto, edit, manual, multiplier = controls(f)
        if not (auto and edit and manual and multiplier and child(f, "auto_text") and child(f, "auto_okbtn")
            and child(f, "dedication_silver") and GODPROTECTION_MULTI_COUNT_TYPING
            and AUTO_GODPROTECTION_DEDICATION_CLICK and WORLD_EVENT_CLICK_DELAY and WORLD_EVENT_CLICK_DELAY > 0
            and WORLD_EVENT_MAX_MULTIPLE and available()) then return false end
        if auto:IsEnable() ~= 1 or edit:IsEnable() ~= 1 or manual:IsEnable() ~= 1 then return false end
        local first = prefs.bet_first and 1 or 2
        local run = {window = f, event = key, map = session.GetMapName(), interval = WORLD_EVENT_CLICK_DELAY + 0.1,
            price = session.GodProtection.GetSilverCost(), second = prefs.bet_second,
            offer = AUTO_GODPROTECTION_DEDICATION_CLICK,
            rate1 = prefs.bet_rate1, rate2 = prefs.bet_rate2, count1 = prefs.bet_count1, count2 = prefs.bet_count2}
        if not balance(run, run["rate" .. first]) or not bind("auto_gacha", "GODPROTECTION_AUTO_COUNT_UPDATE", counted)
            or not bind("auto_gacha", "GODPROTECTION_AUTO_STOP", interrupted)
            or not bind("auto_gacha", "AUTO_godproduction", takeover) then return false end
        -- Commit the event before opening the native controls. A failed
        -- write must not authorize even one offer.
        if not commit_changes({{key = "bet_event", after = key}, {key = "goddess_end", after = key}}) then
            state.bet_error = true
            return false
        end
        state.goddess_done, state.bet_opening = true, true
        local ok = pcall(GODPROTECTION_DO_OPEN)
        state.bet_opening = nil
        if not ok or f:IsVisible() ~= 1 or not permitted() or key ~= stamp() or not clear_window() then return false end
        state.bet = run
        run.due = imcTime.GetAppTime() + run.interval
        if not stage(run, first) then return false end
        f:RunUpdateScript("MINI_ADDONS_RD_BET_STEP", 0.05)
        return true
    end

    local function update()
        if state.bet and not owns("GODPROTECTION_OPEN") then bet.cancel() end
        local bound = bind("auto_gacha", "GODPROTECTION_OPEN", opened)
        if state.bet then
            if not ready(state.bet) or imcTime.GetAppTime() > state.bet.due + 10 then bet.cancel() end
            return
        end
        if not zone_ready() then return "wait_goddess" end
        local button = ui.GetFrame("minimized_godprotection_button")
        if not button or button:IsVisible() ~= 1 then
            if state.bet_start then
                if imcTime.GetAppTime() > state.bet_start.until_time then bet.cancel() end
            else
                state.bet_idle = button and bound and permitted() or nil
            end
            return "wait_goddess"
        end
        state.bet_idle = nil
        if state.goddess_done then return "wait_goddess" end
        local f = ui.GetFrame("godprotection")
        if not (f and IS_GODPROTECTION_MAP and GODPROTECTION_DO_OPEN and session.GodProtection
            and session.GodProtection.GetEndTime and geTime and imcTime) then return "wait_ui" end
        local key = stamp()
        if not key then bet.cancel() return "wait_goddess" end
        local start = state.bet_start
        state.bet_start = nil
        local idle = f:IsVisible() == 0 and clear_window()
        if start and bound and idle and permitted() and start.map == session.GetMapName()
            and start.event == key and key ~= prefs.bet_event and key ~= prefs.goddess_end
            and imcTime.GetAppTime() <= start.until_time then
            local ok, started = pcall(begin, f, key)
            if ok and started then return end
            bet.cancel()
            note("bet_stopped")
            if state.bet_error or prefs.bet_event == key then return "wait_goddess" end
        end
        if prefs.auto_gacha and remember_event(key) and idle then GODPROTECTION_DO_OPEN() end
        return "wait_goddess"
    end

    local function event(msg)
        if msg == "FIELD_BOSS_WORLD_EVENT_END" then
            bet.cancel()
            state.goddess_done, state.bet_idle = true, nil
        elseif not state.bet and not state.bet_start then
            state.goddess_done = nil
            local idle = state.bet_idle
            state.bet_idle = nil
            if idle and permitted() and zone_ready() then
                local key = stamp()
                if key and key ~= prefs.bet_event and key ~= prefs.goddess_end then
                    state.bet_start = {event = key, map = session.GetMapName(), until_time = imcTime.GetAppTime() + 2}
                    note(nil)
                end
            end
        end
    end

    function MINI_ADDONS_RD_GODDESS(_, msg)
        if enabled("auto_gacha") and not pcall(event, msg) then bet.cancel() end
    end
    features.auto_gacha = {update = update, stop = function()
        bet.cancel()
        unbind("auto_gacha")
        state.goddess_done, state.bet_idle = nil, nil
    end}
end

-- Never despawn an actor. Keep its identity as well as the handle so that
-- a later occupant of the same handle cannot be shown by our cleanup.
do
    local function ragana(handle)
        if not handle or info.IsPC(handle) ~= 0 then return end
        local actor = world.GetActor(handle)
        if not actor then return end
        local ok, class = pcall(info.GetMonsterClassName, handle)
        if ok and class and class ~= "" and class ~= "None" then
            if class == "npc_Ragana_shop" then return actor end
            return
        end
        local name = actor:GetName()
        if name == "[마신의 유혹]{nl}마신 라가나의 환영" or name == "[魔神の誘惑]{nl}魔神ラガナの幻影" then
            return actor
        end
    end

    local function same(hidden)
        return hidden.map == session.GetMapName() and ragana(hidden.handle) == hidden.actor
    end

    local function restore()
        local hidden = state.ragana
        if hidden and same(hidden) then
            if movie.ShowModel(hidden.handle, 1) == false then error("Cannot restore Ragana") end
        end
        state.ragana, state.ragana_next = nil, nil
    end

    local function update()
        if not zone_ready() then return "wait_entry" end
        if map_type() ~= "City" then restore() return "wait_ragana" end
        if not (movie and movie.ShowModel and SelectObject and GetHandle and info and info.IsPC
            and world and world.GetActor) then return "wait_ui" end
        if state.ragana and same(state.ragana) then return end
        state.ragana = nil
        local now = imcTime.GetAppTime()
        if state.ragana_next and now < state.ragana_next then return "wait_ragana" end
        state.ragana_next = now + 3
        local pc = GetMyPCObject()
        if not pc then return "wait_entry" end
        local list, count = SelectObject(pc, 1000, "ALL")
        for i = 1, count or 0 do
            local h = GetHandle(list[i])
            local actor = ragana(h)
            if actor then
                state.ragana = {map = session.GetMapName(), handle = h, actor = actor}
                if movie.ShowModel(h, 0) == false then
                    state.ragana = nil
                    return "wait_ui"
                end
                return
            end
        end
        return "wait_ragana"
    end
    features.goodbye_ragana = {update = update, stop = restore}
end

-- The client sets row one on every DIALOG_ADD_SELECT. Wait for the completed
-- list and let the client or SkipSwitch open it. Never submit a choice here.
do
    local warehouses = {
        WAREHOUSE_DLG = "c_Klaipe", ORSHA_WAREHOUSE_DLG = "c_orsha", WAREHOUSE_FEDIMIAN_DLG = "c_fedimian"
    }
    local function cancel() state.storage = nil end

    local function matches(button, n, label)
        if not button or button:IsVisible() ~= 1 or button:IsEnable() ~= 1
            or button:GetEventScript(ui.LBUTTONUP) ~= "control.DialogSelect(" .. n .. ")" then return false end
        local text = plain_text(button):gsub("%s+", "")
        local expected = ClMsg(label)
        return expected and expected ~= "" and expected ~= label and text == expected:gsub("%s+", "")
    end

    local function focus(page)
        local menu = ui.GetFrame("dialogselect")
        if not menu or menu:IsVisible() ~= 1 or ui.GetFirstMsgBox() ~= nil or menu:GetChild("questreward")
            or page.map ~= session.GetMapName() or page.target ~= session.GetTargetHandle()
            or g_lastClassName ~= page.key or DialogSelect_Type ~= 0 or DialogSelect_index ~= 1
            or DialogSelect_count ~= page.rows or page.rows < 2 or page.rows > 3
            or session.IsMultipleSelect() or session.IsShowSelDlgMsgBox() or mouse.IsLBtnPressed() ~= 0 then return end
        local first, second = child(menu, "item1Btn"), child(menu, "item2Btn")
        if not matches(first, 1, "WareHouse") or not matches(second, 2, "AccountWareHouse") then return end
        -- Do not pull the pointer back after a manual move. The stock helper
        -- uses this exact offset and converts it to screen coordinates.
        local x, y = GET_SCREEN_XY(first, first:GetWidth() / 2.5)
        if math.abs(mouse.GetX() - x) > 2 or math.abs(mouse.GetY() - y) > 2 then return end
        DialogSelect_index = 2
        local ok = pcall(DIALOGSELECT_ITEM_SELECT, menu)
        if not ok then DialogSelect_index = 1 end
    end

    function MINI_ADDONS_RD_STORAGE_FOCUS()
        local page = state.storage
        cancel()
        if page and page.queued and enabled("dialog_ctrl") then pcall(focus, page) end
        return 0
    end

    local function dialog(msg, key, n)
        local page = state.storage
        if msg == "DIALOG_ADD_SELECT" and page then
            if type(n) ~= "number" or n ~= page.rows + 1 or n > 3 then return cancel() end
            page.rows = n
            if n == 2 then
                page.queued = true
                ui.GetFrame(id):RunUpdateScript("MINI_ADDONS_RD_STORAGE_FOCUS", 0.03)
            end
            return
        end
        cancel()
        if msg ~= "DIALOG_CHANGE_SELECT" or not warehouses[key] or warehouses[key] ~= session.GetMapName() then return end
        local target = session.GetTargetHandle()
        if target == nil or info.IsPC(target) ~= 0 then return end
        state.storage = {key = key, map = warehouses[key], target = target, rows = 0}
    end

    function MINI_ADDONS_RD_STORAGE(_, msg, key, n)
        if not enabled("dialog_ctrl") then return end
        if not pcall(dialog, msg, key, n) then cancel() end
    end

    features.dialog_ctrl = {stop = cancel, update = function()
        if not (DIALOGSELECT_ITEM_SELECT and GET_SCREEN_XY and ClMsg and session.GetTargetHandle
            and info and info.IsPC and mouse and mouse.GetX and mouse.GetY and mouse.IsLBtnPressed) then
            return "wait_ui"
        end
        return "wait_storage"
    end}
end

-- The two reward controls share a single, account-scoped claim in flight.
-- Only a new GAME_START can arm automatic claims. Rendering and saving
-- preferences never start a request.
do
    local window, button_id = "weeklyboss_reward", "rd_keep_first"

    local function note(key)
        if state.reward_note == key then return end
        state.reward_note = key
        if state.view == "rewards" then state.redraw = true end
    end

    local function finish(reason)
        state.reward_entry, state.reward_run = nil, nil
        note(reason)
    end

    function rewards.cancel(reason)
        finish(reason)
        unbind("keep_first")
        hide(ui.GetFrame(window), button_id)
    end

    local function decimal(value)
        if type(value) == "number" and value >= 0 and value < 9007199254740992 and value % 1 == 0 then
            return string.format("%.0f", value)
        end
        if type(value) == "string" and (value == "0" or value:match("^[1-9]%d*$")) then return value end
    end

    local function identity()
        local player = session.GetMySession()
        local cid = player and tostring(player:GetCID())
        if cid and cid:match("^%d+$") and cid ~= "0" and tostring(session.loginInfo.GetAID()) == state.aid then
            return cid .. "/" .. session.GetMapName()
        end
    end

    local function now_week()
        local week = session.weeklyboss.GetNowWeekNum()
        if type(week) == "number" and week > 0 and week % 1 == 0 then return week end
    end

    local function screen_week(f)
        if not f or f:IsVisible() ~= 1 or f:GetUserValue("REWARD_TYPE") ~= "Damage" then return end
        local week = f:GetUserIValue("WEEK_NUM")
        local info_frame = ui.GetFrame("induninfo")
        if info_frame and info_frame:IsVisible() == 1 and WEEKLY_BOSS_RANK_WEEKNUM_NUMBER() ~= week then return end
        if week > 0 and week <= (now_week() or 0) then return week end
    end

    -- Preserve the first actual threshold, even when that tier is already
    -- claimed. Reject incomplete lists instead of renumbering the tiers.
    local function damage(week, manual, f)
        local api = session.weeklyboss
        local raw = api.GetAbsolutedSectionToString(week)
        local amount = decimal(api.GetWeeklyBossAccumulatedDamage(week))
        if not amount or type(raw) ~= "string" or raw == "" then return end
        local expected, count = {}, 0
        for point in raw:gmatch("[^;]+") do
            if not decimal(point) or expected[point] then return end
            expected[point], count = true, count + 1
        end
        local rows = WEEKLYBOSSREWARD_GET_ABSOLUTED_REWARD_LIST(week)
        if not rows or #rows ~= count or count == 0 then return end
        local previous, next_point, states = nil, nil, {}
        for i, row in ipairs(rows) do
            local point = decimal(row.point)
            if not expected[point] or not row.rewardstr or row.rewardstr == ""
                or (previous and not greater(point, previous)) then return end
            previous = point
            local available = api.CanAcceptAbsoluteReward(week, point)
            if type(available) ~= "boolean" then return end
            states[#states + 1] = point .. (available and "+" or "-")
            if (i > 1 or not prefs.keep_first) and available and not greater(point, amount) then
                if manual then
                    local r = child(f, "REWARD_" .. i)
                    local b = r and child(r, "attr_btn")
                    if not b or b:IsEnable() ~= 1 or b:GetEventScriptArgString(ui.LBUTTONUP) ~= point then return end
                end
                next_point = point
            end
        end
        return amount .. "/" .. table.concat(states, ","), next_point, raw
    end

    -- The native individual ranking button uses base-job rank, not the
    -- class leaderboard or a fixed top-100 cutoff.
    local function ranking(week)
        local api = session.weeklyboss
        local rank = api.GetMyBaseJobRankInfo(week)
        local size = api.GetRankingRewardSize(week)
        local eligible = api.CanAcceptRankingReward(week)
        if type(rank) ~= "number" or rank < 0 or rank % 1 ~= 0 or not size or size < 1
            or type(eligible) ~= "boolean" then return end
        local key = table.concat({rank, size, tostring(eligible)}, "/")
        if not eligible or rank == 0 or rank > size then return key end
        local prize = api.GetRankingRewardToString(week, rank)
        if prize and prize ~= "" then return key, rank end
    end

    local function received(week, kind, value)
        if kind == "Damage" then return session.weeklyboss.CanAcceptAbsoluteReward(week, value) == false end
        return session.weeklyboss.CanAcceptRankingReward(week) == false
    end

    -- Persist the target before issuing a claim. An uncertain result must
    -- survive a map change, a pause, a client restart or another button press.
    local function reconcile(run)
        if not prefs.reward_pending then return true end
        local w, kind, value = prefs.reward_pending:match("^(%d+):(%a+):(%d+)$")
        local week = tonumber(w)
        if week >= run.current - 1 or week == run.week then
            if week ~= run.week or not received(week, kind, value) then return false end
        end
        prefs.reward_pending = nil
        save()
        return not state.unsaved
    end

    local function send(run, kind, value)
        if coexist.blocked(run.manual and "keep_first" or "weekly_boss_reward") then return finish("claim_cancelled") end
        local fn = kind == "Damage" and weekly_boss.RequestAcceptAbsoluteReward
            or kind == "Ranking" and weekly_boss.RequestAccpetRankingReward
        if not fn or prefs.reward_pending then return finish("claim_stop") end
        local token = table.concat({run.week, kind, value}, ":")
        run.sent = run.sent or {}
        if run.sent[token] then return finish("claim_unknown") end
        run.sent[token] = true
        prefs.reward_pending = token
        save()
        if state.unsaved then
            prefs.reward_pending = nil
            return finish("claim_stop")
        end
        run.kind, run.value, run.ack, run.age, run.snapshot = kind, value, false, 0, nil
        note("claim_wait")
        if fn(run.week, value) == false then finish("claim_unknown") end
    end

    function MINI_ADDONS_RD_REWARD_RECEIVED(_, _, kind, week)
        local run = state.reward_run
        if run and run.kind == kind and run.week == tonumber(week) then run.ack = true end
    end

    function rewards.rank(job, week)
        local run = state.reward_run
        if run and run.asked and run.job == job and run.week == week then run.ready = true end
    end

    local function visible(name)
        local f = ui.GetFrame(name)
        return f and f:IsVisible() == 1
    end

    local function town()
        return map_type() == "City" and shops_allowed()
    end

    -- Use the client's throttled rank query. It can report an existing
    -- flight. Only a later reply tagged with both week and job can unlock it.
    local function query(run)
        if not run.week then
            local current = now_week()
            if not current then
                if not run.lookup then
                    run.lookup = true
                    weekly_boss.RequestWeeklyBossNowWeekNum()
                end
                return
            end
            local week = current - (prefs.reward_week == "previous" and 1 or 0)
            if week < 1 then return finish("claim_stop") end
            local job = info.GetJob(session.GetMyHandle())
            if not job or job < 1000 then return finish("claim_stop") end
            run.job = math.floor(job / 1000) * 1000 + 1
            run.current, run.week = current, week
            if weekly_boss.RequestWeeklyBossAbsoluteRewardList(week) == false
                or weekly_boss.RequestGetReceiveAbsoluteReward(week) == false then
                return finish("claim_data")
            end
            if week < current and (weekly_boss.RequestWeeklyBossRankingRewardList(week) == false
                or weekly_boss.RequestGetReceiveRankingReward(week) == false) then
                return finish("claim_data")
            end
        end
        if not run.asked then
            run.asked = INDUNINFO_TRY_COMBAT_WEEKLY_RANK(run.week, run.job) == true
        end
    end

    local function advance(run, f)
        run.age = run.age + 1
        if run.age > 24 then return finish(run.kind and "claim_unknown" or "claim_data") end
        if run.owner ~= identity() or (run.current and now_week() ~= run.current) then
            return finish("claim_cancelled")
        end
        if run.manual then
            if not prefs.keep_first or screen_week(f) ~= run.week then return finish("claim_cancelled") end
        else
            if not prefs.weekly_boss_reward or not town() or visible(window) or visible("induninfo")
                or visible("weeklyboss_reward_class_select") then return finish("claim_cancelled") end
            if not run.ready then return query(run) end
        end
        if run.kind then
            if not run.ack or not received(run.week, run.kind, run.value) then return end
            if not reconcile(run) then return finish("claim_stop") end
            run.kind, run.age = nil, 0
            note("claim_check")
            return
        end

        -- A rank reply alone does not tell us which tiers are unclaimed.
        -- Require matching, complete eligibility readings on separate ticks.
        local snapshot, point, thresholds = damage(run.week, run.manual, f)
        if not snapshot then run.snapshot = nil return end
        if run.thresholds and run.thresholds ~= thresholds then return finish("claim_data") end
        run.thresholds = thresholds
        local rank
        if not run.manual and run.week < run.current and not point then
            local rank_state
            rank_state, rank = ranking(run.week)
            if not rank_state then run.snapshot = nil return end
            snapshot = snapshot .. "/" .. rank_state
        end
        if snapshot ~= run.snapshot then run.snapshot = snapshot return end
        if not reconcile(run) then return finish("claim_unknown") end
        if run.manual and point and child(f, "btn_reward"):IsEnable() ~= 1 then
            return finish("claim_cancelled")
        end
        if point then return send(run, "Damage", point) end
        if rank then return send(run, "Ranking", rank) end
        finish("claim_done")
    end

    -- A click on either built-in button takes priority. Do not change the
    -- native target, button binding, return values or close action.
    local function native(before, ...)
        finish("claim_cancelled")
        state.reward_native = true
        hide(ui.GetFrame(window), button_id)
        return before(...)
    end

    local function manual_button(f)
        local week = prefs.keep_first and screen_week(f)
        if not week then
            state.reward_native = nil
            hide(f, button_id)
            unbind("keep_first")
            return
        end
        if state.reward_native then return end
        if not bind("keep_first", "WEEKLYBOSSREWARD_REWARD_LIST_CLICK", native)
            or not bind("keep_first", "WEEKLYBOSS_REWARD_GET_ALL", native) then
            hide(f, button_id)
            return finish("claim_stop")
        end
        local w, h = f:GetWidth(), f:GetHeight()
        local all, list = child(f, "btn_reward"), child(f, "rewardgb")
        local x, y = math.floor(w / 2) + 70, h - 58
        if not all or not list or x + 154 > w - 6 or y < list:GetY() + list:GetHeight() then
            hide(f, button_id)
            return finish("claim_stop")
        end
        -- Native reward frames use unscaled coordinates.
        local b = f:GetChild(button_id)
        if not b then
            b = control(f, "button", button_id, x, y, 154, 40)
            b:SetSkinName("test_gray_button")
            b:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_CLAIM")
        end
        AUTO_CAST(b)
        if b:GetX() ~= x or b:GetY() ~= y then fit(b, x, y, 154, 40) end
        if b:IsVisible() == 0 or b:GetEventScriptArgString(ui.LBUTTONUP) ~= tostring(week)
            or state.claim_language ~= language then
            b:SetEventScriptArgString(ui.LBUTTONUP, tostring(week))
            b:SetText("{ol}{s15}" .. tr("claim_later"))
            state.claim_language = language
        end
        local snapshot, point = damage(week, true, f)
        local busy = state.reward_run ~= nil
        b:SetEnable(not busy and point and all:IsEnable() == 1 and 1 or 0)
        local hint = busy and state.reward_note or not snapshot and "claim_data"
            or prefs.reward_pending and "claim_unknown" or "claim_keep"
        b:SetTextTooltip("{ol}{s14}" .. tr(hint))
        b:ShowWindow(1)
    end

    local function begin(ctrl, arg)
        local f = ui.GetFrame(window)
        local week = screen_week(f)
        if not week or week ~= tonumber(arg) or not ctrl or ctrl:GetName() ~= button_id
            or ctrl:IsVisible() ~= 1 or ctrl:IsEnable() ~= 1 or child(f, "btn_reward"):IsEnable() ~= 1 then return end
        local _, point, thresholds = damage(week, true, f)
        local owner = identity()
        if not point or not owner then return end
        state.reward_entry = nil
        state.reward_run = {owner = owner, manual = true, current = now_week(), week = week,
            thresholds = thresholds, age = 0}
        ctrl:SetEnable(0)
        note("claim_check")
    end

    function MINI_ADDONS_RD_CLAIM(_, ctrl, arg)
        if not enabled("keep_first") or state.reward_run or state.reward_native
            or state.unsaved or state.read_only then return end
        if not pcall(begin, ctrl, arg) then rewards.cancel("claim_stop") end
    end

    local function update()
        if state.reward_entry and zone_ready() then
            local owner = identity()
            if not owner then
                state.reward_delay = (state.reward_delay or 0) + 1
                if state.reward_delay > 24 then finish("claim_data") end
                return
            end
            if town() then
                state.reward_run = {owner = owner, age = 0}
                note("claim_check")
            end
            state.reward_entry = nil
        end
        local f = ui.GetFrame(window)
        if state.reward_run then advance(state.reward_run, f) end
        if prefs.keep_first then manual_button(f) end
    end

    function rewards.tick()
        if not state.active or not (prefs.keep_first or state.reward_entry or state.reward_run) then return end
        if coexist.blocked("weekly_boss_reward") or coexist.blocked("keep_first") then return end
        if state.unsaved or state.read_only or not pcall(update) then rewards.cancel("claim_stop") end
    end

    -- Velnice resets at 06:00 on Monday. The new claim window opens
    -- three hours later. The native request has no week argument or receipt.
    local key, claim = "solodun_reward", "SOLODUNGEON_RANKINGPAGE_GET_REWARD"
    local busy_frames = {"solodungeonrankingpage", window, "weeklyboss_reward_class_select",
        "induninfo", "indunenter", "warehouse", "accountwarehouse", "exchange", "exchangeagreebox",
        "market", "market_sell", "market_cabinet", "shop", "earthtowershop", "personal_shop_target",
        "personal_shop_register", "godprotection", "silver_gacha", "goddess_equip_manager",
        "relicmanager", "itemcraft"}

    local function claim_week()
        local now = geTime.GetServerSystemTime()
        if not now or now.wDayOfWeek < 0 or now.wDayOfWeek > 6 or now.wHour < 0 or now.wHour > 23
            or now.wMinute < 0 or now.wMinute > 59 or now.wSecond < 0 or now.wSecond > 59 then
            return nil, "solo_clock"
        end
        local passed = ((now.wDayOfWeek + 6) % 7) * 86400 + (now.wHour - 6) * 3600
            + now.wMinute * 60 + now.wSecond
        if passed < 0 then passed = passed + 7 * 86400 end
        if passed < 3 * 3600 then return nil, "solo_early" end
        local start = imcTime.AddSec(now, -passed)
        if not start or start.wYear < 2015 or start.wYear > 9999 or start.wMonth < 1 or start.wMonth > 12
            or start.wDay < 1 or start.wDay > 31 or start.wDayOfWeek ~= 1 then return nil, "solo_clock" end
        return string.format("%04d%02d%02d", start.wYear, start.wMonth, start.wDay)
    end

    local function recorded(week)
        return prefs.solodun_week and prefs.solodun_week >= week
    end

    local function record(week)
        if not commit_changes({{key = "solodun_week", after = week}}) then
            state.solo_failed = "solo_save"
            ui.SysMsg(tr("solo_save"))
            return false
        end
        state.solo_recorded = true
        if state.expanded then state.redraw = true end
        return true
    end

    local function observe()
        local week = claim_week()
        if week and not recorded(week) and tostring(session.loginInfo.GetAID()) == state.aid then
            record(week)
        end
    end

    local function manual(before, ...)
        -- Never block a manual claim, even if the observer cannot save.
        pcall(observe)
        return before(...)
    end

    features.solodun_reward = {
        stop = function()
            unbind(key)
            state.solo_owner, state.solo_recorded, state.solo_reason = nil, nil, nil
        end,
        update = function()
            if not bind(key, claim, manual) then return "held" end
            state.solo_owner = state.solo_owner or identity()
            return state.solo_failed or state.solo_reason
        end
    }

    local function idle()
        if not zone_ready() or not state.solo_owner or identity() ~= state.solo_owner or not town()
            or state.reward_entry or state.reward_run or state.rp_open or state.rp_pending or state.rp_native
            or state.bet or state.bet_start or state.bet_opening or state.upgrade
            or state.coins and (state.coins.pending or next(state.coins.queue))
            or ui.CheckHoldedUI() ~= false or ui.GetFirstMsgBox() then return false end
        for _, name in ipairs(busy_frames) do
            if visible(name) then return false end
        end
        local stats = info.GetStat(session.GetMyHandle())
        return stats and stats.HP > 0
    end

    local function request()
        local ok, week, reason = pcall(claim_week)
        if not ok then return "solo_clock" end
        if not week then return reason end
        if recorded(week) then
            state.solo_recorded = true
            if state.solo_error_week == week then return "solo_error" end
            return
        end
        state.solo_recorded = nil
        if not idle() then return "solo_busy" end
        local hook = hooks[claim]
        local button = child(ui.GetFrame("solodungeonrankingpage"), "getRewardBtn")
        if not hook or _G[claim] ~= hook.callback or not soloDungeonClient
            or button and button:GetEventScript(ui.LBUTTONUP) ~= claim
            or type(soloDungeonClient.ReqSoloDungeonReward) ~= "function" then return "held" end
        if coexist.blocked(key) then return end
        if not record(week) then return "solo_save" end
        local sent, result = pcall(hook.original)
        if not sent or result == false then
            state.solo_error_week = week
            ui.SysMsg(tr("solo_error"))
            return "solo_error"
        end
        ui.SysMsg(tr("solo_sent"))
    end

    -- Only a timer tick may dispatch. Rendering and preference changes cannot.
    function rewards.solo_tick()
        if not enabled(key) or state.solo_failed or state.read_only or state.unsaved then return end
        if state.solo_skipped then return end
        local ok, reason = pcall(request)
        if not ok then reason = "solo_busy" end
        state.solo_reason = reason
    end
end
end

-- Keep observations local to one character in one town. A pickup reports a
-- type and quantity, while the native use path takes a whole inventory GUID.
do
    local values = {1, 100, 1000, 5000, 10000, 50000, 1000000}
    local busy = {"warehouse", "accountwarehouse", "exchange", "exchangeagreebox", "market", "market_sell",
        "market_cabinet", "shop", "earthtowershop", "personal_shop_target", "personal_shop_register",
        "godprotection", "silver_gacha"}

    local function denomination(id)
        if not id or id < 11202085 or id > 11202091 or id % 1 ~= 0 then return end
        local value = values[id - 11202084]
        local cls = GetClassByType("Item", id)
        if cls and cls.ClassName == "SauleCertificateCoin_" .. value .. "p" then return value end
    end

    local function identity()
        if tostring(session.loginInfo.GetAID()) ~= state.aid or not shops_allowed() or map_type() ~= "City" then return end
        local player = session.GetMySession()
        local cid = player and tostring(player:GetCID())
        if cid and cid:match("^%d+$") and cid ~= "0" then return cid .. "/" .. session.GetMapName() end
    end

    local function blocked()
        if state.bet or state.bet_start or state.bet_opening or state.view == "coins" or state.rp_pending
            or state.upgrade then return true end
        for _, name in ipairs(busy) do
            local frame = ui.GetFrame(name)
            if frame and frame:IsVisible() ~= 0 then return true end
        end
        local stats = info.GetStat(session.GetMyHandle())
        return not stats or not stats.HP or stats.HP <= 0
    end

    local function snapshot()
        local bag = session.GetInvItemList()
        local ids = bag:GetGuidList()
        local stacks = {}
        for i = 0, ids:Count() - 1 do
            local guid = ids:Get(i)
            local inv = bag:GetItemByGuid(guid)
            if not inv then return end
            local value = denomination(inv.type)
            if value and inv.count > 0 and inv:GetIESID() == guid then
                stacks[guid] = {guid = guid, id = inv.type, count = inv.count, value = value}
            end
        end
        return stacks
    end

    local function stop()
        state.coins, state.coin_entry = nil, nil
        state.coin_error, state.redraw = true, true
    end

    function coins.change(arg)
        local key, value
        if arg == "coin_use" then
            key, value = arg, not prefs.coin_use
        elseif arg == "coin_new" or arg == "coin_all" then
            key, value = "coin_scope", arg:sub(6)
            if prefs.coin_scope == value then return end
        else return end
        local pending = state.coins and state.coins.pending
        if not commit_changes({{key = key, after = value}}) then return stop() end
        state.coins = nil
        if not prefs.coin_use then state.coin_error = nil
        elseif pending then return stop() end
        state.coin_setup = prefs.coin_use
        state.coin_entry = prefs.coin_use and prefs.coin_scope == "all" and not prefs.paused
    end

    local function pickup(run, id, count)
        if not denomination(id) or not count or count <= 0 or count % 1 ~= 0 then return end
        if identity() ~= run.owner or state.reward_run or blocked() then run.reload = true return end
        -- Duplicate messages never add quantities or extend a matching window.
        local old, now = run.picks[id], imcTime.GetAppTime()
        if not old or old.until_time < now then run.picks[id] = {count = count, until_time = now + 2}
        elseif old.count ~= count then old.count = 0 end
        run.dirty = true
    end

    function MINI_ADDONS_RD_COIN_PICK(_, _, id, count)
        if coexist.blocked("coin_use") then return end
        local run = state.coins
        if run and not pcall(pickup, run, tonumber(id), tonumber(count)) then stop() end
    end

    -- Either the inventory change or ITEM_PICK can arrive first. Ambiguous
    -- matches, transfers and old stacks never qualify as a new-only pickup.
    local function reconcile(run, bag, now)
        for id, pick in pairs(run.picks) do
            if now > pick.until_time then run.picks[id] = nil end
        end
        for id, change in pairs(run.changes) do
            local stack = bag[change.guid]
            if now > change.until_time or not stack or stack.count ~= change.count then run.changes[id] = nil end
        end
        for guid, stack in pairs(bag) do
            local old = run.bag[guid]
            if not old or stack.count > old.count and prefs.coin_scope == "all" then
                local id = stack.id
                stack.added = stack.count - (old and old.count or 0)
                stack.until_time = now + 2
                if run.changes[id] then stack.added = 0 end
                run.changes[id] = stack
            end
        end
        run.bag = bag
        for id, change in pairs(run.changes) do
            local pick = run.picks[id]
            if pick then
                if change.added == pick.count and pick.count > 0 then
                    run.queue[change.guid] = change
                end
                run.changes[id], run.picks[id] = nil, nil
            end
        end
    end

    local function balance()
        local account = GetMyAccountObj()
        return account and tonumber(TryGetProp(account, "SauleCertificate", "None"))
    end

    local function send(run, stack, now)
        local guid = stack.guid
        local inv = session.GetInvItemByGuid(guid)
        run.queue[guid] = nil
        if not inv or inv:GetIESID() ~= guid or inv.type ~= stack.id or inv.count ~= stack.count then return end
        local obj = GetIES(inv:GetObject())
        local inventory = ui.GetFrame("inventory")
        if not inventory or inv.isLockState ~= false or IS_TEMP_LOCK(inventory, inv) ~= false
            or not obj or obj.ClassID ~= stack.id or denomination(stack.id) ~= stack.value
            or obj.ClassName ~= "SauleCertificateCoin_" .. stack.value .. "p" or obj.Usable ~= "YES"
            or IS_INVENTORY_REWARD_BOX(obj) or item.GetCoolDown(stack.id) ~= 0 then return end
        local before = balance()
        if not before or before < 0 or state.reward_run or blocked() or identity() ~= run.owner then return end
        if coexist.blocked("coin_use") then return end
        run.pending = {stack = stack, before = before, deadline = now + 8}
        INV_ICON_USE(inv)
    end

    local function update(run, now)
        if run.pending and now > run.pending.deadline then return stop() end
        if not run.dirty and not run.pending and not next(run.queue) then return end
        local bag = snapshot()
        if not bag then return stop() end
        run.dirty = nil
        reconcile(run, bag, now)
        if run.pending then
            local pending = run.pending
            local old = pending.stack
            local current = bag[old.guid]
            local used = old.count - (current and current.count or 0)
            if used < 0 or current and current.id ~= old.id then return stop() end
            if used == 0 then return end
            local after = balance()
            if not after or after == pending.before then return end
            if after - pending.before ~= used * old.value then return stop() end
            run.pending = nil
            if current then run.queue[old.guid] = current end
            return
        end
        local first
        for _, stack in pairs(run.queue) do
            if not first or stack.value < first.value then first = stack end
        end
        if first then send(run, first, now) end
    end

    local function tick()
        if state.coin_setup and state.expanded then return end
        state.coin_setup = nil
        local owner, run = identity(), state.coins
        if not owner or run and (run.owner ~= owner or run.reload) or blocked() then
            if run and run.pending then return stop() end
            state.coins, state.coin_entry = nil, nil
            return
        end
        -- A weekly claim may start on the same town tick. Wait for it to
        -- finish before taking the initial snapshot or spending held coins.
        if state.reward_run then
            if run and run.pending then return stop() end
            state.coins = nil
            return
        end
        if not run then
            local bag = snapshot()
            if not bag then return end
            run = {owner = owner, bag = bag, picks = {}, changes = {}, queue = {}}
            if state.coin_entry and prefs.coin_scope == "all" then
                for guid, stack in pairs(bag) do run.queue[guid] = stack end
            end
            state.coins, state.coin_entry = run, nil
            return
        end
        update(run, imcTime.GetAppTime())
    end

    function coins.tick()
        if not state.active or not prefs.coin_use or state.coin_error or not zone_ready() then return end
        if coexist.blocked("coin_use") then return end
        if state.read_only or state.unsaved or not pcall(tick) then stop() end
    end
end

-- Session-only history. Member names and member IDs are never recorded.
-- Keep observations across GAME_START only while this Lua session and the
-- current character both survive the map change.
local seen = {}
local function remember_party()
    local player = session.GetMySession and session.GetMySession()
    local cid = player and tostring(player:GetCID())
    if not cid or not cid:match("^%d+$") or cid == "0" then
        seen = {}
        return
    end
    if seen.owner ~= cid then seen = {owner = cid, ids = {}} end
    if not state.active then return end
    local list = session.party.GetPartyMemberList(PARTY_NORMAL)
    if not list then return end
    for i = 0, list:Count() - 1 do
        local member = list:Element(i)
        if member and tostring(member:GetAID()) ~= state.aid and member:GetMapID() > 0
            and member:GetChannel() >= 0 then
            for j = 0, member:GetBuffCount() - 1 do
                local n = member:GetBuffIDByIndex(j)
                if n and not seen.ids[n] and regular(GetClassByType("Buff", n)) then
                    seen.ids[n] = true
                end
            end
        end
    end
end

function MINI_ADDONS_RD_CLEAR_SEEN()
    state.percent_preview, state.percent_slider = nil, nil
    state.coins, state.coin_entry = nil, nil
    rewards.cancel()
    seen = {}
    state.left_map, state.bag_checked = true, nil
    stop("boss_entry")
    stop("market_display")
    stop("relic_gauge")
    stop("inventory_mod")
    stop("icor_status_search")
    for _, key in ipairs({"reroll_option", "auto_craft", "boss_rank", "chat_frame", "memberinfo", "chat_new_btn",
        "channel_info", "group_chat", "chat_system", "event_shout", "baubas_call",
        "auto_gacha", "goodbye_ragana", "dialog_ctrl", "under_staff", "rp_charge", "status_upgrade", "hair_enchant",
        "solodun_reward"}) do stop(key) end
end

-- Keep plain names and image keys only while browsing. Reuse at most 24 rows.
local function catalog()
    local list, count = GetClassList("Buff")
    if not list or not count or count == 0 then return end
    local entries = {}
    for i = 0, count - 1 do
        local cls = GetClassByIndexFromList(list, i)
        local image = selectable(cls)
        if image then
            local title = dictionary.ReplaceDicIDInCompStr(cls.Name)
            if title and title ~= "" then
                entries[#entries + 1] = {id = cls.ClassID, name = title, lower = title:lower(), image = image}
            end
        end
    end
    table.sort(entries, function(a, b)
        if a.lower == b.lower then return a.id < b.id end
        return a.lower < b.lower
    end)
    if #entries > 0 then return entries end
end

local picker_id = id .. "_buff_picker"

-- Keep the row order fixed until a deliberate tab or search change. In
-- particular, clearing a check on the Selected tab must allow a second click.
local function filter_items(editor, tab)
    if tab == "buff_seen" then pcall(remember_party) end
    local query = editor.query:lower()
    local results = {}
    for _, entry in ipairs(editor.items or {}) do
        if (tab == "buff_all" or (tab == "buff_selected" and editor.chosen[entry.id])
            or (tab == "buff_seen" and seen.ids and seen.ids[entry.id]))
            and (entry.lower:find(query, 1, true) or tostring(entry.id):find(query, 1, true)) then
            results[#results + 1] = entry
        end
    end
    editor.tab, editor.results, editor.page = tab, results, 1
end

local function picker_layout()
    local sw, sh = ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
    local width = math.min(765, math.floor((sw - 16) * 100 / prefs.ui_scale))
    local room = math.floor((sh - 16) * 100 / prefs.ui_scale)
    local columns = width >= 654 and 2 or 1
    local top = width >= 600 and 82 or 114
    local footer = 44
    local step = 33
    if room < top + footer + step then
        top, footer, step = 100, 36, 28
    end
    local rows = math.max(1, math.min(12, math.floor((room - top - footer) / step)))
    return {w = width, h = top + rows * step + footer, columns = columns, rows = rows,
        top = top, step = step, foot = top + rows * step, sw = sw, sh = sh}
end

local function picker_tabs(frame, editor, layout)
    local wide = layout.w >= 600
    local end_x = wide and math.floor(layout.w * 0.51) or layout.w - 12
    local y = wide and 40 or layout.top - 38
    local span = math.floor((end_x - 12) / 3)
    for i, name in ipairs({"buff_all", "buff_selected", "buff_seen"}) do
        local x = 12 + (i - 1) * span
        local active = editor.tab == name
        local text = tr(name)
        if name == "buff_selected" then
            if span < 108 then text = "ON" end
            text = text .. " (" .. editor.count .. ")"
        elseif name == "buff_seen" and span < 113 then
            text = "PT"
        end
        local tab = underline_tab(frame, name, px(x), px(y), px(x + span - 1), px(29),
            text, name, active, "active_line", px(y + 30), px(5))
        tab:SetTextTooltip(font(14) .. tr(name))
    end
end

function MINI_ADDONS_RD_QUERY_CHANGED()
    if state.view ~= "buffs" then return end
    local frame = ui.GetFrame(picker_id)
    local field = frame and GET_CHILD(frame, "query", "ui::CEditControl")
    local hint = frame and frame:GetChild("hint")
    if field and hint then hint:ShowWindow(field:GetText() == "" and 1 or 0) end
end

local function picker_header(frame, editor, layout)
    local w, wide = layout.w, layout.w >= 600
    panel_body(frame, 34)
    action(frame, "back", w - 38, 2, 32, 29, "{#ffe198}×", "back", true):SetTextTooltip(font(14) .. tr("back"))
    local x, y = wide and math.floor(w * 0.54) or 12, layout.top == 100 and 35 or 41
    local width = w - x - 85
    mark(frame, "search_edge", px(x), px(y), px(width), px(27), "FF80989F")
    mark(frame, "search_bg", px(x) + 1, px(y) + 1, px(width) - 2, px(27) - 2, "FF0D171B")
    local edit = rd_control(frame, "edit", "query", x + 4, y + 1, width - 29, 25)
    edit:SetSkinName("None")
    edit:SetFontName("white_" .. px(14) .. "_ol")
    edit:SetTextAlign("left", "center")
    edit:SetMaxLen(80)
    edit:SetEventScript(ui.ENTERKEY, "MINI_ADDONS_RD_SEARCH")
    edit:SetTypingScp("MINI_ADDONS_RD_QUERY_CHANGED")
    if not editor.initialized then edit:SetText("") end
    fixed_label(frame, "hint", x + 5, y + 2, width - 31, 23, 13, "{#bdd0d9}" .. tr("buff_hint"))
    MINI_ADDONS_RD_QUERY_CHANGED()
    action(frame, "clear", x + width - 24, y + 1, 23, 25, "{#cfe4ef}×", "clear", true)
        :SetTextTooltip(font(14) .. tr("buff_clear"))
    action(frame, "search", w - 79, y, 67, 27, tr("buff_search"), "search")
    mark(frame, "rule", px(12), px(layout.top - 8), px(w - 24), 1, "647C98A3")
    if layout.columns == 2 then
        mark(frame, "divider", px(math.floor(w / 2)), px(layout.top), 1, px(layout.foot - layout.top), "647C98A3")
    else
        hide(frame, "divider")
    end
end

local function picker_rows(frame, editor, layout)
    local capacity = layout.rows * layout.columns
    local count = #editor.results
    local pages = math.max(1, math.ceil(count / capacity))
    editor.page = math.min(pages, math.max(1, editor.page))
    local start = (editor.page - 1) * capacity
    local finish = math.min(start + capacity, count)
    local width = math.floor((layout.w - 24 - (layout.columns - 1) * 18) / layout.columns)
    editor.visible = {}
    hide(frame, "empty")
    if count == 0 then
        local message = not editor.items and "wait_catalog" or editor.tab == "buff_seen"
            and editor.query == "" and "buff_unseen" or "buff_empty"
        fixed_label(frame, "empty", 12, layout.top, layout.w - 24, 26, 13, tr(message), "center")
    end
    for i = 1, 24 do
        local entry = i <= capacity and editor.results[start + i]
        local name = "buff_row_" .. i
        if entry then
            editor.visible[entry.id] = true
            local x = 12 + math.floor((i - 1) / layout.rows) * (width + 18)
            local y = layout.top + (i - 1) % layout.rows * layout.step
            local h = layout.step - 1
            local b = action(frame, name, x, y, width, h, "", "pick_" .. entry.id, true)
            local selected = editor.chosen[entry.id]
            local size = px(23)
            local img = "{img " .. entry.image .. " " .. size .. " " .. size .. "}"
            fixed_label(b, "icon", 1, 0, 26, h, 14, img)
            local text_width = width - 107
            fixed_label(b, "title", 31, 0, text_width, h, 14, short_title(frame, entry, text_width))
            local toggle = rd_control(b, "checkbox", "check", width - 73, math.floor((h - 23) / 2), 38, 23)
            toggle:SetSkinName("skillability_trait_switch")
            toggle:EnableHitTest(0)
            toggle:SetCheck(selected and 1 or 0)
            fixed_label(b, "value", width - 33, 0, 32, h, 13, on_off(selected), "center")
            b:SetTextTooltip(font(14) .. entry.name .. "  #" .. entry.id)
            mark(b, "line", 0, px(h) - 1, px(width), 1, "315D7883")
        else
            hide(frame, name)
        end
    end

    local y, w = layout.foot + 4, layout.w
    local mid = math.floor(w / 2)
    local area = math.min(110, w - 120)
    local left = mid - math.floor(area / 2)
    local range = (count == 0 and "0" or (start + 1) .. "–" .. finish) .. " / " .. count
    local text = editor.page .. " / " .. pages
    if w < 550 then
        left, area = 48, w - 96
        fixed_label(frame, "page", left, y - 2, area, 15, 13, text, "center")
        fixed_label(frame, "range", left, y + 14, area, 15, 12, "{#c9dce4}" .. range, "center")
        hide(frame, "total")
    else
        local space = left - 79
        fixed_label(frame, "page", left, y, area, 27, 14, text, "center")
        fixed_label(frame, "range", 12, y, space, 27, 13, "{#c9dce4}" .. range)
        local total = state.unsaved and tr("buff_unsaved") or tr("buff_selected") .. "  " .. editor.count
        fixed_label(frame, "total", w - 12 - space, y, space, 27, 13,
            (state.unsaved and "{#ffce87}" or "{#99edb4}") .. total, "right")
    end
    local arrow = math.min(56, left - 17)
    action(frame, "prev", left - arrow - 5, y, arrow, 27, "‹", "prev"):SetEnable(editor.page > 1 and 1 or 0)
    action(frame, "next", left + area + 5, y, arrow, 27, "›", "next"):SetEnable(editor.page < pages and 1 or 0)
end

local function show_picker(editor)
    local frame = ui.GetFrame(picker_id)
    if not frame then
        frame = assert(ui.CreateNewFrame("notice_on_pc", picker_id, 0, 0, 0, 0))
        AUTO_CAST(frame)
        hide(frame, "icon")
        frame:SetLayerLevel(102)
        frame:EnableMove(1)
        frame:EnableHittestFrame(1)
        frame:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_PICKER_MOVED")
    end
    local layout = editor.layout
    if not layout or layout.sw ~= ui.GetClientInitialWidth() or layout.sh ~= ui.GetClientInitialHeight() then
        local first = layout and (editor.page - 1) * layout.columns * layout.rows or 0
        layout = picker_layout()
        editor.layout = layout
        editor.page = math.floor(first / (layout.columns * layout.rows)) + 1
        frame:Resize(px(layout.w), px(layout.h))
        place(frame, (layout.sw - frame:GetWidth()) / 2, (layout.sh - frame:GetHeight()) / 2)
        picker_header(frame, editor, layout)
        editor.initialized = true
    end
    local title = (layout.w >= 350 and "{#b9d9ef}RD Mini   " or "") .. "{#ffffff}" .. tr("party_buff")
    if state.unsaved and layout.w < 550 then title = "{#ffce87}" .. tr("buff_unsaved") end
    fixed_label(frame, "title", 12, 3, layout.w - 52, 28, 15, "{#9adffd}||{/}  " .. title)
    picker_tabs(frame, editor, layout)
    picker_rows(frame, editor, layout)
    frame:ShowWindow(1)
end

function MINI_ADDONS_RD_PICKER_MOVED(frame)
    if state.editor then place(frame, frame:GetX(), frame:GetY()) end
end

local function hide_picker()
    local frame = ui.GetFrame(picker_id)
    if frame then frame:ShowWindow(0) end
    local panel = state.editor and ui.GetFrame(id)
    if panel then panel:ShowWindow(1) end
    state.editor = nil
end

local function open_picker()
    local ok, items = pcall(catalog)
    local chosen = unpack_ids(prefs.party_ids)
    local editor = {items = ok and items or nil, query = "", chosen = chosen, count = 0}
    for _, entry in ipairs(editor.items or {}) do
        if chosen[entry.id] then editor.count = editor.count + 1 end
    end
    filter_items(editor, editor.count > 0 and "buff_selected" or "buff_all")
    state.editor, state.view = editor, "buffs"
end

local function edit_buffs(arg)
    local editor = state.editor
    local n = tonumber(arg:match("^pick_(%d+)$"))
    if arg == "search" or arg == "clear" then
        local field = GET_CHILD(ui.GetFrame(picker_id), "query", "ui::CEditControl")
        if arg == "clear" then field:SetText("") end
        editor.query = field:GetText()
        MINI_ADDONS_RD_QUERY_CHANGED()
        filter_items(editor, editor.tab)
    elseif arg == "buff_selected" or arg == "buff_all" or arg == "buff_seen" then
        filter_items(editor, arg)
    elseif arg == "prev" or arg == "next" then
        editor.page = editor.page + (arg == "next" and 1 or -1)
    elseif n and editor.visible[n] then
        local chosen = editor.chosen
        editor.count = editor.count + (chosen[n] and -1 or 1)
        if chosen[n] then chosen[n] = nil else chosen[n] = true end
        prefs.party_ids = pack_ids(chosen)
        save()
        refresh({"party_buff", "party_info"})
    end
end

-- Divide the available pixels evenly so rounded segment edges always meet.
local function segments(panel, prefix, options, value, left, y, mutable, size, caption)
    local x0, right, top, height = px(left), px(308), px(y), px(27)
    mark(panel, prefix .. "track", x0, top, right - x0, height, "FF727E87")
    for i, option in ipairs(options) do
        local x = x0 + math.floor((right - x0) * (i - 1) / #options)
        local edge = x0 + math.floor((right - x0) * i / #options)
        local selected = option == value
        local name = prefix .. option
        mark(panel, name .. "_fill", x + 1, top + 1, edge - x - 1, height - 2,
            selected and "FFC6D6DF" or "FF232B32")
        local c = action(panel, name, 0, y, 74, 27, "", name, true)
        fit(c, x, top, edge - x, height)
        c:SetEnable(mutable and 1 or 0)
        c:SetText("{s" .. px(size) .. "}{b}" .. (selected and "{#15232c}" or "{#e3e9ed}") .. caption(option))
    end
end

-- Both selectors follow the main panel's geometry, even when the CH window
-- has a different size. The HUD row is also available while that window is off.
local function render_size(panel, prefix, value, left, y, mutable)
    local hint, track = prefix .. "hint", prefix .. "scale_track"
    if not y then
        hide(panel, hint)
        hide(panel, track)
        for _, pct in ipairs(scales) do
            local name = prefix .. "scale_" .. pct
            hide(panel, name)
            hide(panel, name .. "_fill")
        end
        return
    end
    rd_label(panel, hint, 10, y + 4, left - 12, 22, 14, tr(prefix == "" and "ui_scale" or "channel_scale"))
    segments(panel, prefix .. "scale_", scales, value, left, y, mutable, 14,
        function(pct) return tr("scale_" .. pct) end)
end

-- Numeric edits are a draft until Save or Enter. Repainting the panel must
-- not reset a partially typed count, or commit a prefix as a new budget.
do
    local function grouped(n)
        local rev = tostring(n):reverse():gsub("(%d%d%d)", "%1,")
        return (rev:reverse():gsub("^,", ""))
    end

    local function values(panel)
        local numbers, changed = {}, false
        for i, key in ipairs(bet.fields) do
            local field = GET_CHILD(panel, key, "ui::CEditControl")
            local text = field and field:GetText() or ""
            local n = text:match("^%d+$") and tonumber(text)
            if not bet_number(n, i) then return nil, true end
            numbers[key] = n
            if n ~= prefs[key] then changed = true end
        end
        return numbers, changed
    end

    local function summary(panel)
        local v, dirty = values(panel)
        state.bet_dirty = dirty
        if dirty then bet.cancel() end
        local next_text = tr("bet_off")
        if v and auto_bet() then
            local list = {}
            for i, on in ipairs({prefs.bet_first, prefs.bet_second}) do
                if on then list[#list + 1] = v["bet_rate" .. i] .. "×" .. grouped(v["bet_count" .. i]) end
            end
            next_text = tr("bet_next") .. "   " .. table.concat(list, "  →  ")
        end
        local info = not v and "bet_range" or state.bet_error and "bet_error"
            or dirty and "bet_dirty" or prefs.paused and "paused" or state.bet_note
        local base = v and prefs.bet_first and string.format(tr("bet_base"), grouped(v.bet_rate1 * v.bet_count1)) or ""
        rd_label(panel, "bet_plan", 10, 143, 298, 20, 13, "{#a6efd7}" .. next_text)
        rd_label(panel, "bet_status", 10, 167, 196, 23, 12,
            info and "{#ffe6a1}" .. tr(info) or "{#c6dfef}" .. base)
        local save_btn = panel:GetChild("bet_save")
        save_btn:SetEnable(not state.read_only and v and (dirty or state.bet_error) and 1 or 0)
        save_btn:SetTextTooltip(font(13) .. tr("bet_range"))
    end

    function MINI_ADDONS_RD_BET_EDIT()
        if state.view == "goddess" and not state.bet_drawing then
            summary(ui.GetFrame(id):GetChild("options"))
        end
    end

    function bet.render(panel, mutable, entering)
        state.bet_drawing = true
        rd_label(panel, "goddess_show", 10, 7, 218, 22, 14, tr("show_goddess"))
        render_switch(panel, 1, 6, "auto_gacha", mutable)
        rd_label(panel, "bet_label", 10, 34, 218, 22, 14, tr("bet_enabled"))
        local master = render_switch(panel, 2, 33, "bet_enabled", mutable)
        if not coexist.notice("bet_enabled") then master:SetTextTooltip(font(13) .. tr("bet_help")) end
        mark(panel, "bet_rule", px(10), px(60), px(298), 1, "68D0C8B6")
        fixed_label(panel, "bet_rate", 65, 62, 51, 18, 12, tr("bet_multiplier"), "center")
        fixed_label(panel, "bet_times", 123, 62, 102, 18, 12, tr("bet_count"), "center")
        for i, key in ipairs({"bet_first", "bet_second"}) do
            local y = 81 + (i - 1) * 29
            rd_label(panel, "label_" .. key, 10, y + 1, 52, 22, 14, tr(key))
            render_switch(panel, 2 + i, y, key, mutable)
            for j = 1, 2 do
                local k = bet.fields[2 * (i - 1) + j]
                local field = rd_control(panel, "edit", k, j == 1 and 65 or 123, y, j == 1 and 51 or 102, 24)
                field:SetSkinName("test_weight_skin")
                field:SetTextAlign("center", "center")
                field:SetFontName("white_" .. px(14) .. "_ol")
                field:SetNumberMode(1)
                -- Accept one excess digit for validation instead of silently
                -- clamping an out-of-range paste to a valid spending limit.
                field:SetMaxLen(j == 1 and 3 or 9)
                field:SetMaxNumber(j == 1 and 999 or 999999999)
                field:SetTextTooltip(font(13) .. tr("bet_range"))
                field:SetEventScript(ui.ENTERKEY, "MINI_ADDONS_RD_ACTION")
                field:SetEventScriptArgString(ui.ENTERKEY, "bet_save")
                field:SetTypingScp("MINI_ADDONS_RD_BET_EDIT")
                field:SetEnable(mutable and 1 or 0)
                if entering then field:SetText(tostring(prefs[k])) end
                field:ShowWindow(1)
            end
        end
        action(panel, "bet_save", 212, 166, 96, 25, tr("bet_save"), "bet_save")
        rd_label(panel, "bet_warning", 10, 195, 298, 20, 12, "{#ffce87}" .. tr("bet_warning"))
        state.bet_drawing = nil
        summary(panel)
    end

    function bet.change(arg)
        local panel = ui.GetFrame(id):GetChild("options")
        local v, dirty = values(panel)
        local changes = {}
        if arg == "bet_save" then
            if not v then return end
            for _, key in ipairs(bet.fields) do changes[#changes + 1] = {key = key, after = v[key]} end
        elseif arg == "bet_enabled" or arg == "bet_first" or arg == "bet_second" or arg == "auto_gacha" then
            -- Never arm a new sequence while the user is entering numbers.
            if dirty and not prefs[arg] then return end
            changes[1] = {key = arg, after = not prefs[arg]}
        else return end
        bet.cancel()
        state.bet_idle, state.bet_note = nil, nil
        if not commit_changes(changes) then
            state.bet_error = true
            return
        end
        state.bet_error = nil
        if arg == "bet_save" then state.bet_dirty = nil end
        refresh({"auto_gacha"})
    end
end

function gauges.save_size(value)
    value = math.max(gauges.min_size, math.min(gauges.max_size, value))
    if not state.left_map and value ~= prefs.percent_size then
        commit_changes({{key = "percent_size", after = value}})
    end
    -- A failed write leaves prefs intact. Always repaint from committed settings.
    gauges.preview_size(nil)
    state.percent_sync = true
end

function gauges.size_row(panel, mutable)
    local value = state.percent_preview or prefs.percent_size
    fixed_label(panel, "percent_title", 9, 236, 115, 25, 12, tr("percent_size"))
    local function configure()
        local frame = ui.GetFrame(id)
        if not (mutable and frame.RunUpdateScript and mouse and mouse.IsLBtnPressed) then return false end
        local bar = rd_control(panel, "slidebar", "percent_slider", 156, 235, 95, 27)
        if not bar.GetLevel then return false end
        bar:SetSkinName("slidebar")
        bar:SetMinSlideLevel(0)
        bar:SetMaxSlideLevel(gauges.max_size - gauges.min_size)
        bar:SetLevel(value - gauges.min_size)
        bar:EnableHitTest(1)
        bar:ShowWindow(1)
        if not state.percent_slider then frame:RunUpdateScript("MINI_ADDONS_RD_PERCENT_TICK", 0.03) end
        return true
    end
    if state.percent_slider == nil or (state.percent_slider and state.percent_sync) then
        local ok, ready = pcall(configure)
        state.percent_slider = ok and ready
        if not state.percent_slider then hide(panel, "percent_slider") end
    end
    state.percent_sync = nil
    action(panel, "percent_minus", 126, 236, 26, 25, "−", "percent_minus"):SetEnable(
        mutable and value > gauges.min_size and 1 or 0)
    action(panel, "percent_plus", 282, 236, 26, 25, "+", "percent_plus"):SetEnable(
        mutable and value < gauges.max_size and 1 or 0)
    fixed_label(panel, "percent_value", state.percent_slider and 252 or 202, 236, 29, 25, 14, tostring(value), "center")
end

function gauges.render(panel, mutable)
    local self_hint = status.relic_gauge
    local other_hint = state.gauge_other_hint
    if self_hint == "wait_colony" then other_hint = self_hint end
    if prefs.paused then self_hint, other_hint = "paused", "paused" end
    local function tip(reason)
        if not reason then return "" end
        return tr("gauges") .. "{nl}" .. tr(reason)
    end
    fixed_label(panel, "own_header", 151, 4, 74, 23, 13, "{#ffe198}" .. tr("gauge_self"), "center")
    fixed_label(panel, "other_header", 234, 4, 74, 23, 13, "{#ffe198}" .. tr("gauge_other"), "center")
    mark(panel, "rule", px(10), px(27), px(298), 1, "68D0C8B6")
    for i, row in ipairs(gauges.rows) do
        local key = row[1]
        local y = 31 + (i - 1) * 27
        fixed_label(panel, "row_" .. i, 9, y, 140, 23, 13, tr(key))
        local a, b = (i - 1) * 2 + 1, i * 2
        local function relevant(hint)
            if hint == "gauge_shield" then return key == "gauge_marks" end
            if hint == "gauge_ratio" or hint == "gauge_mgt" then return key == "gauge_values" end
            if hint == "gauge_nexus" then return key == "gauge_marks" or key == "gauge_values" end
            if hint == "wait_relic" or hint == "wait_rp" or hint == "held" then return key == "relic_gauge" end
            return true
        end
        local function toggle(n, k, x, reason)
            local hint = prefs[k] and relevant(reason) and tip(reason) or ""
            if key == "gauge_percent" and prefs[k] and state[k .. "_hint"] then
                hint = tip(state[k .. "_hint"])
            end
            local c = render_switch(panel, n, y, k, mutable, x, hint)
            if hint == "" and row[3] then
                c:SetTextTooltip(font(13) .. tr(key == "gauge_values" and "gauge_ratio"
                    or key == "gauge_percent" and "gauge_percent_tip" or "gauge_hint"))
            end
        end
        toggle(a, row[2], 151, self_hint)
        if row[3] then toggle(b, row[3], 234, other_hint) end
    end
    fixed_label(panel, "absent", 234, 139, 74, 23, 13, "{#94a4a6}—", "center")
    mark(panel, "gauge_rule", px(10), px(167), px(298), 1, "68D0C8B6")
    fixed_label(panel, "label_title", 9, 176, 60, 23, 13, tr("gauge_label"))
    segments(panel, "gauge_label_", gauges.labels, prefs.gauge_label, 72, 174, mutable, 11,
        function(code) return language_names[languages[code]] or tr("gauge_" .. code) end)
    for _, code in ipairs(gauges.labels) do
        panel:GetChild("gauge_label_" .. code):SetTextTooltip(font(13) .. tr("gauge_label_tip"))
    end
    fixed_label(panel, "limit_title", 9, 208, 140, 23, 13, tr("gauge_limit"))
    segments(panel, "revenge_limit_", {34, 44}, prefs.revenge_limit, 151, 206, mutable, 13,
        function(limit) return limit .. "%" end)
    gauges.size_row(panel, mutable)
    fixed_label(panel, "legend", 6, 266, 306, 22, 12, string.format(tr("gauge_note"), prefs.revenge_limit), "center")
end

-- The summary button remains usable even when the detail switch is waiting.
function coexist.summary(b, key, value, hint, wide, error_state)
    local reason = coexist.notice(key)
    local tip = reason and coexist.tip(reason) or hint or ""
    if reason and not error_state then value = coexist.caption(reason, true) end
    fixed_label(b, "summary", wide and 147 or 208, 1, wide and 122 or 61, 22, 13, value, "right")
    b:SetTextTooltip(tip ~= "" and font(13) .. tip or "")
end

local function render_tabs(panel, mutable)
    local page = pages[state.tab or 1]
    local left, right = px(8), px(310)
    mark(panel, "tab_rule", left, px(30), right - left, 1, "68D0C8B6")
    for i, p in ipairs(pages) do
        local x = left + math.floor((right - left) * (i - 1) / #pages)
        local edge = left + math.floor((right - left) * i / #pages)
        local tab = underline_tab(panel, "page_" .. i, x, px(3), edge, px(28),
            tr(p[1]), "tab" .. i, p == page, "tab_line", px(29), px(7))
        tab:SetEnable(mutable and 1 or 0)
    end
    for _, key in ipairs(keys) do hide(panel, "name_" .. key) end
    hide(panel, "buff_details")
    hide(panel, "reward_details")
    hide(panel, "coin_details")
    hide(panel, "boss_details")
    hide(panel, "goddess_details")
    hide(panel, "gauge_details")
    if page[1] == "content" or page[1] == "equipment" then
        local coin = page[1] == "equipment"
        local name = coin and "coin_details" or "reward_details"
        local b = action(panel, name, 10, 34 + (#page - 1) * 26, 298, 23, "", name, true)
        rd_label(b, "caption", 0, 1, 202, 22, 14, tr(coin and "coins" or "rewards"))
        if coin then
            local value = state.coin_error and "{#ffce87}!" or on_off(prefs.coin_use)
            coexist.summary(b, "coin_use", value, nil, false, state.coin_error)
        else
            coexist.summary(b, prefs.keep_first and "keep_first" or "weekly_boss_reward", "")
        end
        rd_label(b, "arrow", 278, 0, 20, 22, 15, "{#ffe6a1}›")
        b:SetEnable(mutable and 1 or 0)
    end
    for row = #page, max_rows do
        for _, scale in ipairs(scales) do hide(panel, "toggle_" .. scale .. "_" .. row) end
        hide(panel, "plain_" .. row)
    end
    for i = 2, #page do
        local key = page[i]
        local y = 34 + (i - 2) * 26
        if page[1] == "buttons" and i > 3 then y = y + 26 end
        local text = tr(key)
        if key == "auto_zoom" then text = text .. "  " .. prefs.zoom end
        if key == "relic_gauge" or key == "boss_entry" then
            local gauge = key == "relic_gauge"
            local name = gauge and "gauge_details" or "boss_details"
            local b = action(panel, name, 10, y, 298, 23, "", name, true)
            rd_label(b, "caption", 0, 1, 198, 22, 14, gauge and tr("gauges") or text)
            local active = prefs[key]
            if gauge then
                for _, field in ipairs(gauges.fields) do active = active or prefs[field] end
            end
            coexist.summary(b, key, on_off(active), tr(gauge and "gauge_hint" or "boss_show"))
            rd_label(b, "arrow", 278, 0, 20, 22, 15, "{#ffe6a1}›")
            b:SetEnable(mutable and 1 or 0)
            for _, scale in ipairs(scales) do hide(panel, "toggle_" .. scale .. "_" .. (i - 1)) end
            hide(panel, "plain_" .. (i - 1))
        elseif key == "auto_gacha" then
            local b = action(panel, "goddess_details", 10, y, 298, 23, "", "goddess_details", true)
            rd_label(b, "caption", 0, 1, 144, 22, 14, tr("goddess"))
            local summary = state.bet_error and tr("failed") or auto_bet() and tr("bet_auto")
                or prefs.auto_gacha and tr("bet_only") or "OFF"
            coexist.summary(b, key, "{#b9d9ef}" .. summary, nil, true, state.bet_error)
            rd_label(b, "arrow", 278, 0, 20, 22, 15, "{#ffe6a1}›")
            b:SetEnable(mutable and 1 or 0)
            for _, scale in ipairs(scales) do hide(panel, "toggle_" .. scale .. "_" .. (i - 1)) end
            hide(panel, "plain_" .. (i - 1))
        elseif key == "party_buff" then
            local b = action(panel, "buff_details", 10, y, 218, 23, "", "buff_details", true)
            rd_label(b, "caption", 0, 1, 190, 22, 14, text)
            rd_label(b, "arrow", 194, 0, 20, 22, 15, "{#ffe6a1}›")
            b:SetEnable(mutable and 1 or 0)
        else
            local width = key == "auto_zoom" and 132 or 218
            rd_label(panel, "name_" .. key, 10, y + 1, width, 22, 14, text)
        end
        if key ~= "auto_gacha" and key ~= "relic_gauge" and key ~= "boss_entry" then
            render_switch(panel, i - 1, y, key, mutable)
        end
    end
    for i, arg in ipairs({"minus", "plus"}) do
        local c = action(panel, arg, 148 + (i - 1) * 40, 34, 38, 23, i == 1 and "-" or "+", arg)
        c:ShowWindow(page[1] == "hud" and 1 or 0)
        c:SetEnable(mutable and 1 or 0)
    end
    render_size(panel, "channel_", prefs.channel_scale, language == 2 and 94 or 122,
        page[1] == "hud" and 35 + (#page - 1) * 26, mutable)
    launcher.size_row(panel, page[1] == "buttons", mutable)
end

function launcher.size_row(panel, show, mutable)
    if not show then
        for _, key in ipairs({"shop_size", "shop_value", "shop_smaller", "shop_larger"}) do hide(panel, key) end
        return
    end
    local y = 34 + 2 * 26
    fixed_label(panel, "shop_size", 20, y, 164, 23, 14, tr("shop_size"))
    fixed_label(panel, "shop_value", 217, y, 58, 23, 14, prefs.shop_size .. " px", "center")
    for i, key in ipairs({"shop_smaller", "shop_larger"}) do
        if shop_sizes[prefs.shop_size][key] then
            local image = i == 1 and "btn_worldmap_zoomout" or "btn_worldmap_zoomin"
            local exists = ui.IsImageExist and ui.IsImageExist(image)
            local n = px(21)
            local caption = exists and exists ~= 0 and "{img " .. image .. " " .. n .. " " .. n .. "}"
                or (i == 1 and "−" or "+")
            action(panel, key, i == 1 and 185 or 276, y, 31, 23, caption, key, true):SetEnable(mutable and 1 or 0)
        else
            hide(panel, key)
        end
    end
end

-- Reuse the same native switch controls as the tabs. Clear the previous
-- panel contents only when crossing the boundary between these views.
local function render_options(panel, mutable, detail)
    local entering = state.options_view ~= detail
    if entering then
        for i = 0, panel:GetChildCount() - 1 do panel:GetChildByIndex(i):ShowWindow(0) end
        state.options_view = detail
    end
    if detail == "gauges" then return gauges.render(panel, mutable and not state.read_only) end
    if detail == "goddess" then return bet.render(panel, mutable and not state.read_only, entering) end
    if not detail then return render_tabs(panel, mutable) end
    local last = prefs.reward_week == "previous"
    local can_edit = mutable and not state.read_only
    if detail == "boss" then
        for row, key in ipairs({"boss_entry", "boss_skip", "boss_skip_quest"}) do
            local y = 8 + (row - 1) * 34
            rd_label(panel, "name_" .. key, 10, y + 1, 218, 22, 14, tr(row == 1 and "boss_show" or key))
            local switch = render_switch(panel, row, y, key, can_edit and (row == 1 or prefs.boss_entry))
            if row > 1 then switch:SetTextTooltip(font(13) .. tr("boss_quest_hint")) end
        end
        rd_label(panel, "boss_note", 10, 111, 298, 21, 13, "{#ffe6a1}" .. tr("boss_hint"))
        return
    end
    if detail == "coins" then
        local all = prefs.coin_scope == "all"
        rd_label(panel, "coin_switch", 10, 7, 218, 22, 14, tr("coin_use"))
        render_switch(panel, 1, 6, "coin_use", can_edit)
        rd_label(panel, "coin_scope", 10, 36, 78, 22, 14, tr("coin_scope"))
        choice(panel, "coin_new", 90, 34, 109, tr("coin_new"), not all)
        choice(panel, "coin_all", 199, 34, 109, tr("coin_all"), all)
        for _, name in ipairs({"coin_new", "coin_all"}) do panel:GetChild(name):SetEnable(can_edit and 1 or 0) end
        rd_label(panel, "coin_target", 10, 64, 298, 19, 13, "{#ffe6a1}" .. tr("coin_target"))
        rd_label(panel, "coin_hint", 10, 84, 298, 19, 12, tr(all and "coin_all_hint" or "coin_new_hint"))
        rd_label(panel, "coin_more", 10, 104, 298, 19, 12, tr(all and "coin_close_hint" or "coin_mix_hint"))
        local note = state.coin_error and "coin_stopped" or prefs.paused and "paused" or not all and "coin_close_hint"
        rd_label(panel, "coin_note", 10, 124, 298, 19, 12, note and "{#ffce87}" .. tr(note) or "")
        return
    end
    rd_label(panel, "auto_label", 10, 7, 218, 22, 14, tr("weekly_boss_reward"))
    render_switch(panel, 1, 6, "weekly_boss_reward", can_edit)
    rd_label(panel, "week_label", 10, 36, 105, 22, 14, tr("reward_week"))
    choice(panel, "week_previous", 120, 34, 94, tr("previous"), last)
    choice(panel, "week_current", 214, 34, 94, tr("current_week"), not last)
    for _, name in ipairs({"week_previous", "week_current"}) do
        panel:GetChild(name):SetEnable(can_edit and 1 or 0)
    end
    rd_label(panel, "week_hint", 10, 59, 298, 20, 12, "{#b9d9ef}" .. tr(last and "claim_previous" or "claim_current"))
    rd_label(panel, "keep_label", 10, 82, 218, 22, 14, tr("keep_first"))
    render_switch(panel, 2, 81, "keep_first", can_edit)
    rd_label(panel, "keep_hint", 10, 105, 298, 18, 12, "{#b9d9ef}" .. tr("claim_keep"))
    local message = prefs.paused and "paused" or state.reward_note or coexist.notice("keep_first")
        or coexist.notice("weekly_boss_reward")
        or (prefs.weekly_boss_reward and "claim_entry" or "claim_manual")
    rd_label(panel, "reward_status", 10, 124, 298, 20, 12, "{#ffe6a1}" .. tr(message))
end

local function render_settings(panel)
    render_size(panel, "", prefs.ui_scale, 86, 6, true)
    rd_label(panel, "language", 10, 43, 74, 22, 14, tr("ui_language"))
    segments(panel, "lang_", {"auto", "ja", "en", "ko"}, prefs.ui_language, 86, 39, not state.read_only, 13,
        function(code) return language_names[languages[code]] or tr("lang_auto") end)
    for i, arg in ipairs({"reset", "import", "pause"}) do
        local y = 71 + (i - 1) * 33
        local text = arg == "pause" and ("{#ffd9a6}" .. tr(prefs.paused and "resume" or "pause")) or tr(arg)
        mark(panel, "rule_" .. i, px(10), px(y), px(298), 1, "49D0C8B6")
        local c = action(panel, arg, 10, y + 1, 298, 31, "", arg, true)
        local available = arg ~= "import" or next(state.sources) ~= nil
        local color = available and "" or "{#93989d}"
        rd_label(c, "caption", 1, 5, 270, 22, 14, color .. text)
        if arg ~= "pause" then
            rd_label(c, "arrow", 274, 4, 20, 22, 15, available and "{#ffe6a1}›" or "")
        end
        if arg == "import" then
            c:SetEnable(available and 1 or 0)
            c:SetTextTooltip(available and "" or font(14) .. tr(state.read_only and "invalid" or "missing"))
        end
    end
end

local function render_prompt(panel)
    local title, detail, left, right
    if state.view == "welcome" then
        title, detail = "welcome", "welcome_detail"
        left, right = {"fresh", "fresh"}, {"import", "import"}
    elseif state.view == "choose" then
        title, detail = "choose", "choose_detail"
        left, right = {"original", "original"}, {"p", "p"}
    else
        title, detail = "confirm_reset", "reset_targets"
        left, right = {"cancel", "cancel"}, {"reset", "confirm_reset"}
    end
    rd_label(panel, "title", 12, 14, 294, 24, 15, "{#ffdf96}" .. tr(title))
    rd_label(panel, "detail", 12, 55, 294, 24, 13, tr(detail))
    action(panel, "first", 10, 101, 145, 29, tr(left[1]), left[2])
    action(panel, "second", 163, 101, 145, 29, "{#fff1be}" .. tr(right[1]), right[2])
end

local function review_extra()
    if not state.buff_preview then return 0 end
    return state.buff_scope and 76 or 46
end

local function review_height()
    return math.max(142, 72 + 24 * math.min(#state.changes, 6)) + review_extra()
end

local function render_review(panel)
    local count = #state.changes
    local h = review_height()
    local title = tr(state.source) .. "  (" .. count .. ")"
    rd_label(panel, "summary", 10, 8, 124, 22, 14, "{#ffdf96}" .. title)
    rd_label(panel, "preview", 140, 8, 168, 22, 13, tr("preview"))
    local extra, preview = review_extra(), state.buff_preview
    for _, name in ipairs({"buff_scope", "buff_everything"}) do
        hide(panel, name)
        hide(panel, name .. "_fill")
    end
    hide(panel, "counts")
    hide(panel, "note")
    if state.buff_scope then
        choice(panel, "buff_everything", 10, 32, 149, tr("buff_everything"), not state.buff_only)
        choice(panel, "buff_scope", 159, 32, 149, tr("buff_scope"), state.buff_only)
    end
    if preview then
        local text = preview.count and string.format(tr("buff_counts"), preview.count, preview.skipped) or tr("buff_skip")
        rd_label(panel, "counts", 10, extra - 14, 298, 21, 13, "{#ffdf96}" .. text)
        if preview.count then
            rd_label(panel, "note", 10, extra + 8, 298, 21, 13,
                tr(preview.count > 0 and "buff_note" or "buff_none"))
        end
    end
    local list = rd_control(panel, "groupbox", "changes", 6, 32 + extra, 306, h - 72 - extra)
    -- Keep the scroll position on background status refreshes.
    if state.drawn ~= state.changes then
        list:RemoveAllChild()
        list:SetSkinName("None")
        list:EnableScrollBar(count > 6 and 1 or 0)
        if count > 6 then list:SetScrollBarSkinName("tos_renewal_vscroll") end
        for i, change in ipairs(state.changes) do
            local zoom = change.key == "zoom"
            local before = zoom and tostring(change.before) or on_off(change.before)
            local after = zoom and tostring(change.after) or on_off(change.after)
            if change.key == "party_ids" then
                before, after = tostring(preview.previous), tostring(preview.count)
            end
            local y = (i - 1) * 24
            rd_label(list, "key_" .. i, 4, y, 192, 22, 13, tr(zoom and "zoom_value" or change.key))
            rd_label(list, "diff_" .. i, 198, y, 84, 22, 13, before .. " → " .. after)
        end
        if count == 0 then rd_label(list, "same", 4, 12, 282, 22, 14, tr("same")) end
        list:UpdateData()
        list:SetScrollPos(0)
        state.drawn = state.changes
    end
    action(panel, "cancel", 10, h - 35, 145, 28, tr("cancel"), "cancel")
    local apply = action(panel, "apply", 163, h - 35, 145, 28, "{#fff1be}" .. tr(state.buff_only and "apply_buffs" or "apply"), "apply")
    apply:ShowWindow(count > 0 and 1 or 0)
end

local function main_view()
    if state.percent_preview then gauges.preview_size(nil) end
    state.percent_slider, state.percent_sync = nil, nil
    state.bet_dirty = nil
    if state.editor then hide_picker() end
    state.view, state.sources, state.origin, state.source = nil, nil, nil, nil
    state.changes, state.drawn, state.retry = nil, nil, nil
    state.buff_preview, state.buff_scope, state.buff_only = nil, nil, nil
end

local function render_header(frame, mutable)
    local main = not state.view
    local reason = state.duplicate and "duplicate" or not state.ready and "loading"
        or state.retry and "retry" or state.read_only and "invalid" or state.unsaved and "unsaved"
        or main and prefs.paused and "paused" or main and state.p_reason
    local title = main and "RD Mini Addons   v1.3.0"
        or state.view == "boss" and tr("boss_entry")
        or state.view == "gauges" and tr("gauges")
        or state.view == "coins" and tr("coins")
        or state.view == "goddess" and tr("goddess")
        or state.view == "rewards" and tr("rewards")
        or state.view == "settings" and tr("settings")
        or state.view == "reset" and tr("reset") or tr("import")
    local resume = main and prefs.paused and mutable
    rd_label(frame, "headline", 18, 6, resume and 160 or main and 235 or 207, 21, reason and 12 or 13,
        reason and "{#ffce87}" .. tr(reason) or "{#b9d9ef}" .. title)
    if resume then
        action(frame, "resume", 182, 0, 72, 28, "{#9ff2c5}{ul}" .. tr("resume"), "resume", true)
    end
    if not mutable then return end
    if main then
        local n = px(18)
        local gear = action(frame, "gear", 258, 0, 28, 28, "{img option_icon " .. n .. " " .. n .. "}", "gear", true)
        gear:SetTextTooltip(font(14) .. tr("gear"))
    else
        action(frame, "back", 230, 0, 56, 28, "{#ffe6a1}{ul}" .. tr("back"), "back", true)
    end
end

local function render()
    local frame = ui.GetFrame(id)
    if not frame then return end
    state.redraw = nil
    if state.editor then
        local ok, err = pcall(show_picker, state.editor)
        if ok then
            frame:ShowWindow(0)
            return
        end
        print("[RD Mini Addons] Cannot open party buff picker: " .. tostring(err))
        main_view()
    end
    local expanded = state.expanded
    for _, name in ipairs({"headline", "gear", "back", "resume", "options", "settings", "prompt", "review"}) do
        hide(frame, name)
    end
    -- Keep the frame's deferred gauge, party and equipment updates running
    -- without leaving any visible controls or mouse targets on the HUD.
    state.idle = not expanded and state.menu and not state.duplicate and not prefs.paused
    local grip, open = frame:GetChild("grip"), frame:GetChild("open")
    local visible = state.idle and 0 or 1
    grip:ShowWindow(visible)
    open:ShowWindow(visible)
    frame:EnableHitTest(visible)
    frame:EnableHittestFrame(visible)
    if frame:IsVisible() == 0 then frame:ShowWindow(1) end
    if state.idle then
        frame:SetSkinName("None")
        frame:Resize(1, 1)
        return
    end
    frame:SetSkinName("chat_window")
    local page = pages[state.tab or 1]
    local height = state.view == "review" and review_height() or state.view == "settings" and 175
        or state.view == "gauges" and 293 or state.view == "goddess" and 220 or (state.view == "rewards" or state.view == "coins") and 148 or state.view and 142
        or 38 + 26 * (#page - 1) + (page[1] == "hud" and 30
            or (page[1] == "content" or page[1] == "equipment" or page[1] == "buttons") and 26 or 0)
    -- A single key for the whole tab replaces the per-row explanation bands.
    local legend = expanded and not state.view and state.p_detected
    if legend then height = height + 25 end
    local scrolling = expanded and px(height + 30) > ui.GetClientInitialHeight()
    local viewport = scrolling and math.floor(ui.GetClientInitialHeight() * 100 / prefs.ui_scale) - 31 or height
    frame:Resize(px(expanded and 318 or 94), px(expanded and (viewport + 30) or 28))
    -- Anchor the default header to the tallest tab so switching tabs never moves it.
    local center = expanded and state.menu
    place_window(frame, prefs.x or (center and (ui.GetClientInitialWidth() - frame:GetWidth()) / 2 or 16),
        prefs.y or (center and (ui.GetClientInitialHeight() - px(354)) / 2 or 490), "")
    fit(grip, 0, 0, px(14), px(28))
    grip:SetText(font(13) .. "{#9adffd}||")
    fit(open, px(expanded and 290 or 14), px(1), px(expanded and 26 or 78), px(26))
    open:SetText(font(14) .. (expanded and "×" or state.duplicate and "Mini !" or prefs.paused and "Mini II" or "RD Mini"))
    open:SetTextTooltip(font(14) .. tr(expanded and "close_panel" or state.duplicate and "duplicate"
        or prefs.paused and "paused" or "drag"))
    if not expanded then return end
    local mutable = state.ready and not state.duplicate
    render_header(frame, mutable)
    local view = state.view
    local name = (not view or view == "gauges" or view == "rewards" or view == "goddess" or view == "coins"
        or view == "boss") and "options"
        or (view == "settings" or view == "review") and view or "prompt"
    local panel = rd_control(frame, "groupbox", name, 0, 29, 318, viewport)
    panel:SetSkinName("blackbox_op_80")
    panel:EnableScrollBar(scrolling and 1 or 0)
    panel:ShowWindow(1)
    if name == "options" then
        local changed = state.options_view ~= (view or false) or state.p_tab ~= state.tab
        state.p_tab = state.tab
        render_options(panel, mutable, view or false)
        if legend then
            mark(panel, "p_rule", px(10), px(height - 25), px(298), 1, "68D0C8B6")
            fixed_label(panel, "p_legend", 6, height - 24, 306, 21, 12,
                "{#ffce87}" .. tr("p_legend"), "center")
        else
            hide(panel, "p_rule")
            hide(panel, "p_legend")
        end
        if changed or not scrolling then panel:SetScrollPos(0) end
    elseif view == "settings" then render_settings(panel)
    elseif view == "review" then render_review(panel)
    else render_prompt(panel) end
end

-- Read the native control only while the gauge page is open. Preview values
-- never enter the settings table, even if another feature saves during a drag.
function MINI_ADDONS_RD_PERCENT_TICK()
    if not state.percent_slider or not state.expanded or state.view ~= "gauges" or state.left_map
        or state.duplicate or state.read_only then return 0 end
    local frame = ui.GetFrame(id)
    local panel = frame and frame:GetChild("options")
    local bar = panel and panel:GetChild("percent_slider")
    if bar then AUTO_CAST(bar) end
    local ok, level = pcall(bar and bar.GetLevel, bar)
    if not ok or type(level) ~= "number" or level < 0 or level > gauges.max_size - gauges.min_size then
        state.percent_slider = false
        gauges.preview_size(nil)
        if panel then hide(panel, "percent_slider") end
        render()
        return 0
    end
    local size = gauges.min_size + math.floor(level + 0.5)
    if mouse.IsLBtnPressed() == 0 then
        if state.percent_preview or size ~= prefs.percent_size then
            gauges.save_size(size)
            render()
        end
    elseif size ~= (state.percent_preview or prefs.percent_size) then
        gauges.preview_size(size)
        fixed_label(panel, "percent_value", 252, 236, 29, 25, 14, tostring(size), "center")
    end
    return 1
end

function MINI_ADDONS_RD_SHOP(_, ctrl, arg)
    if not state.active or state.left_map or not state.shop_layout or coexist.blocked("market_display") then return end
    MINI_ADDONS_RD_SHOP_FACE(nil, ctrl, "over")
    local shop = shops[tonumber(arg)]
    if shop and shop_menu() and shops_allowed() and type(_G[shop[2]]) == "function" then
        _G[shop[2]]()
    end
end

local function offer_import()
    if state.expanded and state.new_account and state.ready and not state.duplicate then
        state.new_account = false
        local available = sources()
        if next(available) then
            state.sources, state.view = available, "welcome"
        end
    end
end

function MINI_ADDONS_RD_ESCAPE()
    state.storage = nil
    if state.builds and state.builds.open then return MINI_ADDONS_RD_BUILDS(nil, nil, "close") end
    if state.editor then
        main_view()
        render()
    end
end

function MINI_ADDONS_RD_PANEL()
    if state.editor then return MINI_ADDONS_RD_ESCAPE() end
    state.expanded = not state.expanded
    if state.expanded then
        coexist.sync()
        launcher.register()
    end
    main_view()
    offer_import()
    render()
end

function MINI_ADDONS_RD_OPEN()
    if not state.started or state.left_map then return end
    if not state.expanded then return MINI_ADDONS_RD_PANEL() end
    launcher.register()
    local window = ui.GetFrame(state.editor and picker_id or id)
    if window then window:ShowWindow(1) end
end

function MINI_ADDONS_RD_REGISTER()
    if not state.started or state.left_map then return end
    local previous = state.menu
    state.p_map_ready = true
    launcher.register()
    if previous ~= state.menu and not state.expanded then render() end
end

function MINI_ADDONS_RD_MOVED(frame)
    if not state.ready or state.duplicate or state.editor or state.idle then return end
    save_drag(frame, "")
end

local function reset_positions()
    prefs.x, prefs.y, prefs.daily_x, prefs.daily_y = nil, nil, nil, nil
    prefs.shop_x, prefs.shop_y, state.shop_layout = nil, nil, nil
    state.daily_placed = false
    prefs.record_x, prefs.record_y = nil, nil
    prefs.channel_x, prefs.channel_y, state.channel_layout = nil, nil, nil
    local record = ui.GetFrame("raid_record")
    if state.record and record and record:GetUserValue("MINI_RD_RECORD") == "yes" then
        position_record(record, state.record)
    end
end

local function both_sources()
    return state.sources.original and state.sources.p
end

local function go_back(cancel)
    state.retry, state.changes, state.drawn, state.source = nil, nil, nil, nil
    if state.view == "review" and not cancel and both_sources() then
        state.view = "choose"
    elseif state.view == "review" or state.view == "choose" then
        state.view = state.origin
    elseif state.view == "reset" then
        state.view = "settings"
    else
        main_view()
    end
end

function MINI_ADDONS_RD_ACTION(_, ctrl, arg)
    if not state.ready or state.duplicate or not state.expanded then return end
    local view = state.view
    local tab = tonumber(arg:match("^tab(%d+)$"))
    local scale = tonumber(arg:match("^scale_(%d+)$"))
    local channel_scale = tonumber(arg:match("^channel_scale_(%d+)$"))
    if not view then
        if tab and pages[tab] then
            state.tab = tab
            return render()
        elseif arg == "gauge_details" and (state.tab or 1) == 1 then
            state.view = "gauges"
            return render()
        elseif arg == "goddess_details" and state.tab == 2 then
            state.view = "goddess"
            return render()
        elseif arg == "boss_details" and state.tab == 3 then
            state.view = "boss"
            return render()
        elseif arg == "coin_details" and state.tab == 5 then
            state.view = "coins"
            return render()
        elseif arg == "reward_details" and state.tab == 4 then
            state.view = "rewards"
            return render()
        elseif arg == "buff_details" and (state.tab or 1) == 1 then
            open_picker()
            return render()
        elseif arg == "gear" then
            state.sources, state.view = sources(), "settings"
            return render()
        elseif arg == "resume" and prefs.paused then
            prefs.paused = false
        elseif channel_scale and state.tab == 2 then
            if not valid_scale(channel_scale) or channel_scale == prefs.channel_scale then return end
            prefs.channel_scale = channel_scale
        elseif state.tab == 3 and shop_sizes[prefs.shop_size][arg] then
            prefs.shop_size = shop_sizes[prefs.shop_size][arg]
            save()
            refresh({"market_display"})
            return render()
        elseif (arg == "minus" or arg == "plus") and state.tab == 2 then
            prefs.zoom = math.max(1, math.min(700, prefs.zoom + (arg == "minus" and -10 or 10)))
        elseif arg == "solodun_reward" then
            if state.tab ~= 4 or state.read_only then return render() end
            if commit_changes({{key = arg, after = not prefs.solodun_reward}}) then
                state.solo_failed = nil
            else
                state.solo_failed = "solo_save"
            end
            refresh({arg})
            return render()
        elseif arg == "status_upgrade" then
            if state.tab ~= 5 or state.read_only then return render() end
            if not commit_changes({{key = arg, after = not prefs.status_upgrade}}) then
                state.upgrade_save_failed = true
            else
                state.upgrade_save_failed = nil
            end
            refresh({arg})
            return render()
        elseif arg == "rp_charge" then
            if state.tab ~= 4 or state.read_only then return render() end
            if not commit_changes({{key = arg, after = not prefs.rp_charge}}) then
                state.rp_save_failed = true
            else
                state.rp_save_failed = nil
            end
            refresh({"rp_charge"})
            return render()
        elseif features[arg] and arg ~= "auto_gacha" and arg ~= "relic_gauge" and arg ~= "boss_entry" then
            prefs[arg] = not prefs[arg]
        else
            return
        end
    elseif arg == "back" or arg == "cancel" then
        go_back(arg == "cancel")
        return render()
    elseif view == "boss" and not state.read_only then
        if arg == "boss_entry" or prefs.boss_entry and (arg == "boss_skip" or arg == "boss_skip_quest") then
            if commit_changes({{key = arg, after = not prefs[arg]}}) then refresh({"boss_entry"}) end
        end
        return render()
    elseif view == "gauges" and not state.read_only then
        if arg == "percent_minus" or arg == "percent_plus" then
            gauges.save_size(prefs.percent_size + (arg == "percent_plus" and 1 or -1))
            return render()
        end
        local key, value = arg, not prefs[arg]
        local limit = tonumber(arg:match("^revenge_limit_(%d+)$"))
        local code = arg:match("^gauge_label_(%a+)$")
        if limit == 34 or limit == 44 then
            key, value = "revenge_limit", limit
        elseif code == "off" or code == "shared" or languages[code] then
            key, value = "gauge_label", code
        else
            local known = arg == "relic_gauge"
            for _, field in ipairs(gauges.fields) do known = known or arg == field end
            if not known then return end
        end
        if value ~= prefs[key] and commit_changes({{key = key, after = value}}) then
            if status.relic_gauge == "failed" then stop("relic_gauge") end
            refresh({"relic_gauge"})
        end
        return render()
    elseif view == "goddess" and not state.read_only then
        bet.change(arg)
        return render()
    elseif view == "coins" and not state.read_only then
        coins.change(arg)
        return render()
    elseif view == "rewards" and not state.read_only then
        if arg == "weekly_boss_reward" or arg == "keep_first" then
            prefs[arg] = not prefs[arg]
        elseif arg == "week_previous" or arg == "week_current" then
            local week = arg:sub(6)
            if prefs.reward_week == week then return end
            prefs.reward_week = week
        else
            return
        end
        rewards.cancel()
    elseif view == "buffs" then
        edit_buffs(arg)
        return render()
    elseif view == "review" and state.buff_scope and (arg == "buff_scope" or arg == "buff_everything") then
        state.retry = nil
        review(state.source, arg == "buff_scope")
        return render()
    elseif arg == "import" and (view == "welcome" or view == "settings") then
        if not next(state.sources) then return end
        state.origin, state.retry = view, nil
        if both_sources() then state.view = "choose"
        else review(state.sources.original and "original" or "p") end
        return render()
    elseif view == "choose" and (arg == "original" or arg == "p") then
        review(arg)
        return render()
    elseif view == "welcome" and arg == "fresh" then
        if commit_changes({}) then main_view() end
        return render()
    elseif view == "review" and arg == "apply" and #state.changes > 0 then
        if commit_changes(state.changes) then
            main_view()
            refresh()
        end
        return render()
    elseif view == "settings" and arg:match("^lang_") then
        local code = arg:sub(6)
        if state.left_map or tostring(session.loginInfo.GetAID()) ~= state.aid then return end
        if state.read_only or code == prefs.ui_language or (code ~= "auto" and not languages[code]) then return end
        -- A language change only repaints RD. Never restart gameplay features.
        if commit_changes({{key = "ui_language", after = code}}) then
            select_language(code)
        end
        return render()
    elseif view == "settings" and scale then
        if not valid_scale(scale) or scale == prefs.ui_scale then return end
        prefs.ui_scale = scale
    elseif view == "settings" and arg == "pause" then
        prefs.paused = not prefs.paused
        state.coins, state.coin_entry = nil, nil
        rewards.cancel()
        main_view()
    elseif view == "settings" and arg == "reset" then
        state.view = "reset"
        return render()
    elseif view == "reset" and arg == "confirm_reset" then
        reset_positions()
        main_view()
    else
        return
    end
    save()
    refresh(scale and {"daily_quest"} or channel_scale and {"channel_info"} or nil)
    render()
end

function MINI_ADDONS_RD_SEARCH()
    if state.view == "buffs" then MINI_ADDONS_RD_ACTION(nil, nil, "search") end
end

local function duplicate()
    return type(_G.MINI_ADDONS_ON_INIT) == "function"
end

local function start()
    local aid = tostring(session.loginInfo.GetAID())
    if not aid:match("^%d+$") or aid == "0" then return end
    state.aid = aid
    state.path = "../addons/mini_addons_rd/" .. aid .. ".json"
    state.duplicate = duplicate()
    if not state.duplicate then
        local ok, valid = pcall(load_prefs)
        state.read_only = not ok or not valid
    end
    select_language(prefs.ui_language)
    state.ready = true
    state.reward_entry = prefs.weekly_boss_reward and not prefs.paused and not state.read_only
    state.coin_entry = prefs.coin_use and prefs.coin_scope == "all" and not prefs.paused and not state.read_only
    offer_import()
    refresh()
    pcall(remember_party)
    render()
end

-- The HUD may receive a party message after RD. Coalesce bursts into one
-- pass after the native layout has run, without replacing any party handlers.
function MINI_ADDONS_RD_PARTY()
    if state.active and gauges.others() then MINI_ADDONS_RD_GAUGE_EVENT(nil, "party") end
    if state.active then
        pcall(remember_party)
        if prefs.chat_recv and refresh({"chat_recv"}) then state.redraw = true end
    end
    if state.active and prefs.party_buff and not state.buff_pending and not coexist.blocked("party_buff") then
        local rd = ui.GetFrame(id)
        if rd then
            state.buff_pending = true
            rd:RunUpdateScript("MINI_ADDONS_RD_PARTY_DRAW", 0.01)
        end
    end
end

function MINI_ADDONS_RD_PARTY_DRAW()
    local pending = state.buff_pending
    state.buff_pending = nil
    if pending and state.active and prefs.party_buff and not coexist.blocked("party_buff") then
        if refresh({"party_buff", "party_info"}) then state.redraw = true end
    end
    return 0
end

function MINI_ADDONS_RD_TICK()
    if not state.started or state.left_map then return end -- Wait for the next GAME_START.
    if not state.ready then return start() end
    if state.duplicate then return end
    if duplicate() then
        state.duplicate = true
        rewards.cancel()
        main_view()
        stop_all()
        return render()
    end
    if state.editor then
        local layout = state.editor.layout
        if layout and (layout.sw ~= ui.GetClientInitialWidth() or layout.sh ~= ui.GetClientInitialHeight()) then
            render()
        end
    end
    state.ticks = math.min(6, (state.ticks or 0) + 1)
    if state.ticks >= 6 then state.p_map_ready = true end
    if prefs.paused then
        coexist.sync()
        for key in pairs(coexist.handoff) do
            if state.running[key] then stop(key) end
        end
        return
    end
    rewards.tick()
    local changed = refresh()
    coins.tick()
    rewards.solo_tick()
    -- Rebuilding the panel hides the slider briefly and can interrupt a drag.
    if not state.percent_preview and (state.redraw or (changed and state.expanded and (not state.view or state.view == "gauges"))) then
        render()
    end
end

function MINI_ADDONS_RD_START()
    rewards.cancel()
    hide_picker()
    state = {started = true, running = stop_all(true)}
    prefs, status = defaults(), {}
    select_language("auto")
    ui.GetFrame(id):ShowWindow(0)
    launcher.register()
    start()
end

function MINI_ADDONS_RD_ON_INIT(addon, frame)
    rewards.cancel()
    hide_picker()
    seen = {}
    prefs, state, status = defaults(), {running = stop_all(true)}, {}
    frame:ShowWindow(0)
    hide(frame, "headline")
    hide(frame, "options")
    select_language("auto")
    frame:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_MOVED")
    addon:RegisterMsg("GAME_START", "MINI_ADDONS_RD_START")
    addon:RegisterMsg("GAME_START_3SEC", "MINI_ADDONS_RD_REGISTER")
    addon:RegisterMsg("ITEM_PICK", "MINI_ADDONS_RD_COIN_PICK")
    addon:RegisterMsg("RELIC_AUTO_CHARGE", "MINI_ADDONS_RD_RP_EVENT")
    addon:RegisterMsg("MSG_SUCCESS_RELIC_CHARGE", "MINI_ADDONS_RD_RP_EVENT")
    addon:RegisterMsg("COMMON_EQUIP_UPGRADE_RESULT", "MINI_ADDONS_RD_UPGRADE_RESULT")
    addon:RegisterMsg("ESCAPE_PRESSED", "MINI_ADDONS_RD_ESCAPE")
    addon:RegisterMsg("BARRACK_GOSELECT", "MINI_ADDONS_RD_CLEAR_SEEN")
    addon:RegisterMsg("ZONE_TRAFFICS", "MINI_ADDONS_RD_TRAFFIC")
    addon:RegisterMsg("FIELD_BOSS_WORLD_EVENT_START", "MINI_ADDONS_RD_GODDESS")
    addon:RegisterMsg("FIELD_BOSS_WORLD_EVENT_END", "MINI_ADDONS_RD_GODDESS")
    for _, msg in ipairs({"DIALOG_CHANGE_SELECT", "DIALOG_ADD_SELECT", "DIALOG_ADD_SELECT_MULTIPLE",
        "DIALOG_CHANGE_NEXT", "DIALOG_CHANGE_OK", "DIALOG_STAY", "DIALOG_CLOSE", "DIALOG_NUMBER_RANGE",
        "DIALOG_TEXT_INPUT", "DIALOGSELECT_UP", "DIALOGSELECT_DOWN", "DIALOGSELECT_SELECT",
        "DIALOG_ESCAPE", "LEAVE_TRIGGER"}) do
        addon:RegisterMsg(msg, "MINI_ADDONS_RD_STORAGE")
    end
    for _, msg in ipairs({"NOTICE_Dm_Global_Shout", "NOTICE_Dm_BossAppear", "NOTICE_Dm_BossKill"}) do
        addon:RegisterMsg(msg, "MINI_ADDONS_RD_BOSS")
    end
    for _, msg in ipairs({"PARTY_BUFFLIST_UPDATE", "PARTY_INST_UPDATE", "PARTY_UPDATE"}) do
        addon:RegisterMsg(msg, "MINI_ADDONS_RD_PARTY")
    end
    addon:RegisterMsg("REQ_PLAYER_CONTENTS_RECORD", "MINI_ADDONS_RD_RECORD")
    addon:RegisterMsg("WEEKLY_BOSS_UI_UPDATE", "MINI_ADDONS_RD_RANK_RECEIVED")
    addon:RegisterMsg("WEEKLY_BOSS_RECEIVE_REWARD", "MINI_ADDONS_RD_REWARD_RECEIVED")
    for _, msg in ipairs({"STAT_UPDATE", "TAKE_HEAL", "TAKE_DAMAGE", "UPDATE_RELIC_EQUIP", "RP_UPDATE"}) do
        addon:RegisterMsg(msg, "MINI_ADDONS_RD_GAUGE_EVENT")
    end
    addon:RegisterMsg("EQUIP_ITEM_LIST_GET", "MINI_ADDONS_RD_EQUIP_CHANGED")
    for _, msg in ipairs({"INV_REARRANGE_RESULT", "INV_ITEM_POST_REMOVE", "UPDATE_LOCK_STATE",
        "UPDATE_ITEM_REPAIR", "UPDATE_ITEM_APPRAISAL"}) do
        addon:RegisterMsg(msg, "MINI_ADDONS_RD_BAG_CHANGED")
    end
    for _, msg in ipairs({"INV_ITEM_ADD", "INV_ITEM_REMOVE", "INV_ITEM_CHANGE_COUNT", "INV_ITEM_LIST_GET",
        "ITEM_PROP_UPDATE", "ACCOUNT_UPDATE", "MSG_SUCCESS_ENCHANT_SKILL", "MSG_FAIL_ENCHANT_SKILL"}) do
        addon:RegisterMsg(msg, "MINI_ADDONS_RD_MATERIAL_CHANGED")
    end
    for _, msg in ipairs({"SOLO_D_TIMER_START", "SOLO_D_TIMER_END", "SOLO_D_TIMER_TEXT_GAUGE_UPDATE"}) do
        addon:RegisterMsg(msg, "MINI_ADDONS_RD_WAVE")
    end
    local timer = GET_CHILD(frame, "refresh", "ui::CAddOnTimer")
    timer:Stop()
    timer:EnableHideUpdate(1)
    timer:SetUpdateScript("MINI_ADDONS_RD_TICK")
    timer:Start(0.5)
end
