-- All item lists, RP, callbacks and requests in this test are local.
return function(t)
    local e, ui, s, nx = t.env, t.env.ui, t.env.session, t.nexus
    local show, check = "SHOW_INDUNENTER_DIALOG", "MINI_ADDONS_RD_RP_CHECK"
    local path = t.root .. "905.json"
    local f, inventory = t.frameset("indunenter"), t.frameset("inventory")
    local hub = t.frameset("_nexus_addons")
    local care, normal, large = "misc_Ectonite_Care", "misc_Ectonite", "misc_Ectonite_NoTrade"
    local bag, gear, points, owner, place, list, requests, notes, now, queued, held, limited, native, failure
    local windows = {"relicmanager", "exchange", "warehouse", "accountwarehouse", "exchangeagreebox",
        "market", "market_sell", "market_cabinet", "shop", "earthtowershop", "personal_shop_target",
        "personal_shop_register", "godprotection", "silver_gacha", "itemcraft", "common_skill_enchant",
        "goddess_equip_manager", "common_equip_upgrade", "reroll_item"}
    for _, name in ipairs(windows) do t.frameset(name):ShowWindow(0) end
    for _, name in ipairs({"bigmode", "smallmode", "smallBtn", "withBtn", "enterBtn", "autoMatchText",
        "autoMatchBtn", "multiBtn", "multiCancelBtn", "reEnterBtn", "understaffEnterAllowBtn", "smallUnderstaffEnterAllowBtn"}) do
        f:add(name)
    end
    f.children.bigmode:add("noPicBox")
    local function noop() end
    local function event(msg) e[assert(t.events[msg])](nil, msg) end
    local function material(name, count)
        return {count=count, isLockState=false, GetIESID=function() return name end,
            GetObject=function() return {ClassName=name} end}
    end
    local function new_list()
        list = {}
        function list:Count() return #self end
        function list:PtrAt(i) return self[i+1] end
    end
    s.ResetItemList = new_list
    s.GetItemIDList = function() return list end
    s.AddItemID = function(guid, count) list[#list+1] = {ItemID=guid, count=count} end
    s.GetInvItemByName = function(name) return bag[name] end
    s.GetInvItemByGuid = s.GetInvItemByName
    s.GetInvItemByType = function(id) return bag[id == 11030451 and care or normal] end
    s.GetEquipItemBySpot = function(spot) assert(spot == 77) return gear end
    s.GetMySession = function() return {GetCID=function() return owner end} end
    s.GetMapName = function() return place end
    s.GetCurrentMapProp = function() return {type=11} end
    s.loginInfo.IsPremiumState = function() return false end
    ui.CheckHoldedUI = function() return held end
    ui.SysMsg = function(msg) notes[#notes+1] = msg end
    t.ui.RunUpdateScript = function(_, name, delay)
        assert(name == check and delay > 0 and delay < 0.2)
        queued = true
    end
    t.ui.StopUpdateScript = function(_, name) if name == check then queued = false end end
    e.item.GetEquipSpotNum = function(name) assert(name == "RELIC") return 77 end
    e.item.DialogTransaction = function(name, parts)
        assert(name == "RELIC_CHARGE_RP" and parts == list)
        local req = {}
        for _, part in ipairs(parts) do req[part.ItemID] = part.count end
        requests[#requests+1] = req
        if failure then error("Simulated dispatch error") end
    end
    e.GetMyPCObject = function() return {} end
    e.GetMyEtcObject = e.GetMyPCObject
    e.GetMyAccountObj = function() return {RP=points} end
    e.GetZoneName = s.GetMapName
    e.IsBuffApplied = function(_, name) return name == limited and "YES" or "NO" end
    e.SCR_STRING_CUT = function() return {} end
    e.GetClass = function(name) if name == "Map" then return {MapType=place} end end
    e.GetClassByType = function(name, id)
        if name == "Map" then return {MapType=place, ClassName="Town"} end
        if name == "Indun" then
            return {ClassID=id, DungeonType="Raid", AdmissionItemName="None", Name="Raid",
                AdmissionItemCount=0, AdmissionPlayAddItemCount=0, WeeklyEnterableCount=0}
        end
    end
    e.config.GetServiceNation = function() return "KOR" end
    e.config.GetRelicAutoCharge = function() return native end
    e.imcTime.GetAppTime = function() return now end
    e.IsServerSection = function() return 0 end
    e.RELIC_MAX_RP = 1000
    e.GET_INDUN_MULTIPLE_ITEM_LIST = function() return {} end
    e._INDUNENTER_SET_ENABLE_PARTYMATCHBTN = noop
    for _, name in ipairs({"MULTI_CANCEL", "MAKE_HEADER", "MAKE_PICTURE", "MAKE_ALERT", "MAKE_COUNT_BOX",
        "MAKE_LEVEL_BOX", "MAKE_MULTI_BOX", "UPDATE_PC_COUNT", "MAKE_MONLIST", "MAKE_ETCINFO_BOX",
        "REQUEST_PATTERN", "INIT_MEMBERBOX", "AUTOMATCH_TYPE", "AUTOMATCH_PARTY", "SET_MEMBERCNTBOX",
        "SET_ENABLE_MULTI"}) do e["INDUNENTER_" .. name] = noop end
    if e.TEST_RP_CHARGE then
        e.TEST_RP_CHARGE()
    else
        e.IS_NO_EQUIPITEM = function() return 0 end
        e.shared_item_relic.get_rp = function() return points, 1000 end
        e.shared_item_relic.get_rp_material_name_list = function() return {normal, large, care} end
        e.shared_item_relic.get_rp_material_value_list = function() return {10, 1000, 10} end
        e[show] = function(id, again)
            if f:IsVisible() == 1 then return end
            for k,v in pairs({INDUN_TYPE=id, ENABLE_REENTER=again, FRAME_MODE="BIG", AUTOMATCH_MODE="NO",
                WITHMATCH_MODE="NO", AUTOMATCH_FIND="NO"}) do f:SetUserValue(k, v) end
            f.children.reEnterBtn:ShowWindow(again)
            f:ShowWindow(1)
        end
    end
    local standard = e[show]
    local original = function(...)
        standard(...)
        if nx then e.Quickslot_operate_SHOW_INDUNENTER_DIALOG() end
        return "entry", nil, 7
    end
    e[show] = original
    e.ADDONS = nx and {yomae={_NEXUS_ADDONS=nx}} or nil
    if nx then
        nx.settings.quickslot_operate = {use=1}
        nx.settings.dungeon_rp_charger = {use=1}
        e.Quickslot_operate_get_potion_type = noop
    end
    local function advance(n)
        for _ = 1, n or 1 do now = now + 0.5 t.tick() end
    end
    local function flush()
        if queued then
            queued = false
            now = now + 0.01
            assert(e[check]() == 0)
        end
    end
    local function open(again)
        local a,b,c = e[show](735, again or 0, 1, 1, 1)
        assert(a == "entry" and b == nil and c == 7)
        if nx then assert(nx.quickslot_operate_indun_type == 735) end
    end
    local function reopen()
        f:ShowWindow(0)
        open()
        flush()
    end
    local function reset(opt, rp, locale, size, recovery)
        t.login("905", locale or "Japanese")
        points, owner, place, now, native = rp or 648, "888", "City", 500, 1
        failure, held, limited, queued = false, false, nil, false
        requests, notes, bag = {}, {}, {}
        new_list()
        bag[care], bag[normal], bag[large] = material(care, 20), material(normal, 80), material(large, 10)
        gear = material("relic1", 1)
        inventory:SetUserValue("ITEM_GUID_IN_MORU", "None")
        f:ShowWindow(0)
        if nx then nx.ip_entry = nil end
        hub:RemoveChild("dungeon_rp_charger_timer")
        local cfg = {version=2, paused=false, zoom=336, ui_scale=size or 115, party_ids="1,9", rp_charge=opt,
            coin_use=false, coin_scope="all", bet_enabled=false, bet_first=true, bet_second=true, bet_rate1=20,
            bet_count1=10, bet_rate2=1, bet_count2=99999998, weekly_boss_reward=false, keep_first=true, reward_week="previous"}
        for k in pairs(t.allowed) do cfg[k] = false end
        t.disk[path], t.disk[path .. ".bak"] = nil, nil
        t.disk[recovery and path .. ".bak" or path] = vim.json.encode(cfg)
        t.init()
        advance(7)
    end
    local function panel() t.panel() t.press("page_4") end
    for _, locale in ipairs({"Japanese", "English", "kr"}) do
        for _, size in ipairs({100,115,130}) do
            reset(nil, nil, locale, size)
            assert(e[show] == original)
            open()
            panel()
            t.check_switch("rp_charge", "OFF", true)
            t.layout(t.ui)
            t.press("switch_rp_charge")
            t.check_switch("rp_charge", "ON", true)
            t.layout(t.ui)
            local cfg = vim.json.decode(t.disk[path])
            assert(cfg.rp_charge and cfg.keep_first and cfg.bet_count2 == 99999998 and cfg.coin_scope == "all")
            open()
            advance()
            flush()
            assert(#requests == 0)
            t.panel()
            reopen()
            assert(#requests == 1 and requests[1][care] == 20 and requests[1][normal] == 16 and not requests[1][large])
            assert(list:Count() == 0)
        end
    end
    print("PASS RP charge UI sizes, locales, activation, native dialog, Quickslot and material priority")
    reset(true)
    reopen()
    assert(#requests == 1)
    f:ShowWindow(0)
    local claims = t.watch_velnice()
    advance(2)
    assert(claims() == 0)
    bag[care], bag[normal].count, points = nil, 64, 1000
    event("MSG_SUCCESS_RELIC_CHARGE")
    advance(2)
    assert(claims() == 1)
    for _, case in ipairs({{0,100}, {648,36}, {990,1}, {999,1}, {1000,0}}) do
        reset(true, case[1])
        reopen()
        local r = requests[1] or {}
        assert((r[care] or 0) + (r[normal] or 0) == case[2] and not r[large])
    end
    reset(true)
    bag[care].isLockState = true
    reopen()
    assert(requests[1][normal] == 36 and not requests[1][care])
    reset(true)
    inventory:SetUserValue("ITEM_GUID_IN_MORU", normal)
    open()
    flush()
    open()
    flush()
    assert(#requests == 0 and #notes == 1 and notes[1]:find("36"))
    reset(true)
    bag[care], bag[normal] = nil, nil
    reopen()
    assert(#requests == 0 and #notes == 1)
    reset(true)
    local add = s.AddItemID
    s.AddItemID = function(guid, count)
        if guid == normal then error("Cannot append the second material") end
        add(guid, count)
    end
    reopen()
    s.AddItemID = add
    assert(#requests == 0 and list:Count() == 0)
    reopen()
    assert(#requests == 0)
    reset(true)
    local transaction = e.item.DialogTransaction
    e.item.DialogTransaction = function(...)
        transaction(...)
        new_list()
        add("another-action", 3)
    end
    reopen()
    e.item.DialogTransaction = transaction
    assert(#requests == 1 and list:Count() == 1 and list[1].ItemID == "another-action")
    reset(true)
    open(1)
    flush()
    assert(#requests == 0)
    for _, name in ipairs(windows) do
        reset(true)
        t.frames[name]:ShowWindow(1)
        reopen()
        t.frames[name]:ShowWindow(0)
        assert(#requests == 0, name)
    end
    for _, mode in ipairs({"gear", "owner", "map", "closed", "matching", "party", "small", "relic", "hold",
        "buff", "points", "manual", "locked", "empty", "pause", "off", "barracks", "late", "other"}) do
        reset(true)
        open()
        assert(queued)
        local inner = e[show]
        if mode == "gear" then gear = material("relic2",1)
        elseif mode == "owner" then owner = "889"
        elseif mode == "map" then place = "Field"
        elseif mode == "closed" then f:ShowWindow(0)
        elseif mode == "matching" then f:SetUserValue("AUTOMATCH_MODE","YES")
        elseif mode == "party" then f:SetUserValue("WITHMATCH_MODE","YES")
        elseif mode == "small" then f:SetUserValue("FRAME_MODE","SMALL")
        elseif mode == "relic" then gear = nil
        elseif mode == "hold" then held = true
        elseif mode == "buff" then limited = "GoddessRaid_Limit_Relic_Release_Buff"
        elseif mode == "points" then points = 657
        elseif mode == "manual" then s.AddItemID("unrelated", 4)
        elseif mode == "locked" then bag[normal].isLockState = true
        elseif mode == "empty" then bag[normal].count = 0
        elseif mode == "pause" then t.panel() t.pause()
        elseif mode == "off" then panel() t.press("switch_rp_charge")
        elseif mode == "barracks" then event("BARRACK_GOSELECT")
        elseif mode == "late" then now = now + 1
        elseif mode == "other" then
            e[show] = function(...) return inner(...) end
        end
        flush()
        assert(#requests == 0, mode)
        if mode == "manual" then assert(list:Count() == 1 and list[1].ItemID == "unrelated") end
        if mode == "other" then
            local later = e[show]
            advance()
            assert(e[show] == later)
            reopen()
            assert(#requests == 0)
            e[show] = inner
        end
    end
    print("PASS RP charge rounding, insufficient stock, locks, changed state, shared list and interruption")
    reset(true)
    open()
    event("RELIC_AUTO_CHARGE")
    flush()
    assert(#requests == 0)
    if e.TEST_RP_CHARGE then
        e.RELIC_AUTO_CHARGE()
        assert(#requests == 1 and requests[1][normal] == 80)
        new_list()
    end
    local nativeCount = #requests
    reopen()
    assert(#requests == nativeCount)
    points = 1000
    event("MSG_SUCCESS_RELIC_CHARGE")
    advance()
    points = 990
    reopen()
    assert(#requests == nativeCount + 1)
    reset(true)
    native = 0
    open()
    event("RELIC_AUTO_CHARGE")
    flush()
    assert(#requests == 1)
    if nx then
        for _, rp in ipairs({199, 200}) do
            reset(true, rp)
            local timer = hub:add("dungeon_rp_charger_timer")
            function timer:SetUpdateScript(name) self.callback = name end
            function timer:Start(sec) self.delay = sec end
            nx.map_id = 11244
            e.dungeon_rp_charger_on_init()
            assert(timer.delay == 3 and timer.callback == "Dungeon_rp_charger_auto_charge")
            nx.map_id = 11
            nx.ip_entry = {step="ui", indun_type=735}
            reopen()
            assert(#requests == (rp == 199 and 0 or 1))
            e[timer.callback](hub, timer)
            assert(#requests == 1 and nx.ip_entry.step == "ui")
        end
        reset(true)
        nx.ip_entry = {step="ui", indun_type=735}
        open()
        nx.ip_entry.step = "match"
        flush()
        assert(#requests == 0)
        reset(true, 199)
        hub:add("dungeon_rp_charger_timer")
        nx.settings.dungeon_rp_charger.use = 0
        reopen()
        assert(#requests == 1)
        nx.settings.dungeon_rp_charger.use = 1
    end
    for _, first in ipairs({"balance", "notice", "neither", "dispatch"}) do
        reset(true)
        failure = first == "dispatch"
        reopen()
        reopen()
        if first == "balance" then points = 1000
        elseif first == "notice" then event("MSG_SUCCESS_RELIC_CHARGE") end
        advance()
        assert(#notes == 0 and #requests == 1)
        if first == "balance" or first == "notice" then
            event("MSG_SUCCESS_RELIC_CHARGE")
            points = 1000
            advance()
            assert(#notes == 0)
            bag[care], bag[normal].count = nil, 64
            advance()
            assert(#notes == 1)
            event("MSG_SUCCESS_RELIC_CHARGE")
            advance()
            points = 999
            reopen()
            assert(#requests == 2 and #notes == 1)
        else
            advance(18)
            event("MSG_SUCCESS_RELIC_CHARGE")
            reopen()
            assert(#requests == 1)
        end
    end
    reset(true,nil,nil,nil,true)
    reopen()
    assert(#requests == 0)
    reset(nil)
    panel()
    t.fail(true)
    e.MINI_ADDONS_RD_ACTION(nil, nil, "rp_charge")
    t.fail(false)
    reopen()
    assert(#requests == 0 and not vim.json.decode(t.disk[path]).rp_charge)
    print("PASS RP charge native priority, Dungeon RP Charger, delayed confirmation, no retries and save recovery")
end
