-- Model the two independent server signals: a receipt identifies the week
-- and category, while the eligibility API identifies the individual tier.
return function(t)
    local e, press, panel, init = t.env, t.press, t.panel, t.init
    local path = t.root .. "899.json"
    local f, ind = t.frameset("weeklyboss_reward"), t.frameset("induninfo")
    local list, all = f:add("rewardgb"), f:add("btn_reward")
    local options = t.ui.children.options.children
    local function step(n) for _ = 1, n or 1 do t.tick() end end
    local function read() return vim.json.decode(t.disk[path]) end
    local function event(key, ...)
        e[assert(t.events[key], key)](nil, key, ...)
    end
    local function detail()
        panel()
        press("page_4")
        press("reward_details")
    end
    local function hide_stock()
        f:ShowWindow(0)
        ind:ShowWindow(0)
    end
    hide_stock()
    f:Resize(500, 714)
    list:Resize(458, 570)
    list:SetPos(21, 80)
    all:Resize(120, 40)
    all:SetPos(190, 656)
    local calls, queries, claims, sent, rank, now, owner, city, ready, fail
    local points = {"12", "500", "9007199254740993", "9007199254740994"}
    local amount = points[3]
    local function reset()
        hide_stock()
        calls, queries, claims, sent = {}, {}, {}, {}
        rank, now, owner, city, ready, fail = 3, 42, "550", true, true, false
        amount = points[3]
    end
    reset()
    local function log(kind, w, value)
        calls[#calls + 1] = {kind, w, value}
        if fail then return false end
    end
    local function query(k) return function(w) queries[#queries + 1] = {k, w} end end
    e.weekly_boss = {
        RequestWeeklyBossNowWeekNum = query("week"),
        RequestWeeklyBossAbsoluteRewardList = query("tiers"),
        RequestGetReceiveAbsoluteReward = query("damage"),
        RequestWeeklyBossRankingRewardList = query("ranks"),
        RequestGetReceiveRankingReward = query("rank"),
        RequestAcceptAbsoluteReward = function(w, value) return log("Damage", w, value) end,
        RequestAccpetRankingReward = function(w, value) return log("Ranking", w, value) end,
        RequestAcceptAbsoluteRewardAll = function(w) return log("All", w) end
    }
    e.session.weeklyboss = {
        GetNowWeekNum = function() return now end,
        GetAbsolutedSectionToString = function() return table.concat(points, ";") end,
        GetAbsolutedRewardToString = function(_, v) return "test/" .. v end,
        GetWeeklyBossAccumulatedDamage = function() return amount end,
        CanAcceptAbsoluteReward = function(w, v)
            if ready then return not claims[w .. "/" .. v] end
        end,
        GetMyBaseJobRankInfo = function() return rank end,
        GetMyRankInfo = function() return 655 end,
        GetRankingRewardSize = function() return 4 end,
        GetRankingRewardToString = function(_, r) return r <= 4 and "test/1" or "" end,
        CanAcceptRankingReward = function(w) return not claims[w .. "/Ranking"] end
    }
    e.INDUNINFO_TRY_COMBAT_WEEKLY_RANK = function(w, j)
        sent[#sent + 1] = {w, j}
        return true
    end
    local s = e.session
    s.GetMySession = function() return {GetCID = function() return owner end} end
    s.GetMyHandle = function() return 9 end
    e.info.GetJob = function() return 2005 end
    s.GetMapName = function() return city and "Town" or "Field" end
    s.GetCurrentMapProp = function() return {type = 22} end
    s.world = {IsIntegrateServer = function() return false end}
    local get, by = e.GetClass, e.GetClassByType
    e.GetClass = function(kind, k)
        if kind == "Map" then return {MapType = city and "City" or "Field"} end
        if kind ~= "Housing_Place" then return get(kind, k) end
    end
    e.GetClassByType = function(kind, k)
        if kind == "Map" then return {MapType = city and "City" or "Field", ClassName = s.GetMapName()} end
        return by(kind, k)
    end
    e.StringSplit = function(text)
        local values = {}
        for v in text:gmatch("%d+") do table.insert(values, 1, v) end
        return values
    end
    e.IsGreaterThanForBigNumber = function(a, b)
        return (#a > #b or (#a == #b and a > b)) and 1 or 0
    end
    if not e.TEST_HELPERS then
        function e.WEEKLYBOSSREWARD_GET_ABSOLUTED_REWARD_LIST()
            local rows = {}
            for i, p in ipairs(points) do rows[i] = {point = p, rewardstr = "test"} end
            return rows
        end
        function e.WEEKLYBOSSREWARD_ITEM_BUTTON_SET(row, _, p) row.children.attr_btn.args[1] = p end
        function e.WEEKLYBOSSREWARD_REWARD_LIST_CLICK(_, _, p) log("Damage", f.props.WEEK_NUM, p) end
        function e.WEEKLYBOSS_REWARD_GET_ALL() log("All", f.props.WEEK_NUM) end
    end
    local original = e.WEEKLYBOSS_REWARD_GET_ALL
    local function show(week, kind)
        f:SetUserValue("WEEK_NUM", week)
        f:SetUserValue("REWARD_TYPE", kind or "Damage")
        for i, value in ipairs(points) do
            local row = list:add("REWARD_" .. i)
            row:add("attr_reward_gb")
            row:add("attr_btn")
            e.WEEKLYBOSSREWARD_ITEM_BUTTON_SET(row, 1, value)
        end
        f:ShowWindow(1)
        step()
        return f.children.rd_keep_first
    end
    local function click()
        local b = assert(f.children.rd_keep_first)
        e[b.events[1]](f, b, b.args[1])
    end
    local function expect(i, kind, value, w)
        local c = calls[i]
        assert(#calls == i and c and c[1] == kind and c[2] == (w or 41) and c[3] == value,
            "Expected " .. kind .. " at " .. i .. ", got " .. vim.inspect(calls))
    end
    local function receipt()
        local c = calls[#calls]
        claims[c[2] .. "/" .. (c[1] == "Ranking" and c[1] or c[3])] = true
        event("WEEKLY_BOSS_RECEIVE_REWARD", c[1], c[2])
        step(3)
    end
    t.login("899", "Japanese")
    init()
    detail()
    t.check_switch("weekly_boss_reward", "OFF")
    t.check_switch("keep_first", "OFF")
    press("switch_weekly_boss_reward")
    press("switch_keep_first")
    press("back")
    assert(options.reward_details.visible == 1)
    panel()
    step(10)
    local base = read()
    assert(base.weekly_boss_reward and base.keep_first and base.reward_week == "previous")
    assert(#calls == 0 and #queries == 0 and #sent == 0)
    local function start(auto, keep, current)
        reset()
        base.weekly_boss_reward, base.keep_first = auto, keep
        base.reward_week = current and "current" or "previous"
        t.disk[path] = vim.json.encode(base)
        init()
    end
    -- v0.10.2 has no reward settings. A partial file or recovery from a
    -- backup must never opt the account into a fresh automatic claim.
    local valid = t.disk[path]
    local old = read()
    old.reward_week, old.keep_first, old.weekly_boss_reward = nil, nil, nil
    t.disk[path] = vim.json.encode(old)
    init()
    detail()
    t.check_switch("weekly_boss_reward", "OFF")
    t.check_switch("keep_first", "OFF")
    panel()
    old.reward_week, old.weekly_boss_reward = "previous", true
    t.disk[path] = vim.json.encode(old)
    init()
    step(8)
    t.disk[path], t.disk[path .. ".bak"] = nil, valid
    init()
    step(8)
    assert(#queries == 0 and #calls == 0 and t.disk[path] == nil)
    for _, lang in ipairs({"Japanese", "English", "kr"}) do
        t.login("899", lang)
        for _, scale in ipairs({100, 115, 130}) do
            base.ui_scale = scale
            start(false, false)
            detail()
            t.layout(t.ui)
            for _, name in ipairs({"week_hint", "keep_hint", "reward_status", "week_previous", "week_current"}) do
                local b = options[name]
                assert(b.visible == 1 and b:GetTextWidth() <= b.width, name .. ": " .. b.text)
            end
            press("week_current")
            assert(read().reward_week == "current")
            press("switch_weekly_boss_reward")
            t.check_switch("weekly_boss_reward", "ON")
            press("week_previous")
            press("back")
            t.layout(t.ui)
            assert(options.reward_details.visible == 1 and options.week_hint.visible == 0)
            panel()
            step(10)
            assert(#sent == 0 and #calls == 0)
        end
    end
    t.login("899", "Japanese")
    local function begin_auto(keep, current)
        start(true, keep, current)
        step(6)
        assert(#sent == 1 and sent[1][1] == (current and 42 or 41) and sent[1][2] == 2001)
        assert(#queries == (current and 2 or 4))
        for _, request in ipairs(queries) do assert(request[2] == sent[1][1]) end
        event("WEEKLY_BOSS_UI_UPDATE", "2001", sent[1][1])
        step(2)
    end
    begin_auto(true)
    expect(1, "Damage", points[3])
    assert(read().reward_pending == "41:Damage:" .. points[3])
    event("WEEKLY_BOSS_RECEIVE_REWARD", "Damage", 42)
    event("WEEKLY_BOSS_RECEIVE_REWARD", "Ranking", 41)
    step(2)
    claims["41/" .. points[3]] = true
    step(2)
    assert(#calls == 1)
    receipt()
    expect(2, "Damage", points[2])
    event("WEEKLY_BOSS_RECEIVE_REWARD", "Damage", 41)
    step(2)
    assert(#calls == 2)
    receipt()
    expect(3, "Ranking", 3)
    receipt()
    assert(not read().reward_pending and #calls == 3)
    assert(not claims["41/12"] and ind.visible == 0 and f.visible == 0)
    -- Regression of an already confirmed state in the same run cannot
    -- restart a claim, even if a delayed response looks valid again.
    begin_auto(false)
    claims["41/" .. points[3]] = true
    event("WEEKLY_BOSS_RECEIVE_REWARD", "Damage", 41)
    step()
    claims["41/" .. points[3]] = nil
    step(5)
    assert(#calls == 1)
    begin_auto(true)
    points[1] = "11"
    receipt()
    assert(#calls == 1)
    points[1] = "12"
    begin_auto(false, true)
    expect(1, "Damage", points[3], 42)
    receipt()
    expect(2, "Damage", points[2], 42)
    receipt()
    expect(3, "Damage", points[1], 42)
    receipt()
    step(25)
    assert(#calls == 3)
    -- An unrelated response, partial lists and missing state are not authorization.
    start(true, true)
    step(6)
    event("WEEKLY_BOSS_UI_UPDATE", "2001", 42)
    event("WEEKLY_BOSS_UI_UPDATE", "1001", 41)
    step(3)
    assert(#calls == 0)
    ready = false
    event("WEEKLY_BOSS_UI_UPDATE", "2001", 41)
    step(30)
    ready = true
    step(3)
    assert(#calls == 0)
    start(true, true)
    now = 0
    step(10)
    assert(#queries == 1 and queries[1][1] == "week" and #calls == 0)
    now = 1
    step(10)
    assert(#sent == 0)
    start(true, true)
    rank, amount = 5, "12"
    step(6)
    event("WEEKLY_BOSS_UI_UPDATE", "2001", 41)
    step(8)
    assert(#calls == 0)
    start(true, true)
    city = false
    step(10)
    city = true
    step(8)
    assert(#queries == 0)
    start(true, true)
    ind:ShowWindow(1)
    step(10)
    assert(#queries == 0 and ind.visible == 1)
    start(true, true)
    local lookup = e.weekly_boss.RequestGetReceiveAbsoluteReward
    e.weekly_boss.RequestGetReceiveAbsoluteReward = function() return false end
    step(8)
    event("WEEKLY_BOSS_UI_UPDATE", "2001", 41)
    step(3)
    assert(#calls == 0 and #sent == 0)
    e.weekly_boss.RequestGetReceiveAbsoluteReward = lookup
    start(true, true)
    owner = "0"
    step(8)
    assert(#queries == 0)
    owner = "550"
    step(2)
    assert(#sent == 1 and #calls == 0)
    start(true, false)
    claims["41/12"], claims["41/500"], claims["41/" .. points[3]], claims["41/Ranking"] = true, true, true, true
    step(6)
    event("WEEKLY_BOSS_UI_UPDATE", "2001", 41)
    step(9)
    assert(#calls == 0)

    -- No follow-up after P takes over with a claim already in flight.
    begin_auto(false)
    e._NEXUS_ADDONS_P_ON_INIT = function() end
    receipt()
    step(6)
    e._NEXUS_ADDONS_P_ON_INIT = nil
    assert(#calls == 1)

    -- Never retry an uncertain claim, even across a fresh Lua initialization.
    begin_auto(false)
    step(30)
    assert(#calls == 1)
    init()
    step(6)
    event("WEEKLY_BOSS_UI_UPDATE", "2001", 41)
    step(5)
    assert(#calls == 1 and read().reward_pending)
    -- A fresh read after the next login can reconcile a lost response.
    claims["41/" .. points[3]] = true
    init()
    step(6)
    event("WEEKLY_BOSS_UI_UPDATE", "2001", 41)
    step(2)
    expect(2, "Damage", points[2])
    for _, stop in ipairs({"week", "owner", "field", "pause", "off", "period", "keep", "barrack", "window"}) do
        begin_auto(false)
        if stop == "week" then now = 43
        elseif stop == "owner" then owner = "551"
        elseif stop == "field" then city = false
        elseif stop == "pause" then panel() t.pause()
        elseif stop == "off" then detail() press("switch_weekly_boss_reward")
        elseif stop == "period" then detail() press("week_current")
        elseif stop == "keep" then detail() press("switch_keep_first")
        elseif stop == "barrack" then event("BARRACK_GOSELECT")
        else show(41) end
        receipt()
        step(6)
        assert(#calls == 1, stop)
    end
    start(true, true)
    fail = true
    step(6)
    event("WEEKLY_BOSS_UI_UPDATE", "2001", 41)
    step(20)
    assert(#calls == 1)
    start(true, true)
    t.fail(true)
    step(6)
    event("WEEKLY_BOSS_UI_UPDATE", "2001", 41)
    step(8)
    t.fail(false)
    assert(#calls == 0)

    start(false, true)
    assert(not show(42, "Ranking") or f.children.rd_keep_first.visible == 0)
    local b = assert(show(42))
    assert(b.enabled == 1 and b.x > all.x + all.width and b.x + b.width <= f.width)
    assert(b.y >= list.y + list.height and b.y + b.height <= f.height)
    panel()
    press("gear")
    for _, lang in ipairs({{"ko", "2단계부터 수령"}, {"en", "Claim tiers 2+"}}) do
        press("lang_" .. lang[1])
        step()
        assert(b.text:find(lang[2], 1, true) and b.enabled == 1 and #calls == 0)
    end
    press("lang_auto")
    panel()
    click()
    click()
    step(2)
    expect(1, "Damage", points[3], 42)
    receipt()
    expect(2, "Damage", points[2], 42)
    receipt()
    assert(#calls == 2 and not claims["42/12"] and b.enabled == 0)
    f:ShowWindow(0)
    step()
    assert(e.WEEKLYBOSS_REWARD_GET_ALL == original and b.visible == 0)
    start(false, true)
    show(42)
    list.children.REWARD_3.children.attr_btn.args[1] = "12"
    click()
    step(4)
    assert(#calls == 0 and b.enabled == 0)
    start(false, true)
    show(41)
    click()
    all:SetEnable(0)
    step(3)
    assert(#calls == 0)
    all:SetEnable(1)
    start(false, true)
    show(41)
    click()
    e.WEEKLYBOSSREWARD_REWARD_LIST_CLICK(f, nil, points[1], 0)
    step(6)
    expect(1, "Damage", points[1])
    for _, stop in ipairs({"close", "change", "other", "native"}) do
        start(false, true)
        show(41)
        click()
        step(2)
        expect(1, "Damage", points[3])
        if stop == "close" then f:ShowWindow(0)
        elseif stop == "change" then f:SetUserValue("WEEK_NUM", 42)
        elseif stop == "other" then f:SetUserValue("REWARD_TYPE", "ClassRanking")
        else
            e.WEEKLYBOSS_REWARD_GET_ALL(f)
            expect(2, "All", nil)
        end
        claims["41/" .. points[3]] = true
        event("WEEKLY_BOSS_RECEIVE_REWARD", "Damage", 41)
        step(10)
        assert(#calls == (stop == "native" and 2 or 1), stop)
    end
    start(false, true)
    claims["41/12"] = true
    amount = points[2]
    show(41)
    click()
    step(2)
    expect(1, "Damage", points[2])
    receipt()
    assert(#calls == 1)
    print("PASS weekly rewards, per-tier acknowledgments, manual priority, saved opt-in and interruption")
end
