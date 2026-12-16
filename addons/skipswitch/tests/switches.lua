-- No game input or inventory operations leave this simulated session.
local hook = "BEFORE_APPLIED_NON_EQUIP_ITEM_OPEN"
local book = "SCR_SUMMON_MONSTER_FROM_CARDBOOK"
local legend = "SCR_QUEST_CLEAR_LEGEND_CARD_LIFT"
local next_msg = "DIALOG_CHANGE_NEXT"
local function noop() end
local function load_ui(code, env)
    setfenv(assert(loadstring(code)), env)()
end

local function session_mock(source, client, order, no_check)
    local s = {time = 0, target = 10, map = "town", hp = 1, cooldown = 0,
        prompts = 0, requests = 0, used = 0, advanced = 0, revealed = 0, calls = 0}
    local env = {ipairs = ipairs, pcall = pcall, type = type, tostring = tostring, string = string, print = noop}
    env._G = env
    s.env = env
    local function window()
        local f = {visible = 0, values = {}, children = {}}
        function f:IsVisible() return self.visible end
        function f:ShowWindow(v) self.visible = v end
        function f:SetUserValue(k, v) self.values[k] = v end
        function f:GetUserValue(k) return self.values[k] or "None" end
        function f:GetUserIValue(k) return self.values[k] or 0 end
        function f:GetChild(k) return self.children[k] end
        f.Invalidate = noop
        return f
    end
    local panel, dialog, messages = window(), window(), {}
    local frames = {dialog = dialog, directormode = window(), inventory = window()}
    local text = {flow = 0, more = 0, ClearText = noop, SetFlowSpeed = noop}
    function text:IsFlowed() return self.flow end
    function text:IsNextPage() return self.more end
    function text:SetNextPage(v) self.more = v end
    dialog.children.textlist = text
    s.dialog, s.frames, s.text = dialog, frames, text
    for _, button in ipairs({"NPC", "BOOK"}) do
        panel.children[button] = {SetText = function(self, label) self.label = label end}
    end
    local timer = {}
    function timer:SetUpdateScript(name) self.tick = name end
    function timer:Start(seconds) assert(seconds > 0) end
    panel.children.addontimer = timer
    env.GET_CHILD = function(f, name) return f:GetChild(name) end
    env.imcTime = {GetAppTime = function() return s.time end}
    env.ui = {
        GetFrame = function(name) return frames[name] end, ShowChatFrames = noop, SysMsg = noop,
        GetFirstMsgBox = function() return s.modal end,
        MsgBox_NonNested = function() s.prompts = s.prompts + 1 end,
    }
    env.session = {
        GetMapName = function() return s.map end, GetTargetHandle = function() return s.target end,
        GetInvItemByGuid = function(id) assert(id == "book-guid") return s.current end,
        GetMyHandle = function() return 1 end,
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
    end
    function s.tick(seconds)
        s.time = s.time + (seconds or 0.3)
        assert(env[timer.tick](panel) == 1)
    end
    function s.toggle(which)
        env["SKIPSWITCH_TOGGLE_" .. which](panel)
    end
    function s.state(which)
        return panel.children[which].label:match("(%u+)$")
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
    assert(panel.visible == 1 and s.state("NPC") == "OFF" and s.state("BOOK") == "OFF")
    return s
end

return function(source, client)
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
                s.emit(next_msg, "line")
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
        "DIALOG_CHANGE_OK", "DIALOG_CHANGE_SELECT", "DIALOG_ADD_SELECT", "DIALOG_CLOSE",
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
