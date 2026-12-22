-- Exercise the standard upgrade handler with a fake inventory and a transaction spy.
return function(t)
    local e, nx, path = t.env, t.nexus, t.root .. "906.json"
    local s, ui = e.session, e.ui
    local function noop() end
    local f = t.frameset("goddess_equip_manager")
    local legacy, bag, effect = t.frameset("common_equip_upgrade"), t.frameset("inventory"), t.frameset("result_effect_ui")
    local bg, slot, reinf = f:add("ref_upgrade_bg"), f:add("ref_slot"), f:add("ref_reinforce_bg")
    local btn, inner = bg:add("upg_do_btn"), bg:add("upg_mat_inner")
    bg:Resize(1010,548)
    bg.GetTopParentFrame = function() return f end
    btn:Resize(180,36)
    btn:SetOffset(818,505)
    inner:Resize(368,315)
    inner:SetOffset(630,161)
    inner.CreateOrGetControlSet = function(_, kind)
        assert(kind == "goddess_manager_required_mat")
        local row = t.widget("material")
        for _, name in ipairs({"mat_slot","mat_name","cnt_in_my_bag"}) do row:add(name) end
        return row
    end
    e.GODDESS_MGR_CLEAR_SCROLLBOX = noop
    e.GET_COMMAED_STRING = tostring
    e.imcSlot = {SetImage=function() return {SetColorTone=noop} end}
    e.SET_ITEM_TOOLTIP_BY_TYPE = noop
    local main, tab, guid, inv, obj, cid, map, held, now, message, calls, notices, cost, counts
    local tx = "GODDESS_MGR_UPG_EXEC"
    local result = "COMMON_EQUIP_UPGRADE_RESULT"
    f:add("main_tab").GetSelectItemIndex = function() return main end
    f:add("reforge_tab").GetSelectItemIndex = function() return tab end
    slot.icon = {GetInfo=function() return {GetIESID=function() return guid end} end}
    s.GetInvItemByGuid = function(k) if k == guid then return inv end end
    s.GetMySession = function() return {GetCID=function() return cid end} end
    s.GetMapName = function() return map end
    e.imcTime.GetAppTime = function() return now end
    e.GetIES = function(v) return v end
    e.GetMyAccountObj = function() return counts end
    e.IS_ACCOUNT_COIN = function(k) return k == "SauleCertificate" end
    e.GET_INV_ITEM_COUNT_BY_PROPERTY = function(filter, except_lock)
        local k = filter[1].Value
        assert(filter[1].Name == "ClassName" and not e.IS_ACCOUNT_COIN(k))
        return except_lock and counts["unlocked_" .. k] or counts[k], {}
    end
    e.dic = {getTranslatedStr=function(v) return v end}
    e.GetClass = function(kind, k)
        if kind == "Item" and k ~= "missing" then return {Name=k, Icon=k, ClassID=12} end
    end
    e.TryGetProp = function(o, k, fallback) return o[k] or fallback end
    ui.CheckHoldedUI = function() return held end
    ui.GetFirstMsgBox = function() return message end
    ui.MsgBox = function(text, yes, no)
        assert(not message)
        message = {text=text, yes=yes, no=no}
        return message
    end
    ui.SysMsg = function(text) notices[#notices+1] = text end
    e.pc = {ReqExecuteTx_Item=function(operation, id)
        assert(operation == "UPGRADE_EQUIP" and id == guid)
        calls[#calls+1] = {at=now, guid=id, rank=obj.UpgradeRank}
    end}
    if e.TEST_STATUS_UPGRADE then
        e.TEST_STATUS_UPGRADE()
    else
        e.IS_TEMP_LOCK = function(b, v) return b:GetUserValue("ITEM_GUID_IN_MORU") == v:GetIESID() end
        e.GODDESS_MGR_UPG_GET_MODE = function(o)
            return (o.ClassType == "Neck" or o.ClassType == "Ring") and "ACC" or "EQUIP"
        end
        e.shared_upgrade_equip = {
            is_valid_item=function(o) return o.EnableUpgrade == "YES" and o.UpgradeRank < 20 and o.Reinforce_2 >= 25 end,
            get_cost=function() return {SauleCertificate=2000, misc_ore30=100, misc_BlessedStone_2=1,
                misc_boss_EP18_armor_NoTrade=2} end
        }
        e[tx] = function() e.pc.ReqExecuteTx_Item("UPGRADE_EQUIP", guid) end
    end
    local stock, price = e[tx], e.shared_upgrade_equip.get_cost
    local function original(...)
        stock(...)
        return "stock", nil, 42
    end
    e[tx] = original
    for _, name in ipairs({"GODDESS_EQUIP_MANAGER_CLOSE", "GODDESS_MGR_TAB_CHANGE",
        "GODDESS_MGR_UPG_CLEAR", "GODDESS_MGR_UPG_UPDATE"}) do e[name] = noop end
    if nx then
        nx.continue_reinforce = {use=true}
        nx.settings.continue_reinforce = {use=1}
        e.Continue_reinforce_v2_build = t.forbid
        e.Continue_reinforce_v2_apply_mats = t.forbid
    end
    local function advance(n)
        for _ = 1, n or 1 do now = now + 0.5 t.tick() end
    end
    local function box() return bg:GetChild("rd_upgrade") end
    local function reset(opt, locale, size, recovery)
        t.login("906", locale or "Japanese")
        main, tab, guid, cid, map, now, message, held = 0, 1, "gear", "1204", "Town", 500, nil, false
        obj = {ClassName="EP18_RAID_PLATE_TOP", ClassType="Shirt", GroupName="Armor",
            Name="Plate", UpgradeRank=15, Reinforce_2=25, EnableUpgrade="YES"}
        inv = {GetObject=function() return obj end, isLockState=false, GetIESID=function() return guid end}
        calls, notices, cost, counts = {}, {}, {}, {}
        for k,v in pairs(price(obj)) do cost[k], counts[k] = v, v * 20 end
        counts.SauleCertificate = "40000"
        e.shared_upgrade_equip.get_cost = function() return cost end
        bag:SetUserValue("ITEM_GUID_IN_MORU", "None")
        slot:SetUserValue("ITEM_GUID", guid)
        f:ShowWindow(1)
        bg:ShowWindow(1)
        reinf:ShowWindow(0)
        legacy:ShowWindow(0)
        effect:ShowWindow(0)
        btn:SetEnable(1)
        btn:SetEventScript(ui.LBUTTONUP, tx)
        local cfg = {version=2, paused=false, zoom=336, party_ids="", ui_scale=size or 115, status_upgrade=opt}
        for k in pairs(t.allowed) do cfg[k] = false end
        t.disk[path], t.disk[path .. ".bak"] = nil, nil
        t.disk[recovery and path .. ".bak" or path] = vim.json.encode(cfg)
        t.init()
        advance(7)
        assert(#t.errors == 1, t.errors[2])
        assert(#calls == 0 and not message)
    end
    local function press(k)
        local b = assert(box():GetChild(k or "repeat_upgrade"))
        assert(b:IsEnable() == 1, k)
        e[b.events[1]](box(), b, b.args[1])
    end
    local function confirm(script)
        local token, yes = script:match("^MINI_ADDONS_RD_UPGRADE_CONFIRM%((%d+),([01])%)$")
        message = nil
        e.MINI_ADDONS_RD_UPGRADE_CONFIRM(assert(tonumber(token)), tonumber(yes))
    end
    local function start()
        press()
        confirm(assert(message).yes)
        assert(#calls == 0)
        advance()
        assert(#calls == 1, notices[1])
    end
    local function reply(outcome, before)
        e[t.events[result]](nil, result, outcome or "SUCCESS", before or 15)
    end
    local function panel() t.panel() t.press("page_5") end
    for _, locale in ipairs({"Japanese", "English", "kr"}) do
        for _, size in ipairs({100,115,130}) do
            reset(nil, locale, size)
            assert(not box() and e[tx] == original)
            panel()
            t.check_switch("status_upgrade", "OFF", true)
            t.press("switch_status_upgrade")
            t.check_switch("status_upgrade", "ON", true)
            t.layout(t.ui)
            t.layout(bg)
            assert(vim.json.decode(t.disk[path]).status_upgrade and #calls == 0)
            assert(box().children.goal_value.text:match("20$") and box().children.limit_value.text:match("5$"))
            assert(box().children.goal_plus:IsEnable() == 0)
            press()
            assert(message.text:find("Plate") and message.text:find("15 → 20") and message.text:find("2000 / 10000")
                and message.text:find("100 / 500") and message.text:find("2 / 10") and message.text:find("1 / 5"))
            local old = message.yes
            advance(3)
            confirm(message.no)
            advance()
            press()
            local current = message
            confirm(old)
            message = current
            advance()
            assert(#calls == 0)
            confirm(message.yes)
            advance()
            assert(#calls == 1)
            press()
            reply()
            obj.UpgradeRank = 16
            advance(6)
            assert(#calls == 1)
            t.press("switch_status_upgrade")
            assert(not box() and e[tx] == original)
        end
    end

    -- Advance only after both a matching result and inventory synchronization.
    reset(true)
    if nx then
        nx.continue_reinforce.v2_chain = true
        e.Continue_reinforce_v2_on_tab()
        e.Continue_reinforce_v2_on_reg_item()
        assert(not nx.continue_reinforce.v2_chain and #calls == 0)
    end
    for _ = 1, 3 do press("goal_minus") end
    start()
    reply()
    advance(6)
    assert(#calls == 1)
    obj.UpgradeRank, held = 16, true
    advance(2)
    held = false
    advance()
    assert(#calls == 2 and calls[2].rank == 16)
    obj.UpgradeRank = 17
    advance(5)
    assert(#calls == 2 and #notices == 0)
    reply("SUCCESS", 16)
    advance(10)
    assert(#calls == 2 and notices[1]:find("17") and box().children.repeat_upgrade:IsEnable() == 0)

    reset(true)
    for _ = 1, 4 do press("limit_minus") end
    assert(box().children.limit_minus:IsEnable() == 0)
    press("limit_plus")
    start()
    obj.UpgradeRank = 16
    advance(5)
    assert(#calls == 1)
    reply()
    advance(3)
    assert(#calls == 1)
    advance()
    assert(#calls == 2)
    reply("SUCCESS",16)
    obj.UpgradeRank = 17
    advance(10)
    assert(#calls == 2 and #notices == 1)
    for _ = 1, 18 do press("limit_plus") end
    assert(box().children.limit_plus:IsEnable() == 0)
    print("PASS upgrade controls, costs, confirmation, native handler, delayed rank, goal and attempt limits")

    -- A late result from a stopped request or a manual click must not arm
    -- another run on the same item, even if the displayed rank is unchanged.
    for _, mode in ipairs({"manual", "stopped"}) do
        reset(true)
        if mode == "manual" then e[tx](bg, btn) else start() press() end
        advance(3)
        assert(box().children.repeat_upgrade:IsEnable() == 0)
        reply()
        advance(3)
        assert(box().children.repeat_upgrade:IsEnable() == 0)
        obj.UpgradeRank = 16
        advance(2)
        assert(box().children.repeat_upgrade:IsEnable() == 1 and #calls == 1)
    end

    for _, mode in ipairs({"wrong", "failure", "unknown", "duplicate", "late", "noRank", "noResult", "drop",
        "locked", "temp", "balance", "material", "fee", "removed", "added", "held", "icon", "target",
        "slot", "class", "tab", "main", "close", "hide", "legacy", "change", "clear", "update", "other",
        "off", "pause", "barracks", "reload", "map", "player", "button", "disable", "manual", "wrapper", "shop"}) do
        reset(true)
        start()
        if mode == "wrong" then reply("SUCCESS", 14)
        elseif mode == "failure" then reply("FAIL")
        elseif mode == "unknown" then reply("OTHER")
        elseif mode == "late" then advance(22) reply()
        elseif mode ~= "noResult" then reply() end
        if mode ~= "noRank" then obj.UpgradeRank = 16 end
        if mode == "duplicate" then reply()
        elseif mode == "drop" then obj.UpgradeRank = 14
        elseif mode == "locked" then inv.isLockState = true
        elseif mode == "temp" then bag:SetUserValue("ITEM_GUID_IN_MORU", guid)
        elseif mode == "balance" then counts.SauleCertificate = "1999"
        elseif mode == "material" then counts.unlocked_misc_ore30 = 99
        elseif mode == "fee" then cost.SauleCertificate = 2001
        elseif mode == "removed" then cost.SauleCertificate = nil
        elseif mode == "added" then cost.extra, counts.extra = 1, 100
        elseif mode == "held" then held = true
        elseif mode == "icon" then guid = "other"
        elseif mode == "target" then guid = "replacement" slot:SetUserValue("ITEM_GUID", guid)
        elseif mode == "slot" then slot:SetUserValue("ITEM_GUID", "None")
        elseif mode == "class" then obj.ClassName = "Other"
        elseif mode == "tab" then tab = 0
        elseif mode == "main" then main = 2
        elseif mode == "close" then e.GODDESS_EQUIP_MANAGER_CLOSE(f)
        elseif mode == "hide" then f:ShowWindow(0)
        elseif mode == "legacy" then legacy:ShowWindow(1)
        elseif mode == "shop" then t.frames.shop:ShowWindow(1)
        elseif mode == "change" then e.GODDESS_MGR_TAB_CHANGE()
        elseif mode == "clear" then e.GODDESS_MGR_UPG_CLEAR()
        elseif mode == "update" then e.GODDESS_MGR_UPG_UPDATE()
        elseif mode == "other" then message = {}
        elseif mode == "off" then panel() t.press("switch_status_upgrade")
        elseif mode == "pause" then t.panel() t.pause()
        elseif mode == "barracks" then e.MINI_ADDONS_RD_CLEAR_SEEN()
        elseif mode == "reload" then e.MINI_ADDONS_RD_START()
        elseif mode == "map" then map = "Field"
        elseif mode == "player" then cid = "1205"
        elseif mode == "button" then btn:SetEventScript(ui.LBUTTONUP, "OTHER")
        elseif mode == "disable" then btn:SetEnable(0)
        elseif mode == "manual" then
            local a,b,c = e[tx](bg,btn)
            assert(a == "stock" and b == nil and c == 42)
        elseif mode == "wrapper" then
            local captured = e[tx]
            local later = function(...) return captured(...) end
            e[tx] = later
            advance(6)
            assert(e[tx] == later and not box())
            e[tx] = captured
        end
        advance(23)
        if mode == "shop" then t.frames.shop:ShowWindow(0) end
        assert(#calls == (mode == "manual" and 2 or 1), mode)
        assert(#t.errors == 1, t.errors[2])
    end
    for _, mode in ipairs({"Neck", "Ring", "invalid", "max"}) do
        reset(true)
        if mode == "Neck" or mode == "Ring" then obj.ClassType = mode
        elseif mode == "invalid" then obj.Reinforce_2 = 24
        else obj.UpgradeRank = 20 end
        advance()
        assert(box().children.repeat_upgrade:IsEnable() == 0 and #calls == 0)
    end
    reset(true)
    if e.TEST_STATUS_UPGRADE then
        -- The final standard check can still reject an attempt after our quote.
        local count = e.GET_INV_ITEM_COUNT_BY_PROPERTY
        e.ClMsg = function(k) return k end
        e.GET_INV_ITEM_COUNT_BY_PROPERTY = function(filter, unlocked)
            if not unlocked then return 0 end
            return count(filter, unlocked)
        end
        press()
        confirm(message.yes)
        advance(23)
        assert(#calls == 0 and notices[1] == "NotEnoughMaterial")
        e.GET_INV_ITEM_COUNT_BY_PROPERTY = count
        reset(true)
    end
    cost.missing = 1
    press()
    assert(not message and #calls == 0)
    cost.missing = nil
    counts.misc_ore30 = 100
    press()
    local stale = message.yes
    cost.misc_ore30 = 99
    confirm(stale)
    advance(5)
    assert(#calls == 0)
    press()
    stale = message.yes
    e.GODDESS_EQUIP_MANAGER_CLOSE(f)
    confirm(stale)
    advance(5)
    assert(#calls == 0)
    reset(true, nil, nil, true)
    assert(not box())
    reset(nil)
    panel()
    t.fail(true)
    e.MINI_ADDONS_RD_ACTION(nil, nil, "status_upgrade")
    t.fail(false)
    advance()
    assert(not box() and not vim.json.decode(t.disk[path]).status_upgrade)
    print("PASS upgrade aborts, stale confirmations, lock and price checks, manual actions and hook ownership")
end
