-- A simulated character, two weapon lines, and asynchronous inventory responses.
local hud = ...
local function noop() end
local slots = {"RH", "LH", "RH_SUB", "LH_SUB", "SHIRT", "PANTS", "GLOVES", "BOOTS",
    "SHOULDER", "BELT", "RING1", "RING2", "NECK"}
local A, N = "90071992547409921", "90071992547409922"
local function gear(id, slot, cls)
    return {id = id, invIndex = tonumber(id:sub(-3)), type = 123,
        GetIESID = function(self) return self.id end, GetObject = function(self) return self end,
        DefaultEqpSlot = slot, ClassName = cls or slot, Name = cls or slot}
end

local function window(name)
    local f = {name = name, children = {}, order = {}, visible = 1, x = 0, y = 0, events = {}, args = {}}
    function f:GetChild(key) return self.children[key] end
    function f:GetChildCount() return #self.order end
    function f:GetChildByIndex(i) return self.order[i + 1] end
    function f:CreateOrGetControl(kind, key)
        if not self.children[key] then
            self.children[key] = window(key)
            self.children[key].kind = kind
            self.order[#self.order + 1] = self.children[key]
        end
        assert(self.children[key].kind == kind, key)
        return self.children[key]
    end
    function f:GetName() return self.name end
    function f:SetEventScript(ev, fn) self.events[ev] = fn end
    function f:SetEventScriptArgString(ev, arg) self.args[ev] = arg end
    function f:SetSkinName(skin) self.skin = skin end
    function f:EnableDrawFrame(value) self.draw = value end
    function f:EnableScrollBar(value) self.scrollbar = value end
    function f:SetText(v) self.text = v end
    function f:GetText() return self.text end
    function f:GetWidth() return self.w end
    function f:GetHeight() return self.h end
    function f:SetImage(key) self.image = key end
    function f:SetColorTone(tone) self.tone = tone end
    function f:SetCheck(v) self.checked = v end
    function f:SetEnable(value) self.enabled = value end
    function f:EnableHitTest(value) self.hit = value end
    function f:SetTextTooltip(value) self.tooltip = value end
    function f:Resize(w, h) self.w, self.h = w, h end
    function f:SetMargin(x, y) self.left, self.top = x, y end
    function f:SetOffset(x, y) self.x, self.y = x, y end
    function f:SetPos(x, y) self.x, self.y = x, y end
    function f:GetX() return self.x end
    function f:GetY() return self.y end
    function f:IsVisible() return self.visible end
    function f:ShowWindow(v) self.visible = v end
    function f:EnableMove(v) self.move = v end
    function f:SetUpdateScript(v) self.update = v end
    function f:EnableHideUpdate(v) self.update_hidden = v end
    function f:SetLayerLevel(value) self.layer = value end
    for _, k in ipairs({"SetTitleBarSkin","SetGravity","EnableHittestFrame",
        "SetEnableStretch","Start","AdjustFontSizeByWidth"}) do
        f[k] = noop
    end
    return f
end

local function list(items)
    local guids, entries = {}, {}
    for _, e in pairs(items) do guids[#guids + 1], entries[e.id] = e.id, e end
    local ids = {Count = function() return #guids end, Get = function(_, i) return guids[i + 1] end}
    return {Count = ids.Count, GetGuidList = function() return ids end,
        GetItemByGuid = function(_, id) return entries[id] end}
end

local function mock(source, names, json, client, saved)
    local s = saved or {disk = {}, cid = "100", time = 100, map = "town", line = 1, battle = 0,
        stats = {HP = 42, maxHP = 100}, bag = {}, worn = {}, requests = {}, removed = {}, notices = {}, sound = 0}
    if not saved then
        for i, slot in ipairs(slots) do
            local e = gear(tostring(1000 + i), slot)
            if i <= 5 then e.RandomOption_1 = "vakarine_bless" end
            e.RandomOption_2, e.RandomOptionValue_2 = "revenge", 3
            s.worn[slot] = e
        end
        s.worn.NECK = gear(A, "NECK", "NECK04_103")
        s.bag[N] = gear(N, "NECK", "Regular")
    end
    local env = setmetatable({ADDONS = {}}, {__index = _G})
    env._G = env
    local frames, messages, bar = {}, {}, window("vakarineswitch")
    bar.layer = hud
    for _, name in ipairs(names) do bar:CreateOrGetControl(nil, name) end
    s.env, s.frames, s.bar = env, frames, bar
    s.log_access = s.log_access or 0
    env.print = function(err)
        s.log_access = s.log_access + 1
        if not s.readonly then error(err) end
        s.printed = err
    end
    local diagnostics = "../addons/vakarineswitch/diagnostic.log"
    local previous = "../addons/vakarineswitch/diagnostic.previous.log"
    env.io = {open = function(path, mode)
        if path:match("%.log$") then s.log_access = s.log_access + 1 end
        if path == diagnostics then
            assert(mode == "ab")
            if s.readonly or s.no_diagnostics then return nil, "Read-only", 13 end
            return {seek = function(_, whence)
                assert(whence == "end")
                return #(s.diagnostic or "")
            end, write = function(_, data)
                s.diagnostic = (s.diagnostic or "") .. data
                return true
            end, close = function() return true end}
        end
        if path == "../addons/vakarineswitch/errors.log" then
            assert(mode == "a")
            if s.readonly then return nil, "Read-only", 13 end
            return {write = function(_, data)
                s.log = (s.log or "") .. data
                return true
            end, close = function() return true end}
        end
        assert(path == "../addons/vakarineswitch/layout.json"
            or path:match("^%.%./addons/vakarineswitch/%w+_%d+%.json$"))
        local key = path:match("/([^/]+)$")
        if mode == "r" then
            if not s.disk[key] then return nil, "Missing", 2 end
            return {read = function() return s.disk[key] end, close = noop}
        end
        assert(mode == "w")
        if s.readonly or s.block_write == key then return nil, "Read-only", 13 end
        return {write = function(_, data) s.disk[key] = data; return true end, close = function() return true end}
    end}
    env.require = function(key) assert(key == "json_imc"); return json or vim.json end
    env.os = {time = function() return math.floor(s.time) end}
    env.os.remove = function(name)
        s.log_access = s.log_access + 1
        assert(name == previous)
        s.previous = nil
        return true
    end
    env.os.rename = function(from, to)
        s.log_access = s.log_access + 1
        assert(from == diagnostics and to == previous and not s.previous)
        if s.fail_rotation then return nil, "Access denied" end
        s.previous, s.diagnostic = s.diagnostic, nil
        return true
    end
    env.imcTime = {GetAppTime = function() return s.time end}
    env.imcSound = {PlaySoundEvent = function(event)
        assert(event == "quest_ui_alarm_2")
        s.sound = s.sound + 1
    end}
    env.option = {GetCurrentCountry = function() return s.country or "Japanese" end}
    env.mouse = {IsLBtnPressed = function() return s.dragging and 1 or 0 end}
    env.ui = {LBUTTONUP = 1, RBUTTONUP = 2, RBUTTONDOWN = 3, MOUSEON = 4, MOUSEOFF = 5, LBUTTONDOWN = 6,
        IsImageExist = function(name) return (name == "btn_worldmap_zoomin" or name == "btn_worldmap_zoomout") and 1 or 0 end,
        GetClientInitialWidth = function() return s.width or 800 end,
        GetClientInitialHeight = function() return s.height or 600 end,
        GetSceneWidth = function() return s.scene_width or s.width or 800 end,
        GetSceneHeight = function() return s.scene_height or s.height or 600 end,
        GetFrame = function(k) return frames[k] end,
        CreateNewFrame = function(_, k) frames[k] = window(k); return frames[k] end,
        SysMsg = function(text) s.notices[#s.notices + 1] = text end}
    env.AUTO_CAST = noop
    env.dic = {getTranslatedStr = function(n) return n end}
    env.GET_CHILD = function(f, key) return assert(f:GetChild(key), key) end
    env.GetMyPCObject = function() return s end
    env.GetIES = function(e) return e end
    env.GetExProp = function() return 0 end
    env.TryGetProp = function(e, key, fallback) return e[key] or fallback end
    env.ScpArgMsg = function(k) return k end
    env.shared_item_goddess_icor = {get_max_option_count = function() return 2 end}
    env.GET_SPECIAL_OPTION_VALUE = function() return s.revenge or 100 end
    env.IsBattleState = function() return s.battle end
    env.BEING_TRADING_STATE = function() return false end
    env.CHECK_EQUIPABLE = function() return "OK" end
    env.INV_USER_SLOT_LIMIT = 100
    env.info = {GetStat = function() return s.stats end,
        GetBuff = function(handle, id) if handle == 7 and s.buff == id then return {} end end}
    env.packet = {ReqRemoveBuff = function(id) s.removed[#s.removed + 1] = id end}
    env.GetClassByType = function(_, id)
        return {ClassName = s.buff_name or ({[4139]="Drug_Heal100HP_Dot",[4724]="Drug_Heal100HP_Dot2"})[id],
            UserRemove = s.removable or "YES"}
    end
    env.GetClass = function(_, map)
        if map == "town" then return {MapType = "City"} end
        if map == "field" then return {MapType = "Field"} end
        return {MapType = "Instance", Keyword = ({raid = "IsRaidField;NoTrade", jsr = "FieldBossMap",
            weekly = "WeeklyBossMap"})[map] or "Mission"}
    end
    env.GetClassByStrProp = function(_, _, name)
        if name == "earring" then return {DungeonType = "EarringRaid"} end
    end
    env.quickslot = {GetActiveWeaponLine = function() return s.line end}
    -- The inventory target and active combat line are independent.
    env.INV_EQUIP_FRAME_NAME = "inventory_old"
    local equipment = window(env.INV_EQUIP_FRAME_NAME)
    frames.inventory_old = equipment
    s.selected = s.selected or 1
    function equipment:GetUserIValue(key)
        assert(key == "CURRENT_WEAPON_INDEX")
        return s.selected
    end
    function equipment:SetUserValue(key, index)
        assert(key == "CURRENT_WEAPON_INDEX")
        s.selections = (s.selections or 0) + 1
        if not s.refuse_selection then s.selected = index end
    end
    equipment.GetUserConfig = noop
    env.GET_CHILD_RECURSIVELY = function(_, k) return window(k) end
    env.DO_WEAPON_SLOT_CHANGE = function(frame, index) frame:SetUserValue("CURRENT_WEAPON_INDEX", index) end
    local function by_index(i)
        for _, e in pairs(s.bag) do if e.invIndex == i then return e end end
    end
    env.session = {GetMapName = function() return s.map end, GetMyHandle = function() return 7 end,
        GetMySession = function() return {GetCID = function() return s.cid end} end,
        GetInvItem = by_index, GetInvItemList = function() return list(s.bag) end,
        GetInvItemByGuid = function(id) return s.bag[id] end,
        GetEquipItemList = function() return list(s.worn) end,
        GetEquipItemBySpot = function(index) return s.worn[slots[index]] end}
    local function request(slot, id)
        assert(not s.pending, "Overlapping requests")
        assert(s.battle == 0 or (s.manual_neck and slot == "NECK" and id ~= ""),
            "Unexpected equipment request while the battle flag was set")
        local set = ({RH = 1, LH = 1, RH_SUB = 2, LH_SUB = 2})[slot]
        if set then assert(s.selected == set, "Wrong weapon target for " .. slot) end
        local op = {slot = slot, id = id, selected = s.selected}
        s.requests[#s.requests + 1] = op
        if id ~= s.reject then s.pending = op end
    end
    env.item = {GetEquipSpotNum = function(slot)
        for index, name in ipairs(slots) do if name == slot then return index end end
        return -1
    end, UnEquip = function(index) request(slots[index], "") end}
    env.ITEM_EQUIP = function(index, slot) request(slot, by_index(index).id) end
    env.RunStringScript = function(script)
        local slot, index = script:match('^item%.Equip%("([%w_]+)", (%d+)%)$')
        assert(slot, script)
        request(slot, by_index(tonumber(index)).id)
    end
    if client then setfenv(assert(loadstring(client)), env)() end
    setfenv(assert(loadstring(source)), env)()
    function s.init()
        env.VAKARINESWITCH_ON_INIT({RegisterMsg = function(_, k, fn) messages[k] = fn end}, bar)
    end
    function s.destroy(name)
        local f = assert(frames[name], name)
        frames[name] = nil
        -- The Lua reference survives, but the game has destroyed the native frame.
        local function invalid() error("Invalid UI object") end
        for key in pairs(f) do f[key] = nil end
        setmetatable(f, {__index = invalid, __newindex = invalid})
    end
    s.init()
    function s.event(msg, id, text)
        env[messages[msg]](bar, msg, text or "", id)
        assert(bar.layer == hud)
    end
    function s.tick(dt)
        s.time = s.time + (dt or 0.05)
        if bar.visible == 0 and bar.children.addontimer.update_hidden ~= 1 then return end
        env[bar.children.addontimer.update]()
    end
    function s.remove(slot, delay)
        local old = assert(s.worn[slot], "Duplicate removal of " .. slot)
        s.worn[slot] = nil
        if delay then s.delayed = old else s.bag[old.id] = old end
    end
    function s.ack()
        local op = assert(s.pending)
        s.pending = nil
        if s.worn[op.slot] or op.id == "" then s.remove(op.slot) end
        if op.id ~= "" then
            s.worn[op.slot] = assert(s.bag[op.id])
            s.bag[op.id] = nil
        elseif s.linked and (op.slot == "RH_SUB" or op.slot == "LH_SUB") then
            local other = op.slot == "RH_SUB" and "LH_SUB" or "RH_SUB"
            if s.worn[other] then s.remove(other, s.delay_partner) end
        end
        s.event("EQUIP_ITEM_LIST_GET")
        s.tick()
    end
    function s.complete()
        local idle = 0
        for _ = 1, 90 do
            if s.pending then idle = 0; s.ack()
            else idle = idle + 1; s.tick(0.1) end
            if idle >= 4 then return end
        end
        error("Operation did not finish")
    end
    function s.advance(seconds, acknowledge)
        for _ = 1, math.floor(seconds * 20 + 0.5) do
            if acknowledge and s.pending then s.ack() else s.tick() end
        end
    end
    function s.until_request(slot, id)
        for _ = 1, 80 do
            if s.pending and s.pending.slot == slot and s.pending.id == id then return end
            if s.pending then s.ack() else s.tick(0.1) end
        end
        error("Missing request for " .. slot)
    end
    function s.click(name, frame, event)
        local f = frame or bar
        local c = assert(f.children[name], name)
        if frame then
            assert(f.visible == 1 and c.visible == 1 and c.hit ~= 0, name)
            if c.enabled == 0 then return end
        end
        env[assert(c.events[event or 1])](f, c, c.args[event or 1])
    end
    function s.panel()
        local p = frames.vakarineswitch_options
        if not p or p.visible == 0 then
            s.time = s.time + 0.2
            s.click("hp", nil, env.ui.RBUTTONDOWN)
        end
        p = assert(frames.vakarineswitch_options, s.log)
        assert(p.visible == 1, s.log)
        assert(p.layer == hud + 1 and bar.layer == hud)
        return p
    end
    function s.option(key)
        local p = s.panel()
        if not p.children[key] or p.children[key].visible == 0 then
            if key == "register" or key == "forget" then s.click("necklaces", p)
            else
                for _, name in ipairs(slots) do if key == name then s.click("slots", p) end end
            end
        end
        s.click(key, p)
    end
    function s.resize(scale)
        local p = s.panel()
        local width = 320 * scale / 100
        for _ = 1, 2 do
            if p.w == width then break end
            s.option(p.w < width and "larger" or "smaller")
        end
        assert(p.visible == 1 and p.w == width, s.log or "Unexpected settings width")
    end
    function s.move(map, defer)
        s.event("MOVE_ZONE")
        s.map = map
        s.event("GAME_START")
        s.event("ZONE_ENTER_COMPLETE")
        if not defer then s.event("GAME_START_3SEC") end
        s.tick(0.3)
    end
    function s.result(text)
        local f = assert(frames.vakarineswitch_notice)
        assert(f.layer == hud + 1 and f.hit == 0 and bar.layer == hud)
        local v = f.children.result.text
        assert(f.visible == 1 and v:find(text, 1, true), v .. " expected " .. text)
    end
    s.event("GAME_START")
    if not s.defer_start then s.event("GAME_START_3SEC") end
    s.tick()
    return s
end

return function(source, names, json, client, lock_samples)
    local function start(existing) return mock(source, names, json, client, existing) end
    local function start_logged(s)
        s = s or start()
        s.option("diagnostics")
        assert(s.panel().children.diagnosticsTrack.checked == 1)
        s.option("close")
        return s
    end
    local codec = json or vim.json
    local function wearing_regular()
        local s = start()
        s.worn.NECK, s.bag[A], s.bag[N] = s.bag[N], s.worn.NECK, nil
        return s
    end
    local function check_active(s, expected, paused)
        local c = s.bar.children
        for _, key in ipairs({"gear", "neck"}) do
            local rim, bg, icon = c[key .. "Rim"], c[key .. "bg"], c[key .. "Icon"]
            assert((rim.tone == "FFD08AFF") == (key == expected and not paused), key .. " rim")
            assert((bg.tone == "FF58327E") == (key == expected and not paused), key .. " background")
            local tip = c[key].tooltip
            local busy = s.country == "English" and "Cannot cancel" or "取消不可"
            assert((tip:find(busy, 1, true) ~= nil) == (key == expected), tip)
            if key == expected then
                if paused then
                    assert(rim.tone == "FF49E3EE" and bg.tone == "FF247487")
                    assert(tip:find(s.country == "English" and "resume" or "再開", 1, true))
                end
                assert(icon.tone == "FFFFFFFF" and icon.w + 2 == bg.w and icon.x == bg.x + 1)
                assert(icon.y == bg.y + 1 and rim.w == c[key].w and rim.w - bg.w >= 6)
                assert(icon.hit == 0 and bg.hit == 0 and rim.hit == 0)
            end
        end
        assert(c.potRim.tone ~= "FFD08AFF" and c.potbg.tone == "FF40484C")
    end
    for _, country in ipairs({"Japanese", "English"}) do
        for _, size in ipairs({100, 115, 130}) do
            for _, key in ipairs({"gear", "neck"}) do
                local s = start()
                s.country = country
                s.init()
                s.resize(size); s.option("close")
                local c = s.bar.children
                local tip, width = c[key].tooltip, c[key .. "Icon"].w
                s.click(key)
                assert(s.pending and #s.requests == 1)
                check_active(s, key)
                for _, event in ipairs({s.env.ui.MOUSEOFF, s.env.ui.MOUSEON, s.env.ui.LBUTTONDOWN}) do
                    s.click(key, nil, event)
                    check_active(s, key)
                end
                s.click(key); s.tick(0.8); s.event("CHANGE_RESOLUTION")
                check_active(s, key)
                s.init(); check_active(s, key)
                assert(#s.requests == 1)
                s.until_request("NECK", A)
                check_active(s, key)
                s.ack()
                check_active(s)
                assert(c[key].tooltip == tip and c[key .. "Icon"].w == width)
                assert(c[key .. "Rim"].tone == "FFC5A269" and c[key .. "bg"].tone == "FFFAF6EC")
                assert(#s.requests == (key == "gear" and 26 or 2) and not s.log)
            end
        end
    end
    do
        local s = start()
        s.option("confirm_always"); s.option("close")
        s.click("gear"); check_active(s)
        assert(s.bar.children.gearRim.tone == "FFFFD52E" and #s.requests == 0)
        s.click("gear"); check_active(s, "gear")
        s.event("MOVE_ZONE"); check_active(s)
        s = start(); s.click("neck"); check_active(s, "neck")
        s.cid = "200"; s.event("GAME_START"); check_active(s)
        s = start(); s.option("returnNormal")
        assert(s.pending and s.pending.id == N)
        check_active(s)
        s = start(); s.click("neckAuto"); s.move("raid")
        assert(s.pending and s.pending.id == N)
        check_active(s)
    end
    print("PASS manual gear and Animus highlights, both languages, all sizes and UI resets")
    do
        -- A saved full outfit can return on either wrist after a relog.
        local path = "recovery_100.json"
        local function previous()
            local s, original = start(), {}
            for _, slot in ipairs(slots) do original[slot] = s.worn[slot].id end
            s.disk[path] = codec.encode({cid = "100", active = true, original = original, line = 1})
            s.worn.RING1, s.worn.RING2 = s.worn.RING2, s.worn.RING1
            return s
        end
        local s = previous()
        local other = codec.encode({cid = "200", active = true, original = {RING1 = "881"}})
        s.disk["recovery_200.json"] = other
        s = start(s)
        s.result("装備を復元しました")
        assert(#s.requests == 0 and not codec.decode(s.disk[path]).active)
        assert(s.worn.RING1.id == "1012" and s.worn.RING2.id == "1011")
        assert(s.disk["recovery_200.json"] == other and not s.panel().children.warning)
        s = start(s)
        assert(not s.frames.vakarineswitch_notice and #s.requests == 0)

        s = previous()
        s.remove("NECK")
        s = start(s)
        s.result("装備未復帰　ネックレス")
        assert(#s.requests == 0 and not s.panel().children.warning.text:find("腕輪"))
        s.option("recover")
        assert(s.pending and s.pending.id == A)
        check_active(s)
        s.complete()
        assert(#s.requests == 1 and s.worn.NECK.id == A and not codec.decode(s.disk[path]).active)

        for _, slot in ipairs({"RING1", "RING2"}) do
            s = previous()
            local missing = s.worn[slot].id
            s.remove(slot)
            s = start(s)
            s.result("腕輪" .. slot:sub(-1) .. " 空き")
            assert(#s.requests == 0 and codec.decode(s.disk[path]).active)
            s.option("recover"); s.complete()
            assert(#s.requests == 1 and s.requests[1].id == missing and s.requests[1].slot == slot)
            assert(s.worn.RING1.id == "1012" and s.worn.RING2.id == "1011")
            assert(not codec.decode(s.disk[path]).active and not s.log)
        end

        for _, country in ipairs({"Japanese", "English"}) do
            s = previous()
            s.country = country
            s.remove("RING1"); s.remove("RING2")
            s.worn.RING1 = gear("777", "RING1")
            local record = s.disk[path]
            s = start(s)
            local warning = country == "Japanese" and "腕輪1 別の品 / 腕輪2 空き" or "Bracelet 1 changed / Bracelet 2 empty"
            s.result(warning)
            local c = s.panel().children
            assert(c.warning.text:find(warning, 1, true) and c.warning.y + c.warning.h <= c.recover.y)
            assert(#s.requests == 0 and s.disk[path] == record)
            s.option("recover"); s.complete()
            assert(#s.requests == 1 and s.requests[1].slot == "RING2" and s.worn.RING1.id == "777")
            assert(s.disk[path] == record and not s.log)
            s.remove("RING2"); s.worn.RING2 = gear("778", "RING2")
            s.tick(0.6); s.option("recover"); s.complete()
            assert(#s.requests == 1 and s.disk[path] == record)
        end

        s = previous()
        s.disk[path] = codec.encode({cid = "100", active = true, original = {RING1 = "1011"}})
        s = start(s); s.option("recover"); s.complete()
        assert(#s.requests == 0 and codec.decode(s.disk[path]).active)
        s = previous()
        s.worn.RING1.GetIESID = noop
        s = start(s)
        s.result("腕輪1 読込中")
        assert(codec.decode(s.disk[path]).active and #s.requests == 0)
        s.worn.RING1.GetIESID = s.worn.RING2.GetIESID
        s.tick(0.6)
        assert(not codec.decode(s.disk[path]).active and #s.requests == 0)

        s = previous()
        s.readonly = true
        s = start(s)
        assert(codec.decode(s.disk[path]).active and #s.requests == 0)
        s.readonly = false; s.tick(0.6)
        assert(not codec.decode(s.disk[path]).active and #s.requests == 0)

        -- The server may assign the opposite wrist on the first or last response.
        for _, when in ipairs({"first", "last", "both", "later"}) do
            s = start(); s.click("gear")
            if when == "first" then
                s.until_request("RING1", "1011")
                s.pending.slot = "RING2"; s.ack()
                s.until_request("RING1", "1012")
            elseif when == "later" then
                s.until_request("RH", "1001")
                s.worn.RING1, s.worn.RING2 = s.worn.RING2, s.worn.RING1
            else
                if when == "both" then s.until_request("RING1", "1011")
                else s.until_request("RING2", "1012") end
                s.worn.RING2 = s.worn.RING1 or s.bag["1011"]
                s.worn.RING1 = s.bag["1012"]
                s.bag["1011"], s.bag["1012"], s.pending = nil, nil, nil
                s.event("EQUIP_ITEM_LIST_GET"); s.tick()
            end
            s.complete(); s.result("装備着脱完了")
            assert(s.worn.RING1.id == "1012" and s.worn.RING2.id == "1011")
            assert(#s.requests == (when == "both" and 25 or 26) and not s.log)
            assert(not codec.decode(s.disk[path]).active)
        end
    end
    do
        -- Logging requires a saved opt-in. The choice is shared across characters.
        local s = start()
        local panel = s.panel()
        assert(panel.children.diagnosticsTrack.checked == 0 and not s.diagnostic)
        assert(panel.children.diagnosticsLabel.text:find("診断ログ") and not next(s.disk))
        assert(panel.children.diagnostics.tooltip:find("エラー"))
        s.option("larger"); s.option("lock"); s.option("close")
        s.click("gear"); s.complete()
        assert(s.log_access == 0 and #s.requests == 26 and not s.log)
        s.cid, s.country = "123456789", "English"
        s = start(s)
        panel = s.panel()
        assert(panel.children.diagnosticsLabel.text:find("Diagnostic log"))
        assert(panel.children.diagnostics.tooltip:find("errors"))
        assert(panel.children.diagnosticsTrack.checked == 0 and panel.children.lockTrack.checked == 1)
        s.readonly = true; s.option("diagnostics")
        assert(panel.children.diagnosticsTrack.checked == 0 and s.log_access == 0 and not s.printed)
        s.readonly = false; s.option("diagnostics"); s.option("close")
        assert(codec.decode(s.disk["layout.json"]).log_opt_in == true)
        s.cid = "987656789"
        s = start(s); s.click("gear"); s.complete()
        local text = s.diagnostic
        assert(text:find("char=6789") and not text:find(s.cid) and not text:find(A) and not text:find(N))
        assert(text:find("mode=manual_gear event=start slot=NECK action=unequip"))
        assert(text:find("event=finish result=animus missing=none"))
        local id = text:match("id=(%S+)")
        local rows = 0
        for line in text:gmatch("[^\n]+") do
            assert(line:match("id=(%S+)") == id)
            rows = rows + 1
        end
        assert(rows == 2)
        s.click("neck"); s.pending = nil; s.tick(3.2)
        assert(s.log:find("gear/stop") and s.diagnostic:find("reason=timeout"))
        local errors, access = s.log, s.log_access
        text = s.diagnostic
        s.option("diagnostics"); s.option("close")
        assert(codec.decode(s.disk["layout.json"]).log_opt_in == false)
        s = start(s)
        s.click("neck"); s.pending = nil; s.tick(3.2)
        assert(s.diagnostic == text and s.log == errors and s.log_access == access)
    end
    -- Upgrading must never interpret the old default or an explicit legacy
    -- diagnostics flag as permission to write diagnostic and error logs.
    for _, raw in ipairs({'{}', '{"diagnostics":true}', '{"diagnostics":false}',
        '{"log_opt_in":"true"}', '{"log_opt_in":1}', '{"log_opt_in":true,broken}'}) do
        local s = start()
        s.disk["layout.json"] = raw
        local existing = string.rep("x", 1000000)
        s.diagnostic, s.previous, s.log = existing, "previous", "errors"
        s = start(s)
        assert(s.panel().children.diagnosticsTrack.checked == 0)
        s.option("close")
        s.click("gear"); s.until_request("RH_SUB", "")
        s.pending = nil
        s.event("TAKE_DAMAGE"); s.tick()
        check_active(s, "gear", true)
        s.advance(14, true)
        assert(#s.requests == 19 and not codec.decode(s.disk["recovery_100.json"]).active)
        s.click("neck"); s.pending = nil; s.tick(3.2); s.result("確認できません")
        assert(s.log_access == 0 and s.diagnostic == existing and s.previous == "previous" and s.log == "errors")
    end
    do
        -- A character change reloads the shared file in the same Lua runtime.
        -- A missing or broken file cannot leave the previous opt-in active.
        for _, raw in ipairs({false, '{"log_opt_in":true,broken}'}) do
            local s = start_logged()
            s.disk["layout.json"] = raw or nil
            s.cid = "200"; s.event("GAME_START"); s.tick()
            assert(s.panel().children.diagnosticsTrack.checked == 0)
            s.option("close")
            s.click("gear"); s.complete()
            assert(#s.requests == 26 and s.log_access == 0)
        end
        -- Errors still warn once and leave recovery available while logging is off.
        local s = start()
        s.env.GetClass = function() error("Map lookup failed") end
        s.event("ZONE_ENTER_COMPLETE"); s.event("ZONE_ENTER_COMPLETE")
        assert(#s.notices == 1 and s.log_access == 0)
        s = start()
        s.click("neck")
        s.env.ITEM_EQUIP = function() error("Equip failed") end
        s.ack(); s.tick(1); s.result("アニマス未復帰")
        assert(#s.notices == 1 and codec.decode(s.disk["recovery_100.json"]).active and s.log_access == 0)
        -- A failed save leaves the existing setting and switch in sync.
        s = start_logged()
        s.block_write = "layout.json"
        s.option("diagnostics")
        assert(s.panel().children.diagnosticsTrack.checked == 1 and codec.decode(s.disk["layout.json"]).log_opt_in)
        s.option("close"); s.click("gear"); s.complete()
        assert(s.diagnostic:find("event=finish") and s.log:find("save/layout"))
        s.block_write = nil; s.option("diagnostics"); s.option("close")
        local access = s.log_access
        s.readonly = true; s.env.GetClass = function() error("Map lookup failed") end
        s.event("ZONE_ENTER_COMPLETE")
        assert(s.log_access == access and not s.printed)
    end
    print("PASS opt-in logging, upgrades, saved choices, warnings and recovery without log access")
    do
        local s = start_logged()
        s.no_diagnostics = true; s.click("gear"); s.complete()
        assert(s.log:find("diagnostic/write") and not s.diagnostic and #s.requests == 26)
        assert(not codec.decode(s.disk["recovery_100.json"]).active)
        s = start_logged()
        s.diagnostic = string.rep("x", 1000000)
        s.fail_rotation = true; s.click("gear"); s.complete()
        assert(#s.diagnostic == 1000000 and #s.requests == 26 and s.log:find("diagnostic/write"))
        assert(not codec.decode(s.disk["recovery_100.json"]).active)
    end
    do
        -- Verify the byte boundary and two rotations with real binary streams.
        -- All names are private to this test, outside the game directory.
        local s = start_logged()
        local current, previous = vim.fn.tempname(), vim.fn.tempname()
        local mock_open = s.env.io.open
        s.env.io.open = function(path, mode)
            if path == "../addons/vakarineswitch/diagnostic.log" then return io.open(current, mode) end
            return mock_open(path, mode)
        end
        s.env.os.date = os.date
        s.env.os.remove = function(path)
            assert(path == "../addons/vakarineswitch/diagnostic.previous.log")
            return os.remove(previous)
        end
        s.env.os.rename = function(from, to)
            assert(from == "../addons/vakarineswitch/diagnostic.log")
            assert(to == "../addons/vakarineswitch/diagnostic.previous.log")
            return os.rename(current, previous)
        end
        local function read(path)
            local f = assert(io.open(path, "rb"))
            local data = f:read("*a")
            assert(f:close())
            return data
        end
        local function seed(length, char)
            local f = assert(io.open(current, "wb"))
            assert(f:write(string.rep(char, length)))
            assert(f:close())
        end
        s.click("gear"); s.complete()
        local initial = read(current)
        assert(initial:find("event=start") and initial:find("event=finish") and not s.log)
        local first = #initial:match("^[^\n]*\n")
        seed(1000000 - first, "x")
        s.click("gear")
        assert(#read(current) == 1000000 and not io.open(previous, "rb"))
        s.complete()
        assert(#read(previous) == 1000000 and read(previous):match("event=start[^\n]*\n$"))
        assert(read(current):find("event=finish"))
        seed(999999, "y")
        s.click("gear"); s.complete()
        assert(read(previous) == string.rep("y", 999999) and not s.log)
        assert(#read(current) < 1000 and read(current):find("event=start") and read(current):find("event=finish"))
        assert(os.remove(previous)); assert(os.remove(current))
    end
    do
        -- A party buff can start combat between two confirmations. Keep the same
        -- transaction and finish only the outstanding equip requests.
        local function interrupted(automatic, animus)
            local s = start_logged(wearing_regular())
            if not animus then s.bag[A], s.bag["333"] = nil, gear("333", "BELT") end
            if automatic then
                s.click("gearAuto")
                if animus then s.click("neckAuto") end
                s.move("raid")
            else
                s.click("gear")
            end
            s.until_request("RH_SUB", "1003")
            s.battle = 1; s.ack()
            s.result(automatic and "戦闘解除待ち" or "装着再開待ち")
            assert(not s.pending and #s.requests == 24)
            check_active(s, not automatic and "gear" or nil, not automatic)
            return s
        end
        for _, automatic in ipairs({false, true}) do
            for _, animus in ipairs({false, true}) do
                local s = interrupted(automatic, animus)
                local polls = 0
                s.env.IsBattleState = function() polls = polls + 1; return s.battle end
                s.click("gear"); s.tick(0.1); assert(polls == 0)
                s.advance(9.9)
                check_active(s, not automatic and "gear" or nil, not automatic)
                assert(polls >= 39 and polls <= 50 and #s.requests == 24)
                assert(select(2, s.diagnostic:gsub("\n", "")) == 2)
                s.battle = 0; s.advance(1, true)
                check_active(s)
                assert(s.diagnostic:find("event=combat_wait slot=LH_SUB action=equip source=pc"))
                local wait = tonumber(s.diagnostic:match("event=combat_resume[^\n]*wait_ms=(%d+)"))
                assert(wait >= 10000 and wait <= 10300 and select(2, s.diagnostic:gsub("\n", "")) == 4)
                assert(s.diagnostic:find(automatic and "mode=auto_gear" or "mode=manual_gear"))
                assert(s.diagnostic:find("event=finish result=%w+[_%w]* missing=none"))
                assert(s.requests[25].slot == "LH_SUB" and s.requests[26].slot == "NECK")
                assert(#s.requests == 26 and s.selected == 1 and s.worn.NECK.id == (animus and A or N))
                assert(not codec.decode(s.disk["recovery_100.json"]).active and not s.log)
            end
        end
        local s = interrupted(true, false)
        s.advance(29); s.result("戦闘解除待ち"); s.advance(1.1); s.result("補助武器2")
        assert(s.diagnostic:find("event=stop[^\n]*reason=combat_limit missing=LH_SUB,NECK"))
        assert(not s.diagnostic:find("event=combat_resume"))
        assert(s.selected == 1 and s.notices[1]:find("30秒"))
        s.battle = 0; s.advance(10, true)
        assert(#s.requests == 24 and codec.decode(s.disk["recovery_100.json"]).active)
        s.option("recover"); s.complete(); assert(#s.requests == 26)
        for _, cause in ipairs({"map", "character", "weapon", "trade", "conflict", "dead"}) do
            s = interrupted(false, true)
            if cause == "map" then s.move("field")
            elseif cause == "character" then s.cid = "200"; s.event("GAME_START")
            elseif cause == "weapon" then s.line = 0
            elseif cause == "trade" then s.env.BEING_TRADING_STATE = function() return true end
            elseif cause == "conflict" then s.env.ADDONS.Rakka = {VAKARINE_HELPER = {}}
            else s.stats.HP = 0 end
            s.battle = 0; s.advance(5, true)
            assert(#s.requests == 24 and codec.decode(s.disk["recovery_100.json"]).active, cause)
            assert(select(2, s.diagnostic:gsub("event=stop ", "")) == 1, cause)
        end
        s = interrupted(true, false)
        s.worn.LH_SUB = gear("988", "LH_SUB")
        s.battle = 0; s.advance(3, true)
        assert(s.worn.LH_SUB.id == "988" and #s.requests == 25 and s.requests[25].id == N)
        s.result("補助武器2")

        -- A reply during combat must not be sent again on resume.
        s = start(); s.click("gear"); s.until_request("RING1", "1011")
        s.battle = 1; s.advance(5); s.pending.slot = "RING2"; s.ack(); s.advance(5)
        assert(#s.requests == 20 and not s.pending)
        s.battle = 0; s.advance(2, true)
        assert(#s.requests == 26 and s.worn.RING1.id == "1012" and s.worn.RING2.id == "1011")
        s = wearing_regular(); s.click("gear"); s.until_request("NECK", A)
        s.battle = 1; s.ack(); s.result("装備着脱完了")
        assert(not codec.decode(s.disk["recovery_100.json"]).active)
        s = start(); s.click("neckAuto"); s.move("raid")
        s.battle = 1; s.ack(); s.advance(10); s.battle = 0; s.advance(1, true)
        assert(s.worn.NECK.id == A and #s.requests == 2)
    end
    do
        local function lost(slot, id)
            local s = start_logged()
            s.click("gear"); s.until_request(slot, id)
            s.pending = nil
            return s
        end
        local function count(s, id)
            local n = 0
            for _, op in ipairs(s.requests) do if op.id == id then n = n + 1 end end
            return n
        end
        -- Give each missing item up to three retries, even when another item
        -- never responds. Do not start a new set of retries on relog.
        local s = lost("RH_SUB", "1003")
        s.reject = "1003"; s.tick(3.1); s.result("空き枠を復元中　1/3")
        check_active(s, "gear")
        s.advance(24, true)
        check_active(s)
        assert(count(s, "1003") == 4 and count(s, "1004") == 1 and count(s, A) == 1)
        assert(s.worn.LH_SUB.id == "1004" and s.worn.NECK.id == A and s.selected == 1)
        assert(s.log:find("gear/recovery") and codec.decode(s.disk["recovery_100.json"]).active)
        assert(s.diagnostic:find("event=recovery_start slot=RH_SUB action=equip reason=timeout"))
        for i = 1, 3 do
            assert(s.diagnostic:find("event=retry slot=RH_SUB round=" .. i))
            assert(s.diagnostic:find("event=retry_result slot=RH_SUB round=" .. i .. " result=timeout"))
        end
        assert(s.diagnostic:find("event=retry_result slot=LH_SUB round=1 result=confirmed"))
        assert(s.diagnostic:find("event=finish result=partial rounds=3 missing=RH_SUB"))
        s.result("装備未復帰　主武器2")
        s.reject = nil; s = start(s); s.advance(35, true)
        assert(count(s, "1003") == 4 and not s.pending)
        s.option("recover"); s.complete(); assert(s.worn.RH_SUB.id == "1003")

        -- A late reply, a replacement or a different inventory identity must
        -- never cause a duplicate or an overwrite.
        s = lost("NECK", A); s.tick(3.1)
        s.worn.NECK, s.bag[A] = s.bag[A], nil; s.advance(5, true)
        assert(count(s, A) == 1 and not codec.decode(s.disk["recovery_100.json"]).active)
        s = wearing_regular(); s.click("gear"); s.until_request("NECK", A)
        s.tick(3.1); s.ack(); s.advance(0.6); s.result("アニマス装着")
        assert(count(s, A) == 1 and count(s, N) == 0 and not codec.decode(s.disk["recovery_100.json"]).active)
        s = lost("RING1", "1011"); s.advance(4)
        assert(s.pending.id == "1011"); s.pending.slot = "RING2"; s.ack()
        s.advance(2, true)
        assert(s.worn.RING1.id == "1012" and s.worn.RING2.id == "1011" and not s.log)
        s = lost("RING2", "1012")
        s.worn.RING2 = gear("777", "RING2"); s.advance(10, true)
        assert(s.worn.RING2.id == "777" and count(s, "1012") == 1 and s.worn.NECK.id == A)
        s.result("腕輪2 別の品")
        s = lost("RING1", "1011")
        s.worn.RING2, s.bag["1011"] = s.bag["1011"], nil
        s.advance(10, true)
        assert(s.worn.RING1.id == "1012" and s.worn.RING2.id == "1011" and count(s, "1011") == 1)
        s = lost("NECK", A); s.bag[A] = gear("888", "NECK")
        s.advance(9, true); s.result("装備未復帰")
        assert(count(s, "888") == 0 and count(s, A) == 1)

        -- A second combat window must not reset the retry budget.
        s = lost("NECK", A); s.reject = A; s.advance(4)
        assert(count(s, A) == 2)
        s.battle = 1; s.advance(10); s.result("装着再開待ち")
        assert(count(s, A) == 2)
        s.battle = 0; s.advance(16, true); s.result("装備未復帰")
        assert(count(s, A) == 4)
        s = lost("NECK", A); s.reject = A; s.advance(8)
        assert(count(s, A) == 3)
        s.reject = nil; s.advance(7, true)
        assert(count(s, A) == 4 and s.worn.NECK.id == A and not s.log)
        assert(s.diagnostic:find("event=retry_result slot=NECK round=3 result=confirmed"))
        assert(s.diagnostic:find("event=finish result=restored missing=none"))
        s = lost("NECK", A); s.tick(3.1); s.move("field"); s.advance(10, true)
        assert(count(s, A) == 1 and not s.worn.NECK)
        s = start(); s.click("gear"); s.until_request("RH_SUB", "1003")
        s.pending = nil; s.battle = 1; s.advance(10); s.battle = 0; s.advance(3, true)
        assert(count(s, "1003") == 2 and s.worn.LH_SUB.id == "1004" and s.worn.NECK.id == A)
        assert(s.selected == 1 and not codec.decode(s.disk["recovery_100.json"]).active)
        s = lost("NECK", A); s.tick(3.1); s.cid = "200"; s.event("GAME_START")
        s.advance(10, true)
        assert(count(s, A) == 1 and not s.worn.NECK and not s.disk["recovery_200.json"])
    end
    -- The armor prompt and the combat queue have no equipment side effects.
    do
        local function untouched(s)
            assert(not s.pending and #s.requests == 0 and not s.selections)
            assert(not s.disk["recovery_100.json"] and not s.log, s.log)
        end
        local function queued()
            local s = start_logged()
            s.battle = 1
            s.click("gear"); s.result("戦闘解除後に全身着脱")
            s.tick(0.25); s.click("gear"); s.result("鎧で取消")
            untouched(s)
            return s
        end
        local s = queued()
        local polls = 0
        s.env.IsBattleState = function() polls = polls + 1; return s.battle end
        s.advance(10)
        untouched(s)
        assert(polls >= 39 and polls <= 50 and select(2, s.diagnostic:gsub("\n", "")) == 3)
        s.battle = 0; s.tick(0.25)
        assert(s.pending and s.pending.slot == "NECK" and s.pending.id == "")
        s.click("gear"); s.complete(); s.result("装備着脱完了")
        assert(#s.requests == 26 and not codec.decode(s.disk["recovery_100.json"]).active)
        local id = s.diagnostic:match("id=(%S+)")
        local events = {}
        for line in s.diagnostic:gmatch("[^\n]+") do
            assert(line:match("id=(%S+)") == id)
            events[#events + 1] = line:match("event=(%S+)")
        end
        assert(table.concat(events, " ") == "prompt confirm queue_wait queue_ready start finish", s.diagnostic)
        local ms = tonumber(s.diagnostic:match("event=queue_ready wait_ms=(%d+)"))
        assert(ms >= 10000 and ms <= 10300)

        s = queued(); s.tick(1); s.click("gear"); s.result("取り消しました")
        s.battle = 0; s.advance(5, true); untouched(s)
        assert(s.diagnostic:find("event=cancel wait_ms=1000 reason=user"))
        s = queued(); s.tick(29.9); s.battle = 0; s.tick(0.11); s.result("30秒")
        s.tick(1); untouched(s)
        assert(s.diagnostic:find("reason=combat_limit"))
        s = start_logged(); s.battle = 1; s.click("gear"); s.battle = 0; s.tick(0.3)
        s.result("もう一度押して確定"); untouched(s)
        s.tick(2.8); s.tick(2); untouched(s)
        assert(s.diagnostic:find("reason=expired") and not s.diagnostic:find("event=confirm"))
        s = start_logged(); s.battle = 1; s.click("gear"); s.destroy("vakarineswitch_notice")
        s.click("gear"); s.battle = 0; s.tick(1); untouched(s)
        assert(s.diagnostic:find("reason=prompt_lost"))
        s = start_logged(); s.battle = 1; s.click("gear"); s.time = s.time + 3.1
        s.click("gear"); s.battle = 0; s.tick(1); untouched(s)
        assert(s.diagnostic:find("reason=expired"))
        s = start_logged(); s.battle = 1; s.click("gear"); s.battle = 0; s.click("gear")
        s.complete(); assert(#s.requests == 26 and not s.diagnostic:find("event=queue_wait"))

        for _, reason in ipairs({"zone", "character_change", "line", "changed", "busy", "conflict",
            "wait", "unknown", "settings", "other_action", "unavailable"}) do
            s = queued()
            if reason == "zone" then s.move("field")
            elseif reason == "character_change" then s.cid = "200"; s.event("GAME_START")
            elseif reason == "line" then s.line = 0
            elseif reason == "changed" then s.remove("PANTS")
            elseif reason == "busy" then s.env.BEING_TRADING_STATE = function() return true end
            elseif reason == "conflict" then s.env.ADDONS.Rakka = {VAKARINE_HELPER = {}}
            elseif reason == "wait" then s.stats.HP = 0
            elseif reason == "unknown" then s.battle = 2
            elseif reason == "settings" then s.click("settings")
            elseif reason == "other_action" then s.click("pot")
            elseif reason == "unavailable" then s.env.INV_USER_SLOT_LIMIT = 1 end
            s.tick(0.3); s.battle = 0; s.advance(2, true)
            untouched(s)
            assert(s.diagnostic:find("reason=" .. reason), s.diagnostic)
        end

        s = queued()
        s.battle = 0; s.block_write = "recovery_100.json"; s.tick(0.3); s.block_write = nil; s.tick(2)
        assert(not s.pending and #s.requests == 0 and not s.disk["recovery_100.json"])
        assert(s.diagnostic:find("reason=record_write"))
        s = queued()
        s.worn.RING1, s.worn.RING2 = s.worn.RING2, s.worn.RING1
        s.battle = 0; s.tick(0.3); s.until_request("RH_SUB", "1003")
        check_active(s, "gear")
        s.battle = 1; s.ack(); s.result("再開")
        check_active(s, "gear", true)
        s.click("gear"); s.tick(1); s.battle = 0; s.advance(1, true)
        check_active(s)
        assert(#s.requests == 26 and s.diagnostic:find("event=combat_resume") and not s.diagnostic:find("event=cancel"))
        s = start_logged(); s.click("gearAuto"); s.move("raid", true)
        s.battle = 1; s.click("gear"); s.event("GAME_START_3SEC")
        s.tick(0.4); s.click("gear"); s.battle = 0; s.advance(6, true)
        assert(#s.requests == 26 and not s.diagnostic:find("mode=auto"))
        s = start_logged(); s.battle, s.manual_neck = 1, true
        s.click("gear"); s.click("neck"); s.complete(); s.battle = 0; s.tick(4)
        assert(#s.requests == 2 and s.diagnostic:find("reason=other_action"))
    end
    -- The PC battle flag can be clear while the server still locks equipment.
    do
        local lock = "キャラクターが現在{#FF0000}[戦闘中]{/}です。{nl}8秒後、アイテムの着脱がえきるようになります。"
        local english = "Character is currently in {#FF0000}[Battle]{/}.{nl}You can equip or remove item in 8 second(s)."
        local function display(s, text)
            local notice = s.env.ui.CreateNewFrame(nil, "notice")
            notice:CreateOrGetControl("richtext", "text"):SetText("{@st41_red}" .. text)
        end
        local function deny(s)
            assert(s.battle == 0)
            s.reject = ""
            s.click("gear")
            assert(not s.pending and #s.requests == 1 and s.requests[1].slot == "NECK")
            s.reject = nil
            s.event("NOTICE_Dm_!", 3, lock)
            s.tick()
        end
        do
            local s = start_logged()
            s.click("gear"); s.until_request("RH_SUB", "")
            s.pending = nil
            display(s, lock); s.tick(); s.result("装着再開待ち　約8秒")
            assert(s.diagnostic:find("event=equip_lock slot=RH_SUB seconds=8 source=notice"))
            assert(s.diagnostic:find("event=combat_wait slot=RH_SUB action=unequip source=notice"))
            s.advance(8); assert(#s.requests == 10 and not s.diagnostic:find("recovery_start"))
            s.advance(4, true)
            assert(#s.requests == 19 and not s.diagnostic:find("queue_wait") and not s.diagnostic:find("prompt"))
            for i = 11, 19 do assert(s.requests[i].id ~= "") end

            -- A visible older lock and an unrelated new notice cannot pause a swap.
            s = start_logged(); display(s, lock); s.click("gear"); s.until_request("RH_SUB", "")
            s.event("NOTICE_Dm_!", 3, "8 seconds in battle")
            s.pending = nil; s.tick(3.1); s.event("NOTICE_Dm_!", 3, lock); s.advance(4, true)
            assert(#s.requests == 19 and not s.diagnostic:find("combat_wait") and not s.diagnostic:find("equip_lock"))

            -- Take the later estimate, reconcile a late equip and resume the remaining steps.
            s = start_logged(); s.click("gear"); s.until_request("RH_SUB", "1003")
            s.event("TAKE_DAMAGE"); s.event("NOTICE_Dm_!", 3, english); s.tick()
            s.result("装着再開待ち　約10秒")
            s.advance(4); s.ack(); s.advance(5)
            assert(#s.requests == 24 and not s.diagnostic:find("recovery_start"))
            s.advance(1.7); check_active(s, "gear")
            assert(s.pending and s.pending.slot == "LH_SUB")
            s.complete(); assert(#s.requests == 26 and not s.log)

            -- An interrupted recovery pass retains its round and the outstanding request.
            s = start_logged(); s.click("gear"); s.until_request("NECK", A)
            s.pending = nil; s.advance(3.7); assert(s.pending and #s.requests == 27)
            s.event("TAKE_DAMAGE"); s.tick()
            s.event("NOTICE_Dm_!", 3, (lock:gsub("8秒", "12秒"))); s.advance(0.3)
            s.result("装着再開待ち　約12秒"); check_active(s, "gear", true)
            s.advance(10.5)
            assert(#s.requests == 27 and not s.diagnostic:find("event=retry_result"))
            s.ack(); s.advance(2)
            assert(#s.requests == 27 and s.diagnostic:find("round=1 result=confirmed") and not s.log)
            check_active(s)

            for _, command in ipairs({"gearAuto", "neck"}) do
                s = start_logged(); s.click(command)
                if command == "gearAuto" then s.move("raid") end
                s.event("TAKE_DAMAGE"); s.event("NOTICE_Dm_!", 3, lock)
                s.complete()
                assert(#s.requests == (command == "gearAuto" and 26 or 2) and not s.diagnostic:find("combat_wait"))
                assert(not s.diagnostic:find("equip_lock") and not s.log)
            end
        end
        for _, text in ipairs(lock_samples or {}) do
            local s = start_logged()
            s.reject = ""; s.click("gear"); display(s, text); s.tick()
            assert(s.diagnostic:find("event=equip_lock slot=NECK seconds=8 source=notice"), s.diagnostic)
        end
        if lock_samples then print("Checked equipment lock translations:", #lock_samples) end
        for _, size in ipairs({100, 115, 130}) do
            local s = start_logged()
            s.resize(size); s.option("close")
            local c = s.bar.children
            local tip, w, bg = c.gear.tooltip, c.gearbg.w, c.gearbg.tone
            deny(s)
            s.result("鎧をもう一度押して確定")
            for _, event in ipairs({s.env.ui.MOUSEON, s.env.ui.LBUTTONDOWN, s.env.ui.MOUSEOFF}) do
                s.click("gear", nil, event)
                assert(c.gearRim.tone == "FFFFD52E" and c.gearbg.tone == "FFFF9426" and c.gearbg.w < w)
                assert(c.gear.tooltip:find("もう一度") and c.neckbg.tone == bg and c.neckRim.tone == "FFC5A269")
            end
            s.click("gear"); s.result("鎧で取消")
            s.event("CHANGE_RESOLUTION")
            assert(c.gearRim.tone == "FF49E3EE" and c.gear.tooltip:find("取り消す"))
            s.advance(8, true)
            assert(#s.requests == 1 and not s.pending and codec.decode(s.disk["recovery_100.json"]).active)
            s.advance(0.8)
            assert(s.pending and s.pending.slot == "NECK" and #s.requests == 2, s.diagnostic)
            check_active(s, "gear")
            s.complete(); s.result("装備着脱完了")
            check_active(s)
            assert(c.gearRim.tone == "FFC5A269" and c.gearbg.w == w and c.gearbg.tone == bg and c.gear.tooltip == tip)
            assert(#s.requests == 27 and not s.log and not codec.decode(s.disk["recovery_100.json"]).active)
            assert(s.diagnostic:find("event=equip_lock slot=NECK seconds=8 source=event"))
            assert(s.diagnostic:find("retry=1 source=notice") and not s.diagnostic:find("アイテム"))
            local id = s.diagnostic:match("id=(%S+)")
            for row in s.diagnostic:gmatch("[^\n]+") do assert(row:match("id=(%S+)") == id) end
        end

        local s = start_logged(); s.event("TAKE_DAMAGE"); s.click("gear"); s.click("gear")
        assert(s.diagnostic:find("source=damage") and #s.requests == 0)
        s.advance(10); assert(#s.requests == 0)
        s.advance(0.6); s.complete(); assert(#s.requests == 26 and not s.log)
        s = start_logged(); s.event("TAKE_DAMAGE"); s.click("gear"); s.click("gear")
        for _ = 1, 3 do s.advance(9); s.event("TAKE_DAMAGE") end
        s.advance(3.3); s.result("30秒"); s.advance(10)
        assert(#s.requests == 0 and s.bar.children.gearRim.tone == "FFC5A269")
        s = start_logged()
        s.env.world = {GetActor = function(handle)
            assert(handle == 7)
            return {IsBattleState = function() return 1 end}
        end}
        s.click("gear"); s.click("gear"); s.tick(4)
        assert(#s.requests == 0 and s.diagnostic:find("source=actor"))
        s.env.world.GetActor = function() error("Actor unavailable") end
        s.tick(0.3); s.complete(); assert(#s.requests == 26 and not s.log)
        s = start_logged(); s.event("TAKE_DAMAGE"); s.click("neck"); s.complete()
        assert(#s.requests == 2 and not s.diagnostic:find("prompt"))
        s.move("town"); s.click("gear"); s.complete(); assert(#s.requests == 28)

        s = start_logged(); s.option("confirm_always"); s.option("close")
        s.click("gear"); deny(s); s.result("鎧で取消")
        assert(select(2, s.diagnostic:gsub("event=prompt", "")) == 1)
        s.advance(11, true); assert(#s.requests == 27 and not s.log)
        s = start_logged(); s.battle = 1; s.click("gear"); s.click("gear")
        s.tick(27); s.battle = 0; s.reject = ""; s.tick(0.3)
        s.event("NOTICE_Dm_!", 3, lock); s.tick(); s.result("鎧で取消")
        s.advance(3); s.result("30秒"); s.advance(15)
        assert(#s.requests == 1 and s.diagnostic:find("reason=combat_limit"))
        s = start_logged(); s.option("confirm_combat"); s.option("close")
        s.reject = ""; s.click("gear"); display(s, english); s.tick()
        s.result("鎧で取消")
        assert(s.diagnostic:find("source=notice") and not s.diagnostic:find("event=prompt"))
        s.advance(8.9); assert(#s.requests == 2)
        s.event("NOTICE_Dm_!", 3, english); s.tick(); s.result("着脱制限")
        s.advance(32, true); assert(#s.requests == 2 and s.diagnostic:find("reason=locked"))

        for _, reason in ipairs({"expired", "user", "zone", "line", "changed", "busy", "wait", "conflict"}) do
            s = start_logged(); deny(s)
            if reason ~= "expired" then s.click("gear") end
            if reason == "user" then s.click("gear")
            elseif reason == "zone" then s.move("field")
            elseif reason == "line" then s.line = 0
            elseif reason == "changed" then s.worn.NECK = gear("98765", "NECK", "Regular")
            elseif reason == "busy" then s.env.BEING_TRADING_STATE = function() return true end
            elseif reason == "wait" then s.stats.HP = 0
            elseif reason == "conflict" then s.env.ADDONS.Rakka = {VAKARINE_HELPER = {}} end
            s.advance(18, true)
            assert(#s.requests == 1 and not s.log and s.diagnostic:find("reason=" .. reason), s.diagnostic)
            assert(s.bar.children.gearRim.tone == "FFC5A269")
        end
        -- A stale notice, unrelated countdown or timeout never authorizes another removal.
        s = start_logged(); display(s, lock); s.reject = ""; s.click("gear")
        s.event("NOTICE_Dm_!", 2, "8 seconds in battle")
        s.event("NOTICE_Dm_!", 2, "戦闘中です。8秒後に移動できます。")
        s.advance(4); s.event("NOTICE_Dm_!", 3, lock); s.advance(16, true)
        assert(#s.requests == 1 and not s.diagnostic:find("equip_lock") and s.diagnostic:find("reason=timeout"))
        assert(s.diagnostic:find("notice_event=NOTICE_Dm_! notice_frame=notice") and not s.diagnostic:find("アイテム"))
        for _, late in ipairs({true, false}) do
            s = start_logged(); s.click("gear"); s.event("NOTICE_Dm_!", 3, lock)
            if late then s.tick(); s.click("gear"); s.tick(1) end
            s.ack(); s.advance(0.4)
            check_active(s, "gear", true)
            s.advance(11, true)
            check_active(s)
            assert(s.diagnostic:find("event=late_removal") and not s.log, s.diagnostic)
            assert(#s.requests == 2 and s.requests[2].id == A and s.worn.NECK.id == A)
        end
        s = start(); s.click("gear"); s.event("NOTICE_Dm_!", 3, lock); s.tick()
        s.remove("PANTS"); s.ack(); s.advance(11, true)
        assert(#s.requests == 2 and s.worn.NECK.id == A and not s.worn.PANTS)
        assert(codec.decode(s.disk["recovery_100.json"]).active)
    end
    -- IsBattleState and the game's acceptance of an equip request are independent.
    do
        local s = wearing_regular()
        s.move("raid")
        s.battle, s.manual_neck = 1, true
        s.click("neck")
        assert(s.pending and s.pending.id == A, "Manual Animus equip was blocked by the battle flag")
        check_active(s, "neck")
        s.complete(); s.result("アニマス装着")
        check_active(s)
        assert(#s.requests == 1 and s.worn.NECK.id == A)
        s.click("neck")
        assert(s.pending.id == N)
        s.tick(1); s.click("neck"); s.tick(1)
        assert(#s.requests == 2 and s.worn.NECK.id == A)
        s.ack()
        assert(s.pending.id == A and s.worn.NECK.id == N)
        s.tick(1); assert(#s.requests == 3 and s.worn.NECK.id == N)
        s.ack(); s.result("アニマス再装着")
        assert(s.worn.NECK.id == A and not codec.decode(s.disk["recovery_100.json"]).active)
        assert(not s.log and #s.notices == 0)
    end
    do
        local s = start()
        s.move("jsr")
        s.click("neck")
        s.battle, s.manual_neck = 1, true
        s.tick(0.4); s.ack()
        assert(s.pending and s.pending.id == A and s.worn.NECK.id == N)
        s.tick(0.4); s.ack(); s.result("アニマス再装着")
        assert(#s.requests == 2 and s.worn.NECK.id == A)
    end
    do
        local s = start()
        s.battle, s.manual_neck, s.reject = 1, true, N
        s.click("neck"); s.tick(3.2); s.result("確認できません")
        check_active(s)
        assert(#s.requests == 1 and s.requests[1].id == N and not s.pending)
        s.battle = 0; s.tick(16)
        assert(s.worn.NECK.id == A and #s.requests == 1 and s.sound == 0)
        assert(not codec.decode(s.disk["recovery_100.json"]).active)
    end
    do
        -- A manual click still respects every other precondition.
        local s = start()
        s.battle = 1
        s.env.BEING_TRADING_STATE = function() return true end
        s.click("neck"); s.result("取引中")
        s.env.BEING_TRADING_STATE = function() return false end
        s.stats.HP = 0; s.click("neck"); s.stats.HP = 42
        s.env.ADDONS.Rakka = {VAKARINE_HELPER = {}}
        s.click("neck"); s.result("重複機能")
        s.env.ADDONS.Rakka = nil
        s.env.CHECK_EQUIPABLE = function() return "NOEQUIP" end
        s.click("neck")
        s.env.CHECK_EQUIPABLE = function() return "OK" end
        s.battle = 2; s.click("neck"); s.result("条件を確認")
        assert(#s.requests == 0 and not s.disk["recovery_100.json"])
    end
    -- The folded preview, return action and Animus refresh use the same level order.
    local function alternatives(s)
        s.bag[N].UseLv, s.bag[N].ItemGrade = 480, 9
        s.bag[N].Icon = "chain"
        local high = gear("333", "NECK", "Drop")
        high.UseLv, high.ItemGrade, high.Icon, high.ItemType = "540", 1, "blue", "Equip"
        s.bag["333"] = high
        local blocked = gear("334", "NECK", "Bound")
        blocked.UseLv, blocked.EquipActionType = 600, "EquipCharacterBelonging"
        s.bag["334"] = blocked
        s.bag["335"] = gear("335", "BELT", "Belt")
        s.bag["335"].UseLv = 700
        s.env.dic.getTranslatedStr = function(name) return name == "Drop" and "青いしずく" or name end
    end
    local function in_bounds(p, width, height)
        assert(p.x >= 0 and p.y >= 0 and p.x + p.w <= width and p.y + p.h <= height)
        for _, child in ipairs(p.order) do
            if child.visible == 1 then
                assert(child.x >= 0 and child.y >= 0 and child.x + child.w <= p.w
                    and child.y + child.h <= p.h, child.name)
            end
        end
    end
    for _, country in ipairs({"Japanese", "English"}) do
        for _, corner in ipairs({{0, 0}, {640, 0}, {0, 480}, {640, 480}}) do
            local s = start()
            s.country, s.width, s.height = country, 640, 480
            s.init()
            s.bar:SetPos(corner[1], corner[2])
            s.env.VAKARINESWITCH_DRAG_END()
            local p = s.panel()
            for _, scale in ipairs({100, 115, 130, 115}) do
                s.resize(scale)
                in_bounds(p, 640, 480)
                assert(p.children.diagnostics.visible == 1 and p.children.close.visible == 1)
            end
            s.env.ui.IsImageExist = function() return 0 end
            s.option("smaller")
            assert(p.children.larger.text:find("+", 1, true) and p.children.smaller.visible == 0)
            s.env.ui.IsImageExist = nil
            s.option("larger")
            assert(p.children.smaller.text:find("−", 1, true) and #s.requests == 0)
        end
    end
    for _, country in ipairs({"Japanese", "English"}) do
        local s = start_logged()
        s.country, s.width, s.height = country, 640, 480
        s = start(s)
        local p = s.panel()
        assert(p.children.confirm_alwaysTrack.checked == 0 and p.children.confirm_combatTrack.checked == 1)
        assert(p.children.confirm_alwaysLabel.text:find(country == "Japanese" and "毎回確認" or "Always confirm"))
        for _, size in ipairs({100, 115, 130}) do
            s.resize(size)
            in_bounds(p, 640, 480)
            assert(p.children.confirm_always.visible == 1 and p.children.confirm_combat.visible == 1)
            assert(p.children.confirm_always.tooltip:find("3"))
        end
        s.readonly = true; s.option("confirm_always"); s.readonly = false
        assert(p.children.confirm_alwaysTrack.checked == 0 and p.children.confirm_combat.visible == 1)
        s.option("confirm_combat"); s.option("confirm_always")
        assert(p.children.confirm_alwaysTrack.checked == 1 and p.children.confirm_combat.visible == 0)
        s.option("close")
        s.click("gear"); assert(not s.pending)
        s.tick(2.9); s.click("gear"); s.complete(); assert(#s.requests == 26)
        s.cid = "200"; s = start(s); p = s.panel()
        assert(p.children.confirm_alwaysTrack.checked == 1)
        s.option("close")
        s.click("gear"); s.battle = 1; s.tick(0.3)
        s.result(country == "Japanese" and "戦闘解除後" or "after combat")
        s.click("gear"); assert(not s.pending)
        s.battle = 0; s.tick(0.3); s.complete(); assert(#s.requests == 52)
        s.option("confirm_always")
        assert(p.children.confirm_combat.visible == 1 and p.children.confirm_combatTrack.checked == 0)
        s.option("diagnostics"); s.option("close")
        local before = s.diagnostic
        s.battle = 1; s.click("gear")
        s.result(country == "Japanese" and "鎧で取消" or "Click armor to cancel")
        s.tick(3.2); assert(not s.pending)
        s.battle = 0; s.tick(0.3); s.complete()
        assert(#s.requests == 78 and s.diagnostic == before)
        s.click("gear"); s.complete()
        assert(#s.requests == 104 and s.diagnostic == before)
    end
    for _, country in ipairs({"Japanese", "English"}) do
        local s = start()
        s.country, s.width, s.height = country, 640, 480
        s.disk["recovery_100.json"] = codec.encode({
            cid = "100", active = true, original = {RING1 = "1011", RING2 = "1012"}
        })
        s.remove("RING1"); s.remove("RING2")
        s = start(s); s.battle = 1; s.click("gear"); s.tick(0.6)
        s.result(country == "Japanese" and "未復帰" or "Missing gear")
        assert(not s.diagnostic and not s.pending)
        s.battle = 0; s.option("slots")
        for _, size in ipairs({100, 115, 130}) do
            s.resize(size)
            in_bounds(s.panel(), 640, 480)
            assert(s.panel().children.warning.visible == 1)
        end
        assert(#s.requests == 0)
    end
    for _, country in ipairs({"Japanese", "English"}) do
        local s = start()
        s.country = country
        s.init()
        assert(s.bar.w == 172 and s.bar.h == 75)
        s.bar:SetPos(432, 570)
        s.env.VAKARINESWITCH_DRAG_END()
        s.click("settings")
        local p = s.frames.vakarineswitch_options
        assert(p and p.visible == 1 and p.w == 368)
        assert(not p.children.sizeLabel and not p.children.sizeTrack)
        local labels = country == "Japanese" and {[100]="小", [115]="標準", [130]="大"}
            or {[100]="Small", [115]="Standard", [130]="Large"}
        assert(p.children.smaller.tooltip:find(labels[115] .. " → " .. labels[100], 1, true))
        assert(p.children.larger.tooltip:find(labels[115] .. " → " .. labels[130], 1, true))
        s.option("lock")
        s.option("slots")
        local function check(n)
            s.resize(n)
            local function px(v) return math.floor((v * n + 50) / 100) end
            local function hud(v) return math.floor(v * n / 115 + 0.5) end
            assert(s.bar.w == hud(172) and s.bar.h == hud(75) and p.w == px(320))
            assert(s.bar.move == 0 and s.bar.x == 432)
            assert(p.visible == 1 and p.children.NECKLabel.visible == 1)
            for _, key in ipairs({"smaller", "larger"}) do
                local smaller = key == "smaller"
                local b, next_size = p.children[key], n + (smaller and -15 or 15)
                if labels[next_size] then
                    assert(b.visible == 1 and b.hit == 1 and b.skin == "None")
                    assert(b.text:find(smaller and "btn_worldmap_zoomout" or "btn_worldmap_zoomin", 1, true))
                    assert(b.tooltip:find(labels[n] .. " → " .. labels[next_size], 1, true))
                    assert(b.x == px(smaller and 223 or 254) and b.y == p.children.close.y)
                    assert(b.x >= p.children.header.x + p.children.header.w and b.x + b.w <= p.children.close.x)
                else
                    assert(b.visible == 0)
                    s.env.VAKARINESWITCH_OPTION(p, b)
                    assert(p.w == px(320))
                end
            end
            in_bounds(p, 800, 600)
            local controls = s.bar.children
            assert(s.bar.y + s.bar.h <= 600)
            for _, row in ipairs({{"grip", "hpBg", "pot", "settings"}, {"gear", "gearAuto", "neck", "neckAuto"}}) do
                local edge = hud(4)
                for _, key in ipairs(row) do
                    local b = controls[key]
                    assert(b.x >= edge and b.y >= 0 and b.y + b.h <= s.bar.h, key)
                    if row[1] == "grip" then assert(b.y + b.h <= controls.rowLine.y)
                    else assert(b.y > controls.rowLine.y) end
                    edge = b.x + b.w
                end
                assert(edge == s.bar.w - hud(4))
            end
            assert(controls.neck.x == hud(90) and controls.pot.x == controls.neck.x)
            assert(controls.pot.w == controls.neck.w and controls.settings.x == controls.neckAuto.x)
            assert(controls.hpLabel.text == "{ol}{s" .. hud(11) .. "}{#d6c6a5}HP")
            assert(controls.hpLabel.x + controls.hpLabel.w == controls.hp.x)
            assert(controls.hp.text:find("{s" .. hud(15) .. "}", 1, true))
            assert(controls.hp.y + controls.hp.h <= controls.hpTrack.y and controls.hpTrack.h == hud(3))
            assert(controls.hpFill.x == controls.hpTrack.x and controls.hpFill.y == controls.hpTrack.y)
            assert(controls.hpFill.w == math.floor(controls.hpTrack.w * 0.42 + 0.5))
            for _, key in ipairs({"gear", "neck", "pot"}) do
                local button, icon = controls[key], controls[key == "pot" and "bottle" or key .. "Icon"]
                local arrow, rim = controls[key .. "Arrow"], controls[key .. "Rim"]
                assert(button.w == px(26) and button.h == button.w and icon.hit == 0)
                if key == "pot" then
                    assert(icon.image == "potionhud" and not arrow and controls.slash.hit == 0)
                else
                    assert(icon.image == (key == "gear" and "indun_armour" or "item_necklace_07"))
                    assert(arrow.image == "goldf_reset_button" and arrow.hit == 0)
                    assert(arrow.x + arrow.w == button.x + button.w and arrow.y + arrow.h == button.y + button.h)
                end
                assert(rim.hit == 0 and controls[key .. "bg"].hit == 0)
                local y, idle = icon.y, rim.tone
                s.click(key, nil, s.env.ui.MOUSEON)
                assert(rim.tone ~= idle and icon.y == y)
                s.click(key, nil, s.env.ui.LBUTTONDOWN)
                assert(icon.y > y and icon.y + icon.h <= button.y + button.h)
                s.click(key, nil, s.env.ui.MOUSEOFF)
                assert(icon.y == y and rim.tone == idle)
            end
            for _, key in ipairs({"gearAuto","neckAuto"}) do
                for _, scale in ipairs({100,115,130}) do
                    local c = controls[key .. scale]
                    assert(c.visible == (scale == n and 1 or 0))
                    if n == scale then
                        local target = controls[key]
                        assert(c.hit == 0 and c.checked == 0 and c.text == "")
                        assert(c.w == (n == 130 and 50 or px(38)) and c.h == px(22))
                        assert(c.x >= target.x and c.x + c.w <= target.x + target.w)
                        assert(c.y >= target.y and c.y + c.h <= target.y + target.h and target.tooltip:find("OFF"))
                    end
                end
            end
            assert(s.sound == 0 and #s.requests == 0 and #s.removed == 0 and not s.log)
            assert(not s.disk["settings_100.json"] and not s.disk["recovery_100.json"])
        end
        for _, n in ipairs({130,100,115,100,130}) do check(n) end
        s.width, s.height = 640, 480
        s.event("CHANGE_RESOLUTION")
        in_bounds(p, 640, 480)
        assert(p.children.NECKLabel.visible == 1)
        s.option("slots")
        assert(p.children.current.visible == 1)
        s.readonly = true
        s.option("smaller")
        assert(s.bar.w == 194 and p.children.larger.visible == 0 and p.children.smaller.visible == 1)
        s.readonly = false
        s = start(s)
        local layout = codec.decode(s.disk["layout.json"])
        assert(layout.x == 432 and layout.y == 525 and layout.ui_scale == 130)
        assert(s.bar.w == 194 and s.bar.x == 432 and s.bar.y == 395)
        s.cid = "200"; s.event("GAME_START")
        assert(s.bar.w == 194 and s.bar.move == 0 and #s.requests == 0)
        s.click("gearAuto")
        s.env.ADDONS.Rakka = {VAKARINE_HELPER = {}}
        s.tick(0.6)
        local mark = s.bar.children.gearAutoConflict
        assert(s.bar.children.gearAuto130.checked == 1 and s.bar.children.gearAuto130.text == "")
        assert(mark.visible == 1 and mark.hit == 0 and mark.tone == "FFFFCE87")
        assert(s.bar.children.gearAuto.tooltip:find("Vakarine Helper"))
        s.click("gearAuto")
        assert(s.bar.children.gearAuto130.checked == 0 and mark.visible == 0 and #s.requests == 0)
    end
    do
        local s, scans = start(), 0
        alternatives(s)
        local read = s.env.session.GetInvItemList
        s.env.session.GetInvItemList = function()
            scans = scans + 1
            return read()
        end
        local p = s.panel()
        local c, h = p.children, p.h
        local bg = c.background
        local function check_skin()
            assert(p.skin == "None" and p.order[1] == bg and bg.kind == "groupbox")
            assert(bg.skin == "blackbox_op_80" and bg.hit == 0 and bg.draw == 1 and bg.scrollbar == 0)
            assert(bg.visible == 1 and bg.w == p.w and bg.y + bg.h == p.h and bg.x == 0 and bg.y > 0)
            assert(bg.y == c.headerLine.y + c.headerLine.h and c.header.y + c.header.h <= bg.y)
            assert(c.header.text:find("B9D9EF") and c.headerLine.tone == "68D0C8B6")
            assert(c.header.hit == 0 and c.headerLine.hit == 0)
        end
        local function hover(key)
            assert(c[key].kind == "button" and c[key].skin == "None" and not c[key].image)
            assert(c[key].text == "" and c[key].events[1] == "VAKARINESWITCH_OPTION")
            s.click(key, p, s.env.ui.MOUSEON)
            assert(c[key].skin == "context_select")
            s.click(key, p, s.env.ui.MOUSEOFF)
            assert(c[key].skin == "None")
        end
        check_skin()
        for _, key in ipairs({"necklaces", "lock", "sound", "confirm_always", "confirm_combat", "diagnostics"}) do
            hover(key)
        end
        assert(c.currentIcon.tone == "FFFFFFFF" and c.registeredIconBg.tone == "FFE7E1D1")
        assert(s.bar.children.gearbg.tone == "FFFAF6EC" and s.bar.children.potbg.tone == "FF40484C")
        assert(c.current.text:find("NECK04_103") and c.registered.text:find("{#FFFFFF}青いしずく", 1, true))
        assert(c.registeredIcon.image == "blue" and c.method.text:find("自動選択") and c.count.text:find("2個"))
        assert(c.returnNormal.enabled == 1 and not c.recover and not c.register and not c.NECK)
        s.option("necklaces")
        assert(p.h > h and c.register.enabled == 0 and c.forget.enabled == 0)
        check_skin()
        hover("necklaces")
        hover("slots")
        assert(c.candidate1.text:find("青いしずく") and c.candidate1Level.text:find("540"))
        assert(c.candidate1Check.visible == 1 and c.candidate2Level.text:find("480"))
        s.option("slots")
        assert(c.register.visible == 0 and c.candidate1.visible == 0 and c.NECKLabel.text:find("ネックレス"))
        assert(c.RH.y == c.LH.y and c.RH_SUB.y == c.LH_SUB.y and c.RH_SUB.y > c.RH.y)
        check_skin()
        hover("necklaces")
        hover("slots")
        hover("NECK")
        assert(c.NECKCheck.image == "hero_btn_check_on" and c.slotCount.text:find("13 / 13"))
        s.option("slots")
        assert(p.h == h and c.NECK.visible == 0)
        check_skin()
        s.tick(10)
        s.option("close")
        assert(scans == 1 and #s.requests == 0 and not next(s.disk) and not s.log)
        s.option("returnNormal")
        assert(s.pending.id == "333"); s.complete()
        assert(s.worn.NECK.id == "333" and not s.disk["settings_100.json"])
        s = start(); alternatives(s); s.click("neck")
        assert(s.pending.id == "333"); s.complete()
        assert(#s.requests == 2 and s.worn.NECK.id == A and not s.log)
        s.click("neckAuto"); s.move("jsr"); s.complete()
        assert(s.requests[3].id == "333" and s.requests[4].id == A)
    end
    do
        local s = start()
        alternatives(s)
        for _, value in ipairs({540, "None", -1}) do
            s.bag[N].UseLv = value
            local c = s.panel().children
            assert(c.returnNormal.enabled == 0 and c.method.text:find("要登録") and c.count.text:find("2個"))
            assert(c.registered.text:find(value == 540 and "同じ" or "比較"))
            s.option("returnNormal"); s.option("close")
            s.click("neck"); s.result("右クリック")
            assert(not s.pending and #s.requests == 0 and not next(s.disk))
        end
        s.bag[N], s.bag["333"] = nil, nil
        local c = s.panel().children
        assert(c.method.text:find("未登録") and c.registeredIcon.image == "unknown_item")
        assert(c.registered.text:find("候補なし") and c.count.visible == 0 and c.returnNormal.enabled == 0)
        s.option("close")
        s.bag[N] = gear(N, "NECK", "Single")
        assert(s.panel().children.registered.text:find("Single"))
        s.option("returnNormal"); s.complete()
        assert(s.worn.NECK.id == N)
    end
    do
        local s = start()
        alternatives(s)
        local p = s.panel()
        s.bag["333"] = nil
        s.option("returnNormal")
        assert(not s.pending and p.visible == 1 and p.children.registered.text:find("Regular"))
        s.option("returnNormal"); s.complete(); assert(s.worn.NECK.id == N)
        s.option("register")
        local c = p.children
        assert(c.method.text:find("手動登録") and c.registeredIcon.image == "chain")
        assert(c.returnNormal.enabled == 0 and c.register.enabled == 0 and c.forget.enabled == 1)
        assert(not c.registered.text:find(N:sub(-5)) and codec.decode(s.disk["settings_100.json"]).normal == N)
        s.click("neck"); s.complete()
        alternatives(s)
        s.option("necklaces")
        assert(c.method.text:find("手動登録") and c.registered.text:find("Regular") and c.count.text:find("2個"))
        assert(c.candidate2Check.visible == 1)
        s.click("neck"); assert(s.pending.id == N); s.complete()
        local regular = s.bag[N]
        s.bag[N] = nil
        assert(s.panel().children.registered.text:find("登録品が見つかりません"))
        assert(c.returnNormal.enabled == 0)
        s.bag[N] = regular; regular.invIndex = nil
        s.event("EQUIP_ITEM_LIST_GET")
        assert(c.method.text:find("使用不可") and c.returnNormal.enabled == 0)
        regular.invIndex = 922
        local n = #s.requests
        s.option("forget")
        assert(c.method.text:find("自動選択") and c.registeredIcon.image == "blue" and c.candidate2Check.visible == 0)
        assert(#s.requests == n and not codec.decode(s.disk["settings_100.json"]).normal and not s.log)
    end
    do
        local s = start()
        s.width, s.height = 640, 480
        s.country = "Korean"
        s.init()
        s.worn.NECK.Name = string.rep("Long name ", 6)
        for i = 1, 9 do
            local id = tostring(400 + i)
            s.bag[id] = gear(id, "NECK", "Candidate " .. i)
            s.bag[id].UseLv = 400 + i
        end
        s.bag[N].UseLv = 480
        s.bar:SetPos(416, 454); s.env.VAKARINESWITCH_DRAG_END()
        local p = s.panel()
        local c = p.children
        assert(c.method.text:find("Auto") and c.count.text:find("10 items"))
        assert(c.current.text:find(s.worn.NECK.Name, 1, true) and c.returnNormal.y > c.current.y)
        in_bounds(p, 640, 480)
        s.option("necklaces"); in_bounds(p, 640, 480)
        assert(c.page.text:find("1 / 3") and c.prev.enabled == 0 and c.candidate1Level.text:find("480"))
        s.option("next"); s.option("next")
        assert(c.page.text:find("3 / 3") and c.next.enabled == 0 and c.candidate3.visible == 0)
        assert(c.candidate2.text:find("Candidate 1") and c.candidate1Check.visible == 0)
        s.option("prev")
        for _, size in ipairs({130, 100, 115}) do
            s.resize(size); in_bounds(p, 640, 480)
            assert(c.page.visible == 1 and c.page.text:find("2 / 3"))
        end
        s.option("slots"); in_bounds(p, 640, 480)
        assert(c.NECKLabel.text:find("Necklace") and c.next.visible == 0)
        s.option("BELT")
        assert(c.BELTCheck.image == "hero_btn_check_off" and c.slotCount.text:find("12 / 13"))
        s.cid = "200"; s.event("GAME_START")
        assert(p.visible == 0)
        s.panel()
        assert(c.registered.text:find("Loading") and c.returnNormal.enabled == 0)
        s.event("GAME_START_3SEC")
        assert(c.registered.text:find("Regular") and c.slotCount.text:find("13 / 13"))
        assert(not s.log and #s.requests == 0)
    end
    do
        local s = start()
        s.defer_start = true
        s = start(s)
        local read, count = s.env.session.GetInvItemList, 0
        s.env.session.GetInvItemList = function() count = count + 1 end
        local c = s.panel().children
        assert(count == 0 and c.registered.text:find("読み込み中"))
        s.event("GAME_START_3SEC")
        assert(count == 1 and c.registered.text:find("読み込み中") and c.returnNormal.enabled == 0)
        s.env.session.GetInvItemList = read
        s.event("EQUIP_ITEM_LIST_GET")
        assert(c.registered.text:find("Regular") and not s.log and not next(s.disk))
    end
    do
        local s = start_logged()
        local c = s.panel().children
        assert(s.sound == 0 and c.soundState.text:find("OFF"))
        assert(c.soundTrack.checked == 0 and c.soundTrack.hit == 0 and c.soundTrack.skin == "skillability_trait_switch")
        s.option("sound")
        assert(c.soundTrack.checked == 1 and c.lockTrack.checked == 0)
        assert(s.sound == 1 and c.soundState.text:find("ON") and #s.requests == 0)
        s.option("close"); s = start(s); s.panel()
        assert(s.sound == 1)
        s.option("sound"); assert(s.sound == 1)
        s.readonly = true; s.option("sound")
        assert(s.sound == 1 and s.panel().children.soundState.text:find("OFF"))
        s.readonly = false
        s.env.imcSound.PlaySoundEvent = function() error("Audio unavailable") end
        s.option("sound")
        assert(s.log:find("sound/play") and #s.requests == 0)
        s.click("neck"); s.complete(); s.result("アニマス再装着")
        assert(s.worn.NECK.id == A and #s.requests == 2 and not codec.decode(s.disk["recovery_100.json"]).active)
    end
    -- A manual full swap must finish directly on Animus regardless of auto switches.
    for mask = 0, 7 do
        local s = wearing_regular()
        if mask % 2 == 1 then s.click("gearAuto") end
        if math.floor(mask / 2) % 2 == 1 then s.click("neckAuto") end
        if mask >= 4 then s.click("pot") end
        local settings = s.disk["settings_100.json"]
        s.click("gear")
        assert(codec.decode(s.disk["recovery_100.json"]).original.NECK == N)
        s.complete()
        assert(s.worn.NECK.id == A and s.bag[N], "Manual armor must finish on Animus")
        assert(#s.requests == 26 and s.requests[26].slot == "NECK" and s.requests[26].id == A)
        for _, request in ipairs(s.requests) do assert(request.id ~= N) end
        for i = 1, 12 do assert(s.worn[slots[i]].id == tostring(1000 + i)) end
        assert(s.disk["settings_100.json"] == settings and not s.log)
        assert(not codec.decode(s.disk["recovery_100.json"]).active)
        s.result("アニマス装着")
    end
    do
        local s = wearing_regular()
        s.option("NECK"); s.click("neckAuto"); s.click("gear"); s.complete()
        assert(#s.requests == 24 and s.worn.NECK.id == N)
        for _, request in ipairs(s.requests) do assert(request.slot ~= "NECK") end
        s.click("neck"); s.complete(); assert(s.worn.NECK.id == A)
        s = wearing_regular(); s.click("gearAuto"); s.move("jsr"); s.complete()
        assert(#s.requests == 26 and s.worn.NECK.id == N)
        s = wearing_regular(); s.click("gearAuto"); s.click("neckAuto"); s.move("jsr"); s.complete()
        assert(#s.requests == 26 and s.worn.NECK.id == A)
        s = wearing_regular(); s.remove("NECK"); s.click("gear"); s.complete()
        assert(#s.requests == 25 and s.worn.NECK.id == A)
        s = start(); s.bag["333"] = gear("333", "NECK", "NECK04_103")
        s.click("gear"); s.complete(); s.result("アニマス再装着")
        assert(s.worn.NECK.id == A and #s.requests == 26)
    end
    do
        local s = wearing_regular()
        s.click("gear"); s.bag[A] = nil
        s.bag["333"] = gear("333", "NECK", "NECK04_103")
        s.complete()
        assert(s.worn.NECK.id == N and #s.requests == 26 and not s.log)
        s.result("アニマスを装着できません")
        s = wearing_regular()
        s.click("gear"); s.until_request("NECK", A)
        s.pending = nil; s.tick(3.1)
        assert(#s.requests == 26 and not s.worn.NECK)
        assert(codec.decode(s.disk["recovery_100.json"]).original.NECK == N)
        s.advance(2, true)
        assert(s.worn.NECK.id == N and #s.requests == 27)
        s.result("装備を復元しました")
    end
    do
        for _, scenario in ipairs({"missing", "unusable", "ambiguous"}) do
            local s = wearing_regular()
            if scenario == "missing" then s.bag[A] = nil
            elseif scenario == "unusable" then s.bag[A].invIndex = nil
            else s.bag["333"] = gear("333", "NECK", "NECK04_103") end
            s.option("sound"); s.click("gear"); s.complete()
            assert(s.worn.NECK.id == N and #s.requests == 26 and not s.log and s.sound == 1)
            s.result(({missing = "見つかりません", unusable = "装着できません", ambiguous = "先に装着"})[scenario])
        end
        local s = wearing_regular()
        s.click("gear"); s.battle = 1; s.ack()
        assert(#s.requests == 1 and not s.worn.NECK)
        s.advance(10); s.result("装着再開待ち"); assert(#s.requests == 1)
        s.battle = 0; s.advance(2, true)
        assert(#s.requests == 2 and s.worn.NECK.id == N)
    end
    do
        local s = start()
        local record = codec.encode({cid = "100", active = true, original = {NECK = N}})
        s.disk["settings_100.json"] = codec.encode({cid = "100", normal = N, neckAuto = true})
        s.disk["recovery_100.json"] = record
        s = start(s)
        s.result("装備未復帰")
        s.move("jsr"); s.tick(1); s.click("neck")
        assert(#s.requests == 0 and s.notices[1]:find("通常のネックレスに戻す"))
        local controls = s.panel().children
        assert(controls.warning.text:find("ネックレス") and controls.recover.enabled == 0)
        assert(controls.warningBg.tone == "FF792729")
        assert(controls.returnNormal.enabled == 1)
        s.option("recover"); assert(not s.pending)
        s.battle = 1; s.option("returnNormal"); assert(not s.pending)
        s.battle = 0; s.option("returnNormal")
        assert(s.pending.id == N and s.disk["recovery_100.json"] == record)
        s.complete()
        assert(s.worn.NECK.id == N and not codec.decode(s.disk["recovery_100.json"]).active)
        assert(s.panel().children.recover.visible == 0 and controls.warning.visible == 0)
        s.click("neck"); s.complete(); s.click("neck"); s.complete()
        assert(s.worn.NECK.id == A and #s.requests == 4 and not s.log)
        s.result("アニマス再装着")
    end
    do
        for _, reason in ipairs({"manual", "other", "unregistered", "multi", "unavailable"}) do
            local s = start()
            local original = {NECK = N}
            if reason == "multi" then original.SHIRT = "1005" end
            if reason == "manual" then s.worn.NECK = gear("444", "NECK", "Manual") end
            if reason == "unavailable" then s.bag[N] = nil end
            if reason ~= "unregistered" then
                s.disk["settings_100.json"] = codec.encode({cid = "100", normal = reason == "other" and "334" or N})
            end
            local record = codec.encode({cid = "100", active = true, original = original})
            s.disk["recovery_100.json"] = record
            s = start(s); s.option("returnNormal"); s.tick()
            assert(#s.requests == 0 and not s.log and s.disk["recovery_100.json"] == record, reason)
        end
    end
    do
        -- Return to the barracks with a notice open. The next character has a
        -- registered necklace and two candidates, so using stale settings fails.
        local s = start()
        s.click("pot"); s.click("neck"); s.complete()
        s.result("アニマス再装着")
        s.destroy("vakarineswitch_notice")
        s.disk["settings_200.json"] = codec.encode({cid = "200", normal = N, sound = true})
        s.cid = "200"
        s.bag["334"] = gear("334", "NECK", "Spare")
        s.worn.NECK, s.bag[A], s.bag[N] = s.bag[N], s.worn.NECK, nil
        s.tick(0.3); s.event("GAME_START"); s.event("GAME_START_3SEC"); s.tick()
        assert(not s.log and #s.notices == 0, "Character change used a destroyed notice")
        assert(s.bar.children.slash.visible == 0)
        s.click("neck"); s.complete(); s.result("アニマス装着")
        assert(s.worn.NECK.id == A and s.sound == 1)
        s.destroy("vakarineswitch_notice")
        s.click("neck"); s.complete(); s.result("アニマス再装着")
        assert(#s.requests == 5 and s.requests[4].id == N and s.requests[5].id == A)
        assert(s.sound == 2 and not s.log and #s.notices == 0)
        assert(not codec.decode(s.disk["recovery_200.json"]).active)
    end
    do
        local s = start()
        s.option("sound"); s.destroy("vakarineswitch_options")
        s.move("field"); s.option("sound")
        assert(s.frames.vakarineswitch_options.visible == 1)
        s.destroy("vakarineswitch_options")
        s.cid = "200"; s.event("GAME_START"); s.event("GAME_START_3SEC"); s.tick()
        assert(not s.log and #s.notices == 0)
        s.click("neckAuto"); s.move("raid"); assert(s.pending and s.pending.id == N)
        s.battle = 1; s.ack()
        s.result("戦闘解除待ち"); s.tick(30.1)
        s.result("アニマス未復帰")
        local record = s.disk["recovery_200.json"]
        s.destroy("vakarineswitch_notice"); s.init(); s.tick(0.6)
        s.result("アニマス未復帰")
        assert(s.bar.children.alert1.visible == 1 and s.disk["recovery_200.json"] == record)
        s.resize(130)
        assert(s.bar.children.alert1.x == s.bar.children.neck.x and s.bar.children.alert1.w == s.bar.children.neck.w)
        assert(s.frames.vakarineswitch_notice.h == 34 and s.frames.vakarineswitch_notice.hit == 0)
        local panel, warning = s.panel(), s.frames.vakarineswitch_notice
        for _, y in ipairs({0, 566, 300}) do
            s.bar:SetPos(370, y)
            s.env.VAKARINESWITCH_DRAG_END()
            s.tick(0.6)
            assert(warning.layer == hud + 1 and panel.layer == warning.layer)
            assert(warning.visible == 1 and panel.visible == 1 and panel.children.warning.visible == 1)
            assert(warning.y >= 0 and warning.y + warning.h <= 600)
            assert(warning.y + warning.h <= panel.y or panel.y + panel.h <= warning.y
                or warning.x + warning.w <= panel.x or panel.x + panel.w <= warning.x,
                "Recovery notice overlaps settings")
        end
        -- A full-height panel already has a recovery row. The duplicate
        -- notice must not obscure it or any other controls on small screens.
        s.width, s.height = 640, 480
        s.event("CHANGE_RESOLUTION")
        s.bar:SetPos(112, 0)
        s.env.VAKARINESWITCH_DRAG_END()
        s.option("slots")
        s.tick(0.1)
        assert(panel.children.warning.visible == 1 and warning.visible == 0)
        s.option("close")
        s.tick(0.1)
        assert(warning.visible == 1 and warning.hit == 0)
        s.width, s.height = 800, 600
        s.event("CHANGE_RESOLUTION")
        assert(s.disk["recovery_200.json"] == record and #s.requests == 1)
        s.destroy("vakarineswitch_notice"); s.tick(0.3)
        s.result("アニマス未復帰")
        s.battle = 0; s.option("recover"); s.complete(); s.result("アニマス再装着")
        assert(#s.requests == 2 and not s.log)
        assert(#s.notices == 1 and s.notices[1]:find("30秒"), table.concat(s.notices, " "))
    end
    do
        local s = start()
        s.click("neck"); s.complete()
        s.destroy("vakarineswitch_notice"); s.tick(2)
        assert(not s.frames.vakarineswitch_notice and not s.log)
        s.bag[N] = nil
        s.click("neck"); s.result("交換用")
        s.destroy("vakarineswitch_notice")
        s.bag[N] = gear(N, "NECK", "Regular")
        s.click("neck"); s.tick(); s.complete(); s.result("アニマス再装着")
        assert(#s.requests == 4 and not s.log and #s.notices == 0)
    end
    do
        -- A display failure while a request is in flight must not cancel it.
        local s = start_logged()
        s.battle = 1; s.click("gear"); s.battle = 0
        s.click("neck"); assert(s.pending)
        s.destroy("vakarineswitch_notice")
        local create = s.env.ui.CreateNewFrame
        s.env.ui.CreateNewFrame = function() error("UI unavailable") end
        s.tick(); s.complete()
        assert(s.log:find("UI unavailable", 1, true))
        assert(#s.requests == 2 and s.worn.NECK.id == A)
        assert(not codec.decode(s.disk["recovery_100.json"]).active)
        for _, text in ipairs(s.notices) do assert(not text:find("処理を中断")) end
        s.env.ui.CreateNewFrame = create
        s.tick(0.55); s.result("アニマス再装着")
    end
    do
        -- Loading and HUD events must not read stats, equipped items or the bag.
        local s = start()
        s.defer_start = true
        local record = codec.encode({cid = s.cid, active = true, original = {NECK = A}})
        s.disk["recovery_100.json"] = record
        s = start(s)
        assert(s.disk["recovery_100.json"] == record and not s.frames.vakarineswitch_notice)
        local reads = 0
        local function watch(api, key)
            local original = api[key]
            api[key] = function(...)
                reads = reads + 1
                return original(...)
            end
        end
        watch(s.env.info, "GetStat")
        for _, key in ipairs({"GetEquipItemList", "GetEquipItemBySpot", "GetInvItemList"}) do
            watch(s.env.session, key)
        end
        s.event("EQUIP_ITEM_LIST_GET"); s.event("CHANGE_RESOLUTION"); s.init()
        s.tick(4)
        assert(s.bar.visible == 1 and s.bar.children.hp.text:find("--%", 1, true))
        assert(s.bar.children.hpFill.visible == 0)
        assert(reads == 0 and s.disk["recovery_100.json"] == record)
        s.event("GAME_START_3SEC"); s.tick()
        assert(reads > 0 and not codec.decode(s.disk["recovery_100.json"]).active)
        assert(s.bar.children.hp.text:find("42%", 1, true))
        assert(s.bar.children.hpFill.visible == 1 and s.bar.children.hpFill.w == 24)
        reads = 0
        s.move("field", true); s.tick(3.5)
        assert(reads == 0 and not s.log and s.bar.children.hp.text:find("--%", 1, true))
        s.event("GAME_START_3SEC"); s.tick()
        assert(reads > 0 and #s.requests == 0)
    end
    do
        -- The wait starts on the client signal, not the first HUD refresh.
        local s = start()
        s.click("neckAuto"); s.move("jsr", true)
        s.event("ZONE_ENTER_COMPLETE"); s.tick(6)
        assert(#s.requests == 0)
        local original = s.env.session.GetInvItemList
        local probes = 0
        s.env.session.GetInvItemList = function()
            probes = probes + 1
            return nil
        end
        s.event("GAME_START_3SEC"); s.tick()
        s.event("GAME_START_3SEC"); s.tick(0.1)
        assert(probes == 1 and #s.requests == 0)
        s.tick(0.11); assert(probes == 2)
        s.env.session.GetInvItemList = original
        local equipped = s.env.session.GetEquipItemList
        s.env.session.GetEquipItemList = function() return {GetGuidList = noop} end
        s.event("EQUIP_ITEM_LIST_GET"); s.tick(0.21)
        s.env.session.GetEquipItemList = function() return list({gear("0", "NECK")}) end
        s.tick(0.21)
        assert(not s.pending and not s.log)
        s.env.session.GetEquipItemList = equipped
        s.tick(0.21); s.complete()
        s.event("GAME_START_3SEC"); s.tick(6)
        assert(#s.requests == 2 and s.worn.NECK.id == A)
        s.move("town", true); s.tick(3)
        assert(#s.requests == 2)
        s.event("GAME_START_3SEC"); s.complete()
        assert(#s.requests == 4 and s.worn.NECK.id == A)
    end
    do
        local s = start()
        s.click("gearAuto"); s.move("raid", true)
        local original, probes = s.env.session.GetInvItemList, 0
        s.env.session.GetInvItemList = function() probes = probes + 1 end
        s.event("GAME_START_3SEC")
        for i = 1, 25 do
            s.tick(i == 1 and 0.01 or 0.201)
            if i == 20 then s.event("GAME_START_3SEC") end
        end
        assert(probes == 25 and #s.requests == 0)
        s.env.session.GetInvItemList = original
        s.tick(0.21); s.event("GAME_START_3SEC"); s.tick(5)
        assert(#s.requests == 0 and not s.log)
        s.move("town"); s.move("raid", true); s.event("GAME_START_3SEC")
        s.tick(5.1); assert(#s.requests == 0)
    end
    do
        local s = start()
        s.click("neckAuto"); s.move("raid", true)
        s.click("neck"); assert(s.pending)
        s.complete(); s.event("GAME_START_3SEC"); s.tick(1)
        assert(#s.requests == 2)
        s.move("town", true); s.click("neckAuto"); s.click("neckAuto")
        s.event("GAME_START_3SEC"); s.tick()
        assert(#s.requests == 2)
        s.move("raid", true)
        s.battle = 1
        local bag = s.bag
        s.bag = {}
        s.event("GAME_START_3SEC"); s.tick()
        s.battle, s.bag = 0, bag
        s.tick(1); s.result("戦闘中"); assert(#s.requests == 2)
        s.move("town", true); s.move("field"); s.tick(1)
        assert(#s.requests == 2)
    end
    do
        local s = start()
        s.click("neckAuto"); s.event("MOVE_ZONE"); s.map = "raid"
        local get_class = s.env.GetClass
        s.env.GetClass = noop
        s.event("GAME_START_3SEC"); s.tick()
        assert(not s.pending)
        s.env.GetClass = get_class
        s.tick(0.3); s.complete()
        assert(#s.requests == 2)
        s.move("field", true)
        local session = s.env.session
        local get_session = session.GetMySession
        session.GetMySession = noop
        s.event("GAME_START_3SEC"); s.tick(0.3)
        session.GetMySession = get_session
        s.tick(0.3); s.complete()
        assert(#s.requests == 4)
    end
    do
        local s = start()
        local equipped = s.env.session.GetEquipItemList
        s.env.session.GetEquipItemList = function() return list({}) end
        s.move("field")
        assert(s.bar.children.hp.text:find("ffffff"))
        s.env.session.GetEquipItemList = equipped
        s.tick(0.21)
        assert(s.bar.children.hp.text:find("ff9926") and not s.log)
    end
    do
        -- Log isolated display errors without dropping a gear transaction.
        local s = start_logged()
        local stat = s.env.info.GetStat
        s.env.info.GetStat = function() error("Stat not ready") end
        for _ = 1, 4 do s.tick(0.25) end
        assert(s.log:find("VakarineSwitch v1%.%d+%.%d+ map=town event=tick/hp"))
        assert(select(2, s.log:gsub("Stat not ready", "")) == 1)
        assert(s.log:find("stack traceback", 1, true) and #s.notices == 0)
        assert(s.bar.children.hp.text:find("--%", 1, true))
        s.env.info.GetStat = stat
        s.env.GET_SPECIAL_OPTION_VALUE = function() error("Option unavailable") end
        s.event("EQUIP_ITEM_LIST_GET"); s.tick(0.3)
        assert(s.log:find("tick/scan_options", 1, true) and s.log:find("Option unavailable", 1, true))
        s.click("neck")
        s.env.info.GetBuff = function() error("Buff not ready") end
        s.tick(0.25); s.complete()
        assert(#s.requests == 2 and s.worn.NECK.id == A and s.log:find("Buff not ready", 1, true))
    end
    do
        local s = start_logged()
        s.env.debug = false
        s.env.GetClass = function() error("Map lookup failed") end
        s.event("ZONE_ENTER_COMPLETE")
        assert(#s.notices == 1 and s.log:find("event=ZONE_ENTER_COMPLETE", 1, true))
        assert(s.log:find("Map lookup failed", 1, true) and not s.log:find("stack traceback", 1, true))
        s.env.xpcall, s.readonly = false, true
        s.event("GAME_START")
        assert(s.printed:find("event=GAME_START", 1, true) and not s.pending)
    end
    do
        local s = start_logged()
        s.click("neck")
        s.env.ITEM_EQUIP = function() error("Equip failed " .. A) end
        s.ack()
        check_active(s)
        assert(s.log:find("tick/gear step=2 slot=NECK", 1, true))
        assert(s.log:find("Equip failed", 1, true) and not s.log:find(A, 1, true))
        assert(codec.decode(s.disk["recovery_100.json"]).active and #s.notices == 1)
        s.tick(1); s.result("アニマス未復帰")
        assert(#s.requests == 1)
    end
    do
        local s = start()
        s.worn.NECK = nil
        s.click("neck"); s.result("アニマスが見つかりません")
        check_active(s)
        assert(not s.pending and not s.disk["recovery_100.json"])
        s.tick(2.2); assert(s.frames.vakarineswitch_notice.visible == 0)
        s.worn.NECK, s.bag[N] = s.bag[N], nil
        s.battle = 1; s.click("neck"); s.result("アニマスが見つかりません")
        s.battle = 0
        s.bag[A] = gear(A, "NECK", "NECK04_103")
        s.bag[A].IsPrivate = "YES"
        s.click("neck"); s.result("アニマスを装着できません")
        s.bag[A] = nil
        s.country = "Korean"; s = start(s)
        s.click("neck"); s.result("Animus not found")
        assert(#s.requests == 0)
    end
    do
        local s = start()
        s.worn.NECK = nil
        local saved = codec.encode({cid = "100", active = true, original = {NECK = "1122"}})
        s.disk["recovery_100.json"] = saved
        s = start(s); s.result("装備未復帰")
        s.click("neck"); s.result("装備未復帰"); s.result("アニマスが見つかりません")
        s.tick(0.7); s.result("アニマスが見つかりません")
        s.tick(2); s.result("装備未復帰")
        assert(not s.frames.vakarineswitch_notice.children.result.text:find("見つかりません"))
        assert(not s.pending and s.disk["recovery_100.json"] == saved)
    end
    do
        local s = start()
        local right = s.env.ui.RBUTTONDOWN
        for _, key in ipairs({"hp", "gear", "neck", "pot", "gearAuto", "neckAuto"}) do
            s.click(key, nil, right)
            s.env[s.bar.events[right]](s.bar, s.bar)
            assert(s.frames.vakarineswitch_options.visible == 1, key)
            s.tick(0.25)
            s.env[s.bar.events[right]](s.bar, s.bar)
            assert(s.frames.vakarineswitch_options.visible == 0)
            s.tick(0.25)
        end
        assert(#s.requests == 0 and not s.disk["settings_100.json"])
        s.disk["settings_100.json"] = codec.encode({cid = "100", normal = N})
        s = start(s)
        s.env.dic.getTranslatedStr = function() error("Translation unavailable") end
        s.click("neck", nil, right)
        assert(s.frames.vakarineswitch_options.visible == 1 and not s.pending)
    end
    do
        -- A layout migrates once, without copying a character's switches or gear.
        local s = start()
        local old = codec.encode({cid = "100", x = 750, y = 500, lock = true, normal = N, sound = true,
            gearAuto = true, neckAuto = true, pot = true, skip = {BELT = true}})
        s.disk["settings_100.json"] = old
        s.disk["settings_200.json"] = codec.encode({cid = "200", x = 17, y = 18, lock = false})
        s = start(s)
        assert(s.bar.x == 650 and s.bar.y == 500 and s.bar.move == 0)
        local shared = codec.decode(s.disk["layout.json"])
        assert(shared.x == 750 and shared.ui_scale == 100 and shared.y == 500 and shared.lock == true)
        for key in pairs(shared) do assert(key == "x" or key == "y" or key == "lock" or key == "ui_scale") end
        assert(s.disk["settings_100.json"] == old)
        s.cid = "200"; s.event("GAME_START")
        assert(s.bar.x == 650 and s.bar.y == 500 and s.bar.move == 0)
        assert(s.bar.children.gearAuto.tooltip:find("OFF") and s.bar.children.neckAuto.tooltip:find("OFF"))
        assert(s.bar.children.slash.visible == 0)
        s.option("lock")
        s.option("slots")
        assert(s.bar.move == 1 and s.frames.vakarineswitch_options.children.BELTCheck.image == "hero_btn_check_on")
        s.bar:SetPos(219, 144); s.env.VAKARINESWITCH_DRAG_END()
        s.cid = "100"; s = start(s)
        assert(s.bar.x == 219 and s.bar.y == 144 and s.bar.move == 1)
        assert(s.bar.children.gearAuto.tooltip:find("ON") and s.bar.children.neckAuto.tooltip:find("ON"))
        assert(s.bar.children.slash.visible == 1)
        s.click("gearAuto")
        local prefs = codec.decode(s.disk["settings_100.json"])
        assert(prefs.normal == N and prefs.skip.BELT and prefs.sound)
        assert(prefs.x == nil and prefs.y == nil and prefs.lock == nil and prefs.cid == "100")
    end
    do
        -- Preserve the old right edge without shifting bars deliberately placed elsewhere.
        local s = start()
        s.width, s.height = 1920, 1080
        s.disk["layout.json"] = codec.encode({x = 1552, y = 460, lock = false, ui_scale = 115})
        s = start(s)
        assert(s.bar.x + s.bar.w == 1920 and s.bar.y == 460)
        s.option("larger")
        assert(s.bar.x + s.bar.w == 1920 and s.panel().x + s.panel().w == 1920)
        s.bar:SetPos(1552, 460); s.env.VAKARINESWITCH_DRAG_END()
        s.option("smaller")
        s = start(s)
        assert(s.bar.x == 1552 and s.bar.w == 172)
    end
    do
        local s = start()
        s.bar:SetPos(650, 595); s.env.VAKARINESWITCH_DRAG_END()
        s.option("lock")
        assert(s.bar.x == 628 and s.bar.y == 525)
        s.width, s.height = 0, 0
        s.event("CHANGE_RESOLUTION"); s.tick(0.6)
        assert(codec.decode(s.disk["layout.json"]).x == 628)
        s.width, s.height = 640, 480
        s.event("CHANGE_RESOLUTION")
        assert(s.bar.x == 468 and s.bar.y == 405 and s.bar.move == 0)
        local panel = s.frames.vakarineswitch_options
        assert(panel.x + panel.w <= 640 and panel.y >= 0 and panel.y + panel.h <= 480)
        if client then
            s.scene_width, s.scene_height = 300, 200
            s.tick(0.6)
            assert(s.bar.x == 428 and s.bar.y == 325)
        end
        local corrected = codec.decode(s.disk["layout.json"])
        assert(corrected.x == 628 and corrected.y == 525 and corrected.lock)
        s.width, s.height, s.scene_width, s.scene_height = 800, 600, nil, nil
        s.bar:SetPos(-500, 3000); s.tick(0.6)
        assert(s.bar.x == corrected.x and s.bar.y == corrected.y)
        s.option("lock")
        s.dragging = true; s.bar:SetPos(90, 80); s.tick(0.6)
        assert(s.bar.x == 90 and s.bar.y == 80)
        s.dragging = false; s.env.VAKARINESWITCH_DRAG_END()
        assert(codec.decode(s.disk["layout.json"]).x == 90)
    end
    do
        local s = start()
        s.click("neckAuto"); s.move("raid"); s.complete()
        assert(#s.requests == 2)
        s.init(); s.event("GAME_START"); s.event("ZONE_ENTER_COMPLETE"); s.tick(0.6)
        assert(s.bar.visible == 1 and s.bar.children.neckAuto.tooltip:find("ON"))
        s.bar:ShowWindow(0); s.event("GAME_START_3SEC")
        assert(s.bar.visible == 1)
        s.bar:ShowWindow(0); s.tick(0.6)
        assert(s.bar.visible == 1 and #s.requests == 2)
        s.click("neck"); s.init(); s.event("GAME_START"); s.complete()
        assert(#s.requests == 4 and s.worn.NECK.id == A)
    end
    -- The server can return both weapons of set two for a single unequip.
    for _, automatic in ipairs({false, true}) do
        local s = start()
        s.line, s.selected, s.linked = 0, 2, true
        if automatic then s.click("gearAuto"); s.click("neckAuto"); s.move("jsr")
        else s.click("gear") end
        s.complete()
        assert(#s.requests == 25, s.notices[1] or "Expected one removal for the second set")
        assert(s.requests[10].slot == "RH_SUB" and s.requests[11].slot == "LH")
        assert(s.requests[23].id == "1003" and s.requests[24].id == "1004")
        for i = 1, 12 do assert(s.worn[slots[i]].id == tostring(1000 + i)) end
        assert(s.worn.NECK.id == A and s.selected == 2 and s.line == 0)
        assert((json or vim.json).decode(s.disk["recovery_100.json"]).active == false)
        s.result(automatic and "アニマス再装着" or "装備着脱完了")
    end
    -- The off-hand can disappear later or reach the bag after the slot clears.
    local function at_second_set(s)
        s = s or start()
        s.click("gear"); s.until_request("RH_SUB", "")
        assert(#s.requests == 10)
        return s
    end
    -- A hit after the RH_SUB request can outlast its deadline with both
    -- battle flags clear. Recover only the slots that actually became empty.
    for _, country in ipairs({"Japanese", "English"}) do
        for _, size in ipairs({100, 115, 130}) do
            for _, late in ipairs({false, true}) do
                local s = start_logged()
                local jp = country == "Japanese"
                s.country = country
                s.init(); s.resize(size); s.option("close")
                local c = s.bar.children
                s.event("TAKE_DAMAGE"); s.click("gear")
                assert(c.gearRim.tone == "FFFFD52E")
                s.click("gear"); s.result(jp and "開始待ち　約10秒　鎧で取消" or "Waiting to start ~10s. Click armor to cancel.")
                assert(c.gearRim.tone == "FF49E3EE" and c.gear.tooltip:find(jp and "取り消す" or "to cancel"))
                s.advance(2.1); s.result(jp and "約8秒" or "~8s")
                s.click("gear"); s.result(jp and "取り消しました" or "Canceled queued gear swap")
                assert(#s.requests == 0 and c.gearRim.tone == "FFC5A269")
                s.advance(8.5)
                s.click("gear"); s.until_request("RH_SUB", "")
                check_active(s, "gear")
                s.event("TAKE_DAMAGE"); s.tick()
                s.result(jp and "装着再開待ち　約10秒　取消不可" or "Waiting to resume ~10s. Cannot cancel.")
                s.click("gear"); s.event("CHANGE_RESOLUTION")
                for _, event in ipairs({s.env.ui.MOUSEON, s.env.ui.LBUTTONDOWN, s.env.ui.MOUSEOFF}) do
                    s.click("gear", nil, event)
                    check_active(s, "gear", true)
                end
                local log = s.diagnostic
                assert(log:find("event=combat_wait slot=RH_SUB action=unequip source=damage"), log)
                s.advance(4); s.result(jp and "約6秒" or "~6s")
                if late then s.ack() else s.pending = nil end
                s.event("TAKE_DAMAGE"); s.advance(0.3); s.result(jp and "約10秒" or "~10s")
                s.advance(9.7); s.result(jp and "約1秒" or "~1s")
                check_active(s, "gear", true)
                assert(s.diagnostic == log and #s.requests == 10 and not s.pending)
                s.advance(0.6)
                check_active(s, "gear")
                s.advance(4, true)
                check_active(s)
                assert(#s.requests == (late and 20 or 19), s.diagnostic)
                local restored = {}
                for i = 11, #s.requests do
                    local op = s.requests[i]
                    assert(op.id ~= "" and not restored[op.slot] and s.worn[op.slot].id == op.id)
                    restored[op.slot] = true
                end
                assert((restored.RH_SUB or false) == late and not restored.LH_SUB)
                assert(s.worn.RH_SUB.id == "1003" and s.worn.LH_SUB.id == "1004")
                assert(s.diagnostic:find("event=combat_resume") and not s.diagnostic:find("round=2"))
                assert(not s.log and not codec.decode(s.disk["recovery_100.json"]).active)
            end
        end
    end
    do
        local s = at_second_set(start_logged())
        s.pending = nil
        s.env.world = {GetActor = function() return {IsBattleState = function() return 1 end} end}
        s.tick(); s.result("装着再開待ち　取消不可")
        assert(s.diagnostic:find("action=unequip source=actor"))
        s.event("TAKE_DAMAGE"); s.advance(1); s.result("約9秒")
        s.advance(10); s.result("装着再開待ち　取消不可")
        s.advance(11); s.event("TAKE_DAMAGE"); s.advance(1)
        s.result("装着再開待ち　取消不可")
        s.advance(7.2)
        assert(#s.requests == 10 and s.diagnostic:find("reason=combat_limit") and not s.diagnostic:find("combat_resume"))
        assert(codec.decode(s.disk["recovery_100.json"]).active)
        s.result("装備未復帰"); check_active(s)
    end
    print("PASS manual gear pauses after damage, delayed replies, countdowns and time limits")
    for _, delayed in ipairs({false, true}) do
        local s = at_second_set()
        s.linked, s.delay_partner = delayed, true
        s.ack()
        assert(not s.pending)
        if not delayed then s.remove("LH_SUB", true) end
        s.tick(0.3)
        assert(not s.pending and #s.requests == 10)
        s.bag[s.delayed.id] = s.delayed
        s.complete()
        assert(#s.requests == 25 and s.worn.LH_SUB.id == "1004")
    end
    do
        local s = at_second_set()
        s.linked, s.delay_partner = true, true
        s.ack()
        s.bag[s.delayed.id] = gear("2222", "LH_SUB")
        s.advance(10, true)
        assert(not s.pending and #s.requests == 20 and s.worn.RH_SUB.id == "1003")
        s.result("補助武器2")
        s.country = "Korean"; s = start(s)
        s.result("Off-hand 2")
        s.bag[s.delayed.id] = s.delayed
        s.option("recover"); s.complete()
        assert(#s.requests == 21 and s.worn.LH_SUB.id == "1004")
    end
    do
        local s = at_second_set()
        s.worn.LH_SUB = gear("3333", "LH_SUB")
        s.ack(); s.advance(5, true)
        assert(#s.requests == 20 and s.worn.LH_SUB.id == "3333")
        s.option("recover"); s.complete()
        assert(s.worn.LH_SUB.id == "3333" and s.worn.RH_SUB.id == "1003")
        s.result("補助武器2")
        assert(s.frames.vakarineswitch_notice.children.result.text:match("補助武器2$"))
    end
    do
        local s = at_second_set()
        s.linked, s.battle = true, 1
        s.ack(); s.advance(10); s.result("装着再開待ち")
        assert(#s.requests == 10 and not s.pending)
        s.battle = 0; s.advance(3, true)
        assert(#s.requests == 21 and not s.pending and s.selected == 1)
        for i = 11, 21 do assert(s.requests[i].id ~= "") end
        assert(not codec.decode(s.disk["recovery_100.json"]).active)
    end
    for _, slot in ipairs({"RH_SUB", "LH_SUB"}) do
        local s = start()
        s.option(slot); s.click("gear")
        s.result("ON/OFF")
        assert(not s.pending and not s.disk["recovery_100.json"])
        s.worn[slot] = nil
        s.click("gear"); s.complete()
        assert(#s.requests == 24 and s.worn[slot] == nil)
    end
    do
        local s = start()
        s.worn.LH_SUB = nil
        s.click("gear")
        s.worn.LH_SUB = gear("3333", "LH_SUB")
        s.ack(); s.complete()
        assert(#s.requests == 1 and s.worn.LH_SUB.id == "3333")
    end
    for mask = 0, 7 do
        local g, n, p = mask % 2 == 1, math.floor(mask / 2) % 2 == 1, mask >= 4
        local s = start()
        for key, x in pairs({gear = 4, neck = 90, pot = 90, bottle = 96, slash = 91}) do
            local pic = s.bar.children[key]
            assert(pic.left == x and pic.x == x and pic.w + x <= 172 and pic.h + pic.y <= 75)
        end
        assert(s.bar.children.gearAuto.tooltip:find("OFF") and s.bar.children.slash.visible == 0)
        if g then s.click("gearAuto") end
        if n then s.click("neckAuto") end
        if p then s.click("pot") end
        assert(#s.requests == 0)
        s = start(s)
        s.buff = 4139
        s.event("BUFF_ADD", s.buff); s.event("BUFF_UPDATE", s.buff)
        assert(#s.removed == (p and 2 or 0))
        s.move("field"); s.move("town"); assert(#s.requests == 0)
        s.move("jsr"); s.complete()
        local count = g and 26 or n and 2 or 0
        assert(#s.requests == count and s.worn.NECK.id == A, mask)
        if g then
            assert(s.requests[14].slot == "SHIRT" and s.requests[21].slot == "RING2")
            for i = 1, 4 do assert(s.requests[21 + i].slot == slots[i]) end
            for i = 1, 12 do assert(s.worn[slots[i]].id == tostring(1000 + i)) end
            assert(s.requests[26].id == A and s.line == 1 and s.selected == 1)
        else
            assert(not s.selections)
        end
        s.event("GAME_START_3SEC"); s.move("raid"); s.move("raid")
        assert(#s.requests == count)
        s.move("field"); s.complete()
        assert(#s.requests == count + (n and 2 or 0))
    end
    -- F1 can target either set regardless of the active combat line.
    for _, line in ipairs({0, 1}) do
        for _, selected in ipairs({0, 1, 2}) do
            local run = start()
            run.line, run.selected = line, selected
            run.click("gear"); run.complete()
            assert(run.line == line and run.selected == (selected == 0 and line + 1 or selected))
            assert(#run.requests == 26 and run.requests[24].selected == 2)
            run.result("装備着脱完了")
        end
    end
    -- Recovery from a previous build, with set one already restored. A manually
    -- restored second main hand must be left in place, even after a line change.
    for _, restored in ipairs({2, 3, 13}) do
        local run, original = start(), {}
        for i, slot in ipairs(slots) do
            local e = run.worn[slot]
            original[slot] = e.id
            if i > restored then run.bag[e.id], run.worn[slot] = e, nil end
        end
        run.disk["recovery_100.json"] = (json or vim.json).encode({
            active = true, cid = "100", original = original, line = 0})
        run = start(run)
        assert(not run.pending)
        if restored < 13 then
            run.result(restored == 2 and "主武器2 ほか10件" or "補助武器2 ほか9件")
            run.option("recover"); run.complete()
            assert(run.requests[1].slot == "SHIRT" and run.requests[13 - restored].slot == "NECK")
            run.result("装備を復元しました")
        end
        assert(#run.requests == 13 - restored and run.selected == 1 and run.line == 1)
        for slot, id in pairs(original) do assert(run.worn[slot].id == id) end
        assert((json or vim.json).decode(run.disk["recovery_100.json"]).active == false)
    end
    local s = start()
    s.refuse_selection = true
    s.click("gear")
    assert(not s.pending and not s.disk["recovery_100.json"] and s.notices[1]:find("武器セット"))
    s = start(); s.env.DO_WEAPON_SLOT_CHANGE = nil; s.click("gear")
    assert(not s.pending and not s.disk["recovery_100.json"])
    for i = 1, 4 do s.option(slots[i]) end
    s.click("gear"); s.complete()
    assert(#s.requests == 18 and not s.selections)
    s = start(); s.click("gear"); s.until_request("RH_SUB", "1003")
    s.pending = nil; s.battle = 1; s.tick(); s.tick(30.1); s.battle = 0
    assert(s.selected == 1 and #s.requests == 24 and s.worn.RING2 and s.worn.SHIRT)
    s.result("主武器2 ほか2件")
    assert(s.notices[1]:find("主武器2") and s.notices[1]:find("30秒"))
    s.refuse_selection = true
    s.option("recover"); s.complete()
    s.result("主武器2 ほか1件")
    assert(s.worn.NECK.id == A and s.bar.children.alert1.visible == 0 and #s.requests == 25)
    s.refuse_selection = false
    s.option("recover"); s.complete()
    assert(s.selected == 1 and #s.requests == 27 and s.worn.RH_SUB.id == "1003")
    s = start(); s.click("gear"); s.until_request("RH_SUB", "1003")
    s.battle = 1; s.ack(); s.advance(10); s.battle = 0; s.advance(2, true)
    assert(s.selected == 1 and #s.requests == 26 and s.worn.LH_SUB.id == "1004")
    s = start(); s.click("gear"); s.until_request("LH", "1002"); s.ack()
    assert(s.selected == 2 and not s.pending)
    s.selected = 1; s.tick(0.2); s.tick(3)
    assert(s.selected == 1 and #s.requests == 23 and not s.worn.RH_SUB)
    s = start(); s.click("gear"); s.until_request("RH_SUB", "1003")
    s.move("field"); assert(s.selected == 1)
    s = start(); s.option("RH"); s.option("LH"); s.click("gear"); s.complete()
    assert(#s.requests == 22 and s.selected == 1 and s.worn.RH.id == "1001")
    for _, request in ipairs(s.requests) do assert(request.slot ~= "RH" and request.slot ~= "LH") end
    s = start()
    s.option("sound"); s.click("neck")
    assert(s.pending.id == N)
    s.click("neck"); s.tick(); s.event("EQUIP_ITEM_LIST_GET"); s.tick()
    assert(#s.requests == 1 and not s.frames.vakarineswitch_notice)
    s.ack(); assert(s.pending.id == A); s.ack()
    s.result("アニマス再装着"); assert(s.sound == 2)
    s.tick(1.51); assert(s.frames.vakarineswitch_notice.visible == 0)
    s.option("returnNormal"); s.complete()
    assert(s.worn.NECK.id == N)
    s.option("register")
    s.click("neck"); s.complete(); s.result("アニマス装着")
    s.bag["333"] = gear("333", "NECK", "Regular")
    s = start(s); s.click("neck"); assert(s.pending.id == N); s.complete()
    s.bag[N] = nil
    s.click("neck"); assert(not s.pending); s.result("登録した")
    s.option("forget"); s.bag[N] = gear(N, "NECK", "Regular")
    s.click("neck"); assert(not s.pending); s.result("右クリック")
    s.bag[N], s.bag["333"] = nil, nil
    s.click("neck"); assert(not s.pending); s.result("交換用")
    s = start(); s.bag[A], s.worn.NECK = s.worn.NECK, nil
    s.click("neck"); s.complete(); assert(#s.requests == 1)
    s = start(); s.bag["334"] = gear("334", "NECK", "NECK04_103")
    s.click("neck"); s.complete(); assert(s.worn.NECK.id == A)
    s.worn.NECK, s.bag[A] = nil, s.worn.NECK
    s.click("neck"); assert(not s.pending)
    s = start(); s.option("SHOULDER"); s.option("BELT"); s.click("gear")
    s.complete(); assert(#s.requests == 22)
    s = start(); s.option("NECK"); s.click("gearAuto"); s.click("neckAuto")
    s.move("weekly"); s.complete()
    assert(#s.requests == 26 and s.requests[25].id == N and s.requests[26].id == A)
    s.click("neckAuto"); s.move("town"); assert(not s.pending)
    s = start_logged(); s.battle = 1; s.click("gear"); s.result("戦闘解除後")
    s.tick(3.1); assert(s.frames.vakarineswitch_notice.visible == 0)
    s.click("neckAuto"); s.move("raid"); s.battle = 0; s.tick(15); assert(#s.requests == 0)
    s.click("neck"); s.pending = nil; s.tick(3.2); s.result("確認できません")
    assert(s.log:find("gear/stop step=1 slot=NECK", 1, true) and s.log:find("timeout", 1, true))
    assert(s.diagnostic:find("mode=manual_neck event=stop slot=NECK action=equip reason=timeout"))
    s.tick(12); assert(#s.requests == 1 and s.sound == 0)
    s.manual_neck, s.battle, s.reject = true, 1, A
    s.click("neck"); s.ack(); s.tick(3.2)
    s.result("アニマス未復帰"); assert(not s.pending and s.bar.children.alert1.visible == 1)
    assert(#s.requests == 3 and s.worn.NECK.id == N and s.requests[3].id == A)
    assert(codec.decode(s.disk["recovery_100.json"]).active)
    s.reject, s.manual_neck = nil, false
    s.option("recover"); assert(#s.requests == 3 and not s.pending)
    s.battle = 0; s.tick(60); s.result("アニマス未復帰"); assert(not s.pending)
    assert(#s.requests == 3 and s.sound == 0)
    s = start(s); s.result("アニマス未復帰")
    s.click("gear"); s.click("neck"); assert(not s.pending)
    s.option("recover"); s.complete()
    assert(s.worn.NECK.id == A and s.bar.children.alert1.visible == 0)
    s = start(); s.click("neck"); s.battle = 1; s.tick(3.2); s.result("確認できません")
    s.ack(); s.tick(1); s.result("アニマス未復帰")
    assert(#s.requests == 1 and s.worn.NECK.id == N)
    s = start(); s.click("neck"); s.ack(); s.pending = nil; s.tick(4)
    s.worn.NECK = gear("555", "NECK", "Manual")
    s.option("recover"); assert(not s.pending and s.worn.NECK.id == "555")
    s = start(); s.click("gear"); s.ack(); s.ack(); s.pending = nil
    s.move("field"); assert(not s.pending); s.option("recover"); s.complete()
    assert(s.worn.NECK.id == A and s.worn.RING2.id == "1012")
    s = start(); s.env.INV_USER_SLOT_LIMIT = 10; s.click("gear"); assert(not s.pending)
    s.readonly = true; s.click("neck"); assert(not s.pending)
    s = start(); s.click("neckAuto"); s.event("MOVE_ZONE"); s.map = "earring"
    s = start(s); s.tick(0.3); s.complete(); assert(#s.requests == 2)
    s = start(s); s.tick(1); assert(#s.requests == 2)
    s.move("town"); s.complete(); s.move("mission"); assert(#s.requests == 4)
    s = start(); s.click("neckAuto"); s.event("MOVE_ZONE"); s.map = "raid"; s.time = s.time + 130
    s = start(s); s.tick(2); assert(not s.pending)
    s = start(); s.click("pot"); s.buff = 4724; s.battle = 1; s.stats.HP = 1
    s.event("BUFF_ADD", 4724); assert(#s.removed == 1)
    for _, id in ipairs({4019, 140006, 6006, 6007, 123}) do s.buff = id; s.event("BUFF_ADD", id) end
    s.event("BUFF_ADD", 4139)
    s.buff, s.removable = 4139, "NO"; s.event("BUFF_ADD", 4139)
    s.removable, s.buff_name = "YES", "Unrelated"; s.event("BUFF_UPDATE", 4139)
    assert(#s.removed == 1)
    s = start(); s.click("pot")
    s.env.ADDONS.yomae = {_NEXUS_ADDONS = {settings = {vakarine_equip = {use = 1}}}}
    s.buff = 4139; s.event("BUFF_ADD", 4139); s.click("neck"); s.click("gear")
    assert(not s.pending and #s.removed == 0)
    s = start()
    s.worn.SHIRT.RandomOption_1 = nil
    s.event("EQUIP_ITEM_LIST_GET"); s.tick(0.4)
    assert(s.bar.children.hp.text:find("ff9926"))
    s.worn.LH_SUB.RandomOption_1 = nil
    s.event("EQUIP_ITEM_LIST_GET"); s.tick(0.4)
    assert(s.bar.children.hp.text:find("ffffff"))
    s.stats.HP = 35; s.tick(0.4); assert(s.bar.children.hp.text:find("ff9926"))
    s.stats.HP = 36; s.tick(0.4); assert(s.bar.children.hp.text:find("ffffff"))
    s.stats.HP = 35
    s.revenge = 0
    for _, e in pairs(s.worn) do e.RandomOption_2 = nil end
    s.event("EQUIP_ITEM_LIST_GET"); s.tick(0.4); assert(s.bar.children.hp.text:find("ffffff"))
    s.buff, s.buff_name = 552, "RevengeState_buff"
    s.stats.HP = 45
    s.tick(0.4); assert(s.bar.children.hp.text:find("ff9926"))
    s.stats.HP = 0; s.tick(0.4); assert(s.bar.children.hp.text:find("ffffff"))
    s = start()
    for hp, expected in pairs({[0]="0%", [1]="<1%", [449]="44%", [450]="45%", [451]=">45%", [1000]="100%"}) do
        s.stats.HP, s.stats.maxHP = hp, 1000; s.tick(0.3)
        local label = s.bar.children.hp.text
        assert(label:sub(-#expected) == expected and not label:find("HP"), label)
        local fill, track = s.bar.children.hpFill, s.bar.children.hpTrack
        assert(fill.visible == (hp == 0 and 0 or 1))
        assert(fill.w == math.max(1, math.floor(track.w * hp / 1000 + 0.5)) and fill.h == 3)
        assert((label:find("ff9926", 1, true) ~= nil) == (hp > 0 and hp < 450))
    end
    s.bar:SetPos(990, -40); s.env.VAKARINESWITCH_DRAG_END()
    s.click("gearAuto"); s.option("lock"); s = start(s)
    assert(s.bar.x == 628 and s.bar.y == 0 and s.bar.move == 0)
    -- A new character can have neither Revenge nor Vakarine bonuses.
    s.revenge = 0
    for _, e in pairs(s.worn) do e.RandomOption_1, e.RandomOption_2 = nil, nil end
    s.cid = "200"; s.event("GAME_START"); s.tick(0.3)
    assert(s.bar.visible == 1 and s.bar.x == 628 and s.bar.y == 0)
    assert(s.bar.children.hp.text:find("ffffff"))
    assert(s.bar.children.gearAuto.tooltip:find("OFF") and s.bar.move == 0)
    s.country = "Korean"; s = start(s); s.click("neck"); s.complete(); s.result("Animus re-equipped")
    s.country = "Unknown"; s = start(s); s.battle = 1; s.click("gear"); s.result("after combat")
    print("PASS VakarineSwitch " .. (client and "with client helpers" or "with simulated session"))
end
