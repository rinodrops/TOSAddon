-- Event Monitor. Keep the client's localized response intact, including its arguments.
local ID, VERSION = "eventmonitor", "v1.1.0"
local ACTIVE, INACTIVE, TIMEOUT = 300, 86400, 4
-- UI labels fall back to English for other languages. Polling requires an explicit match.
local auto_languages = {Japanese=true, English=true, en=true, kr=true}
local auto_services = {GLOBAL_JP=true, GLOBAL=true, GLOBAL_KOR=true}
local fanfare, information = "NOTICE_Dm_fanfare", "NOTICE_Dm_information"
local team, cid, path, language, map, prefs
local library, input, guard, retry_menu, last_route, last_reopen
local pending, ready_at, layout, settings, read_only, unsaved
local window, requested_view, placeholder, last_tick
local drag, refresh_on_open, simple_settings
-- Keep the original three saved indices stable.
local scales = {1, 1.15, 1.3, 0.70, 0.85}
local size_names = {"small", "standard", "large", "tiny", "extra_small"}
local size_order = {4, 5, 1, 2, 3}
local startup, last_report = {}
local words = {
    refresh = {"更新", "Refresh", "새로고침"}, common = {"共通設定", "Settings", "공통 설정"},
    back = {"戻る", "Back", "뒤로"}, reset = {"位置を戻す", "Reset position", "위치 초기화"},
    size = {"表示サイズ", "UI size", "표시 크기"}, small = {"小", "Small", "작게"},
    standard = {"標準", "Standard", "기본"}, large = {"大", "Large", "크게"},
    tiny = {"極小", "XXS", "최소"}, extra_small = {"特小", "XS", "아주 작게"},
    reset_width = {"幅を戻す", "Reset width", "너비 초기화"},
    expand = {"展開して更新", "Open and refresh", "펼치고 갱신"},
    store = {"画面端に収納して更新を停止", "Dock and pause updates", "화면 가장자리에 접고 갱신 중지"},
    close = {"完全に非表示", "Hide completely", "완전히 숨기기"},
    reopen = {"Addons から再表示", "Reopen from Addons", "Addons에서 열기"},
    reopen_command = {"/eventmonitor で再表示", "Reopen with /eventmonitor", "/eventmonitor로 열기"},
    no_reopen = {"再表示には AC-Util が必要です", "Reopening requires AC-Util", "다시 열려면 AC-Util이 필요합니다"},
    checking = {"確認中…", "Checking…", "확인 중…"},
    waiting = {"準備中…", "Preparing…", "준비 중…"},
    unavailable = {"表示の再試行中", "Retrying display", "표시 재시도 중"},
    empty = {"未取得", "No result yet", "확인 전"},
    stale = {"更新失敗・自動更新を休止", "Update failed · Paused", "갱신 실패 · 일시 정지"},
    retry = {"「更新」で再試行", "Refresh to retry", "새로고침으로 다시 시도"},
    last = {"最終確認", "Last checked", "마지막 확인"},
    daily = {"次回確認", "Next check", "다음 확인"},
    manual = {"手動更新のみ（/event）", "Manual refresh only (/event)", "수동 갱신만 가능 (/event)"},
    conflict = {"他のアドオンが /event を使用中", "Another addon uses /event", "다른 애드온이 /event 사용 중"},
    old = {"前回の結果", "Previous result", "이전 결과"},
    storage = {"設定を保存できません", "Settings unavailable", "설정 저장 실패"}
}
local function tr(key)
    return words[key][language == "Japanese" and 1 or language == "kr" and 3 or 2]
end
local function now() return imcTime.GetAppTime() end
local function frame() return window end

-- Keep one bounded snapshot. Only fixed stage names enter this file, never
-- callback arguments, raw errors, account IDs, or the contents of a notice.
local function report()
    local text = table.concat({
        VERSION, "last_ok=" .. (startup.ok or "none"), "waiting=" .. (startup.wait or "none"),
        "last_error=" .. (startup.error or "none"), "menu=" .. (startup.menu or "pending"),
        "timer=" .. (startup.timer or "pending"), "display=" .. (startup.display or "hidden")
    }, "\n") .. "\n"
    if last_report == text then return end
    last_report = text
    pcall(function()
        local file = io.open("../addons/eventmonitor/startup.log", "wb")
        if file then
            file:write(text)
            file:close()
        end
    end)
