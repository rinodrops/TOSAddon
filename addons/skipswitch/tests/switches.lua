-- No game input or inventory operations leave this simulated session.
local hud = ...
local hook = "BEFORE_APPLIED_NON_EQUIP_ITEM_OPEN"
local book = "SCR_SUMMON_MONSTER_FROM_CARDBOOK"
local legend = "SCR_QUEST_CLEAR_LEGEND_CARD_LIFT"
local next_msg = "DIALOG_CHANGE_NEXT"
local json
local function noop() end
local function load_ui(code, env)
    setfenv(assert(loadstring(code)), env)()
end

-- Each simulated installation lives in Neovim's temporary directory.
local function installation()
    local dir = vim.fn.tempname()
    local disk = {path = dir .. "/settings.json", writes = 0, warnings = 0, created = 0}
    function disk.open(path, mode)
        assert(path == "../addons/skipswitch/settings.json")
        if mode == "w" and disk.readonly then return nil, "Access denied", 13 end
        local file, message, code = io.open(disk.path, mode)
        if file and mode == "w" then disk.writes = disk.writes + 1 end
        return file, message, code
    end
    function disk.mkdir(command)
        assert(command == [[if not exist "..\addons\skipswitch" mkdir "..\addons\skipswitch"]])
        disk.created = disk.created + 1
        vim.fn.mkdir(dir)
    end
    return disk
end

