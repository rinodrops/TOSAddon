-- Event, dialog and actor APIs are local spies. Never call a live client.
return function(t)
    local e, ui, s, press = t.env, t.env.ui, t.env.session, t.press
    local function event(msg, ...) e[assert(t.events[msg], msg)](nil, msg, ...) end
    local now, map, target, busy = 40, "c_Klaipe", 7, false
    local function step(n)
        for i = 1, n or 1 do now = now + 0.5 t.tick() end
    end
    local function noop() end
    local function no() return false end
    local function zero() return 0 end
    local function actor(name)
        return {GetName = function() return name end}
    end
    local path = t.root .. "901.json"
    local old = {version = 2, paused = false, zoom = 336, ui_scale = 115, party_ids = "15,16",
        reward_week = "current", keep_first = false, weekly_boss_reward = false}
    for key in pairs(t.allowed) do old[key] = false end
    t.login("901", "Japanese")
    t.disk[path] = vim.json.encode(old)
    local function saved() return vim.json.decode(t.disk[path]) end
    local get = e.GetClass
    e.GetClass = function(kind, name)
        if kind == "Map" then return {ClassName = map, MapType = map == "field" and "Field" or "City"} end
        return get(kind, name)
    end
    s.GetMapName = function() return map end
    s.GetTargetHandle = function() return target end
    e.imcTime = {GetAppTime = function() return now end, GetDifSec = function(last) return last.remaining end}
    e.geTime = {GetServerSystemTime = zero}
    local deadline = {wYear = 2026, wMonth = 12, wDay = 20, wHour = 9, wMinute = 5, wSecond = 0, remaining = 10}
    s.GodProtection = {GetEndTime = function() return deadline end, GetSilverCost = function() return 100 end,
        RequestBidFieldBossWorldEvent = t.forbid}
    local button, window = t.frameset("minimized_godprotection_button"), t.frameset("godprotection")
    local silver = t.frameset("silver_gacha")
    window:add("dedication_silver")
    window:ShowWindow(0)
    silver:ShowWindow(0)
    local opens, resets = 0, 0
    ui.GetFirstMsgBox = function() return nil end
    ui.CheckHoldedUI = function() return busy end
    ui.OpenFrame = function(name)
        assert(name == "godprotection")
        opens = opens + 1
        window:ShowWindow(1)
    end
    e.GODPROTECTION_GET_MULTI_COUNT = zero
    e.GODPROTECTION_DEDICATION_INIT = function() resets = resets + 1 end
    e.AUTO_GODPROTECTION_DEDICATION_INIT = noop
    e.GODPROTECTION_REMAIN_TIME, e.GODPROTECTION_ITME_LIST_UPDATE, e.GODPROTECTION_MULTI_COUNT_UPDATE = noop, noop, noop
    e.GODPROTECTION_AUTO_START_BTN_CLICK = t.forbid
    local function native_open(f) return f, 42 end
    e.GODPROTECTION_OPEN = native_open
    if e.TEST_HELPERS then
        e.TEST_HELPERS()
    else
        e.IS_GODPROTECTION_MAP = function(cls) return cls.ClassName == "c_Klaipe" or cls.ClassName == "c_orsha" end
        e.GODPROTECTION_DO_OPEN = function() ui.OpenFrame("godprotection") e.GODPROTECTION_DEDICATION_INIT() end
    end
    local function begin(n)
        deadline.wMinute = n
        event("FIELD_BOSS_WORLD_EVENT_START")
        step()
    end
    t.init()
    t.panel()
    press("page_2")
    t.check_switch("goodbye_ragana", "OFF")
    press("goddess_details")
    t.check_switch("auto_gacha", "OFF")
    t.check_switch("bet_enabled", "OFF", true)
    t.check_switch("bet_first", "ON")
    t.check_switch("bet_second", "ON")
    step(6)
    begin(5)
    assert(opens == 0)
    button:ShowWindow(0)
    press("switch_auto_gacha")
    begin(5)
    assert(opens == 0)
    button:ShowWindow(1)
    step(2)
    assert(opens == 1 and resets == 1 and saved().goddess_end == "20261220090500")
    window:ShowWindow(0)
    begin(5)
    map = "c_orsha"
    event("GAME_START")
    step(8)
    t.init()
    step(7)
    begin(5)
    assert(opens == 1 and window.visible == 0)
    window:ShowWindow(1)
    begin(6)
    window:ShowWindow(0)
    begin(6)
    silver:ShowWindow(1)
    begin(7)
    silver:ShowWindow(0)
    begin(7)
    busy = true
    begin(8)
    busy = false
    deadline.remaining = 0
    begin(9)
    event("FIELD_BOSS_WORLD_EVENT_END")
    deadline.remaining = 10
    step(3)
    map = "field"
    begin(10)
    assert(opens == 1 and resets == 1)
    map = "c_Klaipe"
    begin(11)
    assert(opens == 2 and resets == 2 and saved().reward_week == "current" and saved().party_ids == "15,16")
    deadline.wMinute = 12
    event("FIELD_BOSS_WORLD_EVENT_START")
    local f, code = e.GODPROTECTION_OPEN(window)
    assert(f == window and code == 42)
    window:ShowWindow(0)
    step(2)
    begin(12)
    assert(opens == 2 and resets == 2)
    t.panel()
    press("page_2")
    press("goddess_details")
    press("switch_auto_gacha")
    press("back")
    window:ShowWindow(0)
    begin(13)
    assert(opens == 2 and e.GODPROTECTION_OPEN == native_open)
    print("PASS event display, one open per deadline, manual close, reentry, busy and expired events")

    local menu = t.frameset("dialogselect")
    local first, second = menu:add("item1Btn"), menu:add("item2Btn")
    local x, y, moves, callback = 10, 20, 0, nil
    function t.ui:RunUpdateScript(fn, dt)
        assert(fn == "MINI_ADDONS_RD_STORAGE_FOCUS" and dt > 0)
        callback = e[fn]
    end
    local function flush()
        if callback then assert(callback() == 0) callback = nil end
    end
    e.ClMsg = function(key) return key == "WareHouse" and "Personal Storage" or "Team Storage" end
    e.info = {IsPC = function(h) return h == 101 and 1 or 0 end}
    e.control = {DialogSelect = t.forbid, DialogItemSelect = t.forbid}
    s.SetSelectDlgList, s.IsMultipleSelect, s.IsShowSelDlgMsgBox = t.forbid, no, no
    e.mouse = {GetX = function() return x end, GetY = function() return y end, IsLBtnPressed = zero,
        SetPos = function(a, b) x, y, moves = a, b, moves + 1 end, SetHidable = noop}
    e.GET_SCREEN_XY = function(c) return 10, c == first and 20 or 60 end
    if not e.TEST_HELPERS then
        e.DIALOGSELECT_ITEM_SELECT = function(f)
            e.mouse.SetPos(e.GET_SCREEN_XY(f:GetChild("item" .. e.DialogSelect_index .. "Btn")))
        end
    end
    local function greet(key, count)
        x, y = 10, 20
        e.g_lastClassName = key or "WAREHOUSE_DLG"
        e.DialogSelect_Type, e.DialogSelect_index = 0, 1
        first:SetText("{s18}Personal Storage{/}")
        second:SetText("{b}Team Storage{/}")
        for i, b in ipairs({first, second}) do b:SetEventScript(ui.LBUTTONUP, "control.DialogSelect(" .. i .. ")") end
        event("DIALOG_CHANGE_SELECT", e.g_lastClassName, 0)
        for n = 1, count or 2 do
            e.DialogSelect_count = n
            event("DIALOG_ADD_SELECT", "choice", n)
        end
    end
    press("page_6")
    t.check_switch("dialog_ctrl", "OFF")
    greet()
    flush()
    assert(moves == 0)
    press("switch_dialog_ctrl")
    for town, key in pairs({c_Klaipe = "WAREHOUSE_DLG", c_orsha = "ORSHA_WAREHOUSE_DLG",
        c_fedimian = "WAREHOUSE_FEDIMIAN_DLG"}) do
        map = town
        greet(key, 3)
        local before = moves
        flush()
        assert(moves == before + 1 and y == 60 and e.DialogSelect_index == 2)
        event("DIALOG_ADD_SELECT", "late", 4)
        flush()
        assert(moves == before + 1)
    end
    map = "c_Klaipe"
    greet("ORSHA_WAREHOUSE_DLG") flush()
    greet("NPC_PERSONAL_HOUSING_MANAGER_DLG_2") flush()
    greet(nil, 4) flush()
    greet() x = 30 flush()
    greet() target = 9 flush()
    greet() e.g_lastClassName = "changed" flush()
    greet() second:SetText("Different") flush()
    greet() second:SetEnable(0) flush() second:SetEnable(1)
    greet() e.DialogSelect_index = 3 flush()
    greet() event("DIALOGSELECT_DOWN") flush()
    greet() event("DIALOG_ADD_SELECT_MULTIPLE") flush()
    greet() event("DIALOG_CLOSE") flush()
    greet() press("switch_dialog_ctrl") flush()
    assert(moves == 3)
    print("PASS native warehouse focus, all towns, manual input, no automatic choice")

    -- Drive SkipSwitch's real NPC timer and the client's real list builder
    -- in both callback orders. Only the stock opener may open the list.
    if e.TEST_HELPERS then
        local ss = setmetatable({io = {open = function(_, mode)
            assert(mode == "r")
            return {read = function() return '{"npc":true}' end, close = noop}
        end}}, {__index = e})
        setfenv(assert(loadfile("../../skipswitch/src/skipswitch.lua")), ss)()
        local skip, dialog = t.frameset("skipswitch"), t.frameset("dialog")
        for _, name in ipairs({"SS", "NPC", "BOOK", "addontimer", "grip", "settings", "NPCLabel", "BOOKLabel",
            "NPC100", "NPC115", "NPC130", "BOOK100", "BOOK115", "BOOK130"}) do skip:add(name) end
        local hooks, opened = {}, 0
        ss.SKIPSWITCH_ON_INIT({RegisterMsg = function(_, k, cb) hooks[k] = ss[cb] end}, skip)
        dialog:SetUserValue("DialogType", 2)
        dialog:add("textlist").IsFlowed = zero
        for _, name in ipairs({"shop", "questreward", "inputstring", "editmsgbox", "warningmsgbox",
            "warningmsgbox_ex", "warningmsgbox_item", "directormode"}) do
            if t.frames[name] then t.frames[name]:ShowWindow(0) end
        end
        menu:add("numberEdit")
        menu:add("numberHelp")
        menu:SetUserValue("MAX_WIDTH", 540)
        menu.Update = noop
        e.GET_DIALOGSELECT_ITEMBTN_COUNT = function() return 2 end
        e.DIALOGSELECT_QUEST_REWARD_ADD = zero
        e.dic = {getTranslatedStr = function(text) return text end}
        ui.OpenFrame = function(name)
            assert(name == "dialogselect")
            opened = opened + 1
            menu:ShowWindow(1)
        end
        press("switch_dialog_ctrl")
        for i = 1, 2 do
            local function deliver(msg, str, n)
                if i == 1 then event(msg, str, n) end
                e.DIALOGSELECT_ON_MSG(menu, msg, str, n)
                hooks[msg](skip, msg, str, n)
                if i == 2 then event(msg, str, n) end
            end
            s.SetSelectDlgList = function()
                deliver("DIALOG_ADD_SELECT", "Personal Storage", 1)
                deliver("DIALOG_ADD_SELECT", "Team Storage", 2)
            end
            menu:ShowWindow(0)
            e.g_lastClassName = "WAREHOUSE_DLG"
            deliver("DIALOG_CHANGE_SELECT", e.g_lastClassName, 0)
            now = now + 0.25
            ss.SKIPSWITCH_TICK(skip)
            assert(opened == i and e.DialogSelect_index == 1, t.errors[2] or
                ("Expected one stock list, got " .. opened .. " with row " .. e.DialogSelect_index))
            flush()
            ss.SKIPSWITCH_TICK(skip)
            assert(opened == i and e.DialogSelect_index == 2 and y == 60)
            hooks.DIALOG_CLOSE(skip, "DIALOG_CLOSE")
            event("DIALOG_CLOSE")
        end
        press("switch_dialog_ctrl")
        print("PASS SkipSwitch and stock dialog callbacks in both orders")
    end

    local actors, labels, actions = {}, {}, {}
    local kr = "[마신의 유혹]{nl}마신 라가나의 환영"
    actors[101], labels[101] = actor(kr), "npc_Ragana_shop"
    actors[102], labels[102] = actor(kr), "different"
    actors[103] = actor(kr .. " copy")
    e.SelectObject = function()
        local list = {101, 102, 103}
        if actors[104] then list[#list+1] = 104 end
        return list, #list
    end
    e.GetHandle = function(n) return n end
    e.info.GetMonsterClassName = function(n)
        if n == 103 then error("Unknown NPC") end
        return labels[n]
    end
    e.world = {GetActor = function(h) return actors[h] end, Leave = t.forbid}
    e.movie = {ShowModel = function(h, show)
        assert(h == 104)
        actions[#actions + 1] = show
    end}
    press("page_2")
    press("switch_goodbye_ragana")
    step(7)
    assert(#actions == 0)
    actors[104], labels[104] = actor("localized"), "npc_Ragana_shop"
    step(12)
    assert(table.concat(actions) == "0")
    press("switch_goodbye_ragana")
    assert(table.concat(actions) == "01")
    labels[104], actors[104] = nil, actor(kr)
    press("switch_goodbye_ragana")
    t.pause()
    step(7)
    assert(table.concat(actions) == "0101")
    press("resume")
    assert(table.concat(actions) == "01010")
    actors[104] = actor(kr)
    press("page_2")
    press("switch_goodbye_ragana")
    assert(table.concat(actions) == "01010")
    map = "field"
    press("switch_goodbye_ragana")
    step(6)
    assert(table.concat(actions) == "01010")
    map = "c_Klaipe"
    actors[104] = actor("[魔神の誘惑]{nl}魔神ラガナの幻影")
    step(8)
    event("BARRACK_GOSELECT")
    step(8)
    assert(table.concat(actions) == "0101001")
    print("PASS reversible Ragana model, player exclusion, exact names, pause, actor reuse and barrack")
end