end

local function read(fn)
    local ok, value = pcall(fn)
    if ok then return value end
end

local function country()
    return read(function() return option.GetCurrentCountry() end)
end

local function valid_id(value)
    local s = tostring(value)
    if s:match("^%d+$") and s ~= "0" and #s <= 24 then return s end
end

local function owner()
    local server = valid_id(read(GetServerGroupID))
    if not server then return nil, "server" end
    local aid = valid_id(read(function() return session.loginInfo.GetAID() end))
    if not aid then return nil, "team" end
    return server .. "_" .. aid
end

local function character()
    local id = valid_id(read(function() return session.GetMySession():GetCID() end))
    if not id then return nil, "character" end
    local zone = read(function() return session.GetMapName() end)
    if not zone or zone == "" or zone == "None" then return nil, "map" end
    local lang = country()
    if not lang or lang == "" then return nil, "language" end
    return "c" .. id, zone, lang
end

local function current()
    if not cid or not prefs or owner() ~= team then return false end
    local id, zone, lang = character()
    return id == cid and zone == map and lang == language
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
        or not ({open=true, folded=true, stored=true, closed=true})[data.view]
        or not scales[data.size] or (data.idle and not valid_record(data.idle)) then
        return nil, false
    end
    for k, r in pairs(data.records) do
        if type(k) ~= "string" or not k:match("^c%d+$") or not valid_record(r) then return nil, false end
    end
    if type(data.hold_until) ~= "number" or data.hold_until > os.time() + ACTIVE then
        data.hold_until = nil
    end
    data.x, data.y = tonumber(data.x), tonumber(data.y)
    if data.view == "folded" then data.view = "open" end
    if data.side ~= "right" and data.side ~= "left" then data.side = nil end
    data.inset, data.width = tonumber(data.inset), tonumber(data.width)
    if data.width and data.width <= 0 then data.width = nil end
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
    if prefs.view ~= "open" or prefs.paused[cid] or pending or unsaved or read_only then return false end
    local time = os.time()
    if time < (prefs.hold_until or 0) then return false end
    if prefs.idle then return time >= prefs.idle.at + INACTIVE end
    local r = latest()
    return not r or time >= r.at + ACTIVE
end

local function command_taken()
    return library and library.slashCommands and library.slashCommands["/event"]
end

local function route()
    return auto_languages[language] and config and type(config.GetServiceNation) == "function"
        and auto_services[read(config.GetServiceNation)] and type(ui.Chat) == "function"
        and type(UI_CHAT) == "function" and type(NOTICE_ON_MSG) == "function"
        and input and not command_taken()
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

local function menu_dock()
    local menu = ui.GetFrame("sysmenu")
    return menu and menu:GetChild("hudMenuDock")
end

local function menu_ready(dock)
    local entry = ACUTIL_sysmenuAddons and ACUTIL_sysmenuAddons[ID]
    return dock and entry and entry.functionString == "EVENTMONITOR_OPEN" and dock:GetChild("acutiladdon") ~= nil
end

local function command_ready()
    return library.slashCommands and library.slashCommands["/eventmonitor"] == EVENTMONITOR_OPEN
end

local function reopen_hint()
    if library then
        if read(function() return menu_ready(menu_dock()) end) then return "reopen" end
        if command_ready() then return "reopen_command" end
    end
    return "no_reopen"
end

local function register_menu()
    library = nil
    local lib = require("acutil")
    if type(lib) ~= "table" then return end
    library = lib
    if lib.slashCommand and not command_ready() then
        pcall(lib.slashCommand, "/eventmonitor", EVENTMONITOR_OPEN)
    end
    local dock = menu_dock()
    if not dock then return end
    if not menu_ready(dock) then
        lib.addSysIcon(ID, "option_icon", "Event Monitor", "EVENTMONITOR_OPEN")
    end
    for _, key in ipairs({"character", "content", "community"}) do pcall(align_badge, dock, key) end
    return menu_ready(dock)
end

