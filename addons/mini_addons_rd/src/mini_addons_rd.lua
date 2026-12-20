-- Mini Addons RD by rinodrops. Derived from norisan's Mini Addons v1.8.1.
-- Includes adaptations from Nexus Addons P v2.28.0. See NOTICE.md for provenance.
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
    {"display", "daily_quest", "pt_info", "relic_gauge", "separated_buff"},
    {"hud", "auto_zoom", "pc_name", "quest_hide", "party_info"},
    {"buttons", "mini_btn", "market_display", "cupole_portion", "pet_ring"},
    {"content", "multiple_item", "raid_record", "restart_move", "auto_cast"}
}
local keys = {}
for _, page in ipairs(pages) do
    for i = 2, #page do keys[#keys + 1] = page[i] end
end
local messages = {
    display = {"表示", "Display", "표시"},
    hud = {"画面", "HUD", "화면"},
    buttons = {"ボタン", "Buttons", "버튼"},
    content = {"戦闘", "Battle", "전투"},
    auto_zoom = {"入場時ズーム", "Zoom", "확대"},
    pc_name = {"左上にキャラクター名", "Character name", "캐릭터 이름"},
    quest_hide = {"クエスト欄を隠す", "Hide quest list", "퀘스트 숨기기"},
    party_info = {"PT 欄の幅を調整", "Fit party width", "파티 너비 조정"},
    mini_btn = {"インスタンスの小ボタン非表示", "Hide instance buttons", "인던 버튼 숨기기"},
    market_display = {"街で商店ボタンを表示", "Shop buttons in town", "마을 상점 버튼"},
    cupole_portion = {"クポルポーション欄を隠す", "Hide Kupole potions", "큐폴 포션 숨기기"},
    pet_ring = {"ペットメニューを隠す", "Hide pet menu", "펫 메뉴 숨기기"},
    multiple_item = {"追加報酬券のお知らせ", "Reward ticket alert", "추가 보상권 알림"},
    ticket = {"追加報酬券を所持しています", "Reward ticket available", "추가 보상권 보유 중"},
    raid_record = {"レイド記録をコンパクトに", "Compact raid record", "레이드 기록 축소"},
    restart_move = {"復活窓を移動・カーソル合わせ", "Move panel and cursor", "부활 창 및 커서 이동"},
    auto_cast = {"キャラ別オートキャスト", "Auto-cast per character", "캐릭터별 자동 시전"},
    daily_quest = {"デイリークエストの別窓", "Daily quest window", "일일 퀘스트 창"},
    pt_info = {"PT メンバーのマップと CH", "Party map and channel", "파티원 맵과 채널"},
    relic_gauge = {"レリックの RP ゲージ", "Relic RP gauge", "렐릭 RP 게이지"},
    separated_buff = {"分離バフの背景を隠す", "Hide separated buff background", "분리 버프 배경 숨기기"},
    pause = {"一括停止", "Pause all", "모두 중지"},
    resume = {"再開", "Resume", "다시 시작"},
    import = {"旧設定を選択", "Import settings", "설정 가져오기"},
    original = {"単体版", "Original", "원본"},
    cancel = {"戻る", "Back", "뒤로"},
    apply = {"4 項目を適用", "Apply 4 options", "4개 설정 적용"},
    preview = {"現在 → 取込後", "Current → Import", "현재 → 적용 후"},
    invalid = {"設定を読めません。保存を停止中", "Invalid settings. Saving disabled.", "설정 오류. 저장 중지"},
    unsaved = {"保存失敗。このセッションのみ有効", "Save failed. Session only.", "저장 실패. 현재 세션만 적용"},
    missing = {"取込可能な設定がありません", "No compatible settings found", "가져올 설정 없음"},
    duplicate = {"旧版または P 版と重複のため停止", "Original or P detected. RD paused.", "원본 또는 P 감지. RD 중지"},
    waiting = {"待機", "Waiting", "대기"},
    held = {"競合回避", "Conflict", "충돌"},
    failed = {"利用不可", "Unavailable", "사용 불가"},
    loading = {"起動待ち", "Starting", "시작 중"},
    paused = {"一括停止中", "Paused", "중지됨"},
    drag = {"左端をドラッグして移動", "Drag the left edge to move", "왼쪽 끝을 드래그하여 이동"},
    reset = {"位置を戻す", "Reset position", "위치 초기화"}
}
local language = 2
local function tr(key) return messages[key][language] end
local function defaults()
    local options = {version = 2, paused = false, zoom = 336}
    for _, key in ipairs(keys) do options[key] = false end
    return options
