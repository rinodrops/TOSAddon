-- Every outbound action is a spy, including the stock and No Check paths.
return function(t)
    local e, ui, press, tick = t.env, t.env.ui, t.press, t.tick
    local s, g = e.session, t.nexus
    local path = t.root .. "890.json"
    local options = t.ui.children.options.children
    local function check_size(value)
        assert(options.channel_hint.visible == 1 and options.channel_hint:GetTextWidth() <= options.channel_hint.width)
        for _, pct in ipairs({100, 115, 130}) do
            local key = "channel_scale_" .. pct
            local c, fill = options[key], options[key .. "_fill"]
            assert(c.visible == 1 and c.enabled == 1 and c:GetTextWidth() <= c.width and c.args[1] == key)
            assert(fill.visible == 1 and (fill.tone == "FFC6D6DF") == (value == pct))
            assert(c.x + 1 == fill.x and c.x + c.width == fill.x + fill.width and c.y + 1 == fill.y)
        end
        t.layout(t.ui)
    end
    local now = 1000
    e.os.time = function() return now end
    ui.Chat, e.RUN_GAMEEXIT_TIMER = t.forbid, t.forbid
    local keys = {"channel_info", "group_chat", "chat_system", "event_shout", "baubas_call"}
    local old = {version = 2, paused = false, zoom = 336, party_ids = "17,68", ui_scale = 115, x = 203, y = 81}
    for key in pairs(t.allowed) do old[key] = false end
    for _, key in ipairs(keys) do old[key] = nil end
    -- A v0.10.0 account has no channel size. Preserve the effective size
    -- even if the player's first action is to change the main panel.
    t.login("890", "Japanese")
    for _, size in ipairs({100, 115, 130}) do
        old.ui_scale = size
        old.channel_scale = nil
        t.disk[path] = vim.json.encode(old)
        t.init()
        t.panel()
        press("page_2")
        check_size(size)
        press("gear")
        press(size == 100 and "scale_130" or "scale_100")
        press("back")
        check_size(size)
        assert(vim.json.decode(t.disk[path]).channel_scale == size)
    end
    old.ui_scale, old.channel_scale = 115, "130"
    t.disk[path] = vim.json.encode(old)
    t.init()
    t.panel()
    press("page_2")
    check_size(115)
    press("channel_scale_100")
    check_size(100)
    assert(not t.frames.mini_addons_rd_channels and not vim.json.decode(t.disk[path]).channel_info)
    local before = t.disk[path]
    e.MINI_ADDONS_RD_ACTION(nil, nil, "channel_scale_50")
    press("page_1")
    e.MINI_ADDONS_RD_ACTION(nil, nil, "channel_scale_130")
    assert(t.disk[path] == before)
    old.channel_scale = nil
    t.disk[path] = vim.json.encode(old)
    t.init()
    t.panel()
    for i, key in ipairs(keys) do
        press(i == 1 and "page_2" or "page_6")
        t.check_switch(key, "OFF")
    end
    assert(not t.frames.mini_addons_rd_channels)
    -- The title and edit control have the same original sizes as in helpers.lua.
    local chat = t.frames.chat
    local title = chat.children.edit_to_bg.children.title_to
    local edit = chat.children.mainchat
    chat:ShowWindow(1)
    edit.text = "draft {a SLP 45} and {a ITEM 32}"
    local draft = edit.text
    local a, b, c = "90071992547409931", "90071992547409932", "90071992547409933"
    local rooms = {[a] = "Party", [b] = "Party", [c] = "Other", ["50"] = "Direct"}
    local group = t.frameset("chat_grouplist"):add("chatlist_group")
    for k in pairs(rooms) do group:add("btn_" .. k) end
    group:add("scrollbar")
    local selected, mode, menu, calls = a, e.CT_GROUP, nil, 0
    ui.GetChatType = function() return mode end
    ui.GetGroupChatTargetID = function() return selected end
    ui.SetGroupChatTargetID = function(id) calls = calls + 1 selected = id end
    s.chat.GetByStringID = function(id)
        return rooms[id] and {GetRoomType = function() return id == "50" and 0 or 3 end}
    end
    s.chat.GetRoomConfigTitle = function(id) return rooms[id] end
    ui.AddContextMenuItem = function(m, label, script) m[label] = script end
    ui.OpenContextMenu = function(m) menu = m end
    if not e.TEST_HELPERS then
        local before = e.CHAT_SET_TO_TITLENAME
        e.CHAT_SET_TO_TITLENAME = function(kind, key)
            before(kind, rooms[key] or key)
            return nil, "result", nil
        end
    end
    local stock_title = e.CHAT_SET_TO_TITLENAME
    e.CHAT_SET_TO_TITLENAME(mode, a)
    press("switch_group_chat")
    local function select_cmd(label)
        menu = nil
        e[assert(title.events[1])]()
        assert(menu and not menu.Direct)
        local seq, index = assert(menu[label], label):match("^MINI_ADDONS_RD_GROUP_SELECT%((%d+),(%d+)%)$")
        assert(seq and index)
        return function() e.MINI_ADDONS_RD_GROUP_SELECT(tonumber(seq), tonumber(index)) end
    end
    local command = select_cmd("Party  [" .. b .. "]")
    command()
    command()
    assert(calls == 1 and selected == b and title.text == "Party" and edit.text == draft)
    command = select_cmd("Other")
    rooms[c] = "Renamed"
    command()
    assert(calls == 1)
    command = select_cmd("Renamed")
    rooms[c] = nil
    command()
    assert(calls == 1)
    rooms[c] = "Third"
    command = select_cmd("Third")
    select_cmd("Third")
    command()
    assert(calls == 1)
    press("switch_chat_new_btn")
    select_cmd("Third")()
    assert(calls == 2 and selected == c and title.text == "Third" and edit.text == draft)
    assert(edit.x + edit.width <= chat.children.rd_chat_map.x - 4 and edit.y == 3 and chat.height == 36)
    command = select_cmd("Party  [" .. a .. "]")
    for _, kind in ipairs({e.CT_WHISPER, e.CT_GUILD, 77}) do
        mode = kind
        local _, result = e.CHAT_SET_TO_TITLENAME(mode, "Direct")
        if not e.TEST_HELPERS then assert(result == "result") end
        assert(title.events[1] ~= "MINI_ADDONS_RD_GROUP_MENU")
        command()
        assert(selected == c and calls == 2 and edit.text == draft)
    end
    mode = e.CT_GROUP
    e.CHAT_SET_TO_TITLENAME(mode, c)
    press("switch_chat_new_btn")
    assert(not chat.children.rd_chat_map and title.events[1] == "MINI_ADDONS_RD_GROUP_MENU")
    title.events[1] = "OTHER"
    tick()
    press("switch_group_chat")
    assert(e.CHAT_SET_TO_TITLENAME == stock_title and title.events[1] == "OTHER")
    title.events[1] = ""
    print("PASS group IDs, stale menus, native targets, draft and links")

    local map, current, traffic, stale = 12, 7, 0, false
    local counts = {12, 35, 60, 4, 19, 18, -1, 9}
    local ids = {0, 1, 2, 3, 4, 8, 6, 7}
    local instances = {pcCount = 100}
    function instances:NeedToCheckUpdate() return stale end
    function instances:GetZoneInstCount() return #counts end
    function instances:GetZoneInstByIndex(i)
        assert(i >= 0 and i < #counts)
        return {mapID = map, channel = ids[i+1], maxCount = 100, pcCount = counts[i+1]}
    end
    local buff, colony, personal, missing = nil, false, false, false
    e.GetClass = function(kind, name)
        if kind == "Housing_Place" and personal then return {Type = "Personal"} end
        if kind == "Map" and name == "ep14_2_d_castle_3" then return {Name = "Castle"} end
    end
    e.IsBuffApplied = function(_, key) return key == buff and "YES" or "NO" end
    s.GetMapID = function() return map end
    s.serverState = {GetMap = function() if not missing then return instances end end}
    s.loginInfo.GetChannel = function() return current end
    s.colonywar = {GetIsColonyWarMap = function() return colony end}
    e.app = {RequestChannelTraffics = function() traffic = traffic + 1 end}
    local moves, prompts, skips = {}, 0, 0
    ui.MsgBox = function(_, scp)
        assert(scp:find('"Channel", 8', 1, true))
        prompts = prompts + 1
    end
    if not e.TEST_HELPERS then
        e.IS_ARCHEOLOGY_DUNGEON_BUFF_APPLIED = function() return buff == "Archeology_Portal_Buff" and 1 or 0 end
        e.IS_BOUNTY_BATTLE_BUFF_APPLIED = function() return buff == "BountyHunt_Battle_BUFF" and 1 or 0 end
        e.IS_JUMP_MAP_BUFF_APPLIED = function() return buff == "EVENT_2105_CAMPING_JUMP" and 1 or 0 end
        e.GET_CHANNEL_STRING = function(z)
            return (z.pcCount >= 60 and "{#FF0000}" or z.pcCount >= 20 and "{#FFCC33}" or "{#FFFFFF}") ..
                z.pcCount .. "/" .. z.maxCount, "gauge"
        end
        e.SELECT_ZONE_MOVE_CHANNEL = function(_, id) assert(id == 8) prompts = prompts + 1 end
    end
    local native = e.SELECT_ZONE_MOVE_CHANNEL
    if g then
        g.settings.no_check = {use = 1}
        g.FUNCS = {SELECT_ZONE_MOVE_CHANNEL = native}
        g.get_event_args = function(args) return unpack(args) end
        e.RUN_GAMEEXIT_TIMER = function(kind, id)
            assert(kind == "Channel" and id == 8)
            skips = skips + 1
        end
    end
    e.SELECT_ZONE_MOVE_CHANNEL = function(index, id)
        moves[#moves+1] = {index, id}
        if g then return e.No_check_SELECT_ZONE_MOVE_CHANNEL(nil, {index, id}) end
        return native(index, id)
    end
    press("page_2")
    missing = true
    press("switch_channel_info")
    for _ = 1, 8 do tick() end
    assert(traffic == 1)
    missing = false
    local event = e[t.events.ZONE_TRAFFICS]
    event()
    local f = assert(t.frames.mini_addons_rd_channels)
    assert(f:GetLayerLevel() == t.ui:GetLayerLevel() and f:GetLayerLevel() == 92)
    local function button(i) return assert(f.children["ch_" .. i]) end
    local function click(i, arg)
        local b = button(i)
        e[b.events[1]](f, b, arg or b.args[1])
    end
    assert(f.visible == 1 and f.width == 253 and f.height == 130)
    assert(button(4).y == button(0).y and button(5).y > button(4).y and button(5).x == button(0).x)
    assert(f.children.current.text:find("CH 8") and button(7).skin == "test_pvp_btn")
    assert(button(0).text:find("#FFFFFF") and button(1).text:find("#FFCC33") and button(2).text:find("#FF0000"))
    assert(button(6).enabled == 0 and button(7).enabled == 0 and button(5).text:find("CH 9"))
    click(7)
    click(6)
    for _, name in ipairs({"Archeology_Portal_Buff", "BountyHunt_Battle_BUFF", "EVENT_2105_CAMPING_JUMP"}) do
        buff = name
        click(5)
    end
    buff, colony = nil, true
    click(5)
    colony, personal = false, true
    click(5)
    personal, map = false, 45
    click(5)
    map, current = 12, 0
    click(5)
    current, ids[6] = 7, 5
    click(5)
    ids[6], counts[6] = 8, -1
    click(5)
    counts[6], stale = 20, true
    click(5)
    now = now + 10
    event()
    tick()
    assert(#moves == 0 and traffic == 2 and button(5).enabled == 0)
    stale = false
    event()
    assert(button(5).enabled == 1 and button(5).tip:find("20/100"))
    click(5)
    assert(#moves == 1 and moves[1][1] == 5 and moves[1][2] == 8)
    if g then
        assert(skips == 1 and prompts == 0)
        g.settings.no_check.use = 0
        click(5)
        assert(#moves == 2 and skips == 1)
    end
    assert(prompts == 1)
    f:SetPos(803, 256)
    e[f.events[1]](f)
    local saved = vim.json.decode(t.disk[path])
    assert(saved.channel_x == 803 and saved.channel_y == 256 and saved.party_ids == "17,68" and saved.x == 203)
    for i = 1, 11 do ids[i] = i - 1 end
    local function populate(n)
        counts, current = {}, n - 1
        for i = 1, n do counts[i] = 10 + i end
        event()
    end
    for _, n in ipairs({11, 10, 8, 6, 5, 1, 10}) do
        populate(n)
        assert(f.width == 253 and f.height == (n <= 5 and 82 or n <= 10 and 130 or 178))
        for i = 0, 10 do assert(button(i).visible == (i < n and 1 or 0)) end
        assert(f.children.gold_left.x == button(n - 1).x and f.children.gold_top.y == button(n - 1).y)
        t.layout(f)
    end
    assert(button(9).text:find("CH 10") and f.children.current.text:find("CH 10"))
    local changes = {}
    local function watch(control, method)
        local original = control[method]
        control[method] = function(self, ...)
            changes[#changes+1] = self.name .. "." .. method
            return original(self, ...)
        end
    end
    watch(f, "Resize")
    watch(f, "SetPos")
    for i = 0, 9 do
        for _, method in ipairs({"SetText", "SetOffset", "Resize", "SetSkinName", "ShowWindow", "SetEnable"}) do
            watch(button(i), method)
        end
    end
    counts[10] = 85
    event()
    tick()
    assert(#changes == 1 and changes[1] == "ch_9.SetText" and button(9).text:find("#FF0000}85"))
    changes = {}
    stale = true
    event()
    stale = false
    event()
    assert(#changes == 18)
    for _, method in ipairs(changes) do assert(method:find("SetEnable$")) end
    local dims = {[100] = {220, 113}, [115] = {253, 130}, [130] = {286, 147}}
    for _, locale in ipairs({"Japanese", "English", "kr"}) do
        t.login("890", locale)
        t.init()
        t.panel()
        press("page_2")
        for _, main in ipairs({100, 115, 130}) do
            changes = {}
            press("gear")
            press("scale_" .. main)
            press("back")
            tick()
            assert(#changes == 0, "The main size must not redraw the channel window")
            local w, h = t.ui.width, t.ui.height
            for _, size in ipairs({100, 115, 130}) do
                local function px(v) return math.floor((v * size + 50) / 100) end
                press("channel_scale_" .. size)
                check_size(size)
                assert(w == t.ui.width and h == t.ui.height)
                assert(f.x == 803 and f.y == 256 and f.width == dims[size][1] and f.height == dims[size][2])
                for i = 0, 9 do
                    local b = button(i)
                    assert(b.x == px(6 + i%5 * 42) and b.y == px(25 + math.floor(i/5) * 42))
                    assert(b.width == px(40) and b.height == b.width and b.x + b.width <= f.width)
                    assert(b.text:find("{s" .. px(12) .. "}") and b.text:find("{s" .. px(16) .. "}"))
                end
                for _, key in ipairs({"current", "heading"}) do
                    local c = f.children[key]
                    assert(c:GetTextWidth() <= c.width, c.text)
                end
                assert(f.children.gold_left.x == button(9).x and f.children.gold_top.y == button(9).y)
                assert(f.children.gold_right.x + 2 == button(9).x + button(9).width)
                local prefs = vim.json.decode(t.disk[path])
                assert(prefs.channel_scale == size and prefs.ui_scale == main)
                t.layout(f)
            end
        end
    end
    press("channel_scale_100")
    f:SetPos(1700, 967)
    e[f.events[1]](f)
    press("channel_scale_130")
    assert(f.x + f.width == 1920 and f.y + f.height == 1080)
    e[f.events[1]](f)
    press("channel_scale_100")
    assert(f.x == 1700 and f.y == 967)
    t.pause()
    assert(f.visible == 0)
    press("resume")
    assert(f.visible == 1 and f.width == 220)
    t.login("890", "Japanese")
    t.init()
    t.panel()
    press("page_2")
    check_size(100)
    assert(f.width == 220 and f.x == 1700 and f.y == 967 and t.ui.width == 413)
    press("gear")
    for _, lang in ipairs({{"en","Channels"}, {"ko","채널"}, {"auto","チャンネル"}}) do
        press("lang_" .. lang[1])
        tick()
        assert(f.children.heading.text:find(lang[2], 1, true))
        assert(f.width == 220 and f.x == 1700 and f.y == 967)
    end
    press("reset")
    press("second")
    assert(f.x ~= 1700 and f.y ~= 967 and not vim.json.decode(t.disk[path]).channel_x)
    assert(f.width == 220 and vim.json.decode(t.disk[path]).channel_scale == 100)
    local full = counts
    counts, current = {45, 34}, 0
    event()
    assert(button(1).visible == 1 and button(2).visible == 0 and f.children.gold_left.x == button(0).x)
    counts, current = full, 7
    event()
    assert(button(7).visible == 1)
    print("PASS 5-column channel layout, independent scales, stable traffic updates, restrictions and selection")
end