local function ensure_menu(force)
    if not force and (not retry_menu or now() < retry_menu) then return end
    local ok, done = pcall(register_menu)
    if ok and done then
        startup.menu, retry_menu = "ready", nil
    else
        if not ok then startup.error = "menu" end
        startup.menu, retry_menu = "waiting", now() + 5
    end
end

local function px(n) return math.floor(n * scales[prefs.size] + 0.5) end
local function font(n) return "{ol}{b}{s" .. math.max(11, px(n)) .. "}" end
local function clamp(n, low, high) return math.max(0, math.min(high, math.max(low, math.floor(n)))) end

local function fit(c, x, y, w, h)
    c:SetOffset(x, y)
    c:Resize(w, h)
    return c
end

-- All controls use client UI coordinates. A custom width is independent of font size.
local function control(kind, key, x, y, w, h)
    local c = frame():CreateOrGetControl(kind, key, x, y, w, h)
    AUTO_CAST(c)
    fit(c, x, y, w, h)
    c:EnableHitTest(kind == "button" and 1 or 0)
    c:ShowWindow(1)
    return c
end

local function fill(key, x, y, w, h, color)
    local c = control("picture", key, x, y, w, h)
    c:SetImage("fullwhite")
    c:SetEnableStretch(1)
    c:SetColorTone(color)
    return c
end

local function button(key, x, y, w, h, caption, tip)
    local c = control("button", key, x, y, w, h)
    c:SetSkinName(key == "refresh" and "test_gray_button" or "None")
    c:SetText(caption)
    c:SetEventScript(ui.LBUTTONUP, "EVENTMONITOR_ACTION")
    c:SetEventScriptArgString(ui.LBUTTONUP, key)
    if tip then c:SetTextTooltip(font(13) .. tr(tip)) end
    return c
end

local function drag_target(key, x, y, w, h)
    local c = control("button", key, x, y, w, h)
    c:SetSkinName("None")
    c:SetEventScript(ui.LBUTTONDOWN, "EVENTMONITOR_DRAG_START")
    c:SetEventScriptArgString(ui.LBUTTONDOWN, key)
    c:SetEventScript(ui.LBUTTONUP, "EVENTMONITOR_DRAG_END")
    return c
end

local function header(g)
    local pad, gear = 4, math.max(24, px(30))
    local refresh = math.max(52, px(72))
    local right = g.w - gear - refresh - 2 * pad
    local name = settings and tr("common") or "Event Monitor"
    local text = font(16) .. "{#9ADFFD}||{/}  " .. name
    if settings then
        right = g.w - math.max(60, px(72)) - pad
        button("back", right, 0, g.w - right, g.cap, font(14) .. tr("back"))
    else
        if drag and drag.key == "grip" then
            text = font(16) .. "{#B1F6FF}||  " .. g.w .. " px"
        elseif right >= px(175) and prefs.size <= 3 then
            text = text .. "  " .. font(12) .. "{#D1DEE8}" .. VERSION
        end
        button("refresh", right, 2, refresh, g.cap - 4, font(13) .. tr("refresh"))
            :SetEnable(not pending and route() and 1 or 0)
        button("gear", g.w - gear - pad, 0, gear, g.cap,
            "{img option_icon " .. math.max(17, px(19)) .. " " .. math.max(17, px(19)) .. "}", "common")
    end
    drag_target("move", 0, 0, right, g.cap)
    local title = control("richtext", "title", pad, 0, right - pad, g.cap)
    title:EnableResizeByText(0)
    title:SetTextAlign("left", "center")
    title:SetText(text)
end