end
local prefs = defaults()
local state = {}
local status = {}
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

local function clamp(x, max)
    return math.max(0, math.min(math.floor(x), max))
end

local function place(frame, x, y)
    local w, h = ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
    frame:SetPos(clamp(x, w - frame:GetWidth()), clamp(y, h - frame:GetHeight()))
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
    local ok, result = pcall(require("json_imc").decode, raw)
    if not ok or type(result) ~= "table" then return nil, true end
    return result, false
end

local function load_prefs()
    local data, bad = read_json(state.path, true)
    if bad then return false end
    if not data then
        -- Windows may have stopped between the two renames of the previous save.
        local backup, backup_bad = read_json(state.path .. ".bak", true)
        if backup_bad then return false end
        if not backup then return true end
        data = backup
    end
    if (data.version ~= 1 and data.version ~= 2) or type(data.paused) ~= "boolean" then return false end
    local valid = defaults()
    for i, key in ipairs(keys) do
        if i <= 4 or data.version == 2 then
            if type(data[key]) ~= "boolean" then return false end
            valid[key] = data[key]
        end
    end
    if data.version == 2 then
        if type(data.zoom) ~= "number" or data.zoom % 1 ~= 0 or data.zoom < 1 or data.zoom > 700 then
            return false
        end
        valid.zoom = data.zoom
        for key, v in pairs(data) do
            if key:match("^cast_%d+$") and (v == 0 or v == 1) then valid[key] = v end
        end
    end
    for _, key in ipairs({"x", "y", "daily_x", "daily_y"}) do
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
local function write_prefs()
    local path = state.path
    local tmp, backup = path .. ".tmp", path .. ".bak"
    local raw = require("json_imc").encode(prefs)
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
    local ok, result = pcall(write_prefs)
    state.unsaved = not (ok and result)
end

-- Only preview the selected page. Never evaluate files from other add-ons.
local function preview(source)
    local path = source == "original" and ("../addons/mini_addons/" .. state.aid .. "_1.json")
        or ("../addons/_nexus_addons_p/" .. state.aid .. "/mini_addons.json")
    local ok, data = pcall(read_json, path)
    if not ok or not data then return end
    local result, found = {}, false
    local page = pages[state.tab or 1]
    for i = 2, #page do
        local key = page[i]
        local value = data[key]
        if type(value) == "table" then value = value.use end
        if value == 0 or value == 1 or type(value) == "boolean" then
            result[key] = value == 1 or value == true
            found = true
        else
            result[key] = prefs[key]
        end
    end
    local n = type(data.auto_zoom) == "table" and tonumber(data.auto_zoom.zoom)
    if n and n >= 1 and n <= 700 then result.zoom = math.floor(n) end
    if found then return result end
end


local features = {}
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

function MINI_ADDONS_RD_DAILY_MOVED(frame)
    if not state.active or not prefs.daily_quest then return end
    place(frame, frame:GetX(), frame:GetY())
    prefs.daily_x, prefs.daily_y = frame:GetX(), frame:GetY()
    save()
end

