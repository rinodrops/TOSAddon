-- Drive the shipped UI, then advance a local clock. All currency, timer,
-- event and inventory calls are simulated, including the stock Lua path.
return function(t)
    local e, ui, s, press = t.env, t.env.ui, t.env.session, t.press
    local path = t.root .. "902.json"
    local panel = t.ui.children.options
    local fields = panel.children
    local button, f, silver = t.frameset("minimized_godprotection_button"), t.frameset("godprotection"), t.frameset("silver_gacha")
    local auto, edit, manual = f:add("auto_btn"), f:add("auto_edit"), f:add("dedication_btn")
    local multi, cost = f:add("multiple_count_edit"), f:add("dedication_silver")
    f:add("auto_text")
    f:add("auto_okbtn")
    f:add("dedication_slot")
    local function saved() return vim.json.decode(t.disk[path]) end
    local function event(msg) e[t.events[msg]](nil, msg) end
    local function noop() end
    local function no() return false end
    local map, money, unit, prizes, held, message, now, deadline, timer, calls, opened
    local function step(seconds)
        now = now + (seconds or 0.01)
        if timer and e[timer]() == 0 then timer = nil end
    end
    local function tick(n)
        for _ = 1, n or 1 do now = now + 0.5 t.tick() end
    end
    function f:RunUpdateScript(fn, delay)
        assert(fn == "MINI_ADDONS_RD_BET_STEP" and not timer and delay > 0)
        timer = fn
    end
    function f:StopUpdateScript(fn)
        if timer == fn then timer = nil end
    end

    e.WORLD_EVENT_MAX_MULTIPLE, e.WORLD_EVENT_CLICK_DELAY = 20, 0.9
    e.imcTime = {GetAppTime = function() return now end, GetDifSec = function(last) return last.remaining end}
    s.GetMapName = function() return map end
    s.GetInvItemByName = function(name)
        assert(name == "Vis")
        return {GetAmountStr = function() return tostring(money) end}
    end
    s.GodProtection = {
        GetEndTime = function() return deadline end, GetSilverCost = function() return unit end,
        GetLegendItemListCount = function() return 2 end,
        GetIsLegendItembyIndex = function(i) return i == 1 and prizes end
    }
    ui.GetFirstMsgBox = function() return message end
    ui.CheckHoldedUI = function() return held end
    ui.MsgBox_OneBtnScp = function() message = true end
    ui.OpenFrame = function(name)
        assert(name == "godprotection")
        opened = opened + 1
        f:ShowWindow(1)
        e.GODPROTECTION_OPEN(f)
    end
    ui.CloseFrame = function() f:ShowWindow(0) end
    e.GODPROTECTION_OPEN = noop
    e.GODPROTECTION_ITME_LIST_UPDATE, e.GODPROTECTION_RESULT_EFFECT = noop, noop
    e.GetClassByType, e.ScpArgMsg = noop, noop
    e.imcSound = {PlaySoundEvent = noop}
    e.AddUniqueTimerFunccWithLimitCount = t.forbid
    e.RemoveLuaTimerFunc = function(name) assert(name == "AUTO_GODPROTECTION_DEDICATION_CLICK") end
    e.RequestBidFieldBossWorldEvent = function(...)
        local rate = ...
        assert(select("#", ...) == 1 and rate >= 1 and rate <= 20)
        assert(saved().bet_event and saved().bet_event == saved().goddess_end)
        calls[#calls + 1] = rate
    end
    if e.TEST_GODDESS then
        e.TEST_GODDESS()
    else
        e.AUTO_godproduction = function(n)
            e.AddUniqueTimerFunccWithLimitCount("AUTO_GODPROTECTION_DEDICATION_CLICK", 1000, n)
        end
        e.GODPROTECTION_DO_OPEN = function() ui.OpenFrame("godprotection") end
        e.GODPROTECTION_MULTI_COUNT_TYPING = function() cost:SetText(tonumber(multi.text) * unit) end
        e.AUTO_GODPROTECTION_DEDICATION_CLICK = function() e.RequestBidFieldBossWorldEvent(tonumber(multi.text)) end
        e.GODPROTECTION_AUTO_COUNT_UPDATE = function()
            if auto.enabled == 0 then edit:SetText(tonumber(edit.text) - 1) end
        end
        e.GODPROTECTION_AUTO_STOP = function() auto:SetEnable(1) edit:SetEnable(1) manual:SetEnable(1) end
        e.GODPROTECTION_AUTO_STOP_BTN_CLICK = function() e.GODPROTECTION_AUTO_STOP(f) end
        e.GODPROTECTION_CLOSE = function() e.GODPROTECTION_AUTO_STOP(f) ui.CloseFrame() end
        e.GODPROTECTION_ITEM_GET = function(frame) e.GODPROTECTION_AUTO_COUNT_UPDATE(frame) end
        e.GODPROTECTION_LEGEND_ITEM_GET = function(frame, _, owner)
            if owner == "MINE" then ui.MsgBox_OneBtnScp() e.GODPROTECTION_AUTO_COUNT_UPDATE(frame) end
        end
    end
    local function receipt(kind)
        if kind then e.GODPROTECTION_LEGEND_ITEM_GET(f, "", kind, 1)
        else e.GODPROTECTION_ITEM_GET(f, "", "", 1) end
    end
    local function detail()
        t.panel()
        press("page_2")
        press("goddess_details")
    end
    local function reset(opts, country, size, late)
        t.login("902", country or "Japanese")
        local config = {version = 2, paused = false, zoom = 336, ui_scale = size or 115, party_ids = "1,9",
            bet_enabled = true, bet_first = true, bet_second = true, bet_rate1 = 20, bet_count1 = 10,
            bet_rate2 = 1, bet_count2 = 99999998, weekly_boss_reward = false, keep_first = true, reward_week = "previous"}
        for key in pairs(t.allowed) do config[key] = false end
        for k,v in pairs(opts or {}) do config[k] = v end
        t.disk[path], t.disk[path .. ".bak"] = vim.json.encode(config), nil
        money, unit, prizes, held, message = 100000, 3, true, false, nil
        now, map, timer, calls, opened = 0, "c_Klaipe", nil, {}, 0
        deadline = {wYear = 2026, wMonth = 12, wDay = 22, wHour = 12, wMinute = 7, wSecond = 0, remaining = 420}
        f:ShowWindow(0)
        silver:ShowWindow(0)
        button:ShowWindow(late and 1 or 0)
        e.GODPROTECTION_AUTO_STOP(f)
        edit:SetText("")
        multi:SetText(1)
        t.init()
        tick(7)
    end
    local function begin()
        event("FIELD_BOSS_WORLD_EVENT_START")
        button:ShowWindow(1)
        tick()
    end
    local function change(key, value)
        local c = fields[key]
        c:SetText(value)
        e[c.typing]()
    end

    for _,lang in ipairs({"Japanese", "English", "kr"}) do
        for _,size in ipairs({100, 115, 130}) do
            reset({bet_enabled=false}, lang, size)
            detail()
            t.layout(t.ui)
            assert(fields.bet_rate1.text == "20" and fields.bet_count1.text == "10")
            assert(fields.bet_rate2.text == "1" and fields.bet_count2.text == "99999998")
            t.check_switch("bet_enabled", "OFF", true)
            for _,key in ipairs({"bet_warning","bet_plan","bet_status"}) do
                assert(fields[key]:GetTextWidth() <= fields[key].width, key .. " at " .. size)
            end
            press("switch_bet_enabled")
            assert(saved().bet_enabled and not saved().auto_gacha)
            assert(fields.bet_plan.text:find("20×10", 1, true) and fields.bet_plan.text:find("1×99,999,998", 1, true))
            assert(fields.bet_status.text:find("200",1,true))
            for _,bad in ipairs({"", "0", "21", "1.5", "-1", "1e1"}) do
                change("bet_rate1", bad)
                assert(fields.bet_save.enabled == 0)
            end
            change("bet_rate1", "2")
            change("bet_count2", "100000000")
            assert(fields.bet_save.enabled == 0)
            change("bet_count1", "1")
            change("bet_count2", "99999999")
            assert(fields.bet_save.enabled == 1 and saved().bet_rate1 == 20)
            press("bet_save")
            assert(saved().bet_rate1 == 2 and saved().bet_count1 == 1 and saved().bet_count2 == 99999999)
            press("switch_bet_first")
            press("back")
            t.layout(t.ui)
            press("goddess_details")
            assert(not saved().bet_first and fields.bet_rate1.text == "2" and not saved().auto_gacha)
            press("switch_bet_second")
            assert(not saved().bet_second and not saved().bet_first)
            press("switch_auto_gacha")
            press("back")
            assert(saved().auto_gacha and saved().party_ids == "1,9" and saved().keep_first)
        end
    end
    print("PASS offer settings, validation, stage retention and layout in all languages and sizes")

    reset()
    begin()
    assert(timer and opened == 1 and auto.enabled == 0 and tostring(cost.text) == "60", "Not armed")
    for i = 1, 10 do
        step(1)
        assert(calls[i] == 20 and #calls == i)
        if i == 1 then
            -- Switching the language while an offer is awaiting a receipt
            -- must preserve the timer, stage, deduplication key and count.
            local token = saved().bet_event
            t.panel()
            press("gear")
            press("lang_ko")
            assert(saved().ui_language == "ko" and saved().bet_event == token)
            assert(timer and auto.enabled == 0 and opened == 1 and #calls == 1)
            press("back")
            t.panel()
            event("FIELD_BOSS_WORLD_EVENT_START")
            step(1)
            receipt("OTHER")
            step(1)
            assert(#calls == 1 and tonumber(edit.text) == 10)
        end
        receipt()
        step(0.01)
        if i < 10 then assert(tonumber(edit.text) == 10 - i and tonumber(multi.text) == 20) end
    end
    assert(#calls == 10 and tonumber(edit.text) == 99999998 and tonumber(multi.text) == 1,
        table.concat({#calls, edit.text, multi.text, tostring(timer), tostring(saved().bet_count2)}, "/"))
    assert(tostring(cost.text) == "3")
    step(1)
    assert(#calls == 11 and calls[11] == 1)
    receipt()
    assert(tonumber(edit.text) == 99999997)
    e.GODPROTECTION_AUTO_STOP_BTN_CLICK(f, auto)
    step(3)
    begin()
    assert(not timer and #calls == 11 and auto.enabled == 1)
    button:ShowWindow(0)
    t.init()
    tick(7)
    f:ShowWindow(0)
    begin()
    step(2)
    assert(#calls == 11 and opened == 1 and not timer, "Duplicate start after login")
    print("PASS ten simulated offers at 20x followed by 1x, other winner, reload and manual stop")

    for _,case in ipairs({
        {true, true, true, "2,2,3,3,3"}, {true, true, false, "2,2"}, {true, false, true, "3,3,3"},
        {true, false, false, ""}, {false, true, true, ""}
    }) do
        reset({bet_enabled=case[1], bet_first=case[2], bet_second=case[3],
            bet_rate1=2,bet_count1=2,bet_rate2=3,bet_count2=3})
        begin()
        for i=1,7 do
            local n = #calls
            step(1.1)
            if #calls > n then receipt() end
        end
        assert(table.concat(calls, ",") == case[4] and not timer and auto.enabled == 1, case[4])
    end
    for _,opts in ipairs({{bet_rate1=21},{bet_count2=-1},{bet_second="false"},{bet_enabled=1},
        {bet_count1=2.5},{bet_event="?"},{goddess_end="?"}}) do
        reset(opts)
        begin()
        step(3)
        assert(#calls == 0 and not timer)
    end
    reset()
    t.disk[path .. ".bak"], t.disk[path] = t.disk[path], nil
    t.init()
    tick(7)
    begin()
    step(2)
    assert(not timer and #calls == 0)
    reset(nil,nil,nil,true)
    begin()
    step(3)
    assert(opened == 0 and not timer)
    reset()
    button:ShowWindow(1)
    tick(2)
    begin()
    assert(not timer)
    reset({bet_enabled=false,auto_gacha=true})
    begin()
    detail()
    press("switch_bet_enabled")
    begin()
    assert(opened == 1 and not timer and #calls == 0)
    reset()
    t.fail(true)
    begin()
    t.fail(false)
    assert(not timer and opened == 0 and not saved().bet_event)
    reset()
    f:ShowWindow(1)
    auto:SetEnable(0)
    begin()
    step(2)
    assert(auto.enabled == 0 and not timer and #calls == 0 and opened == 0)
    auto:SetEnable(1)
    reset()
    detail()
    change("bet_count1", "")
    begin()
    assert(not timer and #calls == 0)
    reset()
    detail()
    t.fail(true)
    e.MINI_ADDONS_RD_ACTION(nil, nil, "bet_enabled")
    assert(saved().bet_enabled and fields.bet_save.enabled == 1)
    t.fail(false)
    begin()
    assert(not timer and #calls == 0)
    print("PASS all offer combinations, invalid and recovered settings, late entry, blocked save and manual priority")

    for _,reason in ipairs({"end","closed","close","pause","off","changed","edit","multiplier","account",
        "timer","dup","funds","price","prizes","prompt","held","expiry","different","map","barrack","mine","stop"}) do
        reset({bet_count1=1})
        begin()
        step(1.1)
        assert(timer and #calls == 1 and calls[1] == 20, reason)
        if reason ~= "timer" and reason ~= "mine" then receipt() end
        if reason == "end" then event("FIELD_BOSS_WORLD_EVENT_END")
        elseif reason == "closed" then f:ShowWindow(0)
        elseif reason == "close" then e.GODPROTECTION_CLOSE(f)
        elseif reason == "pause" then t.panel() t.pause()
        elseif reason == "off" then detail() press("switch_bet_enabled")
        elseif reason == "changed" then detail() press("switch_bet_first")
        elseif reason == "edit" then detail() change("bet_rate1", "12")
        elseif reason == "multiplier" then multi:SetText("5")
        elseif reason == "account" then t.login("904","Japanese")
        elseif reason == "timer" then step(8.1) receipt()
        elseif reason == "dup" then receipt()
        elseif reason == "funds" then money = 2
        elseif reason == "price" then unit = 4
        elseif reason == "prizes" then prizes = false
        elseif reason == "prompt" then message = true
        elseif reason == "held" then held = true
        elseif reason == "expiry" then deadline.remaining = 0
        elseif reason == "different" then deadline.wMinute = 8
        elseif reason == "map" then map = "c_orsha"
        elseif reason == "barrack" then event("BARRACK_GOSELECT")
        elseif reason == "mine" then receipt("MINE")
        elseif reason == "stop" then e.GODPROTECTION_AUTO_STOP_BTN_CLICK(f,auto) end
        step(1.1)
        tick(3)
        step(1.1)
        assert(#calls == 1 and not timer and auto.enabled == 1 and manual.enabled == 1, reason)
    end
    reset()
    begin()
    step(1.1)
    receipt()
    money = 59
    step(1.1)
    assert(#calls == 1 and not timer, "Never downgrade when the first stage runs out of silver")
    reset()
    begin()
    local handoff
    e.AddUniqueTimerFunccWithLimitCount = function(fn, delay, n)
        assert(fn == "AUTO_GODPROTECTION_DEDICATION_CLICK" and delay == 1000)
        handoff = n
    end
    e.AUTO_godproduction(8)
    assert(handoff == 8 and auto.enabled == 0 and edit.enabled == 0 and not timer)
    t.panel()
    t.pause()
    assert(auto.enabled == 0 and manual.enabled == 0 and #calls == 0)
    e.GODPROTECTION_AUTO_STOP(f)
    e.AddUniqueTimerFunccWithLimitCount = t.forbid

    reset({bet_count1=1, bet_second=false})
    begin()
    step(1.1)
    receipt()
    step()
    event("FIELD_BOSS_WORLD_EVENT_END")
    f:ShowWindow(0)
    button:ShowWindow(0)
    tick()
    deadline.wMinute = 12
    begin()
    step(1.1)
    assert(opened == 2 and #calls == 2 and saved().bet_event == "20261222121200")
    e.GODPROTECTION_AUTO_STOP(f)
    reset({bet_count1=1, bet_second=false})
    begin()
    e._NEXUS_ADDONS_P_ON_INIT = function() end
    step(1.1)
    assert(#calls == 0 and not timer)
    e._NEXUS_ADDONS_P_ON_INIT = nil
    reset({bet_rate1=20})
    e.WORLD_EVENT_MAX_MULTIPLE = 10
    begin()
    step(2)
    assert(#calls == 0 and not timer)
    e.WORLD_EVENT_MAX_MULTIPLE = 20
    print("PASS interruption at the stage boundary, stale responses, funds, price change and receipt timeout")
end