local function configuration(g)
    local pad, row = 10, math.max(25, px(30))
    local y, width = g.cap + 5, g.w - 2 * pad
    local label = control("richtext", "size", pad, y, width, row)
    label:SetText(font(14) .. tr("size"))
    y = y + row
    for i, idx in ipairs(size_order) do
        local name, active = size_names[idx], idx == prefs.size
        local x = math.floor((i - 1) * width / 5)
        local w = math.floor(i * width / 5) - x - 1
        fill(name .. "_fill", pad + x, y, w, row, active and "FFC6D6DF" or "FF35464F")
        button(name, pad + x, y, w, row, "{b}{s" .. math.max(11, px(13)) .. "}"
            .. (active and "{#15232C}" or "{#E3E9ED}") .. tr(name))
    end
    y = y + row + 5
    button("reset_width", pad, y, width, row, font(14) .. tr("reset_width") .. "   >")
    button("reset", pad, y + row, width, row, font(14) .. tr("reset") .. "   >")
    y = y + 2 * row + 3
    fill("separator", pad, y, width, 1, "8099B4C0")
    last_reopen = reopen_hint()
    local enabled = last_reopen ~= "no_reopen"
    local color = enabled and "{#FFEDB8}" or "{#899399}"
    button("close", pad, y + 2, width, row, font(14) .. color .. tr("close"), last_reopen)
        :SetEnable(enabled and 1 or 0)
    local hint = control("richtext", "reopen", pad, y + row, width, row)
    hint:EnableResizeByText(0)
    hint:SetTextAlign("center", "center")
    hint:SetText(font(13) .. "{#B3C9D1}" .. tr(last_reopen))
    return y + 2 * row + 5
end

local function edge_tab(g, stored)
    local x, y = (stored or g.left) and 0 or g.w - g.edge, stored and 0 or g.cap
    local arrow = g.left == stored and ">" or "<"
    fill("tab_bg", x, y, g.edge, g.tab_h, "EF223436")
    button("tab", x, y, g.edge, g.tab_h, "{ol}{b}{s11}{#FFEDB8}EM{nl}{s15}" .. arrow,
        stored and "expand" or "store")
end

local function grip(g)
    local x = g.left and g.w - g.grip or 0
    local height = g.h - g.cap
    local c = drag_target("grip", x, g.cap, g.grip, height)
    c:SetEventScript(ui.MOUSEON, "EVENTMONITOR_GRIP_ON")
    c:SetEventScript(ui.MOUSEOFF, "EVENTMONITOR_GRIP_OFF")
    local color = drag and drag.key == "grip" and "FFB1F6FF" or "B081A6B3"
    local line_x, line_y = x + math.floor((g.grip - 6) / 2), g.cap + math.floor((height - 30) / 2)
    fill("bar1", line_x, line_y, 2, 30, color)
    fill("bar2", line_x + 4, line_y, 2, 30, color)
end

local function grip_color(color)
    for _, name in ipairs({"bar1", "bar2"}) do
        local line = frame():GetChild(name)
        if line then
            AUTO_CAST(line)
            line:SetColorTone(color)
        end
    end
end

function EVENTMONITOR_GRIP_ON() grip_color("FFB1F6FF") end
function EVENTMONITOR_GRIP_OFF()
    if not drag then grip_color("B081A6B3") end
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
    if not route() then table.insert(lines, tr(command_taken() and "conflict" or "manual")) end
    if read_only or unsaved then table.insert(lines, "{#FFCD96}" .. tr("storage")) end
    return font(13) .. table.concat(lines, "{nl}" .. font(13)), #lines
end

local function wrapped(c, w, text)
    c:Resize(w, 1)
    c:EnableResizeByText(1)
    c:SetTextFixWidth(1)
    c:SetTextMaxWidth(w)
    c:SetText(text)
    return c:GetHeight()
end

-- Validate substitutions even for manual results received while the panel is hidden.
local function message(text, width)
    local box = GET_CHILD(frame(), "viewport", "ui::CGroupBox")
    local body = GET_CHILD(box, "message", "ui::CRichText")
    local height = wrapped(body, width or px(335), "{@st41}{s" .. math.max(12, px(16)) .. "}" .. text)
    local shown = body:GetText() or ""
    if shown == "" or shown:lower():find("clientmessage.xml", 1, true) then return nil end
    local _, breaks = shown:gsub("{nl}", "\n"):gsub("\n", "")
    return math.max(height, (breaks + 1) * math.max(17, px(22))), box
end

