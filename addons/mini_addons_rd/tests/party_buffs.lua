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
    -- Only the old client fixture provides the ShowIcon helper. Simulate
    -- modern class data that disagrees with ShowIcon in both directions.
    local legacy = type(env.IS_PARTY_INFO_SHOWICON) == "function"
    local lookup, available = env.GetClass, true
    if not legacy then
        defs[1].ShowIcon, defs[18].ShowIcon = "FALSE", "TRUE"
    end
    env.GetClass = function(kind, key)
        if kind ~= "party_buff_display" then return lookup(kind, key) end
        assert(not legacy)
        local id = tonumber(key:match("^buff(%d+)$"))
        if available and id and id ~= 18 and id ~= 19 then return {} end
        return nil
    end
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
            local x, y = ui.x, ui.y
            press("buff_details")
            local picker = t.frames.mini_addons_rd_buff_picker
            assert(picker and picker.visible == 1 and ui.visible == 0, t.errors[2])
            local details = picker.children
            assert(picker.width == math.floor(765 * pct / 100 + 0.5))
            assert(picker.height == math.floor(522 * pct / 100 + 0.5))
            assert(picker.x == math.floor((1920 - picker.width) / 2))
            assert(picker.y == math.floor((1080 - picker.height) / 2))
            t.layout(picker)
            assert(details.page.text:find("1 / 1", 1, true))
            assert(details.range.text:find("1–2 / 2", 1, true))
            assert(details.hint.visible == 1 and details.query.text == "")
            assert(details.buff_row_1.args[1] == "pick_2" and details.buff_row_2.args[1] == "pick_13")
            assert(not details.buff_row_3 or details.buff_row_3.visible == 0)
            for _, tab in ipairs({"buff_seen", "buff_selected", "buff_all"}) do
                press(tab)
                t.layout(picker)
                assert(details["caption_" .. tab].text:find("#ffe198") and details[tab].tip ~= "")
            end
            assert(details.range.text:find("1–17 / 17", 1, true))
            local left, right = details.buff_row_1, details.buff_row_13
            assert(left.x < right.x and left.y == right.y and right.args[1] == "pick_13")
            assert(right.children.check.checked == 1 and right.children.check.hit == 0)
            assert(left.children.title.text:find("Buff 01") and left.children.title.fixed == 1)
            assert(left.tip:find("Buff 01  #1", 1, true))
            t.layout(picker)
            details.query:SetText("[A]")
            env[details.query.typing]()
            assert(details.hint.visible == 0)
            env[details.query.events[env.ui.ENTERKEY]]()
            assert(details.buff_row_1.args[1] == "pick_22" and details.buff_row_2.visible == 0)
            press("buff_row_1")
            assert(vim.json.decode(disk[path]).party_ids == "2,13,22")
            press("buff_row_1")
            details.query:SetText("missing%[")
            press("search")
            assert(details.empty.visible == 1 and details.buff_row_1.visible == 0)
            t.layout(picker)
            press("clear")
            assert(details.query.text == "" and details.hint.visible == 1 and details.buff_row_17.visible == 1)
            press("back")
            assert(picker.visible == 0 and ui.visible == 1 and ui.x == x and ui.y == y)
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
    if not legacy then
        local before = disk[path]
        available = false
        t.tick()
        assert(base.visible == 1 and overlay.visible == 0 and debuff.visible == 1)
        press("buff_details")
        local controls = t.frames.mini_addons_rd_buff_picker.children
        assert(controls.empty.visible == 1 and controls.buff_row_1.visible == 0)
        press("back")
        available = true
        t.tick()
        assert(base.visible == 0 and overlay.visible == 1 and disk[path] == before)
        -- Old saved IDs that are now all excluded must not hide the party.
        local hidden = vim.json.decode(before)
        hidden.party_ids = "18,19,21,999"
        disk[path] = vim.json.encode(hidden)
        t.init()
        t.panel()
        redraw()
        assert(base.visible == 1 and overlay.visible == 0 and debuff.visible == 1)
        assert(vim.json.decode(disk[path]).party_ids == hidden.party_ids)
        disk[path] = before
        available = false
        t.init()
        t.panel()
        assert(base.visible == 1 and overlay.visible == 0)
        available = true
        redraw()
        assert(base.visible == 0 and overlay.visible == 1 and disk[path] == before)
    end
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
    local picker = t.frames.mini_addons_rd_buff_picker
    local details = picker.children
    press("buff_selected")
    press("buff_row_1")
    assert(details.buff_row_1.args[1] == "pick_2" and details.buff_row_1.children.check.checked == 0)
    assert(details.caption_buff_selected.text:find("(1)", 1, true) and details.buff_row_2.args[1] == "pick_13")
    press("buff_row_2")
    assert(base.visible == 1 and overlay.visible == 0)
    press("back")
    t.check_switch("party_buff", "ON", true)
    assert(vim.json.decode(disk[path]).party_ids == "")
    assert(disk[lua] == good and disk[fallback] == '{"4":1}')

    -- Remember only normal buffs on other members, without changing the filter.
    press("switch_party_buff")
    t.check_switch("party_buff", "OFF")
    local saved = disk[path]
    press("buff_details")
    press("buff_seen")
    assert(details.range.text:find("1–13 / 13", 1, true), details.range.text)
    assert(details.buff_row_1.args[1] == "pick_1" and details.buff_row_13.args[1] == "pick_13")
    ids = {22, 17, 18, 19, 20, 21}
    me.GetBuffCount = function() return 1 end
    me.GetBuffIDByIndex = function() return 16 end
    t.set_members({me, member})
    env[t.events.PARTY_BUFFLIST_UPDATE]()
    assert(not pending and details.buff_row_14.visible == 0)
    t.set_members({})
    press("buff_seen")
    assert(details.buff_row_14.args[1] == "pick_22" and details.buff_row_15.visible == 0)
    details.query:SetText("22")
    press("search")
    press("buff_selected")
    assert(details.empty.visible == 1)
    press("buff_seen")
    assert(details.query.text == "22" and details.buff_row_1.args[1] == "pick_22")
    press("back")
    assert(disk[path] == saved)
    t.pause()
    ids = {15}
    t.set_members({member})
    env[t.events.PARTY_BUFFLIST_UPDATE]()
    t.set_members({})
    press("resume")
    press("buff_details")
    press("buff_seen")
    assert(details.range.text:find("1–14 / 14", 1, true) and details.buff_row_14.args[1] == "pick_22")
    press("back")
    local old_session = env.session.GetMySession
    env.session.GetMySession = function() return {GetCID = function() return "994" end} end
    env[t.events.GAME_START]()
    t.panel()
    press("buff_details")
    press("buff_seen")
    assert(details.empty.visible == 1)
    t.set_members({member})
    env[t.events.PARTY_UPDATE]()
    t.set_members({})
    press("buff_seen")
    assert(details.buff_row_1.args[1] == "pick_15" and details.buff_row_2.visible == 0)
    env[t.events.BARRACK_GOSELECT]()
    press("buff_seen")
    assert(details.empty.visible == 1)
    press("back")
    env.session.GetMySession = old_session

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
    -- A saved selection outside the current list survives edits and imports.
    local file = t.root .. "878.json"
    first.party_ids = "2,13,18,999"
    disk[file] = vim.json.encode(first)
    t.init()
    t.panel()
    press("buff_details")
    assert(details.caption_buff_selected.text:find("(2)", 1, true))
    press("buff_row_1")
    assert(vim.json.decode(disk[file]).party_ids == "13,18,999")
    press("back")
    press("gear")
    press("import")
    press("buff_scope")
    press("apply")
    assert(vim.json.decode(disk[file]).party_ids == "2,13,18,999")
    local corrupt = vim.json.decode(disk[t.root .. "878.json"])
    corrupt.party_ids = "13,not-an-id"
    disk[t.root .. "878.json"] = vim.json.encode(corrupt)
    t.init()
    t.panel()
    t.check_switch("party_buff", "ON", true)
    t.check_switch("pt_info", "ON", true)
    press("buff_details")
    assert(details.caption_buff_selected.text:find("(0)", 1, true))
    press("back")
    -- Recycle a short caption for a long name with a distinguishing suffix.
    local selected, prefix = {}, "[ヒロイックスキル] " .. string.rep("同じ接頭辞", 5)
    for i = 1, 68 do
        selected[i] = 1000 + i
        define(selected[i], i <= 24 and string.format("0A%02d", i) or prefix .. string.format("末尾%02d", i))
    end
    for i = 1, 2333 do define(2000 + i, "Same name") end
    first.party_ids = table.concat(selected, ",")
    local getw, geth = env.ui.GetClientInitialWidth, env.ui.GetClientInitialHeight
    for _, pct in ipairs({100, 115, 130}) do
        first.ui_scale = pct
        disk[file] = vim.json.encode(first)
        local before = disk[file]
        t.init()
        t.panel()
        local ox, oy = ui.x, ui.y
        press("buff_details")
        assert(details.caption_buff_selected.text:find("(68)", 1, true))
        assert(details.page.text:find("1 / 3", 1, true) and details.range.text:find("1–24 / 68", 1, true))
        assert(details.prev.enabled == 0 and details.buff_row_13.args[1] == "pick_1013")
        local one = details.buff_row_1
        assert(one.children.title.text:find("A01"))
        press("next")
        t.layout(picker)
        local title = one.children.title
        assert(title.text:find("ヒロ") and title.text:find("…") and title.text:find("末尾25"))
        assert(title:GetTextWidth() <= title.width and one.tip:find(prefix .. "末尾25  #1025", 1, true))
        assert(details.buff_row_2.children.title.text:find("末尾26"))
        press("next")
        assert(details.page.text:find("3 / 3", 1, true) and details.range.text:find("49–68 / 68", 1, true))
        assert(details.next.enabled == 0 and details.buff_row_20.visible == 1 and details.buff_row_21.visible == 0)
        press("prev")
        press("prev")
        assert(title.text:find("A01") and not title.text:find("…"))
        press("buff_all")
        assert(details.page.text:find("1 / 101", 1, true) and details.page.fixed == 1)
        if pct == 115 then
            for i = 1, 100 do press("next") end
            assert(details.page.text:find("101 / 101", 1, true) and details.page:GetTextWidth() < details.page.width)
            assert(details.range.text:find("2401–2418 / 2418", 1, true))
            assert(details.range:GetTextWidth() < details.range.width)
        end
        details.query:SetText("sAmE nAmE")
        press("search")
        assert(one.tip:find("Same name  #2001", 1, true))
        assert(details.buff_row_2.tip:find("Same name  #2002", 1, true))
        press("clear")
        env.MINI_ADDONS_RD_ACTION(nil, nil, "buff_details")
        assert(t.frames.mini_addons_rd_buff_picker == picker and picker.visible == 1)
        picker:SetPos(-7, 2000)
        env[picker.events[env.ui.LBUTTONUP]](picker)
        assert(picker.x == 0 and picker.y == 1080 - picker.height)
        for _, viewport in ipairs({{800, 600}, {640, 480}, {320, 240}}) do
            local sw, sh = unpack(viewport)
            env.ui.GetClientInitialWidth = function() return sw end
            env.ui.GetClientInitialHeight = function() return sh end
            t.tick()
            assert(picker.visible == 1 and picker.width <= sw and picker.height <= sh, t.errors[2])
            t.layout(picker)
            if sw <= 640 then assert(details.divider.visible == 0 and details.buff_row_13.visible == 0) end
            assert(details.page:GetTextWidth() <= details.page.width)
            if details.range.visible == 1 then assert(details.range:GetTextWidth() <= details.range.width) end
        end
        env.ui.GetClientInitialWidth, env.ui.GetClientInitialHeight = getw, geth
        t.tick()
        assert(details.divider.visible == 1 and details.buff_row_24.visible == 1)
        env[t.events.ESCAPE_PRESSED]()
        env[t.events.ESCAPE_PRESSED]()
        assert(picker.visible == 0 and ui.visible == 1 and ui.x == ox and ui.y == oy)
        assert(disk[file] == before)
    end
    env.GetClass = lookup
    print("PASS party buff eligibility and saved IDs: " .. (legacy and "legacy ShowIcon" or "party_buff_display"))
    print("PASS party buff picker, 68 selections, 101 pages, narrow layouts and session history")
    print("PASS party buff filter, import formats, search and restoration")
end
