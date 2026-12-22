-- Synthetic parties, gear and music only. Never submit an entry or a roll.
return function(t)
    local e, press, frame = t.env, t.press, t.frameset
    local path = t.root .. "879.json"
    local v06 = {paused = false, version = 2, zoom = 330, ui_scale = 115,
        party_buff = false, party_ids = "2,13", cast_993 = 0}
    local added = {automatch_layer = true, chat_recv = true, equip_info = true, vakarine = true,
        velnice = true, enchant_tooltip = true, skill_enchant = true, bgm = true}
    for k in pairs(t.allowed) do if not added[k] then v06[k] = false end end
    local function saved() return vim.json.decode(t.disk[path]) end
    local function advance(n) for i = 1, n or 1 do t.tick() end end
    local function notify(name, data) e[assert(t.events[name])](nil, name, data) end
    local alerts = {}
    e.ui.SysMsg = function(s) alerts[#alerts + 1] = s end
    e.ReqEnterSoloIndun, e.COMMON_SKILL_ENCHANT_DO, e.StopBgm = t.forbid, t.forbid, t.forbid
    t.set_members({})
    t.login("879", "Japanese")
    t.disk[path] = vim.json.encode(v06)
    local before = t.disk[path]
    t.init()
    t.panel()
    for i = 2, 5 do
        press("page_" .. i)
        for _, c in pairs(t.ui.children.options.children) do
            if c.visible == 1 and added[c.args[1]] then assert(c.checked == 0) end
        end
        t.layout(t.ui)
    end
    assert(t.disk[path] == before)
    local zone, game = "City", "None"
    local get, by_id = e.GetClass, e.GetClassByType
    e.GetClass = function(kind, key)
        if kind == "Map" then return {MapType = zone, Keyword = zone == "Instance" and "Other;IsRaidField" or "None"} end
        if kind == "Item" then return {Name = key} end
        if kind == "Skill" then return {Name = key, ClassID = key == "Blast" and 42 or 41} end
        return get(kind, key)
    end
    e.GetClassByType = function(kind, n)
        if kind == "Indun" then return {DungeonType = tonumber(n) == 201 and "Solo_dungeon" or "Raid"} end
        return by_id(kind, n)
    end
    e.session.mgame.GetCurrentMGameName = function() return game end
    e.ScpArgMsg = function(s) return s end
    e.GetIES = function(v) return v end

    -- Baseline, death and revival on the same channel. Map, channel, offline
    -- and pause transitions never produce a spurious death or revival.
    local hp, map, channel = 20, 1, 0
    local other = {GetAID = function() return "party" end, GetName = function() return "Ally" end,
        GetMapID = function() return map end, GetChannel = function() return channel end,
        GetInst = function() return {hp = hp, maxhp = 50} end, GetBuffCount = function() return 0 end}
    local me = {GetAID = function() return "879" end, GetInst = t.forbid}
    t.set_members({me, other})
    press("page_4")
    press("switch_chat_recv")
    hp = 0
    notify("PARTY_INST_UPDATE")
    notify("PARTY_INST_UPDATE")
    advance(2)
    assert(#alerts == 1 and alerts[1]:find("Ally") and alerts[1]:find("戦闘不能"))
    hp = 36
    notify("PARTY_UPDATE")
    assert(#alerts == 2 and alerts[2]:find("復活"))
    hp, channel = 0, 1
    advance()
    map, hp = 0, 50
    advance()
    map = 1
    advance()
    t.pause()
    hp = 0
    notify("PARTY_INST_UPDATE")
    press("resume")
    advance()
    assert(#alerts == 2)
    t.set_members({})
    assert(saved().party_ids == "2,13" and saved().cast_993 == 0 and saved().zoom == 330)

    -- Matching starts after the stock entry UI. A later writer owns its layer.
    local f = frame("indunenter")
    f.layer = 100
    f:SetUserValue("INDUN_TYPE", "735")
    f:SetUserValue("AUTOMATCH_MODE", "NO")
    local matches = 0
    local function standard(n, allow)
        assert(n == 735 and allow == 1)
        matches = matches + 1
        f:SetUserValue("AUTOMATCH_MODE", "YES")
    end
    local original = e.INDUNENTER_AUTOMATCH_TYPE
    if t.nexus then
        t.nexus.FUNCS = {INDUNENTER_AUTOMATCH_TYPE = standard}
        t.nexus.settings.quickslot_operate = {use = 1}
        e.Quickslot_operate_get_potion_type = function(n) assert(n == 735) end
        e.Quickslot_operate_SHOW_INDUNENTER_DIALOG()
        assert(t.nexus.quickslot_operate_indun_type == 735)
    end
    press("page_2")
    press("switch_automatch_layer")
    assert(f.layer == 100)
    local match = e.Indun_panel_INDUNENTER_AUTOMATCH_TYPE or standard
    match(735, 1)
    advance(2)
    assert(f.layer == 97 and matches == 1 and e.INDUNENTER_AUTOMATCH_TYPE == original)
    f:SetUserValue("AUTOMATCH_MODE", "NO")
    advance()
    assert(f.layer == 100)
    f:SetUserValue("AUTOMATCH_MODE", "YES")
    advance()
    press("switch_automatch_layer")
    assert(f.layer == 100)
    press("switch_automatch_layer")
    assert(f.layer == 97)
    f.layer = 106
    advance()
    press("switch_automatch_layer")
    assert(f.layer == 106 and matches == 1)

    -- Empty equipment slots have a zero GUID. A missing slot is unknown.
    local ark, seal, pieces = "0", "0", 4
    local list = {}
    function list:Count() return 2 end
    function list:GetEquipItemByIndex(i)
        return {equipSpot = i == 0 and "ARK" or "SEAL", GetIESID = function() return i == 0 and ark or seal end}
    end
    function list:GetGuidList()
        return {Count = function() return pieces + 1 end,
            Get = function(_, i) return tostring(math.max(1, i)) end}
    end
    function list:GetItemByGuid()
        return {GetObject = function() return {RandomOption_1 = "vakarine_bless", RandomOption_2 = "vakarine_bless"} end}
    end
    e.session.GetEquipItemList = function() return list end
    e.item.GetEquipSpotName = function(k) return k end
    press("page_5")
    press("switch_equip_info")
    advance(3)
    assert(#alerts == 3 and alerts[3]:find("アークとエンブレム"))
    f:ShowWindow(0)
    advance()
    f:ShowWindow(1)
    f:SetUserValue("INDUN_TYPE", "123")
    advance()
    seal = "6"
    f:SetUserValue("INDUN_TYPE", "738")
    advance(2)
    assert(#alerts == 4 and alerts[4]:find("アークが"))
    ark, seal = "7", "0"
    f:SetUserValue("INDUN_TYPE", "731")
    advance(2)
    assert(#alerts == 5 and alerts[5]:find("エンブレムが"))
    f:ShowWindow(0)
    press("switch_vakarine")
    zone = "Instance"
    advance(7)
    assert(#alerts == 5)
    pieces = 5
    notify("EQUIP_ITEM_LIST_GET")
    advance()
    notify("EQUIP_ITEM_LIST_GET")
    advance()
    assert(#alerts == 6 and alerts[6]:find("ヴァカリネ"))

    -- Use the real Velnice input and confirmation routing when available.
    local box = frame("indun_editmsgbox")
    local edit = box:add("edit")
    box:add("yesBtn")
    box:add("noBtn")
    box:add("text")
    box:add("text_desc")
    e.ui.OpenFrame = function(name) assert(name == box.name) box:ShowWindow(1) end
    e.ui.CloseFrame = function(name) assert(name == box.name) box:ShowWindow(0) end
    e.GetMyAccountObj = function() return {SOLO_DUNGEON_MINI_CLEAR_STAGE = 10} end
    local opened, accepted = 0, 0
    local stock_open = e.INDUN_EDITMSGBOX_FRAME_OPEN
    local confirm = "INDUNINFO_MOVE_TO_SOLO_DUNGEON_PRECHECK"
    local function open(n, title, desc, yes, no, low, high, default)
        opened = opened + 1
        if stock_open then stock_open(n, title, desc, yes, no, low, high, default)
        else edit:SetText(default) end
        return "open", nil, 27
    end
    local function accept(n, num)
        assert(n == 201 and num == "12")
        accepted = accepted + 1
        return true, nil, 54
    end
    e.INDUN_EDITMSGBOX_FRAME_OPEN, e[confirm] = open, accept
    press("page_4")
    press("switch_velnice")
    local function choose(id, cb, upper)
        local a, b, c = e.INDUN_EDITMSGBOX_FRAME_OPEN(id, "Floor", "", cb, "", 1, upper, 1)
        assert(a == "open" and b == nil and c == 27)
        return tonumber(edit.text)
    end
    assert(choose(201, confirm, 15) == 1)
    edit:SetText("12")
    if stock_open then
        e._INDUN_EDITMSGBOX_FRAME_OPEN_YES(box, nil, box.children.yesBtn.args[1])
    else
        local a, b, c = e[confirm](201, "12")
        assert(a == true and b == nil and c == 54)
    end
    assert(saved().velnice_floor == 12 and accepted == 1)
    assert(choose(201, confirm, 15) == 12)
    assert(choose(201, confirm, 7) == 1)
    assert(choose(201, "NotVelnice", 15) == 1)
    assert(choose(203, confirm, 15) == 1 and opened == 5)
    if t.nexus then
        e.Indun_panel_enter_velnice_solo(nil, nil, nil, 201)
        assert(opened == 6 and tonumber(edit.text) == 12)
    end
    local function wave(n) notify("SOLO_D_TIMER_TEXT_GAUGE_UPDATE", "title;part;" .. n .. ";8") end
    wave(2)
    assert(#alerts == 6)
    game = "SOLO_DUNGEON_MINI"
    local clock = frame("solo_d_timer"):add("remaintimeValue")
    function clock:GetTextByKey(k) return k == "min" and 2 or 7 end
    notify("SOLO_D_TIMER_START")
    wave(1)
    wave(2)
    wave(2)
    wave(12)
    assert(#alerts == 7 and alerts[7]:find("1 / 8") and alerts[7]:find("02:07"))
    t.pause()
    wave(3)
    assert(#alerts == 7 and e.INDUN_EDITMSGBOX_FRAME_OPEN == open and e[confirm] == accept)
    press("resume")
    local rd_open = e.INDUN_EDITMSGBOX_FRAME_OPEN
    local wrapper = function(...) return rd_open(...) end
    e.INDUN_EDITMSGBOX_FRAME_OPEN = wrapper
    advance(2)
    assert(e.INDUN_EDITMSGBOX_FRAME_OPEN == wrapper and choose(201, confirm, 15) == 1)
    press("switch_velnice")
    e.INDUN_EDITMSGBOX_FRAME_OPEN = rd_open
    press("switch_velnice")
    assert(choose(201, confirm, 15) == 12)
    press("switch_velnice")
    assert(e.INDUN_EDITMSGBOX_FRAME_OPEN == open and accepted == 1)

    -- Both skill slots use separate overlays. Never replace the standard icon.
    local work = frame("common_skill_enchant")
    frame("inventory")
    work:add("middle_Bg")
    work:add("slot"):SetUserValue("SET_ID", "gear")
    local obj = {CommonSkillStr = "candidate"}
    local gear = {GetObject = function() return obj end}
    e.session.GetInvItemList = function() return {} end
    e.session.GetInvItemByGuid = function(guid) assert(guid == "gear") return gear end
    e.ui.CheckHoldedUI = function() return false end
    e.IS_TEMP_LOCK = function() return false end
    e.shared_common_skill_enchant = {
        is_valid_item = function() return true end,
        get_enchanted_skill = function() return "Wind", 3 end,
        get_canidate_skill = function() return "Blast", 4 end,
        get_cost = function() return {Crystal = 1000} end
    }
    e.COMMON_SKILL_ENCHANT_CHECK_EQUIP_STATE = e.COMMON_SKILL_ENCHANT_CHECK_EQUIP_STATE or function()
        return obj.CommonSkillStr == "None" and 1 or 2
    end
    local calls = 0
    e.SET_SLOT_SKILL_BY_LEVEL = function(slot, n, level)
        calls = calls + 1
        assert((n == 41 and level == 3) or (n == 42 and level == 4))
        slot.skill = n
    end
    for i = 1, 2 do
        local group = work:add("enchant_slot_gb_" .. i)
        group:add("mat_slot" .. i).icon = {id = 77}
        group:add("mat_name" .. i, i == 1 and "[Lv.3] Wind" or "[Lv.4] Blast")
    end
    press("page_5")
    press("switch_enchant_tooltip")
    advance(3)
    local function part(k) return work:GetChildRecursivelyCast(k) end
    assert(calls == 2 and part("rd_skill_tip_1").skill == 41 and part("rd_skill_tip_2").skill == 42)
    part("mat_name1"):SetText("Old skill")
    advance()
    assert(part("rd_skill_tip_1").visible == 0 and part("mat_slot1").icon.id == 77)
    press("switch_enchant_tooltip")
    assert(part("rd_skill_tip_2").visible == 0)

    local bottom = work:add("bottom_Bg")
    bottom:add("scroll")
    local row = bottom:add("ENCHANT_MAT_1")
    function bottom:GetChildByIndex(i) assert(i == 1) return row end
    local slot = row:add("mat_slot")
    local plus = slot:add("plus")
    slot.icon = {SetColorTone = function() end}
    slot:SetEventScript(1, "COMMON_SKILL_ENCHANT_ADD_MAT")
    local name = row:add("mat_name")
    function name:GetTextByKey(key) return key == "value" and "Crystal" or "1,000" end
    local have = row:add("cnt_in_my_bag", "1,000")
    work:add("do_enchant")
    local available, fills, scans = 999, 0, 0
    e.IS_STRING_COIN = function() return false end
    e.GET_INV_ITEM_COUNT_BY_PROPERTY = function() scans = scans + 1 return available end
    e.GET_NOT_COMMAED_NUMBER = function(x) return (x:gsub(",", "")) end
    local add = e.COMMON_SKILL_ENCHANT_ADD_MAT
    e.COMMON_SKILL_ENCHANT_ADD_MAT = function(parent)
        fills = fills + 1
        assert(parent == work)
        if add then return add(parent) end
        plus:ShowWindow(0)
        parent:SetUserValue("IS_READY", "TRUE")
    end
    press("switch_skill_enchant")
    advance()
    obj.CommonSkillStr = "None"
    advance(12)
    assert(scans == 1 and fills == 0)
    gear.isLockState, available = true, 1001
    notify("INV_ITEM_CHANGE_COUNT")
    advance()
    gear.isLockState, have.text = false, "900"
    advance()
    have.text = "1,000"
    work:ShowWindow(0)
    advance()
    assert(fills == 0)
    work:ShowWindow(1)
    advance(3)
    assert(scans == 2 and fills == 1 and plus.visible == 0 and work:GetUserValue("IS_READY") == "TRUE", t.errors[2] or fills)
    press("switch_skill_enchant")
    work:SetUserValue("IS_READY", "FALSE")
    advance()
    assert(fills == 1)

    -- A matching row and title may resume once on the next town visit.
    local music = frame("bgmplayer")
    local btn = music:add("playStart_btn")
    local selected = music:add("MUSICINFO_7")
    local track = selected:add("musictitle_text", "7. 重なる空 [A]")
    music:add("bgm_music_title", "重なる空 [A]")
    function selected:GetParent() return music end
    music.props = {PLAY_START_BTN_IMAGE_NAME = "play", PLAY_HALT_BTN_IMAGE_NAME = "stop",
        CTRLSET_NAME_SELECTED = "MUSICINFO_7", MODE_ALL_LIST = 1, MODE_FAVO_LIST = 0, PLAY_RANDOM = 0}
    btn.image = "stop"
    local plays, paused = 0, 0
    local function noop() end
    e.IsBgmPause = function() return paused end
    e.IsBgmPlayerReductionFrameVisible = function() return 0 end
    e.IsNotPlayArea = function() return false end
    e.BGMPLAYER_PRE_CHECK_CTRL = function() assert(music.visible == 0) end
    e.BGMPLAYER_SET_MUSIC_TITLE, e.BGMPLAYER_REDUCTION_SET_TITLE = noop, noop
    e.BGMPLAYER_PLAYTIME_GAUGE, e.BGMPLAYER_REDUCTION_SET_PLAYBTN = noop, noop
    e.GetPlayBgmTotalTime, e.GetBgmPauseTime = function() return 99999 end, function() return 0 end
    e.GET_BGMPLAYER_MODE = function() return 1 end
    e.SetBgmCurIndex = function(index) assert(index == 7) end
    e.StringSplit = function(s) return {s:sub(1, 1), s:sub(4)} end
    e.PlayBgm = function(_, id)
        assert(zone == "City" and id == "MUSICINFO_7")
        plays = plays + 1
    end
    e.BGMPLAYER_PLAY = e.BGMPLAYER_PLAY or function(f, b)
        e.PlayBgm(nil, f.props.CTRLSET_NAME_SELECTED)
        b.image = "stop"
    end
    zone = "City"
    press("page_3")
    press("switch_bgm")
    assert(plays == 0 and saved().bgm_row == "MUSICINFO_7")
    music:ShowWindow(0)
    btn.image = "play"
    local function visit(area)
        zone = area
        notify("GAME_START")
        advance(9)
    end
    visit("Field")
    assert(plays == 0)
    track.text = "7. A different song"
    visit("City")
    assert(plays == 0)
    track.text = "7. 重なる空 [A]"
    visit("City")
    assert(plays == 1 and btn.image == "stop" and music.visible == 0)
    paused, btn.image = 1, "play"
    advance()
    assert(not saved().bgm_row)
    paused = 0
    visit("City")
    assert(plays == 1)
    assert(#t.errors == 1, t.errors[2])
    print("PASS party events, matching, gear alerts, Velnice, skill helpers and town BGM")
end
