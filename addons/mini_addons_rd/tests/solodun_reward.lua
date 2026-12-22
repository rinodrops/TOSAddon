-- Run the standard claim handler against a fake server. All dates here
-- represent server time, including the offset between reset and payout.
return function(t)
    local e, path = t.env, t.root .. "908.json"
    local s, ui = e.session, e.ui
    local name = "SOLODUNGEON_RANKINGPAGE_GET_REWARD"
    local original = e[name] or function() e.soloDungeonClient.ReqSoloDungeonReward() end
    local cid, place, hp, hold, message, housing, integrated, now
    local sent, notices, mode, persisted, weekly
    local function clock(stamp)
        local d = os.date("!*t", stamp)
        return {wYear=d.year, wMonth=d.month, wDay=d.day, wDayOfWeek=d.wday-1,
            wHour=d.hour, wMinute=d.min, wSecond=d.sec, stamp=stamp}
    end
    local function at(day, hour, min, sec)
        -- 2026-12-21 00:00 UTC is a Monday.
        now = clock(1797811200 + day * 86400 + hour * 3600 + (min or 0) * 60 + (sec or 0))
    end
    local function saved() return vim.json.decode(t.disk[path]) end
    local function advance(count)
        for _ = 1, count or 1 do t.tick() end
        assert(#t.errors == 1, t.errors[2])
    end
    for k, f in pairs(t.frames) do
        if not k:find("mini_addons_rd", 1, true) then f:ShowWindow(0) end
    end
    local rank, trade = t.frameset("solodungeonrankingpage"), t.frameset("exchange")
    local button = rank:add("getRewardBtn")
    button:SetEventScript(ui.LBUTTONUP, name)
    s.GetMySession = function() return {GetCID=function() return cid end} end
    s.GetMyHandle = function() return 88 end
    s.GetMapName = function() return place end
    s.GetCurrentMapProp = function() return {type=1} end
    s.world = {IsIntegrateServer=function() return integrated end}
    s.weeklyboss = {GetNowWeekNum=function() return 0 end}
    e.weekly_boss = {RequestWeeklyBossNowWeekNum=function() weekly = weekly + 1 end}
    e.GetClass = function(kind)
        if kind == "Map" then return {MapType=place} end
        if kind == "Housing_Place" and housing then return {} end
    end
    e.GetClassByType = function(kind)
        if kind == "Map" then return {MapType=place, ClassName="Town"} end
    end
    e.info = {GetStat=function() return {HP=hp} end}
    e.geTime = {GetServerSystemTime=function() return now end}
    e.imcTime.AddSec = function(d, delta) return clock(d.stamp + delta) end
    ui.CheckHoldedUI = function() return hold end
    ui.GetFirstMsgBox = function() return message end
    ui.SysMsg = function(text) notices[#notices + 1] = text end
    e.soloDungeonClient = {ReqSoloDungeonReward=function(...)
        sent = sent + 1
        persisted = saved().solodun_week
        if select("#", ...) ~= 0 then t.forbid() end
        if mode == "error" then error("Request failed") end
    end}
    local function setup(on, opts)
        opts = opts or {}
        cid, place, hp, hold, message, housing, integrated = "37", "City", 42, false, nil, false, false
        sent, notices, persisted, mode, weekly = 0, {}, nil, nil, 0
        rank:ShowWindow(0)
        trade:ShowWindow(0)
        at(0, 9)
        t.login("908", opts.locale or "Japanese")
        local cfg = {version=2, paused=false, zoom=336, ui_scale=opts.size or 115}
        for k in pairs(t.allowed) do cfg[k] = false end
        cfg.solodun_reward = on
        cfg.weekly_boss_reward, cfg.reward_week, cfg.keep_first = opts.boss, "previous", false
        t.disk[path], t.disk[path .. ".bak"] = vim.json.encode(cfg), nil
        if opts.backup then t.disk[path .. ".bak"], t.disk[path] = t.disk[path], nil end
        e.MINI_ADDONS_RD_CLEAR_SEEN()
        e[name] = opts.handler or original
        t.init()
        assert(sent == 0)
    end
    local function panel()
        t.panel()
        t.press("page_4")
        t.layout(t.ui)
    end
    for _, lang in ipairs({"Japanese", "English", "kr"}) do
        for _, size in ipairs({100, 115, 130}) do
            setup(nil, {locale=lang, size=size})
            advance(9)
            panel()
            t.check_switch("solodun_reward", "OFF", true)
            assert(sent == 0 and e[name] == original)
            t.press("switch_solodun_reward")
            t.check_switch("solodun_reward", "ON", true)
            assert(sent == 0 and saved().solodun_reward)
            advance(3)
            assert(sent == 1 and persisted == "20261221" and #notices == 1, tostring(persisted))
            if lang == "Japanese" then
                assert(notices[1]:find("要求しました",1,true))
                t.check_switch("solodun_reward", "ON", "記録済み")
            end
            t.press("switch_solodun_reward")
            assert(e[name] == original)
            t.press("switch_solodun_reward")
            advance(8)
            assert(sent == 1)
        end
    end

    setup(true)
    at(0, 5, 59, 59)
    advance(5)
    assert(sent == 0)
    advance()
    assert(sent == 1 and persisted == "20261214")
    at(0, 6)
    advance()
    at(0, 8, 59, 59)
    advance(3)
    assert(sent == 1)
    panel()
    t.check_switch("solodun_reward", "ON", "受領開始")
    at(0, 9)
    advance(10)
    assert(sent == 2 and persisted == "20261221")
    cid = "55"
    t.init()
    advance(10)
    at(6, 23, 59, 59)
    advance()
    at(7, 0)
    advance()
    assert(sent == 2)
    at(7, 9)
    advance()
    assert(sent == 3 and persisted == "20261228")
    at(12, 16)
    advance()
    assert(sent == 3)
    at(14, 9)
    advance()
    assert(sent == 4 and persisted == "20270104")
    at(7, 9)
    advance()
    assert(sent == 4)

    setup(true)
    now = nil
    advance(8)
    at(0, 9)
    rank:ShowWindow(1)
    advance(6)
    rank:ShowWindow(0)
    button:SetEventScript(ui.LBUTTONUP, "OTHER_CLICK")
    advance()
    assert(sent == 0)
    button:SetEventScript(ui.LBUTTONUP, name)
    trade:ShowWindow(1)
    advance()
    trade:ShowWindow(0)
    message = {}
    advance()
    message, hold = nil, true
    advance()
    hold, hp = false, 0
    advance()
    hp, housing = 4, true
    advance()
    housing, integrated = false, true
    advance()
    integrated, cid = false, "38"
    advance()
    t.login("909", "Japanese")
    cid = "37"
    advance()
    t.login("908", "Japanese")
    assert(sent == 0 and not saved().solodun_week)
    advance()
    assert(sent == 1)

    setup(true)
    place = "Dungeon"
    t.init()
    if t.nexus then
        local board = t.frameset("solodungeonscoreboard")
        board:ShowWindow(1)
        e.keyboard = {IsKeyPressed=function() return 0 end}
        e.Silent_velnice_ranking_keypress()
        assert(board:IsVisible() == 0)
    end
    advance(12)
    place = "City"
    advance()
    assert(sent == 0)
    t.init()
    advance(6)
    assert(sent == 1)

    -- A manual click always reaches the previous callback, including
    -- when an attempted save fails or the week was already recorded.
    setup(true)
    rank:ShowWindow(1)
    advance(8)
    assert(sent == 0)
    e[name](rank, nil)
    assert(sent == 1 and persisted == "20261221")
    rank:ShowWindow(0)
    advance(8)
    assert(sent == 1 and #notices == 0)
    e[name]()
    assert(sent == 2)
    setup(true, {handler=function(a,b) return a, nil, b end})
    local a,b,c = e[name](10,20)
    assert(a == 10 and b == nil and c == 20 and saved().solodun_week == "20261221")
    setup(true)
    t.fail(true)
    e[name]()
    t.fail(false)
    advance(12)
    assert(sent == 1 and not saved().solodun_week and #notices == 1)
    setup(true)
    t.fail(true)
    advance(8)
    t.fail(false)
    advance(10)
    assert(sent == 0 and not saved().solodun_week and #notices == 1)
    setup(true)
    mode = "error"
    advance(10)
    assert(sent == 1 and persisted == "20261221" and notices[1]:find("確認できません",1,true))
    mode = nil
    t.init()
    advance(8)
    assert(sent == 1)
    setup(true, {backup=true})
    advance(8)
    panel()
    t.check_switch("solodun_reward", "OFF", true)
    assert(sent == 0)
    setup(true)
    local hook = e[name]
    local wrapper = function(...) return hook(...) end
    e[name] = wrapper
    advance(10)
    assert(sent == 0 and e[name] == wrapper)
    e[name] = hook
    advance()
    assert(sent == 1)

    for _, event in ipairs({"pause", "leave", "duplicate", "off"}) do
        setup(true)
        advance(5)
        panel()
        if event == "pause" then t.pause()
        elseif event == "leave" then e.MINI_ADDONS_RD_CLEAR_SEEN()
        elseif event == "duplicate" then e._NEXUS_ADDONS_P_ON_INIT = function() end
        else t.press("switch_solodun_reward") end
        advance(8)
        assert(sent == 0 and e[name] == original, event)
        e._NEXUS_ADDONS_P_ON_INIT = nil
    end
    setup(true, {boss=true})
    advance(9)
    assert(weekly == 1 and sent == 0)
    advance(40)
    assert(sent == 1 and weekly == 1)
    print("PASS Velnice reward timing, durable guard, manual claims, interruptions and weekly boss ordering")
end