local function content(g)
    local r = latest()
    local text = r and r.text or tr(pending and "checking" or "empty")
    local caption, count = status(r)
    local x = g.left and g.edge + 5 or g.grip
    local width = g.w - g.edge - 5 - g.grip
    local y = g.cap + px(9)
    local foot, line = 8
    if count > 0 then
        line = control("richtext", "status", x, 0, width, 1)
        foot = foot + 5 + math.max(wrapped(line, width, caption), count * math.max(15, px(20)))
    elseif frame():GetChild("status") then
        frame():GetChild("status"):ShowWindow(0)
    end
    local full, box = message(text, width)
    if not full then return nil end
    local available = math.max(24, g.sh - y - foot)
    if full > available then
        full = message(text, width - 18)
        if not full then return nil end
    end
    local visible = math.min(full, available)
    fit(box, x, y, width, visible)
    local scroll = full > visible and 1 or 0
    box:EnableHitTest(scroll)
    box:EnableScrollBar(scroll)
    if scroll == 1 then box:SetScrollBarSkinName("tos_renewal_vscroll") end
    if not layout or layout.text ~= text or scroll == 0 then box:SetScrollPos(0) end
    box:ShowWindow(1)
    if line then line:SetOffset(x, y + visible + 5) end
    g.text = text
    return math.max(y + visible + foot, g.cap + g.tab_h)
end

local function clear_controls()
    local f = frame()
    for i = 0, f:GetChildCount() - 1 do
        local c = f:GetChildByIndex(i)
        if c:GetName() ~= "addontimer" then c:ShowWindow(0) end
    end
end

-- These controls are in the XML so they also work before dynamic drawing is ready.
local function simple_row(key)
    local f = frame()
    local view = requested_view or (prefs and prefs.view)
    drag, layout = nil, nil
    if view ~= "open" then
        placeholder, startup.display = nil, "hidden"
        f:ShowWindow(0)
        return
    end
    if placeholder == key and (not simple_settings or last_reopen == reopen_hint()) then return end
    if not cid then language = country() end
    pcall(clear_controls)
    f:Resize(375, 32)
    f:SetPos(24, 265)
    if simple_settings then
        last_reopen = reopen_hint()
        local back = GET_CHILD(f, "startup_back", "ui::CButton")
        back:SetText("{ol}{b}{s14}" .. tr("back"))
        back:ShowWindow(1)
        local hide = GET_CHILD(f, "startup_hide", "ui::CButton")
        local enabled = last_reopen ~= "no_reopen"
        hide:SetText("{ol}{b}{s14}" .. tr(enabled and "close" or last_reopen))
        hide:SetTextTooltip("{ol}{s13}" .. tr(last_reopen))
        hide:SetEnable(enabled and 1 or 0)
        hide:ShowWindow(1)
    else
        local title = GET_CHILD(f, "startup", "ui::CRichText")
        title:ShowWindow(1)
        f:GetChild("startup_gear"):ShowWindow(1)
        local caption = "{ol}{b}{s16}{#9ADFFD}||  {/}Event Monitor  {s12}" .. VERSION
        title:SetText(caption .. "    {s14}" .. tr(key))
    end
    f:ShowWindow(1)
    placeholder, startup.display = key, key
end

function EVENTMONITOR_SIMPLE_SETTINGS()
    local key = placeholder
    if not key then return end
    simple_settings, placeholder = not simple_settings, nil
    simple_row(key)
end

local function geometry()
    local sw, sh = ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
    local minimum = math.min(sw, math.max(215, px(260)))
    local width = clamp(prefs.width or px(375), minimum, sw)
    -- Migrate a saved absolute position once. Preserve the distance to the
    -- outside edge when a different font size or resolution changes the width.
    if not prefs.side or not prefs.inset then
        local x = clamp(prefs.x or 24, 0, sw - width)
        prefs.side = x + width / 2 >= sw / 2 and "right" or "left"
        prefs.inset = prefs.side == "left" and x or sw - x - width
    end
    local left = prefs.side == "left"
    local gap = clamp(prefs.inset, 0, sw - width)
    if settings then width = math.min(sw, px(375)) end
    if drag and drag.key == "grip" then width, gap = drag.width, drag.gap end
    local x = clamp(left and gap or sw - gap - width, 0, sw - width)
    return {sw=sw, sh=sh, w=width, x=x, y=prefs.y or 265, left=left, gap=gap,
        cap=math.max(30, px(32)), edge=math.max(26, px(28)), tab_h=math.max(46, px(44)),
        grip=math.max(14, px(14)), minimum=minimum}
end