local function session_mock(source, client, order, no_check, storage)
    local s = {time = 0, target = 10, map = "town", hp = 1, cooldown = 0,
        prompts = 0, requests = 0, used = 0, advanced = 0, revealed = 0, calls = 0,
        fast = 0, opened = 0, prepared = 0}
    local env = {ipairs = ipairs, pcall = pcall, type = type, tostring = tostring, string = string, print = noop}
    local disk = storage or installation()
    env.io, env.os, env.math = {open = disk.open}, {execute = disk.mkdir}, math
    env.require = function(name)
        assert(name == "json_imc")
        return json
    end
    env.CHAT_SYSTEM = function() disk.warnings = disk.warnings + 1 end
    env._G = env
    s.env = env
    local function window()
        local f = {visible = 0, values = {}, children = {}, events = {}}
        function f:SetPos(x,y) self.x, self.y = x,y end
        function f:GetWidth() return self.width end
        function f:GetHeight() return self.height end
        function f:SetText(label) self.label = label end
        function f:SetCheck(v) self.checked = v end
        function f:EnableHitTest(v) self.hit = v end
        function f:SetLayerLevel(v) self.layer = v end
        function f:SetColorTone(v) self.tone = v end
        function f:SetEventScript(k, v) self.events[k] = v end
        function f:SetEventScriptArgNumber(k, v) self.arg = v end
        function f:CreateOrGetControl(kind, key)
            self.children[key] = self.children[key] or window()
            return self.children[key]
        end
        f.SetOffset, f.SetMargin, f.SetGravity, f.SetTextTooltip = f.SetPos, noop, noop, noop
        f.SetSkinName, f.SetTitleBarSkin, f.EnableMove, f.EnableHittestFrame = noop, noop, noop, noop
        f.EnableDrawFrame, f.EnableScrollBar, f.SetImage, f.SetEnableStretch = noop, noop, noop, noop
        function f:IsVisible() return self.visible end
        function f:ShowWindow(v) self.visible = v end
        function f:Resize(w, h) self.width, self.height = w, h end
        function f:SetUserValue(k, v) self.values[k] = v end
        function f:GetUserValue(k) return self.values[k] or "None" end
        function f:GetUserIValue(k) return self.values[k] or 0 end
        function f:GetChild(k) return self.children[k] end
        f.Invalidate = noop
        return f
    end
    local panel, dialog, messages = window(), window(), {}
    panel.layer = hud
    function panel:SetEventScript(event, script)
        assert(event == "mouse_up")
        self.mouse_up = script
    end
    function panel:GetWidth() return self.width end
    function panel:GetHeight() return self.height end
    function panel:GetX() return self.x end
    function panel:GetY() return self.y end
    function panel:SetPos(x, y) self.x, self.y = x, y end
    panel:SetPos(16, 527)
    function s.drag(x, y)
        panel:SetPos(x, y)
        env[panel.mouse_up](panel)
    end
    local frames = {dialog = dialog, dialogselect = window(), directormode = window(), inventory = window()}
    local text = {flow = 0, more = 0, ClearText = noop, SetFlowSpeed = noop}
    function text:IsFlowed() return self.flow end
    function text:IsNextPage() return self.more end
    function text:SetNextPage(v) self.more = v end
    function text:PassAllText() s.fast = s.fast + 1 end
    dialog.children.textlist = text
    s.dialog, s.frames, s.text, s.panel = dialog, frames, text, panel
    for _, button in ipairs({"NPC", "BOOK", "SS", "grip", "settings", "NPCLabel", "BOOKLabel"}) do
        panel.children[button] = window()
    end
    for _, key in ipairs({"NPC", "BOOK"}) do
        for _, pct in ipairs({100, 115, 130}) do panel.children[key .. pct] = window() end
    end
    frames.skipswitch = panel
    env.AUTO_CAST = noop
    env.option = {GetCurrentCountry = function() return disk.country end}
    local timer = {}
    function timer:SetUpdateScript(name) self.tick = name end
    function timer:Start(seconds) assert(seconds > 0) end
    panel.children.addontimer = timer
    env.GET_CHILD = function(f, name) return f:GetChild(name) end
    env.imcTime = {GetAppTime = function() return s.time end}
    env.ui = {
        LBUTTONUP = "mouse_up", RBUTTONUP = "right",
        CreateNewFrame = function(_, key) frames[key] = window(); return frames[key] end,
        GetClientInitialWidth = function() return disk.width or 1920 end,
        GetClientInitialHeight = function() return disk.height or 1080 end,
        GetFrame = function(name) return frames[name] end, ShowChatFrames = noop, SysMsg = noop,
        GetFirstMsgBox = function() return s.modal end,
        OpenFrame = function(name)
            assert(name == "dialogselect")
            s.opened = s.opened + 1
            frames.dialogselect:ShowWindow(1)
        end,
        MsgBox_NonNested = function() s.prompts = s.prompts + 1 end,
    }
    env.session = {
        GetMapName = function() return s.map end, GetTargetHandle = function() return s.target end,
        GetInvItemByGuid = function(id) assert(id == "book-guid") return s.current end,
        GetMyHandle = function() return 1 end,
        SetSelectDlgList = function() s.prepared = s.prepared + 1 end,
    }
    env.control = {DialogOk = function()
        s.advanced = s.advanced + 1
        if s.on_advance then s.on_advance() end
    end}
    env.DIALOG_TEXTVIEW = function(_, _, key) env.g_lastClassName = key end
    env.DIALOG_TEXT_VOICE = noop
    env.tolua = {cast = noop}
    local function identity(value) return value end
    env.ClMsg, env.ScpArgMsg, env.GetIES = identity, identity, identity
    env.imcSound = {PlaySoundEvent = noop}
    env.info = {GetStat = function() return {HP = s.hp} end}
    env.item = {
        GetCoolDown = function() return s.cooldown end,
        UseByGUID = function(id) assert(id == "book-guid") s.used = s.used + 1 end,
    }
    if client then
        load_ui(client, env)
    else
        env.DIALOG_ON_MSG = function(f, msg, key)
            f:ShowWindow(msg == "DIALOG_CLOSE" and 0 or 1)
            f:SetUserValue("DialogType", msg == "DIALOG_CHANGE_SELECT" and 2 or 1)
            env.g_lastClassName = key
        end
        env.DIALOG_ON_SKIP = function()
            if text.flow == 0 then env.control.DialogOk() else text.more = 1 - text.more end
        end
        env.DIALOG_ON_DIRECT_SELECT_DLG_LIST = function(f)
            assert(f:GetUserIValue("DialogType") == 2)
            env.session.SetSelectDlgList()
            env.ui.OpenFrame("dialogselect")
        end
        env[hook] = function(inv)
            if inv and (inv.Script == book or inv.Script == legend) then env.ui.MsgBox_NonNested() end
        end
        env.REQUEST_SUMMON_BOSS_TX = function(id)
            local inv = env.session.GetInvItemByGuid(id)
            if inv and not inv.isLockState and s.hp > 0 and s.cooldown == 0 then env.item.UseByGUID(id) end
        end
    end
    local skip, request, original = env.DIALOG_ON_SKIP, env.REQUEST_SUMMON_BOSS_TX, env[hook]
    env.DIALOG_ON_SKIP = function(...)
        if text.flow == 1 then s.revealed = s.revealed + 1 end
        return skip(...)
    end
    env.REQUEST_SUMMON_BOSS_TX = function(id)
        assert(id == "book-guid")
        s.requests = s.requests + 1
        if s.on_request then s.on_request() end
        request(id)
    end
    env[hook] = function(...)
        s.calls = s.calls + 1
        original(...)
        return "original"
    end
    local function install_no_check()
        local previous = env[hook]
        env[hook] = function(inv)
            if no_check and inv and inv.Script == book then
                return env.REQUEST_SUMMON_BOSS_TX(inv:GetIESID())
            end
            return previous(inv)
        end
    end
    local addon = {RegisterMsg = function(_, name, fn) messages[name] = fn end}
    function s.emit(msg, key)
        if msg == next_msg or msg == "DIALOG_CHANGE_OK" or msg == "DIALOG_CHANGE_SELECT" or msg == "DIALOG_CLOSE" then
            env.DIALOG_ON_MSG(dialog, msg, key, 0)
        end
        env[assert(messages[msg], msg)](panel, msg, key, 0)
        assert(panel.layer == hud)
    end
    function s.tick(seconds)
        s.time = s.time + (seconds or 0.3)
        assert(env[timer.tick](panel) == 1)
    end
    function s.toggle(which)
        env["SKIPSWITCH_TOGGLE_" .. which](panel)
    end
    function s.state(which)
        local scale = ({[64]=100, [74]=115, [83]=130, [320]=100, [368]=115, [416]=130})[panel.width]
        local mark = panel.children[which .. scale]
        assert(mark.hit == 0 and mark.visible == panel.children[which].visible)
        return mark.label:match("(%u+)$")
    end
    function s.open(script, locked)
        local obj = {Script = script, Name = "Test", isLockState = locked, type = 123}
        function obj:GetObject() return self end
        function obj:GetIESID() return "book-guid" end
        s.current = obj
        return env[hook](obj)
    end
    load_ui(source, env)
    if order == "before" then install_no_check() end
    local ready = env[hook]
    if order == "late" then env[hook] = nil end
    env.SKIPSWITCH_ON_INIT(addon, panel)
    if order == "late" then env[hook] = ready end
    if order == "after" then install_no_check() end
    s.emit("GAME_START")
    s.emit("GAME_START_3SEC")
    if storage then return s end
    assert(panel.visible == 1 and s.state("NPC") == "OFF" and s.state("BOOK") == "OFF")
    assert(panel.width == 74 and panel.height == 30 and panel.children.NPC.visible == 0)
    s.toggle("PANEL")
    assert(panel.width == 368 and panel.height == 30 and panel.children.BOOK.visible == 1)
    return s
