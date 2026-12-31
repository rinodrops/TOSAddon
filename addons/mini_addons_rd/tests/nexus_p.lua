-- Exercise the shipped callbacks without running Nexus or touching its files.
return function(t)
    local e, panel = t.env, t.ui.children.options.children
    local function up(name)
        for i = 1, 40 do
            local k, v = debug.getupvalue(e.MINI_ADDONS_RD_TICK, i)
            if k == name then return v end
        end
        error(name)
    end
    local guard = up("coexist")
    local function plain(c) return (c.text:gsub("{[^}]*}", "")) end
    local function badge(c, caption, detail)
        assert(c and c.visible == 1 and plain(c) == caption, c and c.text or caption)
        assert(c.text:find("#ffce87", 1, true) and c.checked == 1)
        assert(c.tip and c.tip:find(detail, 1, true), c.tip)
    end
    local function check_fit(size)
        t.layout(t.ui)
        for name, child in pairs(panel) do
            if child.visible == 1 then
                assert(not name:match("^hold_") and not name:match("^band_") and not name:match("^pause_[lr]_"))
                if name:match("^toggle_") then
                    local image = ({[100]=38, [115]=44, [130]=50})[size]
                    assert(child:GetTextWidth() + image + 2 <= child.width, name .. ": " .. child.text)
                elseif name == "p_legend" then
                    assert(child:GetTextWidth() <= child.width, child.text)
                elseif child.children.summary and child.children.summary.visible == 1 then
                    local summary = child.children.summary
                    assert(summary:GetTextWidth() <= summary.width, summary.text)
                end
            end
        end
    end
    local keys = {
        "daily_quest", "pt_info", "relic_gauge", "separated_buff", "party_buff",
        "auto_zoom", "pc_name", "quest_hide", "party_info", "automatch_layer",
        "auto_gacha", "goodbye_ragana", "channel_info", "mini_btn", "market_display",
        "cupole_portion", "pet_ring", "bgm", "multiple_item", "raid_record",
        "restart_move", "auto_cast", "chat_recv", "velnice", "boss_rank",
        "under_staff", "rp_charge", "solodun_reward", "equip_info", "vakarine",
        "enchant_tooltip", "skill_enchant", "inventory_mod", "icor_status_search", "reroll_option",
        "auto_craft", "status_upgrade", "hair_enchant", "chat_frame", "memberinfo",
        "chat_new_btn", "group_chat", "chat_system", "event_shout", "baubas_call",
        "dialog_ctrl", "weekly_boss_reward", "keep_first", "coin_use"
    }
    local exclusive = {separated_buff=true, quest_hide=true, party_info=true, cupole_portion=true,
        under_staff=true, chat_frame=true, event_shout=true}
    local nested = {auto_zoom=true, cupole_portion=true, velnice=true, event_shout=true, baubas_call=true}
    local function flags(n)
        local cfg = {}
        for _, k in ipairs(keys) do cfg[k] = nested[k] and {use=n} or n end
        return cfg
    end
    local core = {loaded=true, active_id="915", cid="310", map_id=7,
        settings={mini_addons={use=0}, dungeon_rp_charger={use=0}}}
    local mini = {initialized=true, game_start_catch_up=true, active_id="915", cid="310", settings=flags(0)}
    local author = {}
    e.ADDONS = {norisan=author}
    e._NEXUS_ADDONS_ON_INIT = nil
    e.session.GetMapID = function() return 7 end
    e.session.GetMySession = function() return {GetCID=function() return "310" end} end
    local path = t.root .. "915.json"
    local function login(lang, size, all)
        t.login("915", lang)
        local cfg = {version=2, paused=false, zoom=336, ui_scale=size, party_ids="1,9"}
        for _, k in ipairs(keys) do cfg[k] = all end
        cfg.daily_quest = true
        cfg.reward_week, cfg.coin_scope = "previous", "all"
        t.disk[path], t.disk[path .. ".bak"] = vim.json.encode(cfg), nil
        t.init()
        t.panel()
    end
    local function hold(k, reason)
        local value = guard.live(k)
        assert(value == reason, k .. " expected " .. tostring(reason) .. ", got " .. tostring(value))
    end
    login("Japanese", 115, false)
    assert(up("state").running.daily_quest)
    e._NEXUS_ADDONS_P_ON_INIT = function() end
    t.tick()
    hold("daily_quest", "p_loading")
    badge(panel.toggle_115_1, "確認中", "P版を確認中")
    assert(not up("state").running.daily_quest)
    author._NEXUS_ADDONS_P = core
    for _ = 1, 5 do t.tick() end
    assert(up("state").running.daily_quest)
    for _, k in ipairs(keys) do hold(k, nil) end
    core.settings.dungeon_rp_charger.use = 1
    hold("rp_charge", "p_rp")
    core.settings.dungeon_rp_charger.use = 0
    core.settings.mini_addons.use = 1
    t.tick()
    hold("daily_quest", "p_loading")
    author.MINI_ADDONS_P = mini
    mini.game_start_catch_up = false
    hold("daily_quest", "p_unknown")
    mini.game_start_catch_up = true
    for _, k in ipairs(keys) do hold(k, exclusive[k] and "p_control" or nil) end
    dofile("p_handoff.lua")(t, core, mini, hold)
    for _, k in ipairs(keys) do
        local cfg = flags(0)
        cfg[k] = nested[k] and {use=1} or 1
        mini.settings = cfg
        hold(k, k == "relic_gauge" and "p_gauge" or "p_on")
        cfg[k] = nested[k] and {} or 2
        hold(k, "p_unknown")
        cfg[k] = nil
        hold(k, "p_unknown")
    end
    mini.settings = flags(0)
    local cfg = mini.settings
    cfg.weekly_boss_reward = 1
    hold("keep_first", "p_all")
    cfg.weekly_boss_reward, cfg.keep_first = 0, 1
    hold("weekly_boss_reward", "p_keep")
    for k, name in pairs({skill_enchant="common_skill_enchant", auto_craft="itemcraft"}) do
        local f = t.frames[name] or t.frameset(name)
        f:ShowWindow(1)
        cfg[k] = 1
        hold(k, "p_on")
        cfg[k] = 0
        hold(k, "p_window")
        f:ShowWindow(0)
        hold(k, nil)
    end
    local daily = t.frameset("mini_addons_p_q7quest")
    daily:ShowWindow(1)
    hold("daily_quest", "p_visible")
    daily:ShowWindow(0)
    hold("daily_quest", nil)
    cfg.chat_width, cfg.skill_reroll = {use=1}, 1
    hold("chat_new_btn", "p_width")
    hold("skill_enchant", "p_reroll")
    core.settings.another_inventory, core.settings.party_icon_only = {use=1}, {use=1}
    hold("inventory_mod", "p_inventory")
    hold("pt_info", "p_party")
    hold("rp_charge", "p_restart")
    hold("equip_info", nil)
    cfg.icor_status_search = 1
    hold("icor_status_search", "p_on")
    mini.ikor_search_unsupported_logged = true
    local function noop() end
    e.INV_FIXED_SLOTSET_OF_TAB, e.INV_REFRESH_SLOT_FILTER_ALPHA, e.INV_FIXED_SLOT_BY_GUID = noop, noop, noop
    hold("icor_status_search", nil)
    e.INV_FIXED_SLOT_BY_GUID = nil
    hold("icor_status_search", "p_on")
    cfg.daily_quest = 1
    local snapshot = vim.deepcopy(author)
    t.tick()
    assert(not up("state").running.daily_quest)
    local c = panel.toggle_115_1
    local height, x, y, below = t.ui.height, c.x, c.y, panel.toggle_115_2.y
    local function stable()
        assert(t.ui.height == height and c.x == x and c.y == y and panel.toggle_115_2.y == below)
        check_fit(115)
    end
    badge(c, "P待機", "P版で有効なため待機中")
    stable()
    t.press("switch_daily_quest")
    assert(not vim.json.decode(t.disk[path]).daily_quest)
    t.check_switch("daily_quest", "OFF")
    stable()
    t.press("switch_daily_quest")
    assert(vim.json.decode(t.disk[path]).daily_quest)
    badge(c, "P待機", "P版の該当機能をOFF")
    stable()
    -- Exercise the fallback for an old XML frame with a missing checkbox.
    panel.toggle_115_1 = nil
    t.press("page_1")
    assert(plain(panel.plain_1) == "P待機" and panel.plain_1.tip:find("P版で有効"))
    t.press("switch_daily_quest")
    assert(plain(panel.plain_1) == "OFF")
    panel.toggle_115_1 = c
    t.press("page_1")
    t.press("switch_daily_quest")
    assert(panel.plain_1.visible == 0)
    stable()
    assert(vim.deep_equal(author, snapshot))
    cfg.daily_quest = 0
    t.tick()
    assert(up("state").running.daily_quest and plain(c) == "ON" and c.checked == 1)
    assert(not c.tip:find("P版", 1, true))
    stable()
    t.pause()
    cfg.daily_quest = 1
    t.tick()
    t.press("resume")
    assert(not up("state").running.daily_quest)
    cfg.daily_quest = 0
    core.map_id = 8
    t.tick()
    hold("daily_quest", "p_unknown")
    badge(c, "不明", "P版の状態不明")
    core.map_id, mini.active_id = 7, "old"
    hold("daily_quest", "p_unknown")
    mini.active_id = "915"
    e.MINI_ADDONS_RD_START()
    hold("daily_quest", "p_loading")
    e.MINI_ADDONS_RD_REGISTER()
    t.tick()
    assert(up("state").running.daily_quest)
    core.settings.mini_addons.use, author.MINI_ADDONS_P = 0, nil
    hold("daily_quest", nil)
    hold("quest_hide", "p_restart")
    core.settings.mini_addons.use, author.MINI_ADDONS_P, mini.settings = 1, mini, flags(1)
    for _, lang in ipairs({"Japanese", "English", "kr"}) do
        for _, size in ipairs({100, 115, 130}) do
            login(lang, size, true)
            e.MINI_ADDONS_RD_REGISTER()
            t.tick()
            local caption = ({Japanese="P待機", English="P wait", kr="P대기"})[lang]
            local part = ({Japanese="一部待機", English="Partial", kr="일부 대기"})[lang]
            local toggle = "toggle_" .. size .. "_"
            assert(plain(panel[toggle .. 1]) == caption and panel[toggle .. 1].checked == 1)
            assert(plain(panel.gauge_details.children.summary) == part and panel.gauge_details.tip:find("RP"))
            assert(panel.p_legend.visible == 1 and panel.p_legend.text:find(caption, 1, true))
            for i = 1, 6 do
                t.press("page_" .. i)
                check_fit(size)
                local detail = ({[1]="gauge", [2]="goddess", [4]="reward", [5]="coin"})[i]
                if detail then
                    local entry = panel[detail .. "_details"]
                    if i ~= 1 then
                        assert(plain(entry.children.summary) == caption and entry.tip ~= "", detail)
                    end
                    t.press(detail .. "_details")
                    assert(panel.p_legend.visible == 0)
                    check_fit(size)
                    if i == 1 then
                        local rp = panel[toggle .. 9]
                        assert(rp.args[1] == "relic_gauge" and rp.tip:find("RP") and rp.checked == 1)
                        assert(panel[toggle .. 7].args[1] == "self_percent")
                        assert(panel[toggle .. 8].args[1] == "other_percent")
                    elseif i == 2 then
                        e.MINI_ADDONS_RD_BET_EDIT()
                        check_fit(size)
                    else
                        assert(plain(panel[toggle .. 1]) == caption)
                    end
                    t.press("back")
                end
            end
        end
    end
    e.ui.GetClientInitialHeight = function() return 600 end
    t.press("page_4")
    t.layout(t.ui)
    assert(t.ui.height == math.floor(379 * 1.3 + 0.5) and t.ui.children.options.scroll == 0)
    e.ui.GetClientInitialHeight = function() return 420 end
    t.press("page_4")
    assert(t.ui.height <= 420 and t.ui.children.options.scroll == 1)
    t.press("reward_details")
    assert(t.ui.children.options.scroll == 0)
    t.press("back")
    e.ui.GetClientInitialHeight = function() return 1080 end
    login("Japanese", 115, true)
    e.MINI_ADDONS_RD_REGISTER()
    mini.settings.quest_hide = 0
    t.tick()
    t.press("page_2")
    badge(panel.toggle_115_3, "P制御", "P版が制御")
    mini.settings.goodbye_ragana = 0
    t.tick()
    badge(panel.toggle_115_7, "再起動", "再起動待ち")
    check_fit(115)
    assert(#keys == 49)
    print("PASS inline P captions, fixed rows, localized detail buttons, fallback controls and scrolling")
    print("PASS Nexus Addons P: 49 flags, load order, recovery, transfers, controls and localized layouts")
end
