-- Drive both the native Japanese client renderer (when supplied) and the RD
-- observer. All IDs, settings, member handles and names here are synthetic.
return function(t)
    local env, disk, ui, press = t.env, t.disk, t.ui, t.press
    local defs, list = {}, {}
    local function define(id, name)
        local cls = {ClassID = id, Name = name, Icon = "test" .. id,
            ClassName = "buff" .. id, ShowIcon = "TRUE", Group1 = "Buff"}
        defs[id], list[#list + 1] = cls, cls
        return cls
    end
    for i = 1, 16 do define(i, string.format("Buff %02d", i)) end
    define(17, "Venom").Group1 = "Debuff"
    define(18, "Self").ShowIcon = "ONLYMYPC"
    define(19, "Hidden").ShowIcon = "FALSE"
    define(20, "Level").ClassName = "TeamLevel"
    define(21, "Iconless").Icon = "None"
    define(22, "加護 [A]")
    env.dictionary = {ReplaceDicIDInCompStr = function(s) return s end}
    local by_type = env.GetClassByType
    env.GetClassByType = function(kind, k)
        if kind == "Buff" then return defs[k] end
        return by_type(kind, k)
    end
    env.GetClassList = function(kind) assert(kind == "Buff") return list, #list end
    env.GetClassByIndexFromList = function(classes, i) return classes[i + 1] end
    env.GET_BUFF_ICON_NAME = function(cls) return "icon_" .. cls.Icon end
    env.IS_PARTY_INFO_SHOWICON = env.IS_PARTY_INFO_SHOWICON or function(flag) return flag == "TRUE" end
    env.BoolToNumber = function(b) return b and 1 or 0 end
    env.CreateIcon = function(slot)
        local icon = {}
        function icon:Set(image, category, id) self.image, self.id = image, id end
        function icon:SetDrawCoolTimeText(n) self.seconds = n end
        function icon:SetTooltipArg(handle, id) self.handle, self.tooltip = handle, id end
        function icon:SetTooltipType(kind) assert(kind == "buff") end
        slot.icon = icon
        return icon
    end

    local function slotset(row, name, count)
        local s = row:add(name)
        s.x, s.y, s.cols, s.size, s.spacing = 232, 9, 6, 28, 4
        function s:GetSlotCount() return count end
        function s:GetSlotByIndex(i) return self:CreateOrGetControl("slot", "s" .. i, 0, 0, self.size, self.size) end
        function s:GetCol() return self.cols end
        function s:SetColRow(n) self.cols = n end
        function s:SetSpc(n) self.spacing = n end
        function s:SetSlotSize(n) self.size = n end
        function s:GetSlotWidth() return self.size end
        s.GetSlotHeight = s.GetSlotWidth
        function s:GetSpcX() return self.spacing end
        s.GetSpcY = s.GetSpcX
        return s
    end

    local original = "../addons/mini_addons/"
    local orig, json = original .. "877_1.json", original .. "buffs.json"
    local path = t.root .. "877.json"
    local p = "../addons/_nexus_addons_p/877/mini_addons"
    local pfile, lua, fallback = p .. ".json", p .. "_buffs.lua", p .. "_buffs.json"
    disk[orig] = '{"party_buff":1,"auto_zoom":1,"auto_cast":1,"pt_info":0}'
    disk[json] = '{"1":0,"2":1,"13":1,"17":1,"18":1,"19":1,"20":1,"21":1,"999":1}'
    disk[pfile] = '{"party_buff":1,"pt_info":0}'
    disk[lua] = 'return {\r\n["2"]=1, ["13"]=1, ["17"]=1, ["1"]=0,\r\n}'
    disk[fallback] = '{"4":1}'
    local previous = {version = 2, paused = false, zoom = 410, x = 1510, y = 850, cast_991 = 1}
    for k in pairs(t.allowed) do previous[k] = k == "pt_info" or k == "party_info" end
    for _, country in ipairs({"Japanese", "kr", "English"}) do
        for _, pct in ipairs({100, 115, 130}) do
            previous.ui_scale = pct
            disk[path] = vim.json.encode(previous)
            local snapshot = disk[path]
            t.login("877", country)
            t.init()
            t.panel()
            t.check_switch("party_buff", "OFF")
            press("gear")
            press("import")
            press("first")
            local review = ui.children.review.children
            t.layout(ui)
            assert(review.counts.text:gsub("{[^}]*}", ""):match("2%D+6"), review.counts.text)
            assert(review.summary.text:find("(2)", 1, true))
            press("buff_everything")
            assert(review.summary.text:find("(5)", 1, true))
            press("buff_scope")
            press("cancel")
            assert(disk[path] == snapshot)
            press("import")
            press("second")
            assert(review.counts.text:gsub("{[^}]*}", ""):match("2%D+1"), review.counts.text)
            t.fail(true)
            press("apply")
            assert(ui.children.review.visible == 1 and disk[path] == snapshot)
            t.fail(false)
            press("apply")
            local after = vim.json.decode(disk[path])
            assert(after.party_ids == "2,13" and after.party_buff)
            for k, v in pairs(previous) do assert(after[k] == v, k) end
            t.check_switch("party_buff", "ON", true)
            press("buff_details")
            local details = ui.children.buffs.children
            t.layout(ui)
            assert(details.page.text:find("1 / 3", 1, true))
            press("next")
            assert(details.page.text:find("2 / 3", 1, true))
            press("prev")
            press("buff_selected")
            assert(details.buff_row_1.args[1] == "pick_2" and details.buff_row_2.args[1] == "pick_13")
            assert(details.buff_row_3.visible == 0)
            press("buff_all")
            details.query:SetText("[A]")
            env[details.query.events[env.ui.ENTERKEY]]()
            assert(details.buff_row_1.args[1] == "pick_22" and details.buff_row_2.visible == 0)
            press("buff_row_1")
            assert(vim.json.decode(disk[path]).party_ids == "2,13,22")
            press("buff_row_1")
            details.query:SetText("missing%[")
            press("search")
            assert(details.empty.visible == 1 and details.buff_row_1.visible == 0)
            t.layout(ui)
            press("back")
            t.layout(ui)
            assert(ui.children.options.children.buff_details.visible == 1)
        end
    end

    -- P's Lua takes precedence. Never evaluate expressions or silently fall back
    -- to stale JSON after a damaged file is found.
    local good = disk[lua]
    for _, bad in ipairs({'return {["1"]=1} os.remove("x")', 'return {["2"]=1,["2"]=0}',
        'return {["13"]=1,["2"]=true}', 'return {["2"]=1,["13"]=0.5}', 'return {["2"]=0}'}) do
        disk[lua] = bad
        press("gear")
        press("import")
        press("second")
        local before = disk[path]
        press("buff_scope")
        assert(ui.children.review.children.apply.visible == 0)
        press("cancel")
        press("back")
        assert(before == disk[path])
    end
    disk[lua] = nil
    press("gear")
    press("import")
    press("second")
    press("buff_scope")
    press("apply")
    assert(vim.json.decode(disk[path]).party_ids == "4")
    disk[lua] = good
    press("gear")
    press("import")
    press("first")
    press("buff_scope")
    press("apply")
    assert(vim.json.decode(disk[path]).party_ids == "2,13")

    local party = t.frameset("partyinfo")
    local row = party:add("PTINFO_B")
    party.width, party.height = 468, 130
    party.GetOriginalWidth = function() return 468 end
    party.GetChildByIndex = function() return row end
    row:add("hp")
    row:add("sp").height = 45
    row:add("lvbox").x = 76
    for _, key in ipairs({"debuffBg", "debuffLine", "debuffMark"}) do row:add(key):Resize(8, 8) end
    local base, debuff = slotset(row, "buffList", 12), slotset(row, "debuffList", 24)
    local ids, over, ms = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 17}, 4, 9123
    local channel, zone = 1, 2
    local member = {
        GetAID = function() return "B" end, GetMapID = function() return zone end,
        GetChannel = function() return channel end, GetHandle = function() return 913 end,
        GetBuffCount = function() return #ids end, ResetBuff = function() end,
        GetBuffIDByIndex = function(_, i) return ids[i + 1] end,
        GetBuffTimeByIndex = function() return ms end, GetBuffOverByIndex = function() return over end
    }
    local me = {GetMapID = function() return 2 end, GetChannel = function() return 1 end,
        GetAID = function() return "877" end}
    env.session.party.GetMyPartyObj = function() return me end
    t.set_members({me, member})
    local pending
    function ui:RunUpdateScript(callback, delay)
        assert(not pending and delay > 0 and delay < 0.5)
        pending = callback
    end
    function ui:StopUpdateScript(callback)
        if pending == callback then pending = nil end
    end
    local function flush()
        local callback = assert(pending)
        pending = nil
        assert(env[callback]() == 0 and not pending)
    end
    local function redraw()
        env[t.events.PARTY_UPDATE]()
        if env.TEST_STOCK_PARTY_BUFFS then
            env.TEST_STOCK_PARTY_BUFFS(row, member, me)
        else
            base:Resize(188, 60)
            base:ShowWindow(#ids > 1 and 1 or 0)
            debuff:Resize(28, 28)
            debuff:ShowWindow(1)
        end
        local x, y, w, h = debuff.x, debuff.y, debuff.width, debuff.height
        env[t.events.PARTY_BUFFLIST_UPDATE]()
        flush()
        assert(debuff.x == x and debuff.y == y and debuff.width == w and debuff.height == h)
        assert(debuff.visible == 1 and row.height == 78)
        if env.TEST_STOCK_PARTY_BUFFS then assert(debuff:GetSlotByIndex(0).icon.id == 17) end
    end
    t.init()
    t.panel()
    redraw()
    t.tick()
    t.check_switch("party_buff", "ON")
    assert(row.children.rd_location.text:find("CH 2"))
    local overlay = assert(row.children.rd_party_buffs)
    local a, b = overlay.children.rd_buff_1, overlay.children.rd_buff_2
    assert(base.visible == 0 and overlay.visible == 1 and a.icon.id == 2 and b.icon.id == 13)
    assert(a.x == 0 and b.x == a.width + base.spacing and b.width == base.size)
    assert(a.icon.tooltip == 2 and a.icon.seconds == 9 and b.icon.handle == "913")
    assert(b.children.partyStack.children.stack.text == 4)
    assert(party.width == 232 + overlay.width + 12)
    if env.TEST_STOCK_PARTY_BUFFS then
        assert(base:GetSlotByIndex(11).icon.id == 12 and a.width == 17)
        assert(overlay.y + overlay.height <= debuff.y)
    end
    ids, over, ms, channel = {3, 13, 17}, 1, 3210, 2
    redraw()
    assert(a.icon.id == 13 and a.icon.seconds == 3 and a.icon.handle == "0")
    assert(a.children.partyStack.visible == 0 and b.visible == 0 and overlay.width == base.size)
    channel, zone = 1, 9
    redraw()
    assert(a.icon.handle == "0")
    base.width = 1
    t.tick()
    assert(base.visible == 1 and overlay.visible == 0)
    redraw()
    assert(base.visible == 0 and overlay.visible == 1)
    env[t.events.PARTY_BUFFLIST_UPDATE]()
    t.pause()
    assert(not pending and env.MINI_ADDONS_RD_PARTY_DRAW() == 0)
    assert(base.visible == 1 and overlay.visible == 0 and party.width == 468)
    press("resume")
    assert(base.visible == 0 and overlay.visible == 1)
    press("switch_party_buff")
    assert(base.visible == 1 and overlay.visible == 0)
    press("switch_party_buff")
    ids = {1, 17}
    redraw()
    assert(overlay.visible == 0 and base.visible == 0)
    ids = {17}
    redraw()
    assert(overlay.visible == 0 and base.visible == 0)
    ids = {3, 2, 17}
    redraw()
    assert(overlay.visible == 1 and base.visible == 0)
    t.set_members({})
    env[t.events.PARTY_UPDATE]()
    flush()
    assert(base.visible == 1 and overlay.visible == 0)
    t.set_members({member})
    redraw()
    row.children.hp.visible = 0
    env[t.events.PARTY_INST_UPDATE]()
    flush()
    assert(overlay.visible == 0)
    row.children.hp.visible = 1
    redraw()
    press("buff_details")
    press("buff_selected")
    press("buff_row_1")
    press("buff_row_1")
    assert(base.visible == 1 and overlay.visible == 0)
    press("back")
    t.check_switch("party_buff", "ON", true)
    assert(vim.json.decode(disk[path]).party_ids == "")
    assert(disk[lua] == good and disk[fallback] == '{"4":1}')

    -- First-use import combines the selection with the original switches.
    t.set_members({})
    t.login("878", "Japanese")
    disk[original .. "878_1.json"] = '{"party_buff":1,"pt_info":1}'
    t.init()
    t.panel()
    press("second")
    assert(ui.children.review.children.buff_scope.visible == 0)
    press("apply")
    local first = vim.json.decode(disk[t.root .. "878.json"])
    assert(first.party_ids == "2,13" and first.party_buff and first.pt_info)
    local corrupt = vim.json.decode(disk[t.root .. "878.json"])
    corrupt.party_ids = "13,not-an-id"
    disk[t.root .. "878.json"] = vim.json.encode(corrupt)
    t.init()
    t.panel()
    t.check_switch("party_buff", "ON", true)
    t.check_switch("pt_info", "ON", true)
    press("buff_details")
    assert(ui.children.buffs.children.buff_selected.text:find("(0)", 1, true))
    press("back")
    print("PASS party buff filter, import formats, search and restoration")
end