local function show_daily()
    local quest = child(ui.GetFrame("questinfoset_2"), "_Q_7")
    local map = plain_text(child(quest, "QUESTINFOMAP")):match("([^\n]+)$")
    local title = plain_text(child(quest, "groupQuest_title"))
    local progress = plain_text(child(quest, "MON_1")):match("(%d+%s*/%s*%d+)")
    if not map or title == "" then
        hide_daily()
        return "waiting"
    end
    local frame = ui.GetFrame(daily_id)
    if not frame then
        frame = ui.CreateNewFrame("notice_on_pc", daily_id, 0, 0, 0, 0)
        if not frame then return "waiting" end
        AUTO_CAST(frame)
        frame:Resize(258, 62)
        frame:SetSkinName("chat_window")
        frame:SetLayerLevel(92)
        frame:EnableMove(1)
        frame:EnableHittestFrame(1)
        frame:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_DAILY_MOVED")
        state.daily_placed = false
    end
    if not state.daily_placed then
        local w, h = ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
        place(frame, prefs.daily_x or w - 276, prefs.daily_y or h * 0.39)
        state.daily_placed = true
    end
    label(frame, "rd_title", 10, 7, 238, 22, "{ol}{s15}{#ffe599}" .. title)
    label(frame, "rd_area", 10, 32, 162, 22, "{ol}{s14}" .. map)
    label(frame, "rd_count", 174, 32, 80, 22, "{ol}{s14}{#90e4d1}" .. (progress or "—"))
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
        return "waiting"
    end
    local current = {}
    for i = 0, list:Count() - 1 do
        local member = list:Element(i)
        if member and tostring(member:GetAID()) ~= state.aid then
            local name = "PTINFO_" .. member:GetAID()
            local row = frame:GetChild(name)
            local map_id, ch = member:GetMapID(), member:GetChannel()
            local map = row and map_id and map_id > 0 and GetClassByType("Map", map_id)
            if map and map.Name and ch and ch >= 0 then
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
    if not next(current) then return "waiting" end
end
features.pt_info = {update = show_party, stop = clear_party}

local function hide_relic()
    hide(ui.GetFrame("charbaseinfo1_my"), "rd_relic")
end

local function place_relic(frame, gauge)
    local stamina = frame:GetChild("pcStaGauge")
    local x, y = 0, stamina and stamina:GetY() + stamina:GetHeight() or 58
    for _, key in ipairs({"name", "guildName", "familyName", "givenName", "achieveName"}) do
        local c = frame:GetChild(key)
        if c and c:IsVisible() == 1 and c:GetY() < y + 12 and c:GetY() + c:GetHeight() > y
            and plain_text(c) ~= "" then
            x, y = 132, 32
            break
        end
    end
    local pos = x .. "/" .. y
    if gauge:GetUserValue("MINI_RD_POS") ~= pos then
        gauge:SetMargin(x, y, 0, 0)
        gauge:SetUserValue("MINI_RD_POS", pos)
    end
end

local function show_relic()
    local frame = ui.GetFrame("charbaseinfo1_my")
    local map_name = session.GetMapName()
    if not frame or not HEADSUPDISPLAY_OPTION or HEADSUPDISPLAY_OPTION.relic_equip ~= 1
        or not map_name or map_name:find("GuildColony_", 1, true) then
        hide_relic()
        return "waiting"
    end
    local other = frame:GetChild("pcRelicGauge")
    if other and other:IsVisible() == 1 then
        hide_relic()
        return "held"
    end
    local current, maximum = shared_item_relic.get_rp(GetMyPCObject())
    if not current or not maximum or maximum <= 0 then
        hide_relic()
        return "waiting"
    end
    local gauge = child(frame, "rd_relic")
    if not gauge then
        gauge = control(frame, "gauge", "rd_relic", 0, 58, 104, 12)
        gauge:SetGravity(ui.CENTER_HORZ, ui.TOP)
        gauge:EnableHitTest(0)
        gauge:SetSkinName("pcinfo_gauge_rp_relic")
        gauge:StopTimeProcess()
    end
    place_relic(frame, gauge)
    gauge:SetPoint(current, maximum)
    local value = label(gauge, "rd_amount", 0, 0, 104, 16, "{ol}{s12}" .. current)
    value:SetGravity(ui.CENTER_HORZ, ui.CENTER_VERT)
    value:SetTextAlign("center", "center")
    gauge:ShowWindow(1)
