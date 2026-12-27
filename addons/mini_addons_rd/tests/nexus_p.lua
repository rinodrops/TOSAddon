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
    t.check_switch("daily_quest", "ON", "P版で有効なため待機中")
    assert(panel.hold_1.visible == 1 and panel.pause_l_1.visible == 1 and panel.pause_r_1.visible == 1)
    t.press("switch_daily_quest")
    assert(not vim.json.decode(t.disk[path]).daily_quest and panel.hold_1.visible == 0)
    t.press("switch_daily_quest")
    assert(vim.json.decode(t.disk[path]).daily_quest and panel.hold_1.visible == 1)
    assert(vim.deep_equal(author, snapshot))
    cfg.daily_quest = 0
    t.tick()
    assert(up("state").running.daily_quest and panel.hold_1.visible == 0)
    t.pause()
    cfg.daily_quest = 1
    t.tick()
    t.press("resume")
    assert(not up("state").running.daily_quest)
    cfg.daily_quest = 0
    core.map_id = 8
    t.tick()
    hold("daily_quest", "p_unknown")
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
            assert(panel.hold_1.visible == 1)
            for i = 1, 6 do
                t.press("page_" .. i)
                t.layout(t.ui)
                local detail = ({[1]="gauge", [2]="goddess", [4]="reward", [5]="coin"})[i]
                if detail then
                    t.press(detail .. "_details")
                    t.layout(t.ui)
                    t.press("back")
                end
            end
        end
    end
    e.ui.GetClientInitialHeight = function() return 600 end
    t.press("page_4")
    t.layout(t.ui)
    assert(t.ui.height <= 600 and t.ui.children.options.scroll == 1)
    t.press("reward_details")
    assert(t.ui.children.options.scroll == 0)
    t.press("back")
    assert(#keys == 49)
    print("PASS Nexus Addons P: 49 flags, load order, recovery, transfers, controls and localized layouts")
end