end

local function check_settings(source, client)
    for mask = 0, 3 do
        local disk = installation()
        local s = session_mock(source, client, nil, nil, disk)
        assert(s.panel.width == 74 and s.state("NPC") == "OFF" and s.state("BOOK") == "OFF")
        assert(disk.writes == 0)
        s.toggle("PANEL")
        if mask >= 2 then s.toggle("NPC") end
        if mask % 2 == 1 then s.toggle("BOOK") end
        s.drag(1710, 900)
        if mask % 2 == 0 then s.toggle("PANEL") end
        s.emit(next_msg, "pending")
        local writes = disk.writes
        assert(disk.created == 1 and disk.warnings == 0)
        local restored = session_mock(source, client, nil, nil, disk)
        restored.tick()
        assert(restored.advanced == 0 and restored.requests == 0)
        assert(restored.state("NPC") == s.state("NPC") and restored.state("BOOK") == s.state("BOOK"))
        assert(restored.panel.width == s.panel.width and restored.panel.children.NPC.visible == mask % 2)
        assert(restored.panel.x == math.min(1710, 1920 - s.panel.width) and restored.panel.y == 900)
        restored.open(book)
        assert(restored.used == mask % 2 and restored.prompts == 1 - mask % 2)
        restored.emit(next_msg, "new")
        restored.tick()
        assert(restored.advanced == math.floor(mask / 2))
        assert(disk.writes == writes)

        disk.width, disk.height = 1280, 720
        restored.emit("GAME_START")
        assert(restored.panel.x == 1280 - s.panel.width and restored.panel.y == 690)
        restored.toggle("NPC")
        restored.toggle("BOOK")
        local other = session_mock(source, client, nil, nil, disk)
        assert(other.state("NPC") ~= s.state("NPC") and other.state("BOOK") ~= s.state("BOOK"))
    end

    local disk = installation()
    disk.readonly = true
    local s = session_mock(source, client, nil, nil, disk)
    s.toggle("PANEL")
    s.toggle("BOOK")
    assert(s.state("BOOK") == "ON" and disk.warnings == 1 and disk.created == 0)
    disk.readonly = false
    s.drag(0, 0)
    local restored = session_mock(source, client, nil, nil, disk)
    assert(restored.state("BOOK") == "ON" and restored.panel.x == 0 and restored.panel.y == 0)
    for _, bad in ipairs({"", "{bad}", '{"book":true', '{"book":true}{}', '{"book":true,}', "null",
        '{"npc":1,"book":"true","x":7,"y":"oops"}',
        '{"expanded":1,"book":{},"x":3}', '{"book":true}' .. string.rep(" ", 4096)}) do
        local file = assert(io.open(disk.path, "w"))
        file:write(bad)
        file:close()
        local fresh = session_mock(source, client, nil, nil, disk)
        assert(fresh.state("NPC") == "OFF" and fresh.state("BOOK") == "OFF")
        assert((fresh.panel.width == 64 or fresh.panel.width == 74) and fresh.panel.x == 16 and fresh.panel.y == 527)
    end
    local file = assert(io.open(disk.path, "w"))
    file:write('{"npc":true,"book":false,"x":1856,"y":1054}')
    file:close()
    disk.country = "Japanese"
    s = session_mock(source, client, nil, nil, disk)
    local bar = s.panel
    assert(bar.width == 64 and bar.x == 1856 and bar.children.settings.visible == 0)
    s.env[bar.children.SS.events.right](bar)
    local p = s.frames.skipswitch_sizes
    local function size(n)
        local b = p.children["size" .. n]
        s.env[b.events.mouse_up](p, b, "", b.arg)
        assert(p.visible == 1 and p.layer == hud + 1 and bar.layer == hud)
        assert(p.x >= 0 and p.x + p.width <= disk.width)
        assert(p.y >= 0 and p.y + p.height <= bar.y)
        assert(s.state("NPC") == "ON" and s.state("BOOK") == "OFF" and s.requests == 0 and s.advanced == 0)
    end
    disk.width = 1920
    assert(p.children.size115.label:find("標準"))
    size(130)
    assert(bar.width == 83 and bar.x == 1837)
    s.toggle("PANEL")
    assert(p.visible == 0 and bar.width == 416)
    s.env.SKIPSWITCH_SETTINGS(bar)
    for _, n in ipairs({100, 115, 130, 115}) do
        size(n)
        local c = bar.children
        assert(c.settings.x + c.settings.width == bar.width and bar.x + bar.width == 1920)
        assert(c.NPC.x + c.NPC.width == c.BOOK.x and c.BOOK.x + c.BOOK.width == c.settings.x)
        assert(c["NPC" .. n].checked == 1 and c["BOOK" .. n].checked == 0)
        assert(p.children["size" .. n .. "Fill"].tone == "FFC6D6DF")
    end
    disk.readonly = true
    size(130)
    assert(bar.width == 368)
    disk.readonly, disk.country = false, "English"
    local again = session_mock(source, client, nil, nil, disk)
    assert(again.panel.width == 368)
    again.env.SKIPSWITCH_SETTINGS(again.panel)
    assert(again.frames.skipswitch_sizes.children.size115.label:find("Standard"))
    again.toggle("PANEL")
    again.env.SKIPSWITCH_SETTINGS(again.panel)
    local menu = again.frames.skipswitch_sizes
    again.env.SKIPSWITCH_SIZE(menu, menu.children.size100, "", 100)
    assert(again.panel.x == 1856 and again.panel.y == 1054)
    disk.width, disk.height = 800, 600
    again.emit("CHANGE_RESOLUTION")
    assert(menu.layer == hud + 1 and again.panel.layer == hud)
    assert(again.panel.x == 736 and again.panel.y == 574 and menu.y + menu.height <= 574)
