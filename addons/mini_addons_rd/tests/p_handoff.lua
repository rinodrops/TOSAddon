-- Simulate P's live definitions and the controls shared by both timers.
return function(t, core, mini, hold)
    local e, cfg = t.env, mini.settings
    local defs = {
        {name="party_info", updated="2.33.1"},
        {name="separated_buff", updated="2.33.2"},
        {name="quest_hide", updated="2.34.0"}
    }
    core.badge_children = {mini_addons=defs}
    hold("party_info", "p_control")
    hold("cupole_portion", "p_control")
    hold("separated_buff", nil)
    hold("quest_hide", "p_control")
    for _, stamp in ipairs({"VER_NEXT", "2.33.2-beta", "2.9.12", false, 2332}) do
        defs[1].updated = stamp
        hold("party_info", "p_control")
    end
    defs[1].updated = "2.33.10"
    hold("party_info", nil)
    core.badge_children.mini_addons = {
        {name="cupole_portion", updated="2.33.2"},
        {name="party_info", updated="2.33.2"},
        {name="separated_buff", updated="2.33.2"}
    }
    core.settings.separate_buff_custom = {use=1}
    core.settings.party_icon_only = {use=1, expanded=0}
    hold("separated_buff", "p_buff")
    hold("party_info", "p_party")
    hold("cupole_portion", nil)
    core.settings.separate_buff_custom, core.settings.party_icon_only = nil, nil
    local author = e.ADDONS.norisan
    core.settings.mini_addons.use, author.MINI_ADDONS_P = 0, nil
    hold("quest_hide", "p_restart")
    for _, row in ipairs(core.badge_children.mini_addons) do hold(row.name, nil) end
    core.settings.mini_addons.use, author.MINI_ADDONS_P = 1, mini

    local old = {}
    for _, name in ipairs({"cupole_external_addon", "buff_separatedlist", "partyinfo"}) do
        old[name] = t.frames[name]
        t.frameset(name)
    end
    local cup, party = t.frames.cupole_external_addon, t.frames.partyinfo
    local box = t.frames.buff_separatedlist:add("gbox")
    box.skin = "blackbox_op_80"
    party.width, party.height = 468, 160
    party.GetOriginalWidth = function() return 468 end
    party.GetChildCount = function() return 1 end
    local row = party:add("PTINFO_B")
    local slots = row:add("buffList")
    slots.x, slots.width = 232, 90
    party.GetChildByIndex = function() return row end
    local function rd()
        for i, key in ipairs({"separated_buff", "party_info", "cupole_portion"}) do
            t.press("page_" .. i)
            t.press("switch_" .. key)
        end
        t.tick()
    end
    local function p(value)
        cfg.cupole_portion.use, cfg.party_info, cfg.separated_buff = value, value, value
    end
    local function check(visible, skin, width)
        assert(cup.visible == visible, "Kupole visibility " .. cup.visible)
        assert(box.skin == skin, "Split buff skin " .. box.skin)
        assert(party.width == width, "Party width " .. party.width)
    end
    local function map()
        e.MINI_ADDONS_RD_CLEAR_SEEN()
        e.MINI_ADDONS_RD_START()
        hold("cupole_portion", "p_loading")
        e.MINI_ADDONS_RD_REGISTER()
        t.tick()
        t.panel()
    end
    local original = "blackbox_op_80"
    -- Check the visible switch without changing the saved RD preference.
    t.press("page_3")
    t.press("switch_cupole_portion")
    local button = t.ui.children.options.children.toggle_115_3
    local function caption(text)
        assert(button.checked == 1 and button.text:gsub("{[^}]*}", "") == text, button.text)
    end
    caption("ON")
    cfg.cupole_portion.use = 1
    t.tick()
    caption("P待機")
    cfg.cupole_portion.use = 0
    t.tick()
    caption("ON")
    t.press("switch_cupole_portion")
    check(1, original, 468)

    local prev, applied = "MINI_ADDONS_P_PREVIOUS_WIDTH", "MINI_ADDONS_P_APPLIED_WIDTH"
    for _, disable_rd in ipairs({true, false}) do
        for _, p_first in ipairs({true, false}) do
            rd()
            check(0, "None", 334)
            p(1)
            for _, def in ipairs(core.badge_children.mini_addons) do hold(def.name, "p_on") end
            party:SetUserValue(prev, party.width)
            party:SetUserValue(applied, 250)
            party.width = 250
            t.tick()
            if disable_rd then rd() end
            map()
            check(0, "None", 250)
            p(0)
            if not p_first then
                t.tick()
                assert(party.width == 250)
            end
            party.width = tonumber(party:GetUserValue(prev))
            party:SetUserValue(prev, "None")
            party:SetUserValue(applied, "None")
            t.tick()
            if not disable_rd then
                check(0, "None", 334)
                slots.width = 120
                t.tick()
                check(0, "None", 364)
                slots.width = 90
                rd()
            end
            check(1, original, 468)
        end
    end
    rd()
    core.loaded = false
    t.tick()
    t.pause()
    check(0, "None", 334)
    core.loaded = true
    t.tick()
    check(1, original, 468)
    t.press("resume")
    check(0, "None", 334)
    rd()
    check(1, original, 468)

    local item, account = e.GET_CUPOLE_SPECIAL_ITEMS, e.GetMyAccountObj
    t.press("page_3")
    local function toggle() t.press("switch_cupole_portion") end
    for _, value in ipairs({-1, 0, 123, "unknown", "error", "loading"}) do
        cup:ShowWindow(1)
        toggle()
        assert(cup.visible == 0)
        e.GET_CUPOLE_SPECIAL_ITEMS = function()
            if value == "error" then error("Unavailable") end
            if value == "loading" then return 0 end
            return value
        end
        if value == "loading" then e.GetMyAccountObj = function() end end
        toggle()
        assert(cup.visible == ((value == 0 or value == 123) and 1 or 0))
        e.GET_CUPOLE_SPECIAL_ITEMS, e.GetMyAccountObj = item, account
        cup:ShowWindow(1 - cup.visible)
        local expected = cup.visible
        t.tick()
        assert(cup.visible == expected, "Both off must respect the game")
    end
    -- Do not transfer ownership to a different control with the same name.
    cup:ShowWindow(1)
    toggle()
    cup = t.frameset("cupole_external_addon")
    cup:ShowWindow(0)
    toggle()
    assert(cup.visible == 0)
    t.press("page_1")
    for name, frame in pairs(old) do t.frames[name] = frame end
    core.badge_children = nil
    t.tick()
    print("PASS Nexus Addons P HUD handoff, both timer orders, map reuse, pause and Kupole support")
end
