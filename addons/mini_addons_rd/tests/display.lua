local function noop() end
local function identity(x) return x end
local function zero() return 0 end
local function widget(name)
    local w = {name = name, children = {}, props = {}, events = {}, args = {}, visible = 1,
        x = 0, y = 0, width = 456, height = 78, skin = "None", text = ""}
    function w:GetClassString() return "ui::CControl" end
    function w:GetName() return name end
    function w:GetChild(k) return self.children[k] end
    function w:GetChildRecursivelyCast(k)
        if self.children[k] then return self.children[k] end
        for _, c in pairs(self.children) do
            local result = c:GetChildRecursivelyCast(k)
            if result then return result end
        end
    end
    function w:CreateOrGetControl(_, k, x, y, width, height)
        if not self.children[k] then
            local c = widget(k)
            c.x, c.y = x or 0, y or 0
            c.width, c.height = width or c.width, height or c.height
            self.children[k] = c
        end
        return self.children[k]
    end
    function w:add(k, text)
        local c = self:CreateOrGetControl("mock", k)
        c.text = text or ""
        return c
    end
    function w:GetUserValue(k) return self.props[k] or "None" end
    function w:SetUserValue(k, v) self.props[k] = v end
    function w:Resize(x, y) self.width, self.height = x, y end
    function w:SetPos(x, y) self.x, self.y = x, y end
    w.SetOffset = w.SetPos
    w.MoveFrame = w.SetPos
    w.StopUpdateScript = noop
    function w:GetX() return self.x end
    function w:GetY() return self.y end
    function w:GetWidth() return self.width end
    function w:GetHeight() return self.height end
    function w:ShowWindow(x) self.visible = x end
    function w:IsVisible() return self.visible end
    function w:GetText() return self.text end
    function w:SetText(x) self.text = x end
    function w:SetPoint(n, m) self.rp, self.maximum = n, m end
    function w:SetSkinName(x) self.skin = x end
    function w:GetSkinName() return self.skin end
    function w:SetEnable(v) self.enabled = v end
    function w:SetEventScript(k, v) self.events[k] = v end
    function w:SetEventScriptArgString(k, v) self.args[k] = v end
    function w:SetUpdateScript(s) self.callback = s end
    function w:Start(t) assert(not self.timer) self.timer = t end
    function w:Stop() self.timer = nil end
    for _, m in ipairs({"EnableHitTest","EnableTextOmitByWidth","SetTextTooltip","SetTextAlign","SetGravity",
        "SetLayerLevel","EnableMove","EnableHittestFrame","SetMargin","StopTimeProcess","EnableScrollBar",
        "EnableHideUpdate"}) do w[m] = noop end
    return w
end

