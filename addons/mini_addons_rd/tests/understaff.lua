-- Inject only local spies for prompts, the scheduler and the server boundary.
return function(t)
    local e, ui, s, press = t.env, t.env.ui, t.env.session, t.press
    local click, enable = "INDUNENTER_REQ_UNDERSTAFF_ENTER_ALLOW", "INDUNENTER_UNDERSTAFF_BTN_ENABLE"
    local f = t.frameset("indunenter")
    local big, small = f:add("understaffEnterAllowBtn"), f:add("smallUnderstaffEnterAllowBtn")
    local re = f:add("reEnterBtn")
    for _, name in ipairs({"autoMatchTime", "cancelAutoMatch", "autoMatchText", "smallBtn", "smallmode"}) do f:add(name) end
    for _, b in ipairs({big, small}) do b:SetEventScript(ui.LBUTTONUP, click) end
    local cls, ticket = {EnableUnderStaffEnter = "YES", UnderstaffEnterAllowMinMember = 2}, {isLockState = false}
    local now, sent, prompts, last, message, queued = 100, 0, 0
    local nx = t.nexus
    e.ADDONS = nx and {yomae = {_NEXUS_ADDONS = nx}} or nil
    e.os.time = function() return now end
    e.GetClassByType = function(kind, id) if kind == "Indun" and id > 0 then return cls end end
    e.TryGetProp = function(o, k, default) if o then return o[k] or default end return default end
    e.GET_INDUN_MULTIPLE_ITEM_LIST = function() return {"unused", "ticket"} end
    s.GetInvItemByName = function(name) if name == "ticket" then return ticket end end
    ui.SysMsg = function(msg) message = msg end
    ui.MsgBox = function(msg, yes) prompts, last, message = prompts + 1, yes, msg end
    e.ClMsg, e.ScpArgMsg = function(k) return k end, function(k) return k end
    e.ReqUnderstaffEnterAllowMode = function() sent = sent + 1 end
    e.ReqUnderstaffEnterAllowModeWithParty = t.forbid
    e.ReserveScript = function(script, delay)
        assert(script == "Indun_panel_understaff_allow()" and delay == 0.5 and not queued)
        queued = e.Indun_panel_understaff_allow
    end
    e.StringSplit = function(text)
        local parts = {}
        for word in text:gmatch("[^/]+") do parts[#parts+1] = word end
        return parts
    end
    e.PC_INFO_COUNT = 5
    local function noop() end
    e.INDUNENTER_SET_ENABLE, e.INDUNENTER_SET_MEMBERCNTBOX, e.INDUNENTER_AUTOMATCH_TIMER_START = noop, noop, noop
    e.INDUNENTER_MAKE_SMALLMODE, e.INDUNENTER_SMALL = noop, noop
    e.INDUNENTER_INIT_MY_INFO = function(frame, allowed) frame:SetUserValue("MEMBER_INFO", "903/1/560/9/" .. allowed) end
    e.INDUNENTER_INIT_MEMBERBOX = function(frame) e.INDUNENTER_INIT_MY_INFO(frame, "NO") end
    e.INDUNENTER_INIT_REENTER_UNDERSTAFF_BUTTON = function() big:SetEnable(0) end
    if e.TEST_UNDERSTAFF then
        e.TEST_UNDERSTAFF()
    else
        e[enable] = function(_, n) big:SetEnable(n) small:SetEnable(n) end
        e.INDUNENTER_AUTOMATCH_TYPE = function(id, n)
            f:SetUserValue("AUTOMATCH_MODE", id == 0 and "NO" or "YES")
            if id ~= 0 then e[enable](f, n or 1) end
        end
        e[click] = function()
            if f:GetUserIValue("multipleCount") > 0 and ticket.isLockState then return ui.SysMsg("MaterialItemIsLock") end
            local pt = f:GetUserValue("WITHMATCH_MODE") == "YES"
            ui.MsgBox(pt and "CancelUnderstaffMatching" or "prompt", pt and "ReqUnderstaffEnterAllowModeWithParty(735)" or "yes")
        end
        e._INDUNENTER_REQ_UNDERSTAFF_ENTER_ALLOW = function()
            e.ReqUnderstaffEnterAllowMode()
            e.INDUNENTER_INIT_MY_INFO(f, "YES")
            e[enable](f, 0)
        end
    end
    local stock, toggle, start, dialog = e[click], e[enable], e.INDUNENTER_AUTOMATCH_TYPE, ui.MsgBox
    if nx then
        nx.FUNCS = {INDUNENTER_AUTOMATCH_TYPE = start}
        start = e.Indun_panel_INDUNENTER_AUTOMATCH_TYPE
    end
    local function begin(id, n)
        local old = sent
        start(0)
        f:ShowWindow(1)
        big:ShowWindow(1)
        small:ShowWindow(1)
        re:ShowWindow(0)
        for k, v in pairs({ENABLE_REENTER=0, multipleCount=0, AUTOMATCH_FIND="NO", WITHMATCH_MODE="NO",
            INDUN_TYPE=id or 735, FRAME_MODE="BIG"}) do f:SetUserValue(k, v) end
        e.INDUNENTER_INIT_MY_INFO(f, "NO")
        start(id or 735, n)
        t.tick()
        assert(old == sent)
    end
    local function check(button, delta, boxes)
        local a, b = sent, prompts
        e[click](f, button)
        assert(sent == a + delta and prompts == b + boxes, "Unexpected consent or confirmation count")
    end
    t.login("903", "Japanese")
    local cfg = {version=2, paused=false, zoom=336, ui_scale=115, party_ids="1,9",
        weekly_boss_reward=false, keep_first=true, reward_week="previous", bet_enabled=false,
        bet_first=true, bet_second=true, bet_rate1=20, bet_count1=10, bet_rate2=1, bet_count2=99999998}
    for k in pairs(t.allowed) do cfg[k] = false end
    local path = t.root .. "903.json"
    t.disk[path] = vim.json.encode(cfg)
    t.init()
    t.panel()
    press("page_4")
    t.check_switch("under_staff", "OFF", true)
    begin()
    assert(e[click] == stock and e[enable] == toggle)
    check(big, 0, 1)
    press("switch_under_staff")
    t.check_switch("under_staff", "ON", true)
    local saved = vim.json.decode(t.disk[path])
    assert(saved.under_staff and saved.keep_first and saved.bet_count2 == 99999998 and saved.reward_week == "previous")
    check(big, 1, 0)
    assert(big:IsEnable() == 0 and small:IsEnable() == 0)
    check(big, 0, 0)
    begin()
    f:SetUserValue("FRAME_MODE", "SMALL")
    check(big, 0, 0)
    check(small, 1, 0)
    check(small, 0, 0)
    begin(735, 0)
    check(big, 0, 0)
    begin()
    f:SetUserValue("multipleCount", 2)
    ticket.isLockState = true
    check(big, 0, 0)
    assert(message == "MaterialItemIsLock")
    ticket.isLockState = false
    check(big, 1, 0)
    begin()
    f:SetUserValue("WITHMATCH_MODE", "YES")
    check(big, 0, 1)
    assert(last == "ReqUnderstaffEnterAllowModeWithParty(735)")
    e.INDUNENTER_INIT_MY_INFO(f, "YES")
    check(big, 0, 1)
    assert(message == "CancelUnderstaffMatching")
    begin()
    for k, v in pairs({ENABLE_REENTER=1, AUTOMATCH_FIND="YES", MEMBER_INFO="?", FRAME_MODE="unknown",
        AUTOMATCH_MODE="unknown", WITHMATCH_MODE="?"}) do
        local old = f:GetUserValue(k)
        f:SetUserValue(k, v)
        check(big, 0, k == "AUTOMATCH_MODE" and e.TEST_UNDERSTAFF and 0 or 1)
        f:SetUserValue(k, old)
    end
    cls.EnableUnderStaffEnter = "NO"
    check(big, 0, 1)
    cls.EnableUnderStaffEnter = "YES"
    big:SetEventScript(ui.LBUTTONUP, "OTHER_ACTION")
    check(big, 0, 1)
    big:SetEventScript(ui.LBUTTONUP, click)
    re:ShowWindow(1)
    check(big, 0, 1)
    re:ShowWindow(0)
    e.INDUNENTER_INIT_MY_INFO(f, "YES")
    check(big, 0, 0)
    local yes = e._INDUNENTER_REQ_UNDERSTAFF_ENTER_ALLOW
    begin()
    e._INDUNENTER_REQ_UNDERSTAFF_ENTER_ALLOW = function()
        e.ReqUnderstaffEnterAllowMode()
        check(big, 0, 0)
        error("Simulated failure after the request")
    end
    local errors = #t.errors
    check(big, 1, 0)
    assert(#t.errors == errors + 1 and table.remove(t.errors):find("entry confirmation"))
    e._INDUNENTER_REQ_UNDERSTAFF_ENTER_ALLOW = yes
    check(big, 0, 0)
    for _, id in ipairs({1007, 2001, 2003}) do
        begin(id)
        check(big, 1, 0)
        if nx then
            nx.indun_panel_understaff_req = {indun_type=id, time=now}
            begin(id)
            assert(not nx.indun_panel_understaff_req and queued)
            check(big, 0, 0)
            -- The timer may fire late. RD must never take over the reservation.
            now = now + 3
            check(big, 0, 1)
            local old = sent
            queued()
            queued = nil
            check(big, 0, 0)
            assert(sent == old + 1)
            nx.indun_panel_understaff_req = {indun_type=id, time=now-16}
            begin(id)
            assert(not queued)
            check(big, 0, 1)
            press("switch_under_staff")
            begin(id)
            press("switch_under_staff")
            check(big, 0, 1)
        end
    end
    begin()
    t.pause()
    assert(e[click] == stock and e[enable] == toggle)
    check(big, 0, 1)
    press("resume")
    -- P can appear between observing the match and clicking the button.
    begin()
    e._NEXUS_ADDONS_P_ON_INIT = function() end
    check(big, 0, 1)
    e._NEXUS_ADDONS_P_ON_INIT = nil
    t.init()
    begin()
    local inner = e[click]
    assert(inner ~= stock)
    local function later(...) return inner(...) end
    e[click] = later
    check(big, 0, 1)
    t.tick()
    check(big, 0, 1)
    e.MINI_ADDONS_RD_CLEAR_SEEN()
    assert(e[click] == later and e[enable] == toggle)
    check(big, 0, 1)
    assert(ui.MsgBox == dialog and t.errors[2] == nil)
    print("PASS short-party entry buttons, locks, cancellations, repeated input, Panel ownership and cleanup")
end
