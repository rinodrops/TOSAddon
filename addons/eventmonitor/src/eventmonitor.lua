-- Event Monitor. Keep the client's localized response intact, including its arguments.
local ID, VERSION = "eventmonitor", "v0.1.0"
local ACTIVE, INACTIVE, TIMEOUT = 300, 86400, 4
local fanfare, information = "NOTICE_Dm_fanfare", "NOTICE_Dm_information"
local team, cid, path, language, map, prefs
local library, input, guard, retry_menu, last_route
local pending, ready_at, layout, settings, read_only, unsaved
local words = {
    refresh = {"更新", "Refresh", "새로고침"}, common = {"共通設定", "Settings", "공통 설정"},
    back = {"戻る", "Back", "뒤로"}, reset = {"位置を戻す", "Reset position", "위치 초기화"},
    size = {"表示サイズ", "UI size", "표시 크기"}, small = {"小", "Small", "작게"},
    standard = {"標準", "Standard", "기본"}, large = {"大", "Large", "크게"},
    expand = {"展開", "Expand", "펼치기"}, fold = {"折りたたむ", "Collapse", "접기"},
    close = {"閉じて更新を停止", "Close and stop updates", "닫고 갱신 중지"},
    checking = {"確認中…", "Checking…", "확인 중…"},
    empty = {"未取得", "No result yet", "확인 전"},
    stale = {"更新失敗・自動更新を休止", "Update failed · Paused", "갱신 실패 · 일시 정지"},
    retry = {"「更新」で再試行", "Refresh to retry", "새로고침으로 다시 시도"},
    last = {"最終確認", "Last checked", "마지막 확인"},
    daily = {"次回確認", "Next check", "다음 확인"},
    manual = {"手動で /event を入力してください", "Use /event manually", "/event 를 직접 입력하세요"},
    old = {"前回の結果", "Previous result", "이전 결과"},
    storage = {"設定を保存できません", "Settings unavailable", "설정 저장 실패"}
}
local function tr(key)
    return words[key][language == "Japanese" and 1 or language == "kr" and 3 or 2]
end
local function now() return imcTime.GetAppTime() end
local function frame() return ui.GetFrame(ID) end
local function valid_id(value)
    local s = tostring(value)
    if s:match("^%d+$") and s ~= "0" and #s <= 24 then return s end
end

local function identity()
    local player = session.GetMySession()
    local character = player and valid_id(player:GetCID())
    local aid = valid_id(session.loginInfo.GetAID())
    local server = valid_id(GetServerGroupID())
    local zone = session.GetMapName()
    if character and aid and server and zone and zone ~= "" and zone ~= "None" then
        return server .. "_" .. aid, "c" .. character, zone, option.GetCurrentCountry()
    end
end

local function current()
    if not prefs then return false end
    local ok, owner, character, zone, lang = pcall(identity)
    return ok and owner == team and character == cid and zone == map and lang == language
end

-- One layout and one no-event deadline per team. Active results belong to a character.
local function valid_record(r)
    return type(r) == "table" and type(r.at) == "number" and r.at >= 0 and r.at <= os.time() + 300
        and type(r.text) == "string" and #r.text > 0 and #r.text <= 16384 and type(r.lang) == "string"
        and (r.key == nil or type(r.key) == "string")
end

local function load_file(file)
    local f, _, code = io.open(file, "rb")
    if not f then return nil, code == 2 end
    local raw = f:read(1048577)
    f:close()
    if not raw or #raw > 1048576 or not raw:match("^%s*{.*}%s*$") then return nil, false end
    local ok, pair = pcall(require("json_imc").decode, "[" .. raw .. ",true]")
    local data = ok and type(pair) == "table" and pair[1]
    if type(data) ~= "table" or pair[2] ~= true or pair[3] or data.version ~= 1
        or type(data.records) ~= "table" or type(data.paused) ~= "table"
        or not ({open=true, folded=true, closed=true})[data.view]
        or not ({true,true,true})[data.size] or (data.idle and not valid_record(data.idle)) then
        return nil, false
    end
    for k, r in pairs(data.records) do
        if type(k) ~= "string" or not k:match("^c%d+$") or not valid_record(r) then return nil, false end
    end
    if type(data.hold_until) ~= "number" or data.hold_until > os.time() + ACTIVE then
        data.hold_until = nil
    end
    data.x, data.y = tonumber(data.x), tonumber(data.y)
    return data
end

local function load()
    local data, absent = load_file(path)
    if not data then
        local previous, no_backup = load_file(path .. ".bak")
        data = previous
        read_only = not absent or not (previous or no_backup)
    end
    return data or {version=1, size=2, view="open", records={}, paused={}}
