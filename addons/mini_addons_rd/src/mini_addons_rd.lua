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
local keys = {"daily_quest", "pt_info", "relic_gauge", "separated_buff"}
local messages = {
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
    return {version = 1, paused = false, daily_quest = false, pt_info = false,
        relic_gauge = false, separated_buff = false}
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
    if data.version ~= 1 or type(data.paused) ~= "boolean" then return false end
    local valid = defaults()
    for _, key in ipairs(keys) do
        if type(data[key]) ~= "boolean" then return false end
        valid[key] = data[key]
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

-- Import only display switches. Never evaluate files from other add-ons.
local function preview(source)
    local path = source == "original" and ("../addons/mini_addons/" .. state.aid .. "_1.json")
        or ("../addons/_nexus_addons_p/" .. state.aid .. "/mini_addons.json")
    local ok, data = pcall(read_json, path)
    if not ok or not data then return end
    local result, found = {}, false
    for _, key in ipairs(keys) do
        local value = data[key]
        if type(value) == "table" then value = value.use end
        if value == 0 or value == 1 or type(value) == "boolean" then
            result[key] = value == 1 or value == true
            found = true
        else
            result[key] = prefs[key]
        end
    end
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
                local y = row:GetHeight() - 16
                if width >= 60 and y >= 52 then
                    current[name], party_rows[name] = true, true
                    local loc = label(row, "rd_location", x, y, width, 16,
                        "{ol}{s12}{#bce9ff}CH " .. (ch + 1) .. "  " .. map.Name)
                    loc:Resize(width, 16)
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

local function show_relic()
    local frame = ui.GetFrame("charbaseinfo1_my")
    local map_name = session.GetMapName()
    if not frame or not HEADSUPDISPLAY_OPTION or HEADSUPDISPLAY_OPTION.relic_equip ~= 1
        or not map_name or map_name:find("GuildColony_", 1, true) then
        hide_relic()
        return "waiting"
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
        gauge:SetMargin(0, 58, 0, 0)
        gauge:EnableHitTest(0)
        gauge:SetSkinName("pcinfo_gauge_rp_relic")
        gauge:StopTimeProcess()
    end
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
    local expanded = state.expanded
    local open = frame:GetChild("open")
    open:SetText("{ol}{s14}" .. (state.duplicate and "Mini !" or prefs.paused and "Mini II" or "Mini RD"))
    open:SetTextTooltip(tr("drag"))
    frame:Resize(expanded and 352 or 94, expanded and 246 or 28)
    place(frame, prefs.x or 16, prefs.y or 490)
    local panel = frame:GetChild("options")
    if not expanded then
        if panel then panel:ShowWindow(0) end
        return
    end
    panel = control(frame, "groupbox", "options", 0, 29, 352, 216)
    panel:SetSkinName("blackbox_op_80")
    panel:EnableScrollBar(0)
    panel:ShowWindow(1)
    local reason = state.duplicate and "duplicate" or not state.ready and "loading"
        or state.read_only and "invalid" or state.unsaved and "unsaved"
        or state.no_import and "missing" or prefs.paused and "paused"
    label(frame, "headline", 101, 6, 246, 21, "{ol}{s13}" ..
        (reason and "{#ffce87}" .. tr(reason) or "{#b9d9ef}Mini Addons RD   v0.1.0"))
    local importing = state.importing
    local cand = state.candidate
    local mutable = state.ready and not state.duplicate
    for i, key in ipairs(keys) do
        local y = 9 + (i - 1) * 34
        label(panel, "name_" .. key, 12, y + 5, 214, 24, "{ol}{s14}" .. tr(key))
        local value = on_off(prefs[key])
        if importing and cand then
            value = value .. " → " .. on_off(cand[key])
        elseif status[key] then
            value = "{#ffce87}" .. tr(status[key])
        end
        local b = button(panel, "switch_" .. key, 230, y, 112, value, "MINI_ADDONS_RD_ACTION", key)
        b:SetEnable(mutable and not importing and 1 or 0)
    end
    local actions = {
        {"left", importing and tr("original") or tr(prefs.paused and "resume" or "pause"), importing and "original" or "pause"},
        {"middle", importing and "Nexus P" or tr("import"), importing and "p" or "import"},
        {"right", importing and tr("cancel") or tr("reset"), importing and "cancel" or "reset"}
    }
    for i, action in ipairs(actions) do
        local c = button(panel, action[1], 9 + (i - 1) * 113, 149, 108, action[2], "MINI_ADDONS_RD_ACTION", action[3])
        c:SetEnable(mutable and 1 or 0)
    end
    local hint = importing and (state.source and (state.source == "p" and "P   " or tr("original") .. "   ") or "") ..
        tr("preview") or tr("drag")
    label(panel, "hint", 12, 188, 204, 22, "{ol}{s12}{#c7d3df}" .. hint)
    local apply = button(panel, "apply", 219, 182, 123, tr("apply"), "MINI_ADDONS_RD_ACTION", "apply")
    apply:ShowWindow(cand and 1 or 0)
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
    if arg == "import" then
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
        for _, key in ipairs(keys) do prefs[key] = state.candidate[key] end
        cancel_import()
    elseif arg == "pause" then
        prefs.paused = not prefs.paused
    elseif arg == "reset" then
        prefs.x, prefs.y, prefs.daily_x, prefs.daily_y = nil, nil, nil, nil
        state.daily_placed = false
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
    if prefs.paused then return end
    if refresh() and state.expanded then render() end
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
    local timer = GET_CHILD(frame, "refresh", "ui::CAddOnTimer")
    timer:Stop()
    timer:EnableHideUpdate(1)
    timer:SetUpdateScript("MINI_ADDONS_RD_TICK")
    timer:Start(0.5)
end