local draw_step
local function render()
    local f = frame()
    if prefs.view == "closed" then
        layout = nil
        f:ShowWindow(0)
        return true
    end
    local g = geometry()
    if not drag then clear_controls() end
    draw_step = "header"
    if prefs.view == "stored" then
        g.w, g.h = g.edge, g.tab_h
        g.x, g.y = g.left and 0 or g.sw - g.w, g.y + g.cap
        edge_tab(g, true)
    else
        header(g)
        draw_step = "body"
        if settings then
            g.h = configuration(g)
        else
            g.h = content(g)
            if not g.h then return false end
            edge_tab(g, false)
            grip(g)
        end
        fit(f:GetChild("background"), 0, g.cap, g.w, g.h - g.cap):ShowWindow(1)
    end
    draw_step = "position"
    g.y = clamp(drag and drag.y or g.y, 0, g.sh - g.h)
    if drag and drag.key == "move" then g.x = clamp(drag.x, 0, g.sw - g.w) end
    layout = g
    f:Resize(g.w, g.h)
    f:SetPos(g.x, g.y)
    f:ShowWindow(1)
    simple_settings = nil
    return true
end

local function draw()
    placeholder, draw_step = nil, "frame"
    local ok, shown = pcall(render)
    if ok and shown then
        startup.display, startup.ok, startup.wait = prefs.view, "display", nil
    else
        startup.error, startup.wait = "display-" .. draw_step, "display"
        pcall(simple_row, "unavailable")
    end
    report()
    return ok and shown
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

-- ChatAlias also accepts the Korean spelling. Outgoing requests always use /event.
local function is_event_command(msg)
    if type(msg) ~= "string" then return false end
    local command = msg:match("^%s*(/%S+)%s*$") or msg:match("^%s*/[rpysgw]%s+(/%S+)%s*$")
    return command == "/event" or command == "/이벤트"
end

-- Keep the player's command on its original path, including while closed.
-- Any manual input during a poll gives priority to the normal center notice.
local function attach_input()
    if input or type(UI_CHAT) ~= "function" then return end
    local original = UI_CHAT
    input = original
    guard = function(msg, ...)
        if pending then pending.interrupted = true end
        if is_event_command(msg) and current() then
            begin(true)
            pcall(draw)
        end
        return original(msg, ...)
    end
    UI_CHAT = guard
end

local last_request
local function query()
    if pending or not current() or prefs.view ~= "open" or not route() then return end
    local t = now()
    if last_request and t >= last_request and t - last_request < 1 then return end
    last_request = t
    local state = begin(false)
    if not draw() then release() return end
    -- Keep a short-lived guard on disk if loading interrupts the request.
    prefs.hold_until = os.time() + ACTIVE
    save()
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

local function pointer()
    if GET_MOUSE_POS and ui.GetRatioWidth and ui.GetRatioHeight then
        local x, y = GET_MOUSE_POS()
        local sx, sy = ui.GetRatioWidth(), ui.GetRatioHeight()
        if sx > 0 and sy > 0 then return math.floor(x / sx), math.floor(y / sy) end
    end
    return math.floor(ui.GetCursorPosX() * ui.GetClientInitialWidth() / ui.GetSceneWidth()),
        math.floor(ui.GetCursorPosY() * ui.GetClientInitialHeight() / ui.GetSceneHeight())
end

local function drag_step(released)
    local d = drag
    if not d then return 0 end
    if not layout or layout.sw ~= ui.GetClientInitialWidth() or layout.sh ~= ui.GetClientInitialHeight() then
        drag = nil
        draw()
        return 0
    end
    local x, y = pointer()
    local dx, dy = x - d.mx, y - d.my
    if d.key == "grip" then
        local width = clamp(d.start_w + (layout.left and dx or -dx), layout.minimum, layout.sw - d.gap)
        if width ~= d.width then
            d.width = width
            if not draw() then return 0 end
        end
    else
        d.x = clamp(d.start_x + dx, 0, layout.sw - layout.w)
        d.y = clamp(d.start_y + dy, 0, layout.sh - layout.h)
        frame():SetPos(d.x, d.y)
    end
    if not released and mouse.IsLBtnPressed() == 1 then return 1 end

    drag = nil
    if not current() then return 0 end
    if d.key == "grip" then
        EVENTMONITOR_GRIP_OFF()
        if d.start_w == d.width then
            header(layout)
            return 0
        end
        prefs.width, prefs.inset, prefs.x = d.width, d.gap, layout.x
    else
        if d.x == d.start_x and d.y == d.start_y then return 0 end
        local max_x = layout.sw - layout.w
        if d.x < 8 then d.x = 0 elseif max_x - d.x < 8 then d.x = max_x end
        prefs.side = d.x + layout.w / 2 >= layout.sw / 2 and "right" or "left"
        prefs.inset = prefs.side == "left" and d.x or max_x - d.x
        prefs.x, prefs.y = d.x, d.y
    end
    save()
    draw()
    return 0