end

local function write()
    local raw = require("json_imc").encode(prefs)
    if #raw > 1048576 then return false end
    local temp, backup = path .. ".tmp", path .. ".bak"
    local f = assert(io.open(temp, "wb"))
    local wrote = f:write(raw)
    if not f:close() or not wrote then return false end
    local old, _, code = io.open(path, "rb")
    if old then
        old:close()
        os.remove(backup)
        if not os.rename(path, backup) then return false end
    elseif code ~= 2 then
        return false
    end
    if os.rename(temp, path) then return true end
    if old then os.rename(backup, path) end
    return false
end

local function save()
    if read_only then return end
    local ok, saved = pcall(write)
    unsaved = not (ok and saved)
end

local function latest()
    local r = prefs.idle or prefs.records[cid]
    if r and r.lang == language then return r end
end

local function due()
    if prefs.view == "closed" or prefs.paused[cid] or pending or unsaved or read_only then return false end
    local time = os.time()
    if time < (prefs.hold_until or 0) then return false end
    if prefs.idle then return time >= prefs.idle.at + INACTIVE end
    local r = latest()
    return not r or time >= r.at + ACTIVE
end

local function route()
    -- Only the Japanese service and its /event spelling have been tested.
    return language == "Japanese" and config and type(config.GetServiceNation) == "function"
        and config.GetServiceNation() == "GLOBAL_JP" and type(ui.Chat) == "function"
        and type(UI_CHAT) == "function" and type(NOTICE_ON_MSG) == "function"
        and input and not (library and library.slashCommands and library.slashCommands["/event"])
end

local function align_badge(dock, key)
    local group, badge = dock:GetChild("hudGroup_" .. key), dock:GetChild("hudNotice_" .. key)
    if not group or not badge then return end
    local x, y = group:GetX() + 33, group:GetY() + 2
    if badge:GetX() ~= x - 50 or badge:GetY() ~= y then return end
    local origin, margin = group:GetOriginalMargin(), badge:GetOriginalMargin()
    if group:GetX() == origin.left + 50 and group:GetY() == origin.top
        and badge:GetX() == margin.left and badge:GetY() == margin.top then
        badge:SetMargin(x, y, margin.right, margin.bottom)
    end
end

local function register_menu()
    local lib = require("acutil")
    library = lib
    if lib.slashCommand and (not lib.slashCommands or lib.slashCommands["/eventmonitor"] ~= EVENTMONITOR_OPEN) then
        lib.slashCommand("/eventmonitor", EVENTMONITOR_OPEN)
    end
    local menu = ui.GetFrame("sysmenu")
    local dock = menu and menu:GetChild("hudMenuDock")
    if not dock then return end
    local entry = ACUTIL_sysmenuAddons and ACUTIL_sysmenuAddons[ID]
    if not (entry and entry.functionString == "EVENTMONITOR_OPEN" and dock:GetChild("acutiladdon")) then
        lib.addSysIcon(ID, "option_icon", "Event Monitor", "EVENTMONITOR_OPEN")
    end
    for _, key in ipairs({"character", "content", "community"}) do pcall(align_badge, dock, key) end
    return true
end

local scales = {1, 1.15, 1.3}
local function px(n) return math.floor(n * scales[prefs.size] + 0.5) end
local function font(n) return "{ol}{b}{s" .. px(n) .. "}" end
local function fit(c, x, y, w, h)
    c:SetOffset(x, y)
    c:Resize(w, h)
    return c
end

local function control(kind, key, x, y, w, h)
    local c = frame():CreateOrGetControl(kind, key, px(x), px(y), px(w), px(h))
    AUTO_CAST(c)
    fit(c, px(x), px(y), px(w), px(h))
    c:EnableHitTest(kind == "button" and 1 or 0)
    c:ShowWindow(1)
    return c
end

local function label(key, x, y, w, h, text)
    local c = control("richtext", key, x, y, w, h)
    c:EnableResizeByText(0)
    c:SetTextAlign("left", "center")
    c:SetText(text)
end

local function button(key, x, y, w, caption, tip)
    local c = control("button", key, x, y, w, 26)
    c:SetSkinName(key == "refresh" and "test_gray_button" or "None")
    c:SetText(caption)
    c:SetEventScript(ui.LBUTTONUP, "EVENTMONITOR_ACTION")
    c:SetEventScriptArgString(ui.LBUTTONUP, key)
    if tip then c:SetTextTooltip(font(13) .. tr(tip)) end
    return c
end