return function(source, helpers, codec, integration, nexus_first)
    local root = "../addons/mini_addons_rd/"
    local legacy = "../addons/mini_addons/123_1.json"
    local pfile = "../addons/_nexus_addons_p/123/mini_addons.json"
    local saved = root .. "123.json"
    local originals = '{"daily_quest":1,"separated_buff":1,"relic_gauge":1,"pt_info":1,"coin_use":1,"rp_charge":1}'
    local pjson = '{"daily_quest":0,"separated_buff":0,"relic_gauge":0,"pt_info":1,"auto_gacha":{"use":1}}'
    local disk = {[legacy] = originals, [pfile] = pjson}
    local frames, errors, denied = {}, {}, {}
    local function frame(name)
        frames[name] = widget(name)
        return frames[name]
    end
    local function private(path)
        assert(path:sub(1, #root) == root and not path:sub(#root + 1):find("/"))
    end
    local failed_rename = false
    local file_api = {
        open = function(path, mode)
            local bytes = disk[path]
            if mode == "wb" then
                private(path)
                return {write = function(_, data) disk[path] = data return true end, close = function() return true end}
            end
            assert(mode == "rb")
            if not bytes then return nil, "missing", 2 end
            return {read = function(_, n) return bytes:sub(1, n) end, close = noop}
        end
    }
    local sys = {
        remove = function(p) private(p) disk[p] = nil end,
        rename = function(a, b)
            private(a) private(b)
            if failed_rename and a == saved .. ".tmp" then return nil end
            if disk[b] or not disk[a] then return nil end
            disk[b], disk[a] = disk[a], nil
            return true
        end
    }
    local aid, zone, locale = "123", "Town", "Japanese"
    local members = {}
    local remote = {GetAID = function() return "B" end, GetMapID = function() return 2 end,
        GetChannel = function() return 1 end}
    local account = {RP = 760}
    local env = {
        string = string, math = math, table = table, ipairs = ipairs, pairs = pairs, next = next,
        pcall = pcall, type = type, tostring = tostring, tonumber = tonumber, assert = assert,
        print = function(s) errors[#errors+1] = s end, io = file_api, os = sys,
        option = {GetCurrentCountry = function() return locale end},
        require = function(name) assert(name == "json_imc") return codec or vim.json end,
        GET_CHILD = function(f, n) return f:GetChild(n) end,
        GET_CHILD_RECURSIVELY = function(f, n) return f:GetChildRecursivelyCast(n) end,
        AUTO_CAST = identity, tolua = {cast = identity},
        session = {loginInfo = {GetAID = function() return aid end}, GetMapName = function() return zone end,
            party = {GetPartyMemberList = function()
                return {Count = function() return #members end, Element = function(_, i) return members[i + 1] end}
            end}},
        GetClassByType = function(_, n) return n == 2 and {Name = "Area"} or nil end,
        shared_item_relic = {get_rp = function() return account.RP, 1000 end},
        HEADSUPDISPLAY_OPTION = {relic_equip = 1}, GetMyPCObject = function() return {} end,
        RELIC_MAX_RP = 1000, IsServerSection = zero, GetMyAccountObj = function() return account end,
        TryGetProp = function(o, k) return o[k] end,
        ui = {LBUTTONUP = 1, CENTER_HORZ = 2, CENTER_VERT = 3, TOP = 4,
            GetClientInitialHeight = function() return 1080 end, GetClientInitialWidth = function() return 1920 end,
            GetFrame = function(k) return frames[k] end, CreateNewFrame = function(_, k) return frame(k) end}
    }
    env._G = env
    local function forbid()
        denied[#denied+1] = true
        error("Unexpected side effect")
    end
    env.item = {UseByGUID = forbid, DialogTransaction = forbid}
    env.ui.Chat, env.INV_ICON_USE, env.CHAT_SYSTEM, env.ICON_USE = forbid, forbid, forbid, forbid
    if helpers then setfenv(assert(loadstring(helpers)), env)() end
    local panel_settings = {always_open = 1, scale_pct = 100}
    local function nexus()
        env._NEXUS_ADDONS_ON_INIT = noop
        env.indun_panel_on_init, env.Indun_panel_save_settings = noop, forbid
        env.Indun_panel_frame_open, env.Indun_panel_frame_init = noop, noop
        frame("_nexus_addonsindun_panel")
        for _, k in ipairs({"ICON_USE", "DRAW_CHAT_MSG", "SHOW_INDUNENTER_DIALOG", "INVENTORY_OPEN",
            "INDUNENTER_AUTOMATCH_TYPE", "INVENTORY_TOTAL_LIST_GET"}) do env[k] = forbid end
        local settings = {
            indun_panel_settings = {etc = panel_settings},
            settings = {separate_buff_custom = {use = 1}},
            separate_buff_custom_settings = {tracking = 0, location_share = 1, move = 1, x = 129, y = 85}
        }
        setfenv(assert(loadstring("local g = ...\n" .. integration)), env)(settings)
    end
    if nexus_first then nexus() end
    setfenv(assert(loadstring(source, "@mini_addons_rd.lua")), env)()
    local events = {}
    local addon = {RegisterMsg = function(_, msg, fn) events[msg] = fn end}
    local ui = frame("mini_addons_rd")
    local timer, open = ui:add("refresh"), ui:add("open")
    local function init()
        env.MINI_ADDONS_RD_ON_INIT(addon, ui)
        assert(timer.timer == 0.5)
        env[events.GAME_START]()
    end
    local function tick() env[timer.callback]() end
    local function press(k)
        local b = assert(ui.children.options.children[k], k)
        assert(b.visible == 1 and b.enabled ~= 0, k)
        env[b.events[1]](ui, b, b.args[1])
    end
    local function panel() env.MINI_ADDONS_RD_PANEL() end
    local function daily() return frames.mini_addons_rd_daily end
    local function mkquest()
        local q = frame("questinfoset_2"):add("wrapper"):add("_Q_7")
        q:add("MON_1", "Defeat (34/150)")
        q:add("groupQuest_title", "{@title}{#fff000}Daily{/}")
        q:add("QUESTINFOMAP", "Location{nl}Area")
        return q
    end

    -- No Nexus and no optional frames. An account can become available after GAME_START.
    aid = nil
    init()
    tick()
    assert(not next(errors))
    if integration and not nexus_first then nexus() end
    aid = "123"
    tick()
    panel()
    press("middle")
    press("left")
    assert(not disk[saved] and not daily())
    press("right")
    assert(not disk[saved])
    press("middle")
    press("left")
    press("apply")
    assert(disk[saved] and not disk[saved]:find("coin_use") and not daily())
    local q = mkquest()
    local row = frame("partyinfo"):add("PTINFO_B")
    local player_name = row:add("name_text", "Player")
    row:add("lvbox").x = 76
    row:add("buffList").x = 232
    members = {remote}
    local box = frame("buff_separatedlist"):add("gbox")
    box.skin = "blackbox_op_80"
    if integration then env.Separate_buff_custom_frame_move() end
    local hud = frame("charbaseinfo1_my")
    tick()
    assert(daily().children.rd_title.text:find("Daily"))
    assert(daily().children.rd_count.text:find("34/150"))
    assert(daily().children.rd_area.text:find("Area"))
    assert(row.children.rd_location.text:find("CH 2  Area") and player_name.text == "Player")
    assert(box.skin == "None" and hud.children.rd_relic.rp == 760)
    assert(hud.children.rd_relic.maximum == 1000)
    account.RP = 210
    q.children.MON_1.text = "No progress"
    q.children.QUESTINFOMAP.text = "Single-line zone"
    members = {}
    tick()
    assert(row.children.rd_location.visible == 0 and hud.children.rd_relic.rp == 210)
    assert(not daily().children.rd_count.text:find("150"))
    assert(daily().children.rd_area.text:find("Single-line zone", 1, true))
    zone = "GuildColony_stadium"
    q.children.QUESTINFOMAP = nil
    tick()
    assert(daily().visible == 0 and hud.children.rd_relic.visible == 0)
    q = mkquest()
    zone = "Field"
    tick()
    press("left")
    assert(daily().visible == 0 and box.skin == "blackbox_op_80" and hud.children.rd_relic.visible == 0)
    press("left")
    assert(daily().visible == 1 and box.skin == "None")
    box.skin = "foreign"
    tick()
    press("switch_separated_buff")
    assert(box.skin == "foreign")
    box.skin = "chat_window"
    press("switch_separated_buff")
    assert(box.skin == "None")
    daily():SetPos(-10, 4000)
    env.MINI_ADDONS_RD_DAILY_MOVED(daily())
    assert(daily().x == 0 and daily().y == 1018)

    if integration then
        assert(frames.buff_separatedlist.x == 129 and frames.buff_separatedlist.y == 85)
        assert(frames.buff_separatedlist.events[1] == "Separate_buff_custom_end_drag")
    end
    for _, country in ipairs({"Japanese", "kr", "English"}) do
        locale = country
        init()
        tick()
        assert(daily().x == 0 and daily().y == 1018)
        panel()
        assert(hud.children.rd_relic.visible == 1)
        assert(env.CHAT_SYSTEM == forbid and env.ICON_USE == forbid)
        if integration then assert(env.DRAW_CHAT_MSG == forbid) end
        assert(daily().visible == 1 and panel_settings.always_open == 1 and panel_settings.scale_pct == 100)
        panel()
    end
    assert(#errors == 0, errors[1])
    panel_settings.always_open, panel_settings.scale_pct = 0, 85
    tick()
    assert(panel_settings.always_open == 0 and panel_settings.scale_pct == 85)
    panel()
    local old = env.shared_item_relic.get_rp
    env.shared_item_relic.get_rp = nil
    tick()
    tick()
    assert(#errors == 1 and daily().visible == 1 and box.skin == "None")
    assert(hud.children.rd_relic.visible == 0)
    env.shared_item_relic.get_rp = old
    press("switch_relic_gauge")
    press("switch_relic_gauge")
    assert(hud.children.rd_relic.visible == 1)
    press("middle")
    press("middle")
    assert(daily().visible == 1)
    press("apply")
    assert(daily().visible == 0 and box.skin == "chat_window")
    assert(disk[pfile] == pjson and disk[legacy] == originals)
    local kept = disk[saved]
    failed_rename = true
    press("switch_daily_quest")
    assert(disk[saved] == kept)
    failed_rename = false
    init()
    tick()
    assert(daily().visible == 0)
    disk[saved .. ".bak"], disk[saved] = disk[saved], nil
    init()
    assert(daily().visible == 0 and not disk[saved])
    panel()
    press("switch_daily_quest")
    assert(daily().visible == 1)
    env.MINI_ADDONS_ON_INIT = noop
    tick()
    assert(daily().visible == 0)
    env.MINI_ADDONS_ON_INIT = nil
    env._NEXUS_ADDONS_P_ON_INIT = noop
    init()
    assert(daily().visible == 0)
    env._NEXUS_ADDONS_P_ON_INIT = nil
    aid = "456"
    init()
    panel()
    assert(not disk[root .. "456.json"] and daily().visible == 0)
    press("middle")
    press("left")
    assert(ui.children.options.children.apply.visible == 0)
    press("right")
    disk[root .. "456.json"] = "{broken"
    init()
    panel()
    press("switch_pt_info")
    assert(disk[root .. "456.json"] == "{broken")
    disk[root .. "456.json"] = originals .. "{}"
    init()
    panel()
    press("switch_pt_info")
    assert(disk[root .. "456.json"] == originals .. "{}")
    assert(#denied == 0 and #errors == 1)
    print("PASS Mini Addons RD " .. (integration and (nexus_first and "Nexus first" or "RD first")
        or helpers and "client helpers" or "standalone"))
end