end

function EVENTMONITOR_DRAG()
    local ok, result = pcall(drag_step, false)
    if ok then return result end
    drag = nil
    draw()
    return 0
end

function EVENTMONITOR_DRAG_START(_, _, key)
    if drag or not layout or not current() or prefs.view ~= "open" then return end
    if key ~= "move" and (settings or key ~= "grip") then return end
    local mx, my = pointer()
    drag = {key=key, mx=mx, my=my, start_x=layout.x, start_y=layout.y, start_w=layout.w,
        x=layout.x, y=layout.y, width=layout.w, gap=layout.gap}
    if key == "grip" then EVENTMONITOR_GRIP_ON() end
    frame():RunUpdateScript("EVENTMONITOR_DRAG", 0.01, 0, 0, 1)
end

function EVENTMONITOR_DRAG_END()
    if drag then drag_step(true) end
end

function EVENTMONITOR_ACTION(_, _, key)
    if not current() or drag then return end
    if key == "refresh" then query() return end
    if key == "close" then EVENTMONITOR_CLOSE() return end
    if key == "tab" then
        if prefs.view == "stored" then EVENTMONITOR_OPEN() return end
        if prefs.view ~= "open" or settings then return end
        -- Stop suppressing the central notice immediately, but keep the listener
        -- until the existing request completes. A fast reopen must not send twice.
        if pending then
            pending.interrupted = true
            if pending.hook and NOTICE_ON_MSG == pending.hook then NOTICE_ON_MSG = pending.original end
        end
        prefs.view, prefs.y, refresh_on_open = "stored", layout.y, nil
    elseif key == "gear" then settings = true
    elseif key == "back" then settings = false
    elseif key == "reset" then prefs.x, prefs.y, prefs.side, prefs.inset = nil, nil, "left", 24
    elseif key == "reset_width" then prefs.width = nil
    else
        for idx, name in ipairs(size_names) do
            if key == name then prefs.size = idx break end
        end
    end
    if key ~= "gear" and key ~= "back" then save() end
    draw()
end

local function reset_character()
    drag, refresh_on_open, simple_settings = nil, nil, nil
    release()
    if guard and UI_CHAT == guard then
        UI_CHAT, input, guard = input, nil, nil
    end
    cid, map, layout, placeholder, last_route, settings = nil, nil, nil, nil, nil, false
end

function EVENTMONITOR_LOADING()
    reset_character()
    prefs, team, path, ready_at, requested_view = nil, nil, nil, nil, nil
    startup.display = "hidden"
    frame():ShowWindow(0)
end

-- The saved view belongs to a team. It is safe to open or close it before
-- character progress becomes available, but never write to an unverified path.
local function apply_view()
    if not requested_view or not prefs then return end
    if prefs.view ~= requested_view then
        refresh_on_open = prefs.view == "stored" and requested_view == "open" and not pending
        prefs.view = requested_view
        save()
    end
    requested_view = nil
end

function EVENTMONITOR_CLOSE()
    -- Registration can change after the settings panel was drawn.
    if reopen_hint() == "no_reopen" then return end
    drag, refresh_on_open, simple_settings, settings, layout = nil, nil, nil, false, nil
    requested_view, placeholder, startup.display = "closed", nil, "hidden"
    release()
    if team and owner() == team then apply_view() end
    frame():ShowWindow(0)
    report()
end