end
features.relic_gauge = {update = show_relic, stop = hide_relic}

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
        if string.lower(box:GetSkinName() or "") == "none" then box:SetSkinName(previous) end
        box:SetUserValue(skin_key, "None")
    end
end

local function hide_background()
    local box = buff_box()
    if not box then return "waiting" end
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
        if not zone_ready() then return "waiting" end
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
        if not c or not pc then return "waiting" end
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
        if c and state.name_before and c:GetText() == state.name_after then c:SetText(state.name_before) end
        state.name_before, state.name_after = nil, nil
    end
}

local function hide_frames(names, allowed)
    local function restore()
        for _, name in ipairs(names) do
            local f = ui.GetFrame(name)
            if f and f:GetUserValue("MINI_RD_HIDDEN") == "yes" then
                f:SetUserValue("MINI_RD_HIDDEN", "no")
                if f:IsVisible() == 0 then f:ShowWindow(1) end
            end
        end
    end
    return {
        update = function()
            if allowed and not allowed() then return "waiting" end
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
            if not found then return "waiting" end
        end,
        stop = restore
    }
end
features.quest_hide = hide_frames({"questinfoset_2"})
features.cupole_portion = hide_frames({"cupole_external_addon"})
features.mini_btn = hide_frames({
    "openingameshopbtn", "minimized_pilgrim_mode", "minimized_total_shop_button",
    "minimized_total_party_button", "minimized_tp_button", "minimized_total_board_button",
    "minimized_guidequest_button", "minimized_fullscreen_navigation_menu_button"
}, function() return zone_ready() and map_type() == "Instance" end)