local function header()
    local name = settings and tr("common") or "Event Monitor"
    label("handle", 3, 0, 14, 32, font(16) .. "{#9ADFFD}||")
    label("title", 19, 0, 165, 32, font(16) .. name .. "  " .. font(12) .. "{#D1DEE8}" .. VERSION)
    if settings then
        button("back", 264, 3, 70, font(14) .. tr("back"))
    else
        button("refresh", 198, 3, 72, font(13) .. tr("refresh")):SetEnable(not pending and route() and 1 or 0)
        button("gear", 275, 3, 30, "{img option_icon " .. px(19) .. " " .. px(19) .. "}", "common")
        local folded = prefs.view == "folded"
        button("toggle", 309, 3, 30, font(18) .. (folded and "+" or "−"), folded and "expand" or "fold")
    end
    button("close", 343, 3, 29, font(19) .. "×", "close"):SetEnable(library and 1 or 0)
end

local function configuration()
    label("size", 13, 41, 95, 26, font(14) .. tr("size"))
    for i, name in ipairs({"small", "standard", "large"}) do
        local x, active = 108 + (i - 1) * 85, i == prefs.size
        local fill = control("picture", name .. "_fill", x, 41, 84, 26)
        fill:SetImage("fullwhite")
        fill:SetEnableStretch(1)
        fill:SetColorTone(active and "FFC6D6DF" or "FF232B32")
        button(name, x, 41, 84, "{b}{s" .. px(13) .. "}" .. (active and "{#15232C}" or "{#E3E9ED}") .. tr(name))
    end
    button("reset", 10, 75, 355, font(14) .. tr("reset") .. "   >")
    return px(110)
end

local function status(r)
    local lines = {}
    if r or prefs.idle then
        local at = (r or prefs.idle).at
        local stamp = tr("last") .. "  " .. os.date("%m/%d %H:%M", at)
        if prefs.idle and not prefs.paused[cid] and route() then
            stamp = stamp .. "    " .. tr("daily") .. "  " .. os.date("%m/%d %H:%M", at + INACTIVE)
        end
        table.insert(lines, "{#A9E7E3}" .. stamp)
    end
    if pending then
        if r then table.insert(lines, tr("checking")) end
    elseif prefs.paused[cid] then
        table.insert(lines, "{#FFCD96}" .. tr("stale") .. " · " .. tr(r and "old" or "empty"))
        if route() then table.insert(lines, tr("retry")) end
    end
    if not route() then table.insert(lines, tr("manual")) end
    if read_only or unsaved then table.insert(lines, "{#FFCD96}" .. tr("storage")) end
    return font(13) .. table.concat(lines, "{nl}" .. font(13)), #lines
end

-- Validate offscreen as well, so a folded window never accepts a broken translation.
local function message(text)
    local box = GET_CHILD(frame(), "viewport", "ui::CGroupBox")
    local body = GET_CHILD(box, "message", "ui::CRichText")
    local w = px(335)
    body:Resize(w, 1)
    body:EnableResizeByText(1)
    body:SetTextFixWidth(1)
    body:SetTextMaxWidth(w)
    body:SetText("{@st41}{s" .. px(16) .. "}" .. text)
    local shown = body:GetText() or ""
    if shown == "" or shown:lower():find("clientmessage.xml", 1, true) then return nil end
    local _, breaks = shown:gsub("{nl}", "\n"):gsub("\n", "")
    return math.max(body:GetHeight(), (breaks + 1) * px(22)), box
end

local function content(height)
    local r = latest()
    local text = r and r.text or tr(pending and "checking" or "empty")
    local caption, count = status(r)
    local foot = px(20 * count + 14)
    local full, box = message(text)
    if not full then return nil end
    local visible = math.min(full, math.max(px(24), height - px(48) - foot))
    fit(box, px(11), px(41), px(353), visible)
    local scroll = full > visible and 1 or 0
    box:EnableHitTest(scroll)
    box:EnableScrollBar(scroll)
    if scroll == 1 then box:SetScrollBarSkinName("tos_renewal_vscroll") end
    if not layout or layout.text ~= text or scroll == 0 then box:SetScrollPos(0) end
    box:ShowWindow(1)
    if count > 0 then
        local line = control("richtext", "status", 11, 0, 353, count * 20)
        line:SetOffset(px(11), px(45) + visible)
        line:SetText(caption)
    end
    return px(41) + visible + foot, text
end

