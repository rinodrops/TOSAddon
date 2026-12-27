-- No real inventory, account, network or coin use. The optional client run
-- uses the native temporary lock and right-click functions with a local spy.
return function(t)
    local e, s, press, nx = t.env, t.env.session, t.press, t.nexus
    local path, fields = t.root .. "904.json", t.ui.children.options.children
    local values = {1, 100, 1000, 5000, 10000, 50000, 1000000}
    local bag, wallet, now, calls, cd, hp, cid, place, classes
    local inv = t.frameset("inventory")
    local blocked = {"warehouse", "accountwarehouse", "exchange", "exchangeagreebox", "market", "market_sell",
        "market_cabinet", "shop", "earthtowershop", "personal_shop_target", "personal_shop_register", "godprotection", "silver_gacha"}
    for _, name in ipairs(blocked) do t.frameset(name):ShowWindow(0) end
    local function event(msg, ...) e[assert(t.events[msg], msg)](nil, msg, ...) end
    local function step(n)
        for _ = 1, n or 1 do now = now + 0.5 t.tick() end
    end
    local function saved() return vim.json.decode(t.disk[path]) end
    local function details()
        t.panel()
        press("page_5")
        press("coin_details")
    end
    local function put(guid, index, count, locked)
        local id = 11202084 + index
        local obj = {ClassID = id, ClassName = "SauleCertificateCoin_" .. tostring(values[index]) .. "p",
            Usable = "YES", Name = "Coin " .. index, ClientScp = "None"}
        classes[id] = obj
        local entry = {type = id, count = count or 1, isLockState = locked or false,
            GetObject = function() return obj end, GetIESID = function() return guid end}
        bag[guid] = entry
        return entry, obj
    end
    local function pick(index, count)
        event("ITEM_PICK", tostring(11202084 + index), count or 1)
    end
    local function credit(guid, count)
        local it = assert(bag[guid])
        wallet = wallet + count * values[it.type - 11202084]
        it.count = it.count - count
        if it.count == 0 then bag[guid] = nil end
        event(it.count == 0 and "INV_ITEM_REMOVE" or "INV_ITEM_CHANGE_COUNT", guid)
        event("ACCOUNT_UPDATE")
    end
    local function reset(scope, opts, country, size, backup)
        bag, classes, calls, cd = {}, {}, {}, {}
        for i = 1, 7 do put("seed", i) end
        bag.seed = nil
        wallet, now, hp, cid, place = 1000, 0, 10, "1204", "City"
        inv:SetUserValue("ITEM_GUID_IN_MORU", "None")
        t.login("904", country or "Japanese")
        local cfg = {version=2, paused=false, zoom=336, ui_scale=size or 115, party_ids="1,9",
            keep_first=true, weekly_boss_reward=false, reward_week="previous", bet_enabled=false,
            bet_first=true, bet_second=true, bet_rate1=20, bet_count1=10, bet_rate2=1, bet_count2=99999998}
        for k in pairs(t.allowed) do cfg[k] = false end
        if scope then cfg.coin_use, cfg.coin_scope = true, scope end
        for k, v in pairs(opts or {}) do cfg[k] = v end
        t.disk[path], t.disk[path .. ".bak"] = nil, nil
        t.disk[backup and path .. ".bak" or path] = vim.json.encode(cfg)
        t.init()
    end
    e.GetMyAccountObj = function() return {SauleCertificate=tostring(wallet)} end
    e.GetClass = function(kind) if kind == "Map" then return {MapType=place} end end
    e.GetClassByType = function(kind, id)
        if kind == "Map" then return {MapType=place, ClassName="Town"} end
        if kind == "Item" then return classes[id] end
    end
    s.GetMySession = function() return {GetCID=function() return cid end} end
    s.GetCurrentMapProp = function() return {type=1} end
    s.GetMapName = function() return place end
    s.world = {IsIntegrateServer = function() return false end}
    s.GetMyHandle = function() return 88 end
    e.info = {GetStat=function() return {HP=hp} end}
    e.imcTime = {GetAppTime=function() return now end}
    e.GetIES = function(o) return o end
    e.IS_INVENTORY_REWARD_BOX = function(o) return o.box or false end
    s.GetInvItemByGuid = function(k) return bag[k] end
    s.GetInvItemList = function()
        local ids = {}
        for guid in pairs(bag) do ids[#ids+1] = guid end
        return {GetGuidList = function()
            return {Count=function() return #ids end, Get=function(_, i) return ids[i+1] end}
        end, GetItemByGuid = function(_, guid) return bag[guid] end}
    end
    e.item.GetCoolDown = function(id) return cd[id] or 0 end
    e.item.UseByGUID = function(guid) calls[#calls+1] = guid end
    if e.TEST_COINS then
        e.TEST_COINS()
    else
        e.IS_TEMP_LOCK = function(frame, it) return frame:GetUserValue("ITEM_GUID_IN_MORU") == it:GetIESID() end
        e.INV_ICON_USE = function(it) e.item.UseByGUID(it:GetIESID()) end
    end
    local standard = e.INV_ICON_USE
    for _, country in ipairs({"Japanese", "English", "kr"}) do
        for _, size in ipairs({100, 115, 130}) do
            reset(nil, nil, country, size)
            put("held", 1)
            step(8)
            details()
            t.check_switch("coin_use", "OFF")
            assert(fields.coin_new.text:find("#15232c") and fields.coin_target.visible == 1)
            t.layout(t.ui)
            press("switch_coin_use")
            press("coin_all")
            t.check_switch("coin_use", "ON")
            assert(fields.coin_all.text:find("#15232c"))
            t.layout(t.ui)
            press("back")
            t.layout(t.ui)
            assert(fields.coin_details.visible == 1 and fields.coin_new.visible == 0)
            step(5)
            assert(#calls == 0)
            local cfg = saved()
            assert(cfg.coin_use and cfg.coin_scope == "all" and cfg.keep_first and cfg.bet_count2 == 99999998)
            t.panel()
            step(2)
            assert(#calls == 1 and calls[1] == "held")
        end
    end
    reset("new")
    put("old", 1, 9)
    step(7)
    bag.old.count = 10
    pick(1)
    event("INV_ITEM_CHANGE_COUNT", "old")
    step(2)
    assert(#calls == 0)
    put("deposit", 3)
    event("INV_ITEM_ADD")
    step(6)
    pick(3)
    step()
    assert(#calls == 0)
    put("fresh", 2, 2)
    event("INV_ITEM_ADD")
    step()
    assert(#calls == 0)
    pick(2, 2)
    pick(2, 2)
    step(2)
    assert(#calls == 1 and calls[1] == "fresh")
    credit("fresh", 1)
    step(2)
    assert(#calls == 2 and calls[2] == "fresh")
    credit("fresh", 1)
    step(2)
    pick(4)
    step()
    put("later", 4)
    event("INV_ITEM_ADD")
    step()
    assert(#calls == 3 and calls[3] == "later")
    credit("later", 1)
    step()
    if nx then
        nx.pick_item_tracker_items = {}
        local notified, recorded
        e.Inventory_plus_invtree_notify = function(msg) notified = msg end
        e.Pick_item_tracker_frame_update = function(_, count) recorded = count end
        e.Inventory_plus_invtree_MSG(nil, "INV_ITEM_ADD")
        e.Pick_item_tracker_ITEMMSG_ITEM_COUNT(nil, "ITEM_PICK", "11202088", 1)
        assert(notified == "INV_ITEM_ADD" and recorded == 1)
    end
    assert(e.INV_ICON_USE == standard)
    print("PASS coin scope, UI, legacy preferences, pickup ordering, mixed stacks, delayed receipt and tracker coexistence")
    reset("all")
    for i = 1, 7 do put("coin" .. i, i) end
    step(7)
    for i = 1, 7 do
        assert(#calls == i and calls[i] == "coin" .. i)
        step(3)
        assert(#calls == i)
        credit(calls[i], 1)
        step(2)
    end
    assert(wallet == 1067101 and #calls == 7)
    reset("all")
    put("a", 1)
    put("b", 2)
    step(7)
    bag.a = nil
    event("INV_ITEM_REMOVE", "a")
    step(4)
    assert(#calls == 1)
    wallet = wallet + 1
    step(2)
    assert(#calls == 2 and calls[2] == "b")
    credit("b", 1)
    step()
    put("held", 3)
    details()
    press("back")
    t.panel()
    step(4)
    assert(#calls == 2)
    -- The weekly status request owns the first few town ticks. It must
    -- neither race with the entry sweep nor silently consume its trigger.
    for _, name in ipairs({"induninfo", "weeklyboss_reward", "weeklyboss_reward_class_select"}) do
        t.frameset(name):ShowWindow(0)
    end
    local weekQueries = 0
    s.weeklyboss.GetNowWeekNum = function() return nil end
    e.weekly_boss.RequestWeeklyBossNowWeekNum = function() weekQueries = weekQueries + 1 end
    reset("all", {weekly_boss_reward=true, keep_first=false})
    put("after", 1)
    step(10)
    assert(#calls == 0 and weekQueries == 1)
    step(21)
    assert(#calls == 1 and calls[1] == "after")
    reset("all")
    put("first", 1)
    e.ui.CheckHoldedUI = function() return false end
    local claims = t.watch_velnice()
    step(9)
    assert(#calls == 1 and claims() == 0)
    credit("first", 1)
    step(2)
    assert(claims() == 1)
    reset("all")
    put("locked", 1, 1, true)
    put("temp", 2)
    inv:SetUserValue("ITEM_GUID_IN_MORU", "temp")
    cd[put("cd", 3).type] = 1
    local _, invalid = put("wrong", 4)
    invalid.ClassName = "AustejaCertificateCoin_5000p"
    local _, box = put("box", 5)
    box.box = true
    local _, disabled = put("disabled", 6)
    disabled.Usable = "NO"
    local _, dummy = put("dummy", 8)
    dummy.ClassName = "dummy_SauleCertificate"
    step(22)
    assert(#calls == 0)
    for _, name in ipairs(blocked) do
        reset("new")
        step(7)
        t.frames[name]:ShowWindow(1)
        put("transfer", 1)
        pick(1)
        event("INV_ITEM_ADD")
        t.frames[name]:ShowWindow(0)
        step(6)
        assert(#calls == 0, name)
    end
    reset("new")
    step(7)
    put("reload", 1)
    pick(1)
    event("INV_ITEM_LIST_GET")
    step(4)
    hp = 0
    put("dead", 2)
    pick(2)
    step()
    hp = 10
    step(3)
    assert(#calls == 0)
    reset("new")
    step(7)
    put("rearranged", 1)
    pick(1)
    event("INV_REARRANGE_RESULT")
    step(4)
    assert(#calls == 0)
    for _, mode in ipairs({"timeout", "pause", "off", "character", "map", "manual", "barracks", "reload"}) do
        reset("all")
        put("one", 1)
        put("two", 2)
        step(7)
        assert(#calls == 1)
        if mode == "pause" then t.panel() t.pause()
        elseif mode == "off" then details() press("switch_coin_use") t.panel()
        elseif mode == "character" then cid = "1205"
        elseif mode == "map" then place = "Field"
        elseif mode == "manual" then bag.one = nil wallet = wallet + 300
        elseif mode == "barracks" then event("BARRACK_GOSELECT")
        elseif mode == "reload" then event("INV_ITEM_LIST_GET") end
        step(20)
        assert(#calls == 1, mode)
        if mode == "timeout" then
            credit("one", 1)
            step(4)
            details()
            assert(#calls == 1 and fields.coin_note.text:find("停止"))
        end
    end
    for _, opts in ipairs({{coin_scope="?"}, {coin_use=1}, {paused=true}}) do
        reset("all", opts)
        put("held", 1)
        step(9)
        assert(#calls == 0)
    end
    -- A late P startup must cancel an unsent transaction without a retry.
    reset("all")
    put("held", 1)
    step(6)
    e._NEXUS_ADDONS_P_ON_INIT = function() end
    step(3)
    e._NEXUS_ADDONS_P_ON_INIT = nil
    step(5)
    assert(#calls == 0)
    reset("all", nil, nil, nil, true)
    put("held", 1)
    step(9)
    details()
    t.check_switch("coin_use", "OFF")
    assert(#calls == 0)
    reset(nil)
    step(7)
    details()
    press("coin_all")
    t.fail(true)
    e.MINI_ADDONS_RD_ACTION(nil, nil, "coin_use")
    t.fail(false)
    t.panel()
    put("held", 1)
    step(9)
    assert(not saved().coin_use and #calls == 0)
    print("PASS coin denominations, locks, blocked windows, manual changes, timeout, cancellation and storage recovery")
end
