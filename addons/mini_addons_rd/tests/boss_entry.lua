-- Simulate board controls and server state. Never enter a raid or load P.
-- With a client snapshot, run the stock handlers against the same spies.
return function(t)
    local e, press, path = t.env, t.press, t.root .. "916.json"
    local fields = t.ui.children.options.children
    local board = t.frameset("induninfo")
    local tab, overlay = board:add("tab"), board:add("v3FavOverlay")
    overlay:ShowWindow(0)
    local box = board:add("v3ListBox")
    local head = box:add("v3ListHead", "0/10")
    local rows = box:CreateOrGetControl("groupbox", "v3ListRows", 0, 32, 556, 356)
    local detail, manage = board:add("v3Detail", "selected"), box:add("v3FavManage")
    local stock, joint = board:add("joinenter"), board:add("field_boss_joinenter")
    function stock:GetParent() return board end
    joint.GetParent = stock.GetParent
    local used, limit, week, now = 2, 3, 10, 100
    local quest, requests, modal, hold = "PROGRESS", {}
    local clock = {wYear=2026, wMonth=12, wDay=31, wHour=13, wMinute=0, wSecond=0}
    local schedule = {StartHour_1=13, StartHour_2=21, EnteranceDurationSecond=90}
    local values = {cur=0, max=0}
    function stock:SetTextByKey(k, v) values[k] = v end
    function stock:GetTextByKey(k) return values[k] end
    tab.index = 0
    function tab:GetSelectItemIndex() return self.index end
    function rows:Update() self.updated = (self.updated or 0) + 1 end
    local function original(frame, index)
        assert(frame == board)
        tab.index = index
        return "native", nil, index
    end
    e.INDUNINFO_V3_ON_TOGGLE = original
    e.imcTime.GetAppTime = function() return now end
    e.geTime = {GetServerSystemTime=function() return clock end}
    e.ui.CheckHoldedUI = function() return hold == true end
    e.ui.GetFirstMsgBox = function() return modal end
    e.session.weeklyboss = {GetNowWeekNum=function() return week end}
    e.g_weeklyBossCategory = 804
    e.GetClassByNumProp = function(cls, prop, id)
        assert(cls == "Indun" and prop == "PlayPerResetType" and id == 804)
        return {PlayPerReset=limit}
    end
    e.GetMyAccountObj = function() return {IndunWeeklyEnteredCount_804=used} end
    e.TryGetProp = function(obj, k, fallback) return obj and obj[k] or fallback end
    e.GET_CONNECTED_SERVER_NATION = function() return "GLOBAL" end
    e.GetServerGroupID = function() return "TestServer" end
    e.GetClass = function(cls, id)
        if cls == "fieldboss_worldevent_schedulel" and id == "TestServer" then return schedule end
        return {Name="Test", StartMap="Town"}
    end
    e.GetMyPCObject = function() return {} end
    e.ClMsg, e.ScpArgMsg = function() return "Enter?" end, function() return "Reminder" end
    local quest_id
    e.SCR_QUEST_CHECK = function(_, id) quest_id = id return quest end
    e.ui.MsgBox = function(text, callback)
        local kind = callback == "WEEKLY_BOSS_JOIN_ENTER_CLICK_MSG(0)" and "weekly" or "joint"
        assert(kind == "weekly" or callback == "FIELD_BOSS_JOIN_ENTER_CLICK_MSG()")
        requests[#requests + 1] = kind .. (text:find("Reminder") and " reminder" or " prompt")
    end
    e.ReqEnterWeeklyBossIndun = function(mode)
        assert(mode == 0 and values.cur == used and values.max == limit)
        requests[#requests + 1] = "weekly entry"
    end
    e.ReqEnterFieldBossIndun = function() requests[#requests + 1] = "joint entry" end
    if e.TEST_BOSS_ENTRY then
        e.TEST_BOSS_ENTRY()
    else
        e.SET_WEEKLYBOSS_INDUN_COUNT = function() values.cur, values.max = used, limit end
        e.INDUNINFO_V3_FIELDBOSS_HOURS = function()
            return {schedule.StartHour_1, schedule.StartHour_2}, schedule.EnteranceDurationSecond
        end
        e.WEEKLY_BOSS_JOIN_ENTER_CLICK_MSG = e.ReqEnterWeeklyBossIndun
        e.FIELD_BOSS_JOIN_ENTER_CLICK_MSG = e.ReqEnterFieldBossIndun
        local function message(id, callback)
            local text = e.SCR_QUEST_CHECK({}, id) == "POSSIBLE" and "Reminder" or ""
            e.ui.MsgBox(text .. "Enter?", callback)
        end
        e.WEEKLY_BOSS_JOIN_ENTER_CLICK = function()
            message("P_W_EP13_12", "WEEKLY_BOSS_JOIN_ENTER_CLICK_MSG(0)")
        end
        e.FIELD_BOSS_JOIN_ENTER_CLICK = function()
            message("P_W_EP13_13", "FIELD_BOSS_JOIN_ENTER_CLICK_MSG()")
        end
    end
    local native_weekly, native_joint = e.WEEKLY_BOSS_JOIN_ENTER_CLICK, e.FIELD_BOSS_JOIN_ENTER_CLICK
    local function p_shortcut() e.FIELD_BOSS_JOIN_ENTER_CLICK(board, joint) end
    local function setup(country, size)
        local cfg = {version=2, paused=false, zoom=336, ui_scale=size, party_ids="1,9"}
        for k in pairs(t.allowed) do cfg[k] = false end
        t.disk[path], t.disk[path .. ".bak"] = vim.json.encode(cfg), nil
        t.login("916", country)
        t.init()
        t.panel()
        press("page_3")
        t.layout(t.ui)
        press("boss_details")
        t.layout(t.ui)
        t.check_switch("boss_entry", "OFF")
        local tip = ({Japanese="週間クエスト", English="weekly quest", kr="주간 퀘스트"})[country]
        t.check_switch("boss_skip", "ON", tip)
        t.check_switch("boss_skip_quest", "OFF", tip)
        assert(fields["toggle_" .. size .. "_2"].enabled == 0 and fields["toggle_" .. size .. "_3"].enabled == 0)
        assert(rows.y == 32 and rows.height == 356)
        press("switch_boss_entry")
        assert(rows.y == 90 and rows.height == 298, t.errors[2])
        t.layout(t.ui)
    end
    for j, country in ipairs({"English", "kr", "Japanese"}) do
        setup(country, ({100, 130, 115})[j])
        local label = ({"Weekly Boss Raid", "주간 보스 레이드", "週間ボスレイド"})[j]
        assert(box.children.mini_rd_weekly.text:find(label, 1, true))
        assert(fields["toggle_" .. ({100, 130, 115})[j] .. "_2"].enabled == 1)
    end
    local w, j = box.children.mini_rd_weekly, box.children.mini_rd_joint
    assert(w.text:find("残り1回") and j.text:find("受付中") and values.max == 0)
    assert(w.y >= 32 and w.y + w.height <= rows.y and w.x + w.width < j.x and j.x + j.width <= 556)
    assert(rows:GetChildCount() == 0 and head.text == "0/10")
    for n = 1, 10 do rows:add("row" .. n) end
    head.text, rows.scroll_pos = "10/10", 180
    local writes = rows.margin_writes
    t.tick()
    assert(rows.margin_writes == writes and rows.scroll_pos == 180)
    -- A stock rebuild can restore just the height. Never reserve two rows.
    rows:Resize(556, 356)
    t.tick()
    t.tick()
    assert(rows.y == 90 and rows.height == 298)
    for _, idx in ipairs({1, 2, 3, 4, 0}) do
        local a, b, c = e.INDUNINFO_V3_ON_TOGGLE(board, idx)
        assert(a == "native" and b == nil and c == idx)
        assert(rows.y == (idx == 0 and 90 or 32) and rows.y + rows.height == 388)
        assert(w.visible == (idx == 0 and 1 or 0) and w.visible == j.visible)
    end
    assert(rows:GetChildCount() == 10 and head.text == "10/10" and detail.text == "selected" and manage.visible == 1)
    assert(#requests == 0 and values.max == 0)
    local function click(button, expected, rapid)
        if not rapid then now = now + 3 end
        local count = #requests
        quest_id = nil
        e[button.events[1]](box, button, button.args[1])
        assert(#requests == count + (expected and 1 or 0), t.errors[2] or expected or requests[#requests])
        if expected then
            assert(requests[#requests] == expected, requests[#requests] .. " vs " .. expected)
            assert(quest_id == (button == w and "P_W_EP13_12" or "P_W_EP13_13"))
        end
    end
    for _, plain in ipairs({true, false}) do
        if not plain then press("switch_boss_skip") end
        for _, reminder in ipairs({false, true}) do
            if reminder then press("switch_boss_skip_quest") end
            for _, button in ipairs({w, j}) do
                local kind = button == w and "weekly" or "joint"
                quest = "SUCCESS"
                click(button, kind .. (plain and " entry" or " prompt"))
                click(button, nil, true)
                click(button == w and j or w, nil, true)
                quest = "POSSIBLE"
                click(button, kind .. (reminder and " entry" or " reminder"))
                quest = nil
                click(button, kind .. " prompt")
            end
        end
        press("switch_boss_skip_quest")
    end
    assert(e.WEEKLY_BOSS_JOIN_ENTER_CLICK == native_weekly and e.FIELD_BOSS_JOIN_ENTER_CLICK == native_joint)
    quest = "PROGRESS"
    press("switch_boss_skip")
    p_shortcut()
    assert(requests[#requests] == "joint prompt")
    assert(values.cur == 2 and values.max == 3)
    print("PASS Favorites layout, 10 slots, three languages, independent reminders, stock and P-style clicks")

    week = 11
    click(w)
    click(w, "weekly entry")
    used = 3
    click(w)
    assert(w.enabled == 0 and w.text:find("残り0回"))
    for _, n in ipairs({1, 2}) do
        week = n
        t.tick()
        click(w, "weekly entry")
    end
    week, used = 0, 0
    t.tick()
    click(w)
    week, used = 12, nil
    t.tick()
    assert(w.text:find("情報未取得") and w.enabled == 0)
    click(w)
    used = 1
    t.tick()
    local sync = e.SET_WEEKLYBOSS_INDUN_COUNT
    e.SET_WEEKLYBOSS_INDUN_COUNT = function() values.max = 0 end
    click(w)
    e.SET_WEEKLYBOSS_INDUN_COUNT = sync
    clock.wHour, clock.wMinute, clock.wSecond = 12, 59, 59
    t.tick()
    assert(j.enabled == 0 and j.text:find("受付時間外"))
    click(j)
    clock.wHour, clock.wMinute, clock.wSecond = 13, 0, 0
    t.tick()
    click(j, "joint entry")
    clock.wMinute, clock.wSecond = 1, 29
    click(j, "joint entry")
    clock.wSecond = 30
    click(j)
    assert(j.enabled == 0)
    clock.wHour, clock.wMinute, clock.wSecond = 21, 0, 0
    t.tick()
    clock.wDay = 1
    click(j)
    click(j, "joint entry")
    schedule.EnteranceDurationSecond = nil
    click(j)
    assert(j.enabled == 0 and j.text:find("情報未取得"))
    schedule.EnteranceDurationSecond = 90
    t.tick()
    modal = {}
    click(j)
    modal, hold = nil, true
    click(w)
    hold = false
    overlay:ShowWindow(1)
    click(j)
    overlay:ShowWindow(0)
    tab.index = 1
    click(w)
    t.tick()
    assert(rows.y == 32)
    tab.index = 0
    t.tick()
    board:ShowWindow(0)
    click(j)
    t.tick()
    assert(rows.y == 32 and w.visible == 0)
    board:ShowWindow(1)
    t.tick()
    assert(rows.y == 90 and w.visible == 1)
    press("switch_boss_entry")
    assert(rows.y == 32 and rows.height == 356 and e.INDUNINFO_V3_ON_TOGGLE == original)
    click(w)
    press("switch_boss_entry")
    local saved = vim.json.decode(t.disk[path])
    assert(saved.boss_entry and saved.boss_skip and not saved.boss_skip_quest and saved.zoom == 336)
    press("back")
    t.pause()
    assert(rows.y == 32 and j.visible == 0)
    click(j)
    press("resume")
    assert(rows.y == 90)
    e.MINI_ADDONS_RD_CLEAR_SEEN()
    assert(rows.y == 32 and w.visible == 0)
    local count = #requests
    t.init()
    t.tick()
    assert(rows.y == 90 and #requests == count)
    t.login("917", "Japanese")
    click(w)
    assert(#requests == count)
    t.login("916", "Japanese")
    t.disk[path], t.disk[path .. ".bak"] = nil, vim.json.encode(saved)
    t.init()
    t.tick()
    assert(rows.y == 32 and j.visible == 0 and #requests == count)
    print("PASS boss entry count sync, week changes, server deadlines, cooldown, pause and map lifecycle"
        .. (e.TEST_BOSS_ENTRY and " with client callbacks" or " with mock callbacks"))
end