local function draw()
    local f = frame()
    if prefs.view == "closed" then f:ShowWindow(0) return true end
    local sw, sh = ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
    for i = 0, f:GetChildCount() - 1 do
        local c = f:GetChildByIndex(i)
        if c:GetName() ~= "addontimer" then c:ShowWindow(0) end
    end
    header()
    local w, h, text = px(375), px(32)
    if settings then h = configuration()
    elseif prefs.view == "open" then h, text = content(sh) end
    if not h then return false end
    f:Resize(w, h)
    if h > px(32) then
        fit(f:GetChild("background"), 0, px(32), w, h - px(32)):ShowWindow(1)
    end
    local x = math.max(0, math.min(prefs.x or 24, sw - w))
    local y = math.max(0, math.min(prefs.y or 265, sh - h))
    layout = {x=x, y=y, sw=sw, sh=sh, text=text}
    f:SetPos(x, y)
    f:ShowWindow(1)
    return true
end

local function identify(text)
    return text:match("%f[%w_]EVENT_[%w_]+_STATUS%f[^%w_]")
        or text:match("(%[[^%]\r\n{}]-イベント状況%])")
end

local function no_event(text)
    if text:find("%f[%w_]EventNotExist%f[^%w_]") or text == "現在進行中のイベントがありません。" then
        return true
    end
    if type(ClMsg) == "function" then
        local ok, value = pcall(ClMsg, "EventNotExist")
        return ok and text == value
    end
end

local function decode(msg, arg)
    if type(arg) ~= "string" or arg == "" then return end
    if msg ~= fanfare and msg ~= information and msg ~= "NOTICE_Dm_!" and msg ~= "NOTICE_SCREEN" then return end
    local text = dic.getTranslatedStr(arg)
    if type(text) ~= "string" or text == "" or #text > 16384 or text:lower():find("clientmessage.xml", 1, true) then return end
    local idle = no_event(arg) or no_event(text)
    local key = identify(arg) or identify(text)
    if not idle and (not key or (msg ~= fanfare and msg ~= information)) then return end
    if idle and text == "EventNotExist" then text = ClMsg(text) end
    if not text or text == "" or text == "EventNotExist" then return end
    return {text=text, key=key, lang=language, kind=msg, at=os.time()}, idle
end

local function release()
    local state = pending
    pending = nil
    if state and state.hook and NOTICE_ON_MSG == state.hook then NOTICE_ON_MSG = state.original end
end

local function fail()
    release()
    prefs.hold_until, prefs.paused[cid] = nil, true
    save()
    draw()
end

local function accept(record, idle)
    -- Render even when collapsed. A failed substitution must leave the previous sample intact.
    if not message(record.text) then fail() return false end
    release()
    prefs.hold_until, prefs.paused[cid] = nil, nil
    if idle then
        prefs.idle, prefs.records = record, {}
    else
        prefs.idle, prefs.records[cid] = nil, record
    end
    save()
    return draw()
end

local function observe(state, msg, arg, stock)
    if pending ~= state or now() >= state.deadline or not current() then return false end
    local record, idle = decode(msg, arg)
    if not record then return false end
    if idle or state.manual then
        accept(record, idle)
        return false
    end
    -- The registered listener may run first. Give the stock handler a chance to
    -- intercept this exact notification, but also support a cached stock callback.
    local old = latest()
    local known = old and old.key and old.key == record.key and old.kind == msg
    if old and old.key and not known then
        -- Allow a new event to replace an old one only if the expected reply
        -- never arrives. A competing notification always reaches the center.
        if msg == fanfare and record.key ~= old.key then
            if state.alternate and state.alternate.key ~= record.key then state.ambiguous = true end
            state.alternate = record
        end
        return false
    end
    if not stock then
        state.candidate = state.candidate or record
        return false
    end
    local first = (not old or prefs.idle) and msg == fanfare and record.key:match("^EVENT_")
    local certain = not state.interrupted and (known or first)
    return accept(record, false) and certain
end

function EVENTMONITOR_NOTICE(_, msg, arg)
    if pending then pcall(observe, pending, msg, arg, false) end
end

local function begin(manual)
    release()
    pending = {manual=manual, deadline=now() + TIMEOUT}
    return pending
end

-- Keep the player's command on its original path, including while closed.
-- Any manual input during a poll gives priority to the normal center notice.
local function attach_input()
    if input or type(UI_CHAT) ~= "function" then return end
    local original = UI_CHAT
    input = original
    guard = function(msg, ...)
        if pending then pending.interrupted = true end
        if type(msg) == "string" and (msg:match("^%s*/event%s*$") or msg:match("^%s*/[rpysgw]%s+/event%s*$"))
            and current() then
            begin(true)
            pcall(draw)
        end
        return original(msg, ...)
    end
    UI_CHAT = guard
end