end

return function(source, client, codec)
    json = codec or vim.json
    check_settings(source, client)
    for _, order in ipairs({"absent", "late", "before", "after"}) do
        for _, enabled in ipairs({false, true}) do
            local no_check = enabled and (order == "before" or order == "after")
            for mask = 0, 3 do
                local s = session_mock(source, client, order, no_check)
                local npc_on, book_on = mask >= 2, mask % 2 == 1
                if npc_on then s.toggle("NPC") end
                if book_on then s.toggle("BOOK") end
                assert(s.state("NPC") == (npc_on and "ON" or "OFF"))
                assert(s.state("BOOK") == (book_on and "ON" or "OFF"))
                s.toggle("PANEL")
                local tab = s.panel.children.SS.label:gsub("{[^}]+}", "")
                assert((tab:find("N") ~= nil) == npc_on and (tab:find("B") ~= nil) == book_on)
                assert(s.panel.width == 74 and s.panel.children.NPC.visible == 0 and s.panel.children.BOOK.visible == 0)
                s.emit(next_msg, "line")
                s.tick(0.05)
                assert(s.fast == (npc_on and 1 or 0) and s.advanced == 0)
                s.tick()
                assert(s.advanced == (npc_on and 1 or 0))
                s.open(book)
                local automatic = book_on or no_check
                assert(s.requests == (automatic and 1 or 0) and s.used == s.requests)
                assert(s.prompts == 1 - s.requests)
                s.open(legend)
                assert(s.prompts == 2 - s.requests and s.used == s.requests)
                local calls = s.calls
                assert(s.open("OTHER") == "original" and s.calls == calls + 1)
            end
        end
    end

    local warehouse = session_mock(source, client)
    warehouse.emit("DIALOG_CHANGE_SELECT", "greeting")
    warehouse.emit("DIALOG_ADD_SELECT", "personal")
    warehouse.tick()
    assert(warehouse.fast == 0 and warehouse.opened == 0)
    warehouse.toggle("NPC")
    warehouse.tick(0.05)
    assert(warehouse.fast == 1 and warehouse.opened == 0)
    warehouse.emit("DIALOG_ADD_SELECT_MULTIPLE", "team")
    warehouse.tick()
    warehouse.tick()
    assert(warehouse.prepared == 1 and warehouse.opened == 1 and warehouse.advanced == 0)
    warehouse.emit("DIALOG_CHANGE_SELECT", "already open")
    warehouse.tick()
    assert(warehouse.fast == 2 and warehouse.opened == 1 and warehouse.advanced == 0)
    warehouse.frames.dialogselect:ShowWindow(0)
    warehouse.emit(next_msg, "ordinary")
    warehouse.tick()
    warehouse.emit("DIALOG_CHANGE_OK", "confirm")
    warehouse.tick()
    warehouse.tick()
    assert(warehouse.fast == 4 and warehouse.advanced == 1 and warehouse.opened == 1)
    warehouse.emit("DIALOG_CHANGE_SELECT", "another")
    warehouse.tick(0.05)
    warehouse.toggle("NPC")
    warehouse.tick()
    assert(warehouse.fast == 5 and warehouse.opened == 1 and warehouse.advanced == 1)
    for _, msg in ipairs({"DIALOG_CLOSE", "DIALOG_TEXT_INPUT", "DIALOG_NUMBER_RANGE", "DIALOG_SKIP"}) do
        local interrupted = session_mock(source, client)
        interrupted.toggle("NPC")
        interrupted.emit("DIALOG_CHANGE_SELECT", "greeting")
        interrupted.tick(0.05)
        interrupted.emit(msg)
        interrupted.tick()
        assert(interrupted.opened == 0 and interrupted.advanced == 0 and interrupted.fast == 1)
    end
    local changed = session_mock(source, client)
    changed.toggle("NPC")
    changed.emit(next_msg, "before")
    changed.text.PassAllText = function() changed.emit("DIALOG_CHANGE_OK", "after") end
    changed.tick()
    assert(changed.advanced == 0 and changed.opened == 0)
    local s = session_mock(source, client)
    s.emit(next_msg, "A")
    s.toggle("NPC")
    s.tick(0.1)
    s.toggle("NPC")
    s.tick()
    assert(s.advanced == 0)
    s.toggle("NPC")
    s.emit(next_msg, "A")
    s.text.flow = 1
    s.tick()
    s.tick()
    assert(s.advanced == 0 and s.revealed == 2)
    s.text.flow = 0
    s.tick()
    s.emit(next_msg, "A")
    s.tick()
    assert(s.advanced == 1)
    s.emit(next_msg, "B")
    s.tick(0.15)
    s.emit(next_msg, "C")
    s.tick(0.15)
    assert(s.advanced == 1)
    s.on_advance = function() s.emit(next_msg, "D") end
    s.tick()
    s.on_advance = nil
    s.tick()
    assert(s.advanced == 3)

    for _, msg in ipairs({
        "DIALOG_CHANGE_OK", "DIALOG_ADD_SELECT", "DIALOG_CLOSE",
        "DIALOG_NUMBER_RANGE", "DIALOG_TEXT_INPUT", "DIALOG_ADD_SELECT_MULTIPLE", "DIALOG_SKIP",
        "DIALOG_ESCAPE", "DIALOG_DIRECT_SELECT_DLG_LIST", "ESCAPE_PRESSED", "LEAVE_TRIGGER", "GAME_START",
    }) do
        s.emit(next_msg, "A")
        s.emit(msg, "A")
        s.tick()
        assert(s.advanced == 3, msg)
    end
    for _, change in ipairs({
        function(t) t.map = "field" end, function(t) t.target = 11 end,
        function(t) t.modal = {} end, function(t) t.env.g_lastClassName = "B" end,
        function(t) t.dialog:ShowWindow(0) end, function(t) t.text.flow = -1 end,
        function(t) t.dialog:SetUserValue("DialogType", 2) end,
        function(t) t.dialog:SetUserValue("DialogType", 3) end,
        function(t) t.dialog:SetUserValue("DialogNewOpen", 1) end,
        function(t) t.dialog:SetUserValue("DIALOGOKSCRIPT", "custom") end,
        function(t) t.time = 5 end,
        function(t) t.env.ui.GetFirstMsgBox = nil end,
    }) do
        local t = session_mock(source, client)
        t.toggle("NPC")
        t.emit(next_msg, "A")
        change(t)
        t.tick()
        assert(t.advanced == 0 and t.revealed == 0)
    end
    for _, name in ipairs({"dialogselect", "questreward", "shop", "inputstring", "editmsgbox",
        "warningmsgbox", "warningmsgbox_ex", "warningmsgbox_item", "directormode"}) do
        s.emit(next_msg, "A")
        s.frames[name] = s.dialog
        s.tick()
        s.frames[name] = nil
        s.tick()
        assert(s.advanced == 3, name)
    end
    local unknown = session_mock(source, client)
    unknown.toggle("NPC")
    unknown.target = nil
    unknown.emit(next_msg, "missing target")
    unknown.tick()
    unknown.target, unknown.map = 0, ""
    unknown.emit(next_msg, "missing map")
    unknown.tick()
    unknown.map = "town"
    unknown.emit(next_msg, "")
    unknown.tick()
    assert(unknown.advanced == 0)
    unknown.text.flow = 1
    unknown.emit(next_msg, "stuck flow")
    for _ = 1, 24 do unknown.tick() end
    assert(unknown.revealed > 0 and unknown.revealed < 24 and unknown.advanced == 0)

    s.toggle("BOOK")
    s.open(book, true)
    s.hp = 0
    s.open(book)
    s.hp, s.cooldown = 1, 10
    s.open(book)
    assert(s.used == 0 and s.requests == 3)
    s.cooldown = 0
    s.on_request = function() s.env[hook](s.current) end
    s.open(book)
    assert(s.used == 1 and s.requests == 4)
    s.on_request = function() error("Simulated failure") end
    s.open(book)
    assert(s.requests == 5 and s.prompts == 0)
    s.env.REQUEST_SUMMON_BOSS_TX = nil
    s.open(book)
    assert(s.prompts == 1 and s.requests == 5)
    print("PASS SkipSwitch " .. (client and "with local client functions" or "with mocks"))
end
