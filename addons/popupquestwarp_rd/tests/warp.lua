-- Simulate the client's event loop. All item use, travel and file writes stay in memory.
local function noop() end
local function same(v) return v end
local function window(name)
    local f = {name = name, children = {}, order = {}, events = {}, args = {}, nums = {}, users = {},
        x = 0, y = 0, w = 10, h = 10, visible = 1, scroll = 0}
    function f:GetName() return self.name end
    function f:GetChild(key) return self.children[key] end
    function f:CreateOrGetControl(kind, key)
        if not self.children[key] then
            local c = window(key)
            c.kind = kind
            self.children[key], self.order[#self.order + 1] = c, c
        end
        assert(self.children[key].kind == kind, key)
        return self.children[key]
    end
    function f:GetChildCount() return #self.order end
    function f:GetChildByIndex(i) return self.order[i+1] end
    function f:RemoveAllChild() self.children, self.order = {}, {} end
    function f:Resize(w, h) assert(w > 0 and h > 0); self.w, self.h = w, h end
    function f:SetPos(x, y) self.x, self.y = x, y end
    f.SetOffset = f.SetPos
    function f:GetX() return self.x end
    function f:GetY() return self.y end
    function f:GetWidth() return self.w end
    function f:GetHeight() return self.h end
    function f:ShowWindow(v) self.visible = v end
    function f:IsVisible() return self.visible end
    function f:SetEventScript(event, key) self.events[event] = key end
    function f:SetEventScriptArgString(event, value) self.args[event] = value end
    function f:SetEventScriptArgNumber(event, value) self.nums[event] = value end
    function f:SetUserValue(key, value) self.users[key] = tostring(value) end
    function f:GetUserValue(key) return self.users[key] or "None" end
    function f:SetImage(value) self.image = value end
    function f:SetText(value) self.text = value end
    function f:SetColorTone(value) self.tone = value end
    function f:SetSkinName(value) self.skin = value end
    function f:EnableDrawFrame(value) self.draw = value end
    function f:EnableHitTest(value) self.hit = value end
    function f:EnableScrollBar(value) self.scrollbar = value end
    function f:EnableMove(value) self.movable = value end
    function f:GetScrollCurPos() return self.scroll end
    function f:SetScrollPos(n) self.scroll = n end
    function f:SetUpdateScript(fn) self.update = fn end
    for _, method in ipairs({"SetGravity", "SetMargin", "SetEnableStretch", "SetTextAlign",
        "SetTextTooltip", "SetTitleBarSkin", "SetLayerLevel", "EnableHittestFrame", "SetAngleLoop",
        "AdjustFontSizeByWidth", "SetScrollBarSkinName", "Start", "EnableHideUpdate"}) do f[method] = noop end
    return f
end

local path = "../addons/popupquestwarp_rd/setting.json"
local old = "../addons/popupquestwarp/setting.json"
local sub = "../addons/popupquestwarp/setting_sub.json"
local scroll = "Scroll_Warp_Klaipe"
local stone = "EscapeStone_Klaipeda"

local function mock(source, client, json, disk)
    local s = {bag = {}, cooldown = 0, time = 5, map = "town", layer = 0, cid = "9", x = 115, y = 8,
        events = {}, frames = {}, calls = {}, uses = {}, disk = disk or {}, menus = {}, messages = {},
        width = 800, height = 600, logged = {}, commands = {}, requests = 0, reads = 0, pc = {Lv = 100}}
    local e = setmetatable({}, {__index = _G})
    s.e = e
    e._G = e
    e.print = function(err) s.logged[#s.logged + 1] = err end
    e.io = {open = function(file, mode)
        if mode == "r" then
            if not s.disk[file] then return nil, "File not found", 2 end
            return {read = function() return s.disk[file] end, close = noop}
        end
        assert(file == path and mode == "w")
        if s.readonly then return nil, "Read-only", 13 end
        return {write = function(_, value) s.disk[path] = value; return true end, close = function() return true end}
    end}
    e.require = function(key)
        if key == "acutil" then return {slashCommand = function(cmd, fn) s.commands[cmd] = fn end} end
        assert(key == "json_imc")
        return json
    end
    e.option = {GetCurrentCountry = function() return s.country or "Japanese" end}
    e.imcTime = {GetAppTime = function() return s.time end}
    e.ui = {LBUTTONUP = 1, MOUSEMOVE = 2, RBUTTONDOWN = 3, MOUSEON = 4, MOUSEOFF = 5,
        GetFrame = function(key) return s.frames[key] end,
        CreateNewFrame = function(_, key) s.frames[key] = window(key); return s.frames[key] end,
        CreateContextMenu = function() s.menus = {}; return s.menus end, OpenContextMenu = noop,
        AddContextMenuItem = function(menu, label, action) menu[action] = label end,
        GetClientInitialWidth = function() return s.width end, GetClientInitialHeight = function() return s.height end,
        GetRatioWidth = function() return 1 end, GetRatioHeight = function() return 1 end,
        MsgBox = function(_, fn) s.confirm = fn end,
        SysMsg = function(message) s.messages[#s.messages + 1] = message end}
    e.ui.GetSceneWidth, e.ui.GetSceneHeight = e.ui.GetClientInitialWidth, e.ui.GetClientInitialHeight
    e.mouse = {GetX = function() return s.x end, GetY = function() return s.y end, IsLBtnPressed = function() return 0 end}
    e.AUTO_CAST, e.GET_CHILD = noop, function(f, key) return assert(f:GetChild(key)) end
    e.GetMyPCObject = function() return s.pc end
    e.GetLayer = function() return s.layer end
    e.GetZoneName = function() return s.map end
    e.world = {GetLayer = e.GetLayer}
    e.GetIES, e.ClMsg, e.ScpArgMsg = same, same, same
    e.dictionary = {ReplaceDicIDInCompStr = same}
    e.table = setmetatable({find = function(t, value)
        for i, v in ipairs(t) do if v == value then return i end end
        return 0
    end}, {__index = table})
    local function zero() return 0 end
    local function no() return false end
    e.session = {GetMySession = function() return {GetCID = function() return s.cid end} end,
        GetMapName = e.GetZoneName, GetMyHandle = zero, GetInvItemByGuid = function(id) return s.bag[id] end,
        GetInvItemList = function()
            s.reads = s.reads + 1
            if s.wait then return end
            local ids = {}
            for key in pairs(s.bag) do ids[#ids + 1] = key end
            table.sort(ids)
            return {GetGuidList = function()
                return {Count = function() return #ids end, Get = function(_, i) return ids[i+1] end}
            end}
        end,
        colonywar = {GetIsColonyWarMap = no}, party = {GetPartyMemberInfoByAID = noop},
        IsSoloChallengeMap = no, IsAutoChallengeMap = no, IsWarpDisabledRaidMap = function() return s.raid end}
    function s.add(id, name, count)
        local obj = {ClassName = name, Name = name, Icon = "icon_" .. name}
        local inv = {count = count, type = 42, GetObject = function() return obj end,
            GetIESID = function() return id end}
        s.bag[id] = inv
        return inv
    end
    local function use(id) s.uses[#s.uses + 1] = id end
    e.item = {GetCoolDown = function() return s.cooldown end, UseByGUID = use}
    e.RUN_CLIENT_SCP = no
    e.IS_LIFETIME_OVER = function(obj) return obj.expired and 1 or 0 end
    e.INV_ICON_USE = function(inv) use(inv:GetIESID()) end
    e.info = {GetLevel = function() return 100 end, GetStat = function() return {HP = 1} end}
    e.control = {IsRestSit = no}
    e.GetExProp, e.IsServerSection = zero, zero
    e.IsInstrumentState = function() return "NO" end
    e.GetSessionObject = function() return {QSTARTZONETYPE = "None"} end
    e.TryGetProp = function(obj, key, fallback) return obj and obj[key] or fallback end
    e.GET_QUEST_LOCATION = function(q) return q.StartMap end
    e.GET_QUESTINFO_PC_FID = zero
    e.SCR_QUESTINFO_GET_PC = e.GetMyPCObject
    e.GET_QUESTINFOSET_ICON_BY_STATE_MODE = same
    e.GetClassByIndexFromList = function(list, i) return list[i+1] end
    e.GetClassByType = function(_, id) return s.quests[id] end
    e.GetClassByNameFromList = function(_, key) return e.GetClass("Map", key) end
    s.quests = {}
    for id, state in ipairs({"POSSIBLE", "PROGRESS", "SUCCESS", "POSSIBLE", "SUCCESS", "PROGRESS"}) do
        local target = id == 5 and "c_Klaipe" or "field"
        s.quests[id] = {ClassID = id, ClassName = "Q" .. id, Name = "Quest " .. id, QStartZone = "None", state = state,
            StartNPC = "start", EndNPC = "end", ProgNPC = "progress", StartMap = target, ProgMap = target, EndMap = target,
            POSSI_WARP = id == 1 and "YES" or "NO", PROG_WARP = id == 2 and "YES" or "NO", SUCC_WARP = "YES"}
    end
    local special = {ClassName = "Q4", CheckQuestName = "None"}
    e.GetClassList = function(k)
        if k == "mainquest_startnpcwarp" then return {special}, 1 end
        return s.quests, #s.quests
    end
    e.GetClass = function(k, key)
        if k == "Item" then return {Name = key, Icon = "icon_" .. key} end
        if k == "Map" then return {Type = "Field", Keyword = s.flag or "", QuestLevel = s.level or 90} end
        if k == "mainquest_startnpcwarp" then if key == "Q4" then return special end; return end
        return s.quests[tonumber(key:sub(2))]
    end
    e.SCR_QUEST_CHECK_C = function(_, key) return e.GetClass("QuestProgressCheck", key).state end
    e.SCR_QUEST_CHECK_Q = e.SCR_QUEST_CHECK_C
    e.GET_QUEST_NPC_STATE = function(q, state, pc)
        if state == "POSSIBLE" and (q.POSSI_WARP == "YES" or pc and q.ClassID == 4) then return "Start" end
        if state == "PROGRESS" and q.PROG_WARP == "YES" then return "Prog" end
        if state == "SUCCESS" and q.SUCC_WARP == "YES" then return "End" end
    end
    e.geMapTable = {GetMapProp = function(k)
        local key = function() return k end
        return {GetClassName = key, GetName = key, GetNPCPropByDialog = function()
            return {GenList = {Count = function() return 1 end, Element = noop}}
        end}
    end}
    e.QUESTION_QUEST_WARP = function(_, _, _, id) s.calls[#s.calls + 1] = id end
    e.movie = {QuestWarp = function(_, action) s.calls[#s.calls + 1] = tonumber(action:match("(%d+)$")) end}
    e.packet = {ClientDirect = function(key) assert(key == "QuestWarp"); s.requests = s.requests + 1 end}
    if client then setfenv(assert(loadstring(client)), e)() end
    setfenv(assert(loadstring(source)), e)()
    local bar = window("popupquestwarp_rd")
    s.frames[bar.name], s.bar = bar, bar
    local timer = bar:CreateOrGetControl("timer", "refresh")
    function s.init() e.POPUPQUESTWARP_RD_ON_INIT({RegisterMsg = function(_, msg, fn) s.events[msg] = fn end}, bar) end
    function s.event(msg) e[s.events[msg]](bar, msg) end
    function s.tick(dt)
        s.time = s.time + (dt or 0.4)
        e[timer.update]()
        assert(not s.logged[1], s.logged[1])
    end
    function s.click(parent, name, event)
        local c = assert(parent:GetChild(name), name)
        event = event or 1
        assert(c.visible == 1, name)
        e[assert(c.events[event], name)](parent, c, c.args[event], c.nums[event])
        assert(not s.logged[1], s.logged[1])
    end
    function s.open()
        s.x, s.y = bar:GetX() + 15, bar:GetY() + 15
        s.click(bar, "quests", 2)
        local panel = assert(s.frames.popupquestwarp_rd_list)
        assert(panel.visible == 1)
        return panel:GetChild("town_list"), panel:GetChild("quest_list"), panel
    end
    return s
end

return function(source, client, json)
    json = json or vim.json
    local function start(disk) return mock(source, client, json, disk) end
    local legacy = {[old] = '{"Lang":"jp","PosX":109,"PosY":0,"Horizontal":true,"Movable":true}',
        [sub] = '{"BookMarkList":{"field":1},"DisplayOrsha":false,"Lang":"en"}'}
    local disk = {[old] = legacy[old], [sub] = legacy[sub]}
    local s = start(disk)
    s.wait = true
    s.init()
    assert(s.bar.x == 109 and s.bar.y == 0 and s.bar.w == 42)
    local p = json.decode(disk[path])
    assert(p.Lang == "jp" and not p.DisplayOrsha and p.BookMarkList.field == 1)
    s.wait = false
    s.add("a", scroll, 5)
    s.add("s", stone, 1)
    s.tick()
    assert(s.bar.children["item_" .. stone].visible == 1)
    local left, right, panel = s.open()
    local function check_skin()
        local bg = panel.children.back
        assert(panel.skin == "None" and panel.order[1] == bg and bg.kind == "groupbox")
        assert(bg.skin == "blackbox_op_50" and bg.draw == 1 and bg.hit == 0 and bg.scrollbar == 0)
        assert(bg.visible == 1 and bg.x == 0 and bg.y == 0 and bg.w == panel.w and bg.h == panel.h)
        assert(panel.children.headerBg.tone == "613D3024" and panel.children.headerLine.tone == "76BFA47A")
        assert(panel.children.headerBg.hit == 0 and panel.children.headerLine.hit == 0)
        for _, box in ipairs({left, right}) do
            assert(box.skin == "None" and box.hit == 1 and box.scrollbar == 1)
        end
    end
    local function hover(box, key, base)
        local row = box.children[key]
        assert(row.hit == 1 and row.tone == base)
        s.click(box, key, s.e.ui.MOUSEON)
        assert(row.tone == "FF756542")
        s.click(box, key, s.e.ui.MOUSEOFF)
        assert(row.tone == base and #s.calls == 0 and #s.uses == 0)
    end
    check_skin()
    hover(left, "DisplayKlaipeda", "303D3024")
    hover(left, "quest_1", "00000000")
    hover(right, "quest_1", "00000000")
    assert(right.children.quest_1_icon.tone == "FFFFFFFF" and right.children.quest_1_title.hit == 0)
    assert(right.children.quest_1.args[1] == "quest" and right.children.quest_1.nums[1] == 1)
    local function amount(n)
        assert(left.children["item_" .. scroll .. "_count"].text:sub(-1) == tostring(n))
    end
    amount(5)
    assert(left.children.favorites and left.children.quest_1 and right.children.quest_1)
    s.click(right, "map_field"); s.tick()
    assert(not left.children.favorites and not json.decode(disk[path]).BookMarkList.field)
    s.click(left, "DisplayKlaipeda"); s.tick()
    assert(not left.children.quest_5 and not left.children["item_" .. scroll])
    assert(right.children.quest_5 and not right.children.map_c_Klaipe)
    check_skin()
    hover(right, "quest_5", "00000000")
    s.click(left, "DisplayKlaipeda"); s.tick()
    assert(left.children.quest_5 and not right.children.quest_5)
    s.bag.a.count = 4
    left:SetScrollPos(8)
    right:SetScrollPos(12)
    s.event("INV_ITEM_CHANGE_COUNT"); s.tick()
    assert(left.scroll == 8 and right.scroll == 12)
    check_skin()
    amount(4)
    s.bag.a.isLockState = true
    s.add("b", scroll, 3)
    s.event("INV_ITEM_ADD"); s.tick()
    amount(7)
    s.cooldown = 12000; s.tick()
    assert(left.children["item_" .. scroll .. "_cd"].text:find("12"))
    s.click(left, "item_" .. scroll); assert(#s.uses == 0)
    s.cooldown = 0
    s.bag.b = nil
    s.add("c", scroll, 2)
    s.click(left, "item_" .. scroll)
    assert(#s.uses == 1 and s.uses[1] == "c")
    s.open(); s.click(left, "item_" .. scroll)
    assert(#s.uses == 1)
    s.tick(3.2)
    s.bag.c:GetObject().expired = true
    s.click(left, "item_" .. scroll)
    assert(#s.uses == 1)
    s.bag.a, s.bag.c, s.bag.s = nil, nil, nil
    s.event("INV_ITEM_REMOVE"); s.tick()
    amount(0)
    assert(s.bar.children["item_" .. stone].visible == 0)
    s.click(s.bar, "quests", 3)
    assert(s.menus["POPUPQUESTWARP_RD_OPTION('update')"] and panel.visible == 0)
    s.e.POPUPQUESTWARP_RD_OPTION("Horizontal")
    s.e.POPUPQUESTWARP_RD_OPTION("Movable")
    assert(s.bar.h == 42 and s.bar.w == 28 and s.bar.movable == 0)
    assert(disk[old] == legacy[old] and disk[sub] == legacy[sub])
    s = start(disk); s.init()
    assert(s.bar.h == 42 and s.bar.movable == 0 and not json.decode(disk[path]).BookMarkList.field)
    s.commands["/ppqw"]({}); assert(s.bar.visible == 0)
    s.commands["/ppqw"]({}); assert(s.bar.visible == 1)
    s.e.POPUPQUESTWARP_RD_OPTION("Movable")
    s.bar:SetPos(9999, 9999); s.e.POPUPQUESTWARP_RD_DRAG_END()
    s.width, s.height = 640, 480
    s.event("CHANGE_RESOLUTION"); s.tick()
    left, right, panel = s.open()
    check_skin()
    assert(panel.x >= 0 and panel.y >= 0 and panel.x + panel.w <= 640 and panel.y + panel.h <= 480)
    assert(s.bar.x + s.bar.w <= 640 and s.bar.y + s.bar.h <= 480)
    s.x, s.y = -10, -10; s.tick()
    assert(panel.visible == 0)
    s.frames.popupquestwarp_rd_list = nil
    s.event("MOVE_ZONE"); s.map = "field"; s.cid = "19"
    s.event("GAME_START"); s.event("ZONE_ENTER_COMPLETE"); s.event("GAME_START_3SEC")
    s.open()
    assert(#s.calls == 0 and #s.uses == 0 and not s.logged[1])

    s = start()
    s.init()
    left, right = s.open()
    for i = 1, 4 do
        local b = assert(right.children["quest_" .. i])
        assert(b.users.RETURN_QUEST_NAME == "Q" .. i and b.users.PC_FID == "0")
        assert(right.children["quest_" .. i .. "_icon"].image == s.quests[i].state)
    end
    assert(not right.children.quest_6)
    if client then
        for i, q in ipairs(s.quests) do
            local icon = window("standard")
            s.e.MAKE_QUEST_INFO_COMMON(s.pc, q, icon, q.state)
            local parent = i == 5 and left or right
            assert((icon.events[1] == "QUESTION_QUEST_WARP") == (parent.children["quest_" .. i] ~= nil))
        end
    end
    s.quests[1].state = "COMPLETE"
    s.click(right, "quest_1"); s.tick()
    assert(not right.children.quest_1 and #s.calls == 0)
    s.quests[2].ProgMap = "new_field"
    s.click(right, "quest_2"); s.tick()
    assert(not s.calls[1] and right.children.map_new_field)
    s.layer = 1
    s.click(right, "quest_3"); s.event("LAYER_CHANGE"); s.tick()
    assert(right.children.empty and #s.calls == 0)
    s.layer, s.raid = 0, true
    s.event("QUEST_UPDATE"); s.tick()
    assert(right.children.empty)
    s.raid = false
    s.map = "d_prison_62_1_event"; s.event("GAME_START"); s.open()
    assert(right.children.empty)
    s.map = "town"; s.event("GAME_START"); s.open()
    assert(right.children.quest_4)
    s.click(right, "quest_4"); s.click(right, "quest_4")
    s.event("GAME_START_3SEC"); s.open(); s.click(right, "quest_4")
    assert(#s.calls == 1 and s.calls[1] == 4)
    if client then
        assert(s.requests == 1)
        s.level = 150
        s.tick(3.1); s.open(); s.click(right, "quest_3")
        assert(s.confirm:find("_QUESTION_QUEST_WARP") and #s.calls == 1)
    end
    local bad = {[path] = "{"}
    s = start(bad); s.country = "Korean"; s.init()
    assert(s.messages[1]:find("unreadable"))
    s.e.POPUPQUESTWARP_RD_OPTION("Horizontal")
    assert(s.disk[path] == "{")
    s = start(); s.country = "Korean"; s.readonly = true; s.init()
    assert(s.messages[1]:find("Cannot save"))
    s.open()
    assert(s.frames.popupquestwarp_rd_list.children.title.text:find("Quest warp"))
    print("PASS Popup Quest Warp RD " .. (client and "with client functions" or "with mocks"))
end