local last_request
local function query()
    if pending or not current() or prefs.view == "closed" or not route() then return end
    local t = now()
    if last_request and t >= last_request and t - last_request < 1 then return end
    last_request = t
    local state = begin(false)
    -- Keep a short-lived guard on disk if loading interrupts the request.
    prefs.hold_until = os.time() + ACTIVE
    save()
    draw()
    local original = NOTICE_ON_MSG
    state.original = original
    state.hook = function(f, msg, arg, ...)
        if pending == state then
            local ok, handled = pcall(observe, state, msg, arg, true)
            if ok and handled then return end
        end
        return original(f, msg, arg, ...)
    end
    NOTICE_ON_MSG = state.hook
    local ok = pcall(ui.Chat, "/event")
    if not ok and pending == state then fail() end
end

function EVENTMONITOR_MOVED()
    if not layout or not current() then return end
    local x, y = frame():GetX(), frame():GetY()
    if x == layout.x and y == layout.y then return end
    prefs.x, prefs.y = x, y
    draw()
    prefs.x, prefs.y = layout.x, layout.y
    save()
end

function EVENTMONITOR_ACTION(_, _, key)
    if not current() then return end
    if key == "refresh" then query() return end
    if key == "close" then
        release()
        settings, prefs.view = false, "closed"
    elseif key == "toggle" then prefs.view = prefs.view == "folded" and "open" or "folded"
    elseif key == "gear" then settings = true
    elseif key == "back" then settings = false
    elseif key == "reset" then prefs.x, prefs.y = nil, nil
    elseif key == "small" then prefs.size = 1
    elseif key == "standard" then prefs.size = 2
    elseif key == "large" then prefs.size = 3
    else return end
    if key ~= "gear" and key ~= "back" then save() end
    draw()
end

function EVENTMONITOR_OPEN()
    if not current() then return end
    settings = false
    if prefs.view ~= "open" then prefs.view = "open" save() end
    draw()
    ui.SetTopMostFrame(frame())
end

function EVENTMONITOR_LOADING()
    release()
    if guard and UI_CHAT == guard then
        UI_CHAT, input, guard = input, nil, nil
    end
    prefs, layout, ready_at, settings = nil, nil, nil, false
    frame():ShowWindow(0)
end

function EVENTMONITOR_START(_, msg)
    if msg == "GAME_START" then
        EVENTMONITOR_LOADING()
        ready_at = now() + 4
    elseif not prefs then
        ready_at = now()
    end
end

local function tick()
    if not ready_at or now() < ready_at then return end
    if prefs and not current() then
        EVENTMONITOR_LOADING()
        ready_at = now() + 3
        return
    end
    if not prefs then
        team, cid, map, language = identity()
        if not team or not language then return end
        path = "../addons/" .. ID .. "/" .. team .. ".json"
        read_only, unsaved = false, false
        prefs = load()
        retry_menu, last_route = 0, nil
    end
    if retry_menu and now() >= retry_menu then
        local ok, done = pcall(register_menu)
        if ok and done then retry_menu = nil else retry_menu = now() + 5 end
    end
    attach_input()
    local available = not not route()
    if last_route ~= available then
        last_route = available
        draw()
    end
    if pending then
        if pending.candidate then accept(pending.candidate, false)
        elseif now() >= pending.deadline then
            if pending.alternate and not pending.ambiguous then accept(pending.alternate, false)
            else fail() end
        end
    end
    if layout and (layout.sw ~= ui.GetClientInitialWidth() or layout.sh ~= ui.GetClientInitialHeight()) then
        draw()
    end
    if due() and route() then query() end
end

function EVENTMONITOR_TICK()
    local ok = pcall(tick)
    if not ok and pending then pcall(fail) end
    return 1
end

function EVENTMONITOR_ON_INIT(addon, f)
    EVENTMONITOR_LOADING()
    for _, msg in ipairs({fanfare, information, "NOTICE_Dm_!", "NOTICE_SCREEN"}) do
        addon:RegisterMsg(msg, "EVENTMONITOR_NOTICE")
    end
    addon:RegisterMsg("START_LOADING", "EVENTMONITOR_LOADING")
    addon:RegisterMsg("BARRACK_GOSELECT", "EVENTMONITOR_LOADING")
    addon:RegisterMsg("GAME_START", "EVENTMONITOR_START")
    addon:RegisterMsg("GAME_START_3SEC", "EVENTMONITOR_START")
    f:EnableMove(1)
    f:SetEventScript(ui.LBUTTONUP, "EVENTMONITOR_MOVED")
    local timer = GET_CHILD(f, "addontimer", "ui::CAddOnTimer")
    timer:Stop()
    timer:SetUpdateScript("EVENTMONITOR_TICK")
    timer:EnableHideUpdate(1)
    timer:Start(0.5)
end