local function prepare()
    local account, reason = owner()
    if team ~= account then
        reset_character()
        team, prefs, path = nil, nil, nil
        if account then
            path = "../addons/" .. ID .. "/" .. account .. ".json"
            read_only, unsaved = false, false
            prefs = load()
            team, startup.ok = account, "settings"
        end
    end
    if not account then
        startup.wait = reason
        simple_row("waiting")
        return false
    end
    apply_view()
    local id, zone, lang = character()
    if cid and (id ~= cid or zone ~= map or lang ~= language) then
        reset_character()
        ready_at = now() + 3
    end
    if not id then
        startup.wait = zone
        simple_row("waiting")
        return false
    end
    if not cid then
        cid, map, language = id, zone, lang
        startup.ok, startup.wait = "character", nil
    end
    return true
end

local function tick()
    ensure_menu(false)
    if not ready_at or not prepare() then return end
    attach_input()
    if drag and mouse.IsLBtnPressed() == 0 then EVENTMONITOR_DRAG_END() end
    local available = not not route()
    if last_route ~= available or placeholder or (settings and last_reopen ~= reopen_hint()) or
        (layout and (layout.sw ~= ui.GetClientInitialWidth() or layout.sh ~= ui.GetClientInitialHeight())) then
        if not draw() then
            if pending then fail() end
            last_route = nil
            return
        end
        last_route = available
    end
    if pending then
        if pending.candidate then accept(pending.candidate, false)
        elseif now() >= pending.deadline then
            if pending.alternate and not pending.ambiguous then accept(pending.alternate, false)
            else fail() end
        end
    end
    if now() >= ready_at and not drag and available and (refresh_on_open or due()) then
        refresh_on_open = nil
        query()
    end
end

local function update()
    local ok = pcall(tick)
    if not ok then
        startup.error = prefs and "update" or "settings"
        if pending then pcall(fail) end
        last_route = nil
        pcall(simple_row, "unavailable")
    end
    report()
end

function EVENTMONITOR_OPEN()
    drag, simple_settings = nil, nil
    requested_view, settings, placeholder, last_route = "open", false, nil, nil
    if ready_at then update() else simple_row("waiting") end
    ui.SetTopMostFrame(frame())
end

function EVENTMONITOR_START(_, msg)
    -- Initialization may precede the system menu. Recheck it independently
    -- of the character and render directly, even with a dormant hidden timer.
    ensure_menu(true)
    last_route = nil
    if not ready_at then ready_at = now() + 4 end
    if msg == "GAME_START_3SEC" then ready_at = now() end
    update()
end

function EVENTMONITOR_TICK()
    last_tick, startup.timer = now(), "running"
    update()
    return 1
end

function EVENTMONITOR_FPS()
    local t = now()
    if last_tick and t >= last_tick and t - last_tick < 1 then return end
    last_tick, startup.timer = t, "fallback"
    update()
end

local function start_timer(f)
    if f.EnableHideProcess then f:EnableHideProcess(1) end
    local timer = GET_CHILD(f, "addontimer", "ui::CAddOnTimer")
    timer:Stop()
    timer:SetUpdateScript("EVENTMONITOR_TICK")
    timer:EnableHideUpdate(1)
    timer:Start(0.5)
end

function EVENTMONITOR_ON_INIT(addon, f)
    window, last_tick, last_report = f, nil, nil
    startup = {ok="init", wait="entry"}
    report()
    EVENTMONITOR_LOADING()
    for _, msg in ipairs({"GAME_START", "ZONE_ENTER_COMPLETE", "GAME_START_3SEC"}) do
        addon:RegisterMsg(msg, "EVENTMONITOR_START")
    end
    for _, msg in ipairs({"START_LOADING", "MOVE_ZONE", "BARRACK_GOSELECT"}) do
        addon:RegisterMsg(msg, "EVENTMONITOR_LOADING")
    end
    addon:RegisterMsg("FPS_UPDATE", "EVENTMONITOR_FPS")
    for _, msg in ipairs({fanfare, information, "NOTICE_Dm_!", "NOTICE_SCREEN"}) do
        addon:RegisterMsg(msg, "EVENTMONITOR_NOTICE")
    end
    startup.ok = "callbacks"
    ensure_menu(true)
    if pcall(start_timer, f) then
        startup.timer = "armed"
    else
        startup.error, startup.timer = "timer", "failed"
    end
    report()
    f:EnableMove(0)
    f:SetEventScript(ui.LBUTTONUP, "EVENTMONITOR_DRAG_END")
end