features.pet_ring = {
    update = function()
        local f = ui.GetFrame("petcommand")
        if not f then return "waiting" end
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

local function shops_allowed()
    local prop = session.GetCurrentMapProp()
    local map = prop and GetClassByType("Map", prop.type)
    return map and map.MapType == "City" and not GetClass("Housing_Place", map.ClassName)
        and not session.world.IsIntegrateServer()
end

local function clear_shops()
    if state.shop_icons then
        state.shop_icons, state.redraw = nil, true
    end
end

local function modern_shops(menu)
    if not shops_allowed() then
        clear_shops()
        return "waiting"
    end
    if state.shop_icons or state.dismissed_shops then return end
    local icons = {}
    for i, shop in ipairs(shops) do
        local c = child(menu, "hudLabel_" .. shop[1])
        local text = c and c:GetText()
        local icon = text and text:match("{img%s+([%w_]+)%s+")
        if not icon or type(_G[shop[2]]) ~= "function" then return "waiting" end
        icons[i] = {icon = icon, tooltip = text}
    end
    state.shop_icons, state.redraw = icons, true
end

features.market_display = {
    update = function()
        if not zone_ready() then return "waiting" end
        local menu = shop_menu()
        if menu then return modern_shops(menu) end
        clear_shops()
        if type(UI_CHECK_LEGACY_HUD_SHORTCUT) == "function" and UI_CHECK_LEGACY_HUD_SHORTCUT() == 0 then
            return "waiting"
        end
        if state.shops_checked and not state.opened_shops then return end
        if map_type() ~= "City" then return "waiting" end
        local fold = ui.GetFrame("minimized_folding_button")
        if state.shops_checked then
            if not fold or fold:IsVisible() == 0 then state.opened_shops = nil end
            return
        end
        local market = ui.GetFrame("minimized_market_button")
        local button = ui.GetFrame("minimized_total_shop_button")
        if not fold or not market or not button or button:IsVisible() == 0 or
            not ui.GetFrame("minimized_pvpmine_shop_button") or
            not ui.GetFrame("minimized_certificate_shop_button") then return "waiting" end
        state.shops_checked = true
        if fold:IsVisible() == 0 and market:IsVisible() == 0 then
            MINIMIZED_TOTAL_SHOP_BUTTON_CLICK()
            state.opened_shops = true
        end
    end,
    stop = function()
        clear_shops()
        state.dismissed_shops = nil
        local fold = ui.GetFrame("minimized_folding_button")
        if state.opened_shops and fold and fold:IsVisible() == 1 and map_type() == "City" then
            MINIMIZED_TOTAL_SHOP_BUTTON_CLICK()
        end
        state.shops_checked, state.opened_shops = nil, nil
    end
}

-- Respect the client's variable row heights. Only shrink the empty right margin.
local function fit_party()
    local frame = ui.GetFrame("partyinfo")
    if not frame then return "waiting" end
    local full = frame:GetOriginalWidth()
    if frame:GetWidth() ~= full and frame:GetWidth() ~= state.party_width then return "held" end
    local required, found = 248, false
    for i = 0, frame:GetChildCount() - 1 do
        local row = frame:GetChildByIndex(i)
        if row:GetName():sub(1, 7) == "PTINFO_" and row:IsVisible() == 1 then
            found = true
            for _, name in ipairs({"buffList", "debuffList"}) do
                local slots = row:GetChild(name)
                if slots and slots:IsVisible() == 1 then
                    required = math.max(required, row:GetX() + slots:GetX() + slots:GetWidth() + 12)
                end
            end
        end
    end
    local width = found and math.min(full, required) or full
    if frame:GetWidth() ~= width then frame:Resize(width, frame:GetHeight()) end
    state.party_width = width
    if not found then return "waiting" end
end

features.party_info = {
    update = fit_party,
    stop = function()
        local frame = ui.GetFrame("partyinfo")
        if frame and state.party_width and frame:GetWidth() == state.party_width then
            frame:Resize(frame:GetOriginalWidth(), frame:GetHeight())
        end
        state.party_width = nil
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
    if not zone_ready() then return "waiting" end
    local raid = session.mgame.GetCurrentMGameName()
    local pair = tickets[raid]
    if not pair then return "waiting" end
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
    state.check_ticket = true
end
features.multiple_item = {update = ticket_notice, stop = function() state.ticket_checked = nil end}

local function restore_record()
    local f = ui.GetFrame("raid_record")
    local old = state.record
    if old and f and f:GetWidth() == 550 and f:GetHeight() == 260 then
        f:Resize(old.w, old.h)
        for i, key in ipairs({"gboxRecordList", "gboxRecordList2"}) do
            local c = f:GetChild(key)
            if c and c:GetY() == old[i].applied then
                c:SetMargin(old[i].left, old[i].top, old[i].right, old[i].bottom)
            end
        end
    end
    state.record = nil
end

local function compact_record()
    local f = ui.GetFrame("raid_record")
    if not f or f:IsVisible() == 0 then
        if state.record then restore_record() end
        return "waiting"
    end
    if state.record then return end
    local a, b = f:GetChild("gboxRecordList"), f:GetChild("gboxRecordList2")
    if not a or not b then return "waiting" end
    if f:GetWidth() ~= 700 or f:GetHeight() ~= 500 or a:GetHeight() + b:GetHeight() > 230 then
        return "held"
    end
    local old = {w = f:GetWidth(), h = f:GetHeight()}
    for i, c in ipairs({a, b}) do
        local m = c:GetMargin()
        old[i] = {left = m.left, top = m.top, right = m.right, bottom = m.bottom,
            applied = i == 1 and 12 or 22 + a:GetHeight()}
    end
    state.record = old
    f:Resize(550, 260)
    for i, c in ipairs({a, b}) do
        c:SetMargin(old[i].left, old[i].applied, old[i].right, old[i].bottom)
    end
end
features.raid_record = {update = compact_record, stop = restore_record}

local function reset_restart()
    for _, name in ipairs({"restart", "restart_contents"}) do
        local frame = ui.GetFrame(name)
        if frame and frame:GetUserValue("MINI_RD_MOVABLE") == "yes" then
            frame:EnableMove(0)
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
    if not shown then return "waiting" end
end
features.restart_move = {update = move_restart, stop = reset_restart}

-- Capture the user's normal setting on first use. A new character has no forced default.
local function character_cast()
    if not zone_ready() then return "waiting" end
    local player = session.GetMySession()
    local cid = player and tostring(player:GetCID())
    if not cid or not cid:match("^%d+$") or cid == "0" then return "waiting" end
    local key = "cast_" .. cid
    local value = config.GetEnableAutoCasting()
    if value ~= 0 and value ~= 1 then return "waiting" end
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
        if player and state.cast_key == "cast_" .. tostring(player:GetCID())
            and config.GetEnableAutoCasting() == state.cast_applied then
            config.SetEnableAutoCasting(state.cast_base)
            local check = child(ui.GetFrame("systemoption"), "Check_EnableAutoCasting")
            if check then check:SetCheck(state.cast_base) end
        end
        state.cast_applied, state.cast_base, state.cast_key = nil, nil, nil
    end
}

local function stop(key)
    if state.running and state.running[key] then
        local ok = pcall(features[key].stop)
        if not ok then status[key] = "failed" return end
        state.running[key] = nil
    end
    status[key] = nil
end

local function stop_all()
    state.active = false
    for _, key in ipairs(keys) do stop(key) end
end

local function refresh()
    local changed = false
    state.active = state.ready and not state.duplicate and not prefs.paused
    for _, key in ipairs(keys) do
        local old = status[key]
        if not state.active or not prefs[key] then
            stop(key)
        elseif old ~= "failed" then
            state.running[key] = true
            local ok, result = pcall(features[key].update)
            if ok then
                status[key] = result
            else
                stop(key)
                status[key] = "failed"
                print("[Mini Addons RD] Display update failed: " .. key .. " (" .. tostring(result) .. ")")
            end
        end
        if old ~= status[key] then changed = true end
    end
    return changed
end

local function button(box, name, x, y, w, caption, action, arg)
    local c = control(box, "button", name, x, y, w, 28)
    c:SetSkinName("test_gray_button")
    c:SetText("{ol}{s14}" .. caption)
    c:SetEventScript(ui.LBUTTONUP, action)
    c:SetEventScriptArgString(ui.LBUTTONUP, arg or "")
    c:ShowWindow(1)
    return c
end

local function on_off(enabled)
    if enabled then return "{#99edb4}ON{/}" end
    return "{#d6dde1}OFF{/}"
end

local function render()
    local frame = ui.GetFrame(id)
    if not frame then return end
    state.redraw = nil
    local expanded = state.expanded
    local open = frame:GetChild("open")
    open:SetText("{ol}{s14}" .. (state.duplicate and "Mini !" or prefs.paused and "Mini II" or "Mini RD"))
    open:SetTextTooltip(tr("drag"))
    local show_shops = state.shop_icons and not expanded and state.active
    frame:Resize(expanded and 352 or show_shops and 122 or 94, expanded and 280 or show_shops and 59 or 28)
    place(frame, prefs.x or 16, prefs.y or 490)
    if show_shops then
        for i, entry in ipairs(state.shop_icons) do
            local b = button(frame, "shop_" .. i, 1 + (i - 1) * 40, 30, 39, "{img " .. entry.icon .. " 21 24}",
                "MINI_ADDONS_RD_SHOP", tostring(i))
            b:SetTextTooltip(entry.tooltip)
        end
        button(frame, "shop_close", 94, 0, 27, "×", "MINI_ADDONS_RD_SHOP", "close")
    else
        for i = 1, #shops do hide(frame, "shop_" .. i) end
        hide(frame, "shop_close")
    end
    local panel = frame:GetChild("options")
    if not expanded then
        if panel then panel:ShowWindow(0) end
        return
    end
    panel = control(frame, "groupbox", "options", 0, 29, 352, 250)
    panel:SetSkinName("blackbox_op_80")
    panel:EnableScrollBar(0)
    panel:ShowWindow(1)
    local reason = state.duplicate and "duplicate" or not state.ready and "loading"
        or state.read_only and "invalid" or state.unsaved and "unsaved"
        or state.no_import and "missing" or prefs.paused and "paused"
    label(frame, "headline", 101, 6, 246, 21, "{ol}{s13}" ..
        (reason and "{#ffce87}" .. tr(reason) or "{#b9d9ef}Mini Addons RD   v0.2.0"))
    local importing = state.importing
    local cand = state.candidate
    local mutable = state.ready and not state.duplicate
    local page = pages[state.tab or 1]
    for i, p in ipairs(pages) do
        local caption = (p == page and "{#a6f5cf}" or "") .. tr(p[1])
        local tab = button(panel, "page_" .. i, 8 + (i - 1) * 85, 6, 81, caption, "MINI_ADDONS_RD_ACTION", "tab" .. i)
        tab:SetEnable(importing and 0 or 1)
    end
    for _, key in ipairs(keys) do
        hide(panel, "name_" .. key)
        hide(panel, "switch_" .. key)
    end
    for i = 2, #page do
        local key = page[i]
        local y = 43 + (i - 2) * 34
        local text = tr(key)
        if key == "auto_zoom" then
            text = text .. "  " .. prefs.zoom
            if cand and cand.zoom then text = text .. " → " .. cand.zoom end
        end
        label(panel, "name_" .. key, 12, y + 5, 214, 24, "{ol}{s14}" .. text)
        local value = on_off(prefs[key])
        if importing and cand then
            value = value .. " → " .. on_off(cand[key])
        elseif status[key] then
            value = "{#ffce87}" .. tr(status[key])
        end
        local b = button(panel, "switch_" .. key, 230, y, 112, value, "MINI_ADDONS_RD_ACTION", key)
        b:SetEnable(mutable and not importing and 1 or 0)
    end
    for i, arg in ipairs({"minus", "plus"}) do
        local c = button(panel, arg, 148 + (i - 1) * 40, 43, 38, i == 1 and "-" or "+",
            "MINI_ADDONS_RD_ACTION", arg)
        c:ShowWindow(page[1] == "hud" and not importing and 1 or 0)
    end
    local actions = {
        {"left", importing and tr("original") or tr(prefs.paused and "resume" or "pause"), importing and "original" or "pause"},
        {"middle", importing and "Nexus P" or tr("import"), importing and "p" or "import"},
        {"right", importing and tr("cancel") or tr("reset"), importing and "cancel" or "reset"}
    }
    for i, action in ipairs(actions) do
        local c = button(panel, action[1], 9 + (i - 1) * 113, 183, 108, action[2], "MINI_ADDONS_RD_ACTION", action[3])
        c:SetEnable(mutable and 1 or 0)
    end
    local hint = importing and (state.source and (state.source == "p" and "P   " or tr("original") .. "   ") or "") ..
        tr("preview") or tr("drag")
    label(panel, "hint", 12, 222, 204, 22, "{ol}{s12}{#c7d3df}" .. hint)
    local apply = button(panel, "apply", 219, 216, 123, tr("apply"), "MINI_ADDONS_RD_ACTION", "apply")
    apply:ShowWindow(cand and 1 or 0)
end

function MINI_ADDONS_RD_SHOP(_, ctrl, arg)
    if not state.active or state.expanded or not state.shop_icons then return end
    if arg == "close" then
        state.dismissed_shops = true
        clear_shops()
        return render()
    end
    local shop = shops[tonumber(arg)]
    if shop and shop_menu() and shops_allowed() and type(_G[shop[2]]) == "function" then
        _G[shop[2]]()
    end
end

local function cancel_import()
    state.importing, state.source, state.candidate, state.no_import = nil, nil, nil, nil
end

function MINI_ADDONS_RD_PANEL()
    state.expanded = not state.expanded
    cancel_import()
    if not state.expanded then hide(ui.GetFrame(id), "headline") end
    render()
end

function MINI_ADDONS_RD_MOVED(frame)
    if not state.ready or state.duplicate then return end
    place(frame, frame:GetX(), frame:GetY())
    local x, y = frame:GetX(), frame:GetY()
    if prefs.x ~= x or prefs.y ~= y then
        prefs.x, prefs.y = x, y
        save()
    end
end

function MINI_ADDONS_RD_ACTION(_, ctrl, arg)
    if not state.ready or state.duplicate then return end
    local tab = tonumber(arg:match("^tab(%d+)$"))
    if tab and pages[tab] and not state.importing then
        state.tab = tab
        return render()
    elseif arg == "import" then
        state.importing = true
        return render()
    elseif arg == "cancel" then
        cancel_import()
        return render()
    elseif state.importing then
        if arg == "original" or arg == "p" then
            state.source = arg
            state.candidate = preview(arg)
            state.no_import = state.candidate == nil
            return render()
        end
        if arg ~= "apply" or not state.candidate then return end
        local page = pages[state.tab or 1]
        for i = 2, #page do
            local key = page[i]
            prefs[key] = state.candidate[key]
        end
        if page[1] == "hud" then prefs.zoom = state.candidate.zoom or prefs.zoom end
        cancel_import()
    elseif arg == "pause" then
        prefs.paused = not prefs.paused
    elseif arg == "reset" then
        prefs.x, prefs.y, prefs.daily_x, prefs.daily_y = nil, nil, nil, nil
        state.daily_placed = false
    elseif arg == "minus" or arg == "plus" then
        prefs.zoom = math.max(1, math.min(700, prefs.zoom + (arg == "minus" and -10 or 10)))
    elseif features[arg] then
        prefs[arg] = not prefs[arg]
    else
        return
    end
    save()
    refresh()
    render()
end

local function duplicate()
    return type(_G.MINI_ADDONS_ON_INIT) == "function"
        or type(_G._NEXUS_ADDONS_P_ON_INIT) == "function"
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
    state.ready = true
    refresh()
    render()
end

function MINI_ADDONS_RD_TICK()
    if not state.started then return end
    if not state.ready then return start() end
    if state.duplicate then return end
    if duplicate() then
        state.duplicate = true
        cancel_import()
        stop_all()
        return render()
    end
    state.ticks = math.min(6, (state.ticks or 0) + 1)
    if prefs.paused then return end
    local changed = refresh()
    if state.redraw or (changed and state.expanded) then render() end
end

function MINI_ADDONS_RD_START()
    stop_all()
    local frame = ui.GetFrame(id)
    state = {started = true, running = {}}
    prefs, status = defaults(), {}
    hide(frame, "headline")
    start()
end

function MINI_ADDONS_RD_ON_INIT(addon, frame)
    stop_all()
    prefs, state, status = defaults(), {}, {}
    hide(frame, "headline")
    hide(frame, "options")
    local country = option.GetCurrentCountry()
    language = country == "Japanese" and 1 or country == "kr" and 3 or 2
    frame:SetEventScript(ui.LBUTTONUP, "MINI_ADDONS_RD_MOVED")
    addon:RegisterMsg("GAME_START", "MINI_ADDONS_RD_START")
    addon:RegisterMsg("REQ_PLAYER_CONTENTS_RECORD", "MINI_ADDONS_RD_RECORD")
    local timer = GET_CHILD(frame, "refresh", "ui::CAddOnTimer")
    timer:Stop()
    timer:EnableHideUpdate(1)
    timer:SetUpdateScript("MINI_ADDONS_RD_TICK")
    timer:Start(0.5)
end
