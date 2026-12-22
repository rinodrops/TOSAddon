-- Run on a v0.8 profile, with and without the optional client functions.
return function(t)
    local e, ui, press, tick = t.env, t.env.ui, t.press, t.tick
    local function noop() end
    local function identity(x) return x end
    local function no() return false end
    if e.TEST_HELPERS then e.TEST_HELPERS() end
    e.GetIES, e.GetMyPCObject = identity, function() return {} end
    e.TryGetProp = function(obj, key, default)
        if obj[key] == nil then return default end
        return obj[key]
    end
    e.GET_COMMAED_STRING = tostring
    e.dictionary.ReplaceDicIDInCompStr = identity
    ui.DROP, ui.RBUTTONUP = 20, 21
    local path = t.root .. "881.json"
    local v08 = {version = 2, zoom = 336, ui_scale = 115, paused = false, party_ids = "13,68"}
    for key in pairs(t.allowed) do v08[key] = false end
    local pages = {
        {4, "boss_rank"}, {5, "reroll_option", "auto_craft"}, {6, "chat_frame", "memberinfo", "chat_new_btn"}
    }
    for _, tab in ipairs(pages) do
        for i = 2, #tab do v08[tab[i]] = nil end
    end
    t.disk[path] = vim.json.encode(v08)
    t.login("881", "Japanese")
    t.init()
    t.panel()
    for _, tab in ipairs(pages) do
        press("page_" .. tab[1])
        for i = 2, #tab do t.check_switch(tab[i], "OFF") end
    end
    local function click(parent, name)
        local b = assert(parent.children[name], name)
        assert(b.visible == 1, name)
        return e[b.events[1]](parent, b, b.args[1])
    end
    local function clean()
        assert(#t.errors == 1, t.errors[2])
    end
    press("page_5")
    local item = {GroupName = "Icor", RandomOption_1 = "ATK", RandomOptionValue_1 = 99,
        RandomOption_2 = "DEF", RandomOptionValue_2 = 120}
    local roll, options = t.frameset("reroll_item"), t.frameset("reroll_item_option")
    options.visible = 0
    local box, slot = roll:add("currentGbox_inner"), roll:add("slot")
    local first, second = box:add("PROPERTY_CSET_1"), box:add("PROPERTY_CSET_2")
    first:add("property_name", "ATK 99")
    second:add("property_name", "DEF 120")
    second.children.property_name:SetEventScript(ui.LBUTTONUP, "REROLL_ITEM_OPTION_LBTN_CLICK")
    second.children.property_name:SetEventScriptArgNumber(ui.LBUTTONUP, 2)
    e.MAX_RANDOM_OPTION_COUNT = 2
    e.GET_SLOT_ITEM = function(s)
        assert(s == slot)
        return {GetObject = function() return item end, GetIESID = function() return "sample" end}
    end
    local function range(_, key)
        if key == "ATK" then return 1, 100 end
        if key == "DEF" then return 10, 120 end
    end
    e.shared_item_goddess_icor = {get_option_value_range_icor = range}
    e.shared_item_belt = {get_option_value_range_equip = range}
    e.shared_item_shoulder = {get_option_value_range_equip = range}
    ui.OpenFrame = function(name) t.frames[name].visible = 1 end
    ui.CloseFrame = function(name) t.frames[name].visible = 0 end
    press("switch_reroll_option")
    clean()
    assert(first.children.rd_cap.text:find("100") and second.children.rd_cap.text:find("99edb4"))
    assert(options.visible == 0)
    assert(second.children.rd_cap:GetEventScriptArgNumber(ui.LBUTTONUP) == 2)
    roll.props.CURRENT_INDEX = 1
    tick()
    assert(options.visible == 1)
    options.visible = 0
    tick()
    assert(options.visible == 0)
    roll.props.CURRENT_INDEX, item.GroupName = 2, "BELT"
    tick()
    assert(options.visible == 1)
    item.RerollIndex, item.RerollStr, item.GroupName = 2, "ATK/92;UNKNOWN/1", "SHOULDER"
    local third = box:add("PROPERTY_CSET_3")
    third:add("property_name")
    tick()
    assert(options.visible == 0 and first.children.rd_cap.text:find("120"))
    assert(second.children.rd_cap.text:find("100") and not third.children.rd_cap)
    item.RerollStr, roll.props.CURRENT_INDEX, options.visible = "None", 1, 1
    tick()
    press("switch_reroll_option")
    assert(options.visible == 1 and not first.children.rd_cap and first.children.property_name.width == 456)
    assert(first.children.property_name.text == "ATK 99")

    local bag, craft = t.frameset("inventory"), t.frameset("itemcraft")
    local page, row = craft:add("page"), craft:add("Recipe_Test")
    local up = row:add("upDown")
    craft.props.IDSPACE = "Recipe"
    function page:GetTopParentFrame() return craft end
    function page:GetObjectRow() return 1 end
    function page:GetFocusedRow() return self.focus or 0 end
    function page:SetFocusedRow(r) self.focus = r end
    page.SetFocusedRowHeight = noop
    function up:GetParent() return row end
    up.GetTopParentFrame = page.GetTopParentFrame
    function up:GetNumber() return up.num end
    function up:SetNumberValue(n) self.num = n end
    local recipe = {Item_1_1 = "Ore", Item_2_1 = "Wood"}
    local entries, materials, need, pending = {}, {}, {2, 3}, {}
    for i, name in ipairs({"Ore", "Wood"}) do
        local obj = {ClassID = i, ClassName = name, MaxStack = 999}
        local entry = {type = i, count = i == 1 and 23 or 14, isLockState = false}
        function entry:GetIESID() return name end
        function entry:GetObject() return obj end
        entries[i], materials[name] = entry, obj
        local set = row:add("EACHMATERIALITEM_" .. i)
        set.props.ClassName = name
        set:add("needcount")
        set:add("btn")
        set:add("registered")
        set:add("shortage")
        function set:GetParent() return row end
        local s = set:add("slot")
        s.icon = t.widget("icon")
        function s:GetEventScriptArgNumber(k) assert(k == ui.DROP) return i end
        function s:GetEventScriptArgString(k) assert(k == ui.DROP) return tostring(need[i]) end
    end
    e.GetClass = function(kind, name)
        if kind == "Recipe" and name == row.name then return recipe end
        return materials[name]
    end
    e.GET_RECIPE_REQITEM_CNT = function(_, key) return need[tonumber(key:sub(6, 6))], 0 end
    e.GET_PC_ITEM_COUNT_BY_LEVEL = function(i) return entries[i].count end
    e.SCR_GET_RECIPE_ITEM = function() return {entries[2]} end
    e.session.GetInvItemByType = function(i) return entries[i] end
    e.session.GetItemIDList = function() return {Count = function() return #pending end} end
    e.session.ResetItemList = function() pending = {} end
    e.session.AddItemID = function(guid, n) pending[#pending + 1] = {guid, n} end
    e.CRAFT_MINIMIZE_FOCUS, e.RESET_INVENTORY_ICON, e.INVENTORY_SET_ICON_SCRIPT = noop, noop, noop
    e.CLOSE_ALL_ANOTHER_PAGE, e.EARTHTOWERSHOP_UPDATE_MATERIAL_ACTION = noop, noop
    e.INVENTORY_SET_CUSTOM_RBTNDOWN = function(s) bag.props.CUSTOM_RBTN_SCP = s end
    e.INVENTORY_UPDATE_ICONS, e.SET_ITEM_TOOLTIP_BY_OBJ, e.IS_EQUIP = noop, noop, no
    e.CRAFT_CRAFT_SET_DETAIL = function(r, mode)
        r.props.DETAILMODE, craft.props.ITEM_CRAFT_NOW_FOCUSED_CSET_NAME = mode, r.name
        up.num = 1
        for i = 1, 2 do r.children["EACHMATERIALITEM_" .. i].props.MATERIAL_IS_SELECTED = "nonselected" end
        return 50
    end
    if not e.TEST_HELPERS then
        e.CRAFT_RECIPE_FOCUS = function(p, r)
            e.session.ResetItemList()
            if p.props.minimized == 0 then p.props.minimized = 1 return end
            p.props.minimized = 0
            e.CRAFT_CRAFT_SET_DETAIL(r, 1)
        end
        e.IS_TEMP_LOCK = function(f, entry) return f.props.ITEM_GUID_IN_MORU == entry:GetIESID() end
        e.GET_MATERIAL_VALIDATION_SCRIPT = function() return "IS_VALID_RECIPE_MATERIAL_BY_NAME" end
        e.IS_VALID_RECIPE_MATERIAL_BY_NAME = function(name, obj) return obj.ClassName == name end
        e.GET_RECIPE_MATERIAL_INFO = function(_, i)
            local obj = entries[i]:GetObject()
            return need[i], entries[i].count, obj, entries[i], 0, obj.MaxStack == 1 and {} or nil
        end
        e.ITEMCRAFT_SET_MATERIAL_REGISTERED = function(set) set.props.MATERIAL_IS_SELECTED = "selected" end
        e.ITMCRAFT_BUTTON_UP = noop
    end
    local original = e.CRAFT_RECIPE_FOCUS
    press("switch_auto_craft")
    local function focus()
        e.CRAFT_RECIPE_FOCUS(page, row)
        clean()
    end
    focus()
    assert(#pending == 2 and up.num == 4 and pending[1][1] == "Ore" and pending[2][2] == 3)
    assert(row.children.EACHMATERIALITEM_1.children.slot.args[ui.RBUTTONUP] == "Ore")
    if e.TEST_HELPERS then assert(row.children.EACHMATERIALITEM_2.children.needcount.text == 12) end
    up.num = 2
    tick()
    assert(up.num == 2 and #pending == 2)
    focus()
    assert(#pending == 0)
    local function manual()
        focus()
        assert(#pending == 0 and up.num == 1)
        focus()
    end
    entries[2].isLockState = true
    manual()
    entries[2].isLockState, entries[2].count = false, 2
    manual()
    entries[2].count, materials.Wood.MaxStack = 9, 1
    manual()
    materials.Wood.MaxStack, bag.props.ITEM_GUID_IN_MORU = 999, "Wood"
    manual()
    bag.props.ITEM_GUID_IN_MORU = nil
    focus()
    assert(up.num == 3)
    focus()
    press("switch_auto_craft")
    assert(e.CRAFT_RECIPE_FOCUS == original)
    focus()
    assert(#pending == 0 and up.num == 1)
    focus()

    press("page_6")
    local popup, dragging, saved = t.frameset("chatpopup_17"), 1, 0
    popup:Resize(320, 180)
    e.mouse = {IsLBtnPressed = function() return dragging end}
    e.GET_MOUSE_POS = function() return 4000, 3000 end
    ui.GetRatioWidth, ui.GetRatioHeight = function() return 2 end, function() return 2 end
    ui.GetSceneWidth, ui.GetSceneHeight = function() return 3840 end, function() return 2160 end
    e.g_chatmainpopoupframename = {chatpopup_17 = "open"}
    e.MOVE_FRAME_MAIN_POPUP_CHAT_END = function(f) assert(f == popup) saved = saved + 1 end
    local drag = e._PROCESS_MOVE_MAIN_POPUPCHAT_FRAME or function(f) e.MOVE_FRAME_MAIN_POPUP_CHAT_END(f) return 0 end
    e._PROCESS_MOVE_MAIN_POPUPCHAT_FRAME = drag
    press("switch_chat_frame")
    assert(e._PROCESS_MOVE_MAIN_POPUPCHAT_FRAME(popup) == 1)
    assert(popup.x == 1600 and popup.y == 900 and saved == 0)
    dragging = 0
    assert(e._PROCESS_MOVE_MAIN_POPUPCHAT_FRAME(popup) == 0 and saved == 1)
    ui.GetSceneWidth = function() return 2560 end
    tick()
    assert(popup.x == 960 and popup.y == 900)

    ui.GetSceneWidth = function() return 5120 end
    dragging = 1
    e._PROCESS_MOVE_MAIN_POPUPCHAT_FRAME(popup)
    assert(popup.x == 2000 and popup.y == 900)
    dragging = 0
    local messages, menu = {}, {}
    e.ClMsg, e.ScpArgMsg, e.GET_PRIVATE_CHANNEL_ACTIVE_STATE = identity, identity, no
    e.GETMYFAMILYNAME = function() return "Self" end
    e.session.world.IsIntegrateServer = no
    ui.Chat = function(msg) messages[#messages + 1] = msg end
    ui.CreateContextMenu = function() return {} end
    ui.AddContextMenuItem = function(m, label, script) m[#m + 1] = script end
    local function open(m) menu = m end
    ui.OpenContextMenu = open
    local function native()
        ui.OpenContextMenu({"original"})
        return nil, "result", nil
    end
    local log = t.frameset("chatframe")
    local speaker = log:add("speaker")
    function log:GetParent() return log end
    speaker.props.TARGET_NAME, speaker.props.SENTENCE = "A_B", "Sample"
    local context = e.CHAT_RBTN_POPUP or native
    e.CHAT_RBTN_POPUP = context
    e.POPUP_DUMMY, e.CONTEXT_PARTY = native, native
    e.session.party.GetPartyMemberInfoByAID = function() return {GetName = function() return "PT" end} end
    e.POPUP_GUILD_MEMBER = function() error("native failure") end
    e.session.friends = {GetFriendByAID = function()
        return {GetInfo = function() return {GetFamilyName = function() return "Friend" end} end}
    end}
    e.POPUP_FRIEND_COMPLETE_CTRLSET = native
    e.info = {IsPC = function() return 1 end, GetTargetInfo = function() return {} end}
    e.world = {GetActor = function() return {IsMyPC = function() return 0 end,
        GetPCApc = function() return {GetFamilyName = function() return "Player" end} end} end}
    e.SHOW_PC_CONTEXT_MENU = native
    context(log, speaker)
    local count = #menu
    press("switch_memberinfo")
    local function token()
        return assert(tonumber(menu[#menu]:match("^MINI_ADDONS_RD_MEMBER%((%d+)%)$")))
    end
    e.CHAT_RBTN_POPUP(log, speaker)
    assert(#menu == count + 1 and #messages == 0 and ui.OpenContextMenu == open)
    local seq = token()
    e.MINI_ADDONS_RD_MEMBER(seq)
    e.MINI_ADDONS_RD_MEMBER(seq)
    assert(#messages == 1 and messages[1] == "/memberinfo A_B")
    local _, result = e.CONTEXT_PARTY(log, speaker, "entry")
    assert(result == "result" and menu[1] == "original")
    seq = token()
    e.POPUP_DUMMY(1, {name = "bad /other"})
    e.MINI_ADDONS_RD_MEMBER(seq)
    assert(#menu == 1 and #messages == 1)
    e.POPUP_FRIEND_COMPLETE_CTRLSET(log, speaker)
    e.MINI_ADDONS_RD_MEMBER(token())
    assert(messages[2] == "/memberinfo Friend")
    e.SHOW_PC_CONTEXT_MENU(1)
    e.MINI_ADDONS_RD_MEMBER(token())
    assert(messages[3] == "/memberinfo Player")
    assert(not pcall(e.POPUP_GUILD_MEMBER, log, speaker) and ui.OpenContextMenu == open)

    local chat = t.frameset("chat")
    chat:Resize(500, 36)
    local edit = chat:add("mainchat", "draft")
    local emoji = chat:add("button_emo")
    local kind = chat:add("button_type")
    local title = chat:add("edit_to_bg")
    local recipient = title:add("title_to")
    chat:add("edit_bg"):Resize(460, 36)
    emoji:Resize(36, 36)
    emoji:SetOffset(458, 0)
    kind:Resize(110, 36)
    title:Resize(0, 32)
    title:SetOffset(110, 2)
    title:ShowWindow(0)
    title.SetVisible = title.ShowWindow
    edit:Resize(305, 30)
    edit:SetOffset(110, 3)
    function edit:GetOriginalWidth() return 415 end
    function edit:GetOriginalHeight() return 30 end
    function edit:GetOriginalY() return 3 end
    function title:GetOriginalHeight() return 32 end
    function title:GetOriginalY() return 2 end
    function kind:GetOriginalWidth() return 110 end
    function recipient:SetText(value)
        self.text, self.width = value, #value * 10
    end
    local parent_resizes = 0
    function chat:Resize(w, h)
        parent_resizes = parent_resizes + 1
        self.width, self.height = w, math.max(h, 150)
        emoji.x = w - 42
        edit.y, title.y = (self.height - 30) / 2, (self.height - 32) / 2
    end
    e.config.GetServiceNation = function() return "GLOBAL_JP" end
    e.CT_WHISPER, e.CT_GROUP, e.CT_GUILD = 1, 2, 3
    e.ScpArgMsg = function(key, _, target) return target or key end
    e.session.chat = {GetRoomConfigTitle = identity}
    if not e.TEST_HELPERS then
        e.CHAT_OPEN_INIT = function()
            edit:Resize(328 - title.width, 30)
            return nil, "opened"
        end
        e.CHAT_SET_TO_TITLENAME = function(_, target)
            recipient:SetText(target)
            title:Resize(target == "" and 0 or recipient.width + 20, 32)
            title:ShowWindow(target == "" and 0 or 1)
            edit:Resize(305 - title.width, 30)
            edit:SetOffset(110 + title.width, 3)
        end
    end
    local open_chat, set_title = e.CHAT_OPEN_INIT, e.CHAT_SET_TO_TITLENAME
    local function aligned()
        assert(parent_resizes == 0 and chat.width == 500 and chat.height == 36)
        assert(edit.y == 3 and edit.height == 30 and title.y == 2 and title.height == 32)
        assert(emoji.x == 458 and emoji.y == 0)
        for i, name in ipairs({"rd_chat_map", "rd_chat_pt", "rd_chat_bag"}) do
            local b = assert(chat.children[name], name)
            assert(b.visible == 1 and b.x == 353 + (i - 1) * 35 and b.y == 1 and b.height == 34)
            assert(edit.x + edit.width <= b.x - 4 and b.x + b.width < emoji.x)
        end
    end
    chat.props.recipient = "Whisper"
    function edit:GetLinkCount() return self.count or 0 end
    function edit:GetCursurLeftText() return self.text:sub(1, 2) end
    function edit:GetCursurRightText() return self.text:sub(3) end
    edit.AcquireFocus = noop
    local warnings, toggle = 0, 0
    ui.SysMsg = function() warnings = warnings + 1 end
    ui.MsgBox = ui.SysMsg
    ui.ToggleFrame = function(name) assert(name == "inventory") toggle = toggle + 1 end
    e.party = {ReqChangeProperty = t.forbid}
    local policy = {AllowLinkJoin = 0}
    local team = {GetObject = function() return policy end, info = {GetPartyID = function() return 45 end, name = "test"}}
    e.session.party.GetPartyInfo = function() return team end
    local map = t.frameset("map")
    map:add("map"):Resize(800, 600)
    map:add("my"):Resize(16, 16)
    e.GET_C_XY = function() return 42, 22 end
    e.geMapTable = {GetMapProp = function() return {MinimapPosToWorldPos = function(_, x, y, w, h)
        assert(x == 50 and y == 30 and w == 800 and h == 600)
        return {x = 230, y = 810}
    end} end}
    e.MAKE_LINK_MAP_TEXT = function(_, x, y) return "M" .. x .. "x" .. y end
    local ctrl, pops, linked = 0, 0, 0
    e.keyboard = {IsKeyPressed = function() return ctrl end}
    local cell = bag:add("fixed")
    local parent = bag:add("invFixedSlotset_1")
    function cell:GetParent() return parent end
    cell.icon = {GetInfo = function() return entries[1] end}
    e.session.GetInvItemByGuid = function(guid) assert(guid == "Ore") return entries[1] end
    e.LINK_ITEM_TEXT = function(entry) assert(entry == entries[1]) linked = linked + 1 end
    function bag:SetValue(v) assert(v == 0) pops = pops + 1 end
    if not e.TEST_HELPERS then
        e.LINK_PARTY_INVITE = function() edit.text = "dr{a SLP 45}aft" end
        e.LINK_MAP_POS = function(name, x, y) edit.text = "dr" .. e.MAKE_LINK_MAP_TEXT(name, x, y) .. "aft" end
        e.INVENTORY_OP_POP = function(f) f:SetValue(0) end
        e.INV_FIXED_IS_FIXED_SLOT = function(s) return s:GetParent().name:find("^invFixedSlotset_") end
    end
    local pop = e.INVENTORY_OP_POP
    press("switch_chat_new_btn")
    clean()
    aligned()
    assert(edit.width == 239 and edit.text == "draft")
    local _, result = e.CHAT_OPEN_INIT()
    if not e.TEST_HELPERS then assert(result == "opened") end
    aligned()
    assert(edit.width == 239)
    press("switch_chat_new_btn")
    assert(edit.width == 328 and not chat.children.rd_chat_pt and parent_resizes == 0)
    assert(e.CHAT_SET_TO_TITLENAME == set_title and e.CHAT_OPEN_INIT == open_chat)
    press("switch_chat_new_btn")
    for _, channel in ipairs({e.CT_WHISPER, e.CT_GROUP, e.CT_GUILD}) do
        e.CHAT_SET_TO_TITLENAME(channel, "Team")
        aligned()
        assert(edit.x == 170 and edit.width == 179 and recipient.text == "Team" and title.visible == 1)
        tick()
        tick()
        e.CHAT_SET_TO_TITLENAME(channel, string.rep("X", 20))
        assert(edit.x == 330 and edit.width == 85 and title.visible == 1)
        assert(not chat.children.rd_chat_map and not chat.children.rd_chat_pt and not chat.children.rd_chat_bag)
        tick()
        t.check_switch("chat_new_btn", "ON", true)
        e.CHAT_SET_TO_TITLENAME(channel, "")
        aligned()
        assert(edit.width == 239 and edit.x == 110 and title.visible == 0)
        assert(edit.text == "draft")
    end
    -- A smaller third-party edit size must survive pausing the feature.
    edit:Resize(180, 30)
    tick()
    press("switch_chat_new_btn")
    assert(edit.width == 180 and parent_resizes == 0)
    press("switch_chat_new_btn")
    aligned()
    assert(edit.width == 180)
    e.CHAT_SET_TO_TITLENAME(e.CT_WHISPER, "Team")
    aligned()
    assert(edit.width == 179 and edit.text == "draft")
    click(chat, "rd_chat_pt")
    assert(policy.AllowLinkJoin == 0 and warnings == 1 and edit.text == "draft")
    policy.AllowLinkJoin = 1
    click(chat, "rd_chat_pt")
    assert(edit.text:find("^dr{a SLP 45}") and edit.text:find("aft$"))
    aligned()
    assert(recipient.text == "Team" and edit.x == 170)
    edit.text = "draft"
    click(chat, "rd_chat_map")
    assert(edit.text == "drM230x810aft")
    if e.TEST_HELPERS then
        edit.count = 3
        click(chat, "rd_chat_pt")
        assert(warnings == 2 and edit.text == "drM230x810aft")
        edit.count = 0
    end
    e.session.GetMyHandle = function() return 902 end
    e.world.GetActorPos = function(handle) assert(handle == 902) return {x = 30, z = -22} end
    edit.text = "draft"
    click(chat, "rd_chat_map")
    assert(edit.text == "drM30x-22aft")
    click(chat, "rd_chat_bag")
    assert(toggle == 1 and chat.props.recipient == "Whisper" and #messages == 3)
    e.INVENTORY_OP_POP(bag, cell)
    assert(pops == 1 and linked == 1)
    ctrl = 1
    e.INVENTORY_OP_POP(bag, cell)
    ctrl, parent = 0, bag:add("classified")
    e.INVENTORY_OP_POP(bag, cell)
    parent, bag.props.CUSTOM_RBTN_SCP = bag.children.invFixedSlotset_1, "ITEMCRAFT_INV_RBTN"
    e.INVENTORY_OP_POP(bag, cell)
    bag.props.CUSTOM_RBTN_SCP, chat.visible = nil, 0
    e.INVENTORY_OP_POP(bag, cell)
    assert(pops == 5 and linked == 1)
    chat.visible = 1
    local tree = bag:add("inventoryGbox"):add("nx_tree_body")
    e.INVENTORY_OP_POP(bag, cell)
    assert(pops == 6 and linked == 1)
    tree.visible = 0
    bag.props.SLOT_APPLY_FUNC = "TARGET"
    e.INVENTORY_OP_POP(bag, cell)
    assert(pops == 7 and linked == 1)
    bag.props.SLOT_APPLY_FUNC = nil
    t.pause()
    assert(chat.width == 500 and not chat.children.rd_chat_map and e.CHAT_RBTN_POPUP == context)
    assert(edit.width == 245 and edit.x == 170 and title.y == 2 and edit.y == 3 and parent_resizes == 0)
    assert(e.CHAT_OPEN_INIT == open_chat and e.CHAT_SET_TO_TITLENAME == set_title)
    assert(e._PROCESS_MOVE_MAIN_POPUPCHAT_FRAME == drag and e.INVENTORY_OP_POP == pop)
    press("resume")
    clean()
    aligned()
    assert(edit.width == 179 and edit.text == "drM30x-22aft")

    local indun, sent = t.frameset("induninfo"), {}
    indun:Resize(1095, 610)
    local tab = indun:add("tab")
    function tab:GetSelectItemIndex() return self.index or 3 end
    local week, job, ready, blocked = 57, 1001, "waiting", true
    local snap = {rows = {{"Red", 1000}, {"Blue", 1990}}}
    local response = {{"Red", 1000}, {"Blue", 1500}, {"Lime", "9007199254740993"}}
    e.GET_JOB_LIST = function(base)
        if base == 1001 then return {{ClassID = 1001, Name = "Base"}, {ClassID = 1002, Name = "Guard"}} end
        if base == 2001 then return {{ClassID = 2001, Name = "Mage"}} end
        return {}
    end
    e.WEEKLY_BOSS_RANK_WEEKNUM_NUMBER = function() return week end
    e.INDUNINFO_WEEKLY_STATE = function() return ready, ready, snap, job end
    e.INDUNINFO_TRY_COMBAT_WEEKLY_RANK = function(w, key)
        assert(w == week)
        if blocked then return false end
        sent[#sent + 1] = key
        return true
    end
    e.session.weeklyboss = {
        GetRankInfoListSize = function() return #response end,
        GetRankInfoTeamName = function(i) return response[i+1][1] end,
        GetRankInfoDamage = function(i) return response[i+1][2] end
    }
    local function receive(key, w)
        e[t.events.WEEKLY_BOSS_UI_UPDATE](nil, "WEEKLY_BOSS_UI_UPDATE", tostring(key), w)
        tick()
        clean()
    end
    press("page_4")
    press("switch_boss_rank")
    t.check_switch("boss_rank", "ON", true)
    assert(not indun.children.rd_builds and #sent == 0)
    ready = "ready"
    tick()
    clean()
    click(indun, "rd_builds")
    local builds = assert(t.frames.mini_addons_rd_builds)
    local r = builds.children
    t.layout(builds)
    assert(r.team1.text:find("Blue") and r.progress.text:find("1 / 3") and #sent == 0)
    local draft = edit.text
    press("gear")
    for _, lang in ipairs({{"en", "Builds", "Insert party invite"}, {"auto", "ビルド集計", "PT 募集リンクを挿入"}}) do
        press("lang_" .. lang[1])
        tick()
        assert(indun.children.rd_builds.text:find(lang[2], 1, true))
        assert(chat.children.rd_chat_pt.tip:find(lang[3], 1, true) and edit.text == draft)
        assert(builds.visible == 1 and r.team1.text:find("Blue") and #sent == 0)
    end
    press("back")
    click(builds, "rd_tree")
    tick()
    assert(#sent == 0)
    blocked = false
    tick()
    assert(#sent == 1 and sent[1] == 1002)
    receive(1002, 56)
    receive(2001, 57)
    receive("", 0)
    assert(r.progress.text:find("1 / 3") and #sent == 1)
    receive(1002, 57)
    assert(r.progress.text:find("2 / 3") and #sent == 1 and r.rd_stop.visible == 0)
    assert(r.team1.text:find("Lime") and r.damage1.text:find("9,007,199,254,740,993"))
    assert(r.jobs3.text:find("Base / Guard") and not r.jobs2.text:find("Guard"))
    click(builds, "rd_all")
    tick()
    assert(sent[2] == 2001)
    response = {{"Gold", "9007199254740992"}}
    for i = 1, 120 do response[#response+1] = {"M" .. i, i} end
    receive(2001, 57)
    assert(r.progress.text:find("3 / 3") and r.team1.text:find("Lime") and r.team2.text:find("Gold"))
    assert(r.page.text:find("1 / 10"))
    click(builds, "rd_next")
    assert(r.page.text:find("2 / 10"))
    click(builds, "rd_prev")
    assert(r.page.text:find("1 / 10"))
    assert(#snap.rows == 2 and snap.rows[1][2] == 1000)
    local long_name = string.rep("長いチーム名", 6) .. "Z"
    week, snap = 58, {rows = {{"Yellow", 100}, {long_name, 80}}}
    tick()
    assert(builds.visible == 0)
    click(indun, "rd_builds")
    assert(r.progress.text:find("1 / 3") and r.team1.text:find("Yellow"))
    assert(r.team2.text:find("…") and r.team2.text:find("Z$") and r.team2.tip:find(long_name))
    assert(r.team2:GetTextWidth() <= r.team2.width)
    t.layout(builds)
    click(builds, "rd_all")
    tick()
    click(builds, "rd_stop")
    receive(1002, 58)
    assert(#sent == 3 and r.progress.text:find("1 / 3"))
    click(builds, "rd_all")
    tick()
    job, snap = 2001, {rows = {}}
    receive(1002, 58)
    assert(#sent == 4 and r.rd_stop.visible == 0 and r.progress.text:find("2 / 3"))
    click(builds, "rd_all")
    for _ = 1, 27 do tick() end
    assert(#sent == 5 and r.rd_stop.visible == 0 and r.progress.text:find("応答待ち終了"))
    click(builds, "rd_all")
    tick()
    tab.index = 2
    tick()
    receive(1002, 58)
    assert(builds.visible == 0 and indun.children.rd_builds.visible == 0 and #sent == 6)
    tab.index = 3
    tick()
    click(indun, "rd_builds")
    click(builds, "rd_all")
    tick()
    t.pause()
    receive(1002, 58)
    assert(builds.visible == 0 and not indun.children.rd_builds and #sent == 7)
    local loaded = vim.json.decode(t.disk[path])
    assert(loaded.party_ids == "13,68" and loaded.ui_scale == 115 and loaded.boss_rank)
    press("resume")
    press("page_6")
    press("switch_chat_new_btn")
    e.INVENTORY_OP_POP = function(f, c)
        pop(f, c)
        edit.text = edit.text .. "first"
    end
    press("switch_chat_new_btn")
    e.INVENTORY_OP_POP(bag, cell)
    assert(pops == 8 and linked == 1 and edit.text:find("first$"))
    local after = e.INVENTORY_OP_POP
    e.INVENTORY_OP_POP = function(...) return after(...) end
    tick()
    e.INVENTORY_OP_POP(bag, cell)
    assert(chat.width == 500 and pops == 9 and linked == 1)
    assert(edit.width == 245 and parent_resizes == 0 and not chat.children.rd_chat_pt)
    -- Remove the simulated outer hook before leaving this test session.
    e.INVENTORY_OP_POP = after
    e[t.events.BARRACK_GOSELECT]()
    tick()
    clean()
    assert(e.CHAT_RBTN_POPUP == context and e._PROCESS_MOVE_MAIN_POPUPCHAT_FRAME == drag)
    print("PASS chat frame height, recipient changes, link placement and width restoration")
    print("PASS recipe, option limits, chat placement, menus, links, weekly builds and v0.8 migration")
end
