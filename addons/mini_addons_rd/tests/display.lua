local xml = ...
local function noop() end
local function identity(x) return x end
local function zero() return 0 end

-- Verify hit boxes independently of the text. Hidden controls can keep their
-- previous dimensions until their tab is shown again.
local headers = {
    mini_addons_rd_buff_picker = "title", mini_addons_rd_hair = "caption",
    mini_addons_rd_builds = "title", mini_addons_rd_channels = "heading"
}
local function check_layout(parent)
    local visible = {}
    local heading = headers[parent.name]
    if heading then
        local title, bg = assert(parent.children[heading]), assert(parent.children.rd_body)
        assert(parent.skin == "None" and not parent.children.header and title.text:find("||", 1, true))
        assert(title.hit == 0 and title.y + title.height <= bg.y)
        assert(bg.x == 0 and bg.width == parent.width and bg.y + bg.height == parent.height)
        assert(bg.skin == "blackbox_op_80" and bg.visible == 1 and bg.draw == 1 and bg.hit == 0 and bg.scroll == 0)
    end
    for _, c in pairs(parent.children) do
        if c.visible == 1 and c.name ~= "refresh" then
            assert(c.x >= 0 and c.y >= 0 and c.x + c.width <= parent.width
                and (parent.scroll == 1 or c.y + c.height <= parent.height), c.name .. " is outside " .. parent.name)
            if parent.name == "mini_addons_rd_buff_picker" and c.name == "hint" then
                assert(c.hit == 0 and parent.children.query.text == "")
            elseif c.name:match("^caption_") then
                -- Only the matching input surface may sit under a tab label.
                local tab = assert(parent.children[c.name:sub(9)])
                assert(c.hit == 0 and c.fixed == 1 and c.horizontal == "center" and c.vertical == "center")
                assert(tab.visible == 1 and tab.text == "" and tab.events[1] == "MINI_ADDONS_RD_ACTION")
                assert(c.x == tab.x and c.y == tab.y and c.width == tab.width and c.height == tab.height)
                assert(c:GetTextWidth() <= c.width, c.name .. " too wide: " .. c.text)
                if c.text:find("#ffe198") then
                    local line = parent.children.tab_line or parent.children.active_line
                    assert(line.hit == 0 and line.visible == 1 and 2 * line.x + line.width == 2 * c.x + c.width)
                end
            elseif c.name == "rd_body" then
                -- The decorative background sits behind the interactive controls.
                assert(heading and c.hit == 0)
            elseif not c.image or parent.name == "mini_addons_rd_shops" then
                for _, other in ipairs(visible) do
                    assert(c.x + c.width <= other.x or other.x + other.width <= c.x
                        or c.y + c.height <= other.y or other.y + other.height <= c.y,
                        c.name .. " overlaps " .. other.name)
                end
                visible[#visible + 1] = c
            else
                assert(c.hit == 0 and c.stretch == 1)
            end
            check_layout(c)
        end
    end
end

local function widget(name)
    local w = {name = name, children = {}, props = {}, events = {}, args = {}, visible = 1,
        x = 0, y = 0, width = 456, height = 78, skin = "None", text = ""}
    function w:GetClassString() return "ui::CControl" end
    function w:GetName() return name end
    function w:GetChild(k) return self.children[k] end
    function w:RemoveChild(k) self.children[k] = nil end
    function w:GetUserIValue(k) return tonumber(self.props[k]) or 0 end
    function w:GetChildByIndex(i)
        for _, child in pairs(self.children) do
            if i == 0 then return child end
            i = i - 1
        end
    end
    function w:GetChildCount()
        local count = 0
        for _ in pairs(self.children) do count = count + 1 end
        return count
    end
    function w:GetIcon() return self.icon end
    function w:CreateOrGetControlSet(kind, k)
        assert(kind == "partyinfo_buff_stack")
        local stack = self:add(k)
        stack:add("stack")
        return stack
    end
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
    function w:GetTextByKey() return self.text end
    function w:GetEventScript(event) return self.events[event] end
    function w:GetTopParentFrame() return self end
    function w:GetUserConfig(k) return self.props[k] end
    function w:GetImageName() return self.image end
    function w:SetTooltipArg(v) self.tip = v end
    function w:SetTextByKey(_, text) self.text = text end
    function w:SetTextTooltip(value) self.tip = value end
    function w:SetCheck(value) self.checked = value end
    function w:SetFontName(value) self.font = value end
    function w:SetLayerLevel(value) self.layer = value end
    function w:GetLayerLevel() return self.layer end
    function w:SetGravity(x, y) self.horizontal, self.vertical = x, y end
    function w:GetMargin()
        return {left = self.x, top = self.y, right = self.right or 0, bottom = self.bottom or 0}
    end
    function w:SetMargin(x, y, right, bottom)
        self.x, self.y, self.right, self.bottom = x, y, right, bottom
        self.margin_writes = (self.margin_writes or 0) + 1
    end
    function w:EnableResizeByText(v) self.auto_text = v end
    function w:SetTextFixWidth(v) self.fixed = v end
    function w:SetTextMaxWidth(v) self.max_text = v end
    function w:SetTypingScp(fn) self.typing = fn end
    function w:SetText(x)
        if self.fixed == 1 then assert(self.auto_text == 0 and self.max_text == self.width, self.name) end
        self.text = x
    end
    function w:GetTextWidth()
        local size = tonumber(self.text:match("{s(%d+)}")) or 14
        local width = 0
        for ch in self.text:gsub("{[^}]*}", ""):gmatch("[^\128-\191][\128-\191]*") do
            width = width + (#ch == 1 and size * 0.55 or size)
        end
        return math.ceil(width)
    end
    function w:SetPoint(n, m) self.rp, self.maximum = n, m end
    function w:SetSkinName(x) self.skin = x end
    function w:GetSkinName() return self.skin end
    function w:SetEnable(v) self.enabled = v end
    function w:IsEnable() return self.enabled or 1 end
    function w:GetEventScriptArgString(k) return self.args[k] end
    function w:SetEventScript(k, v) self.events[k] = v end
    function w:SetEventScriptArgString(k, v) self.args[k] = v end
    function w:SetEventScriptArgNumber(k, v) self.numbers = self.numbers or {} self.numbers[k] = v end
    function w:GetEventScriptArgNumber(k) return self.numbers[k] end
    function w:SetUpdateScript(s) self.callback = s end
    function w:Start(t) assert(not self.timer) self.timer = t end
    function w:Stop() self.timer = nil end
    function w:SetImage(value)
        self.image = value
        if name:match("^shop_%d$") then self.x, self.y, self.width, self.height = 0, 0, 44, 44 end
    end
    function w:SetEnableStretch(value) self.stretch = value end
    function w:SetColorTone(tone) self.tone = tone end
    function w:EnableHitTest(value) self.hit = value end
    function w:EnableDrawFrame(value) self.draw = value end
    function w:EnableScrollBar(value) self.scroll = value end
    function w:SetScrollPos(value) self.scroll_pos = value end
    function w:RemoveAllChild() self.children = {} end
    function w:SetTextAlign(x, y) self.horizontal, self.vertical = x, y end
    for _, m in ipairs({"EnableTextColorTone","EnableTextOmitByWidth",
        "EnableDrag","EnableHide","SetNumberMode","SetMaxNumber","SetMinNumber","AcquireFocus",
        "EnableMove","EnableHittestFrame","StopTimeProcess","SetScrollBarSkinName","UpdateData",
        "EnableHideUpdate","SetMaxLen","EnablePop","EnableDrop","SetKeyboardSelectable"}) do w[m] = noop end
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
            if failed_rename and a:sub(-4) == ".tmp" then return nil end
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
        string = string, math = math, table = table, ipairs = ipairs, pairs = pairs, next = next, unpack = unpack, select = select, error = error,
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
        ui = {LBUTTONUP = 1, ENTERKEY = 5, CENTER_HORZ = 2, CENTER_VERT = 3, TOP = 4,
            LEFT = 6, MOUSEON = 7, MOUSEOFF = 8, LBUTTONDOWN = 9,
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
    local nexus_state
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
        nexus_state = settings
        setfenv(assert(loadstring("local g = ...\n" .. integration)), env)(settings)
    end
    if nexus_first then nexus() end
    setfenv(assert(loadstring(source, "@mini_addons_rd.lua")), env)()
    local events = {}
    local addon = {RegisterMsg = function(_, msg, fn) events[msg] = fn end}
    local ui = frame("mini_addons_rd")
    local hud_layer = assert(tonumber(xml:match('<layer%s+layerlevel="(%d+)"')))
    ui.layer = hud_layer
    ui:add("grip")
    local options = ui:add("options")
    options.visible = 0
    for name in xml:gmatch('<checkbox name="(toggle_%d+_%d+)"') do
        local toggle = options:add(name)
        toggle.visible = 0
        toggle.skin = "skillability_trait_switch"
    end
    local timer, open = ui:add("refresh"), ui:add("open")
    open.visible, ui.children.grip.visible = 0, 0
    local function init()
        env.MINI_ADDONS_RD_ON_INIT(addon, ui)
        assert(timer.timer == 0.5)
        env[events.GAME_START]()
        assert(ui.layer == hud_layer)
    end
    local function tick() env[timer.callback]() end
    local function switch(key)
        if ui.visible ~= 1 or options.visible ~= 1 then return end
        local found
        for _, c in pairs(options.children) do
            if c.visible == 1 and c.args[1] == key then
                assert(not found, "Duplicate switch " .. key)
                found = c
            end
        end
        return found
    end
    local function press(k)
        local key = k:match("^switch_(.+)$")
        local picker = frames.mini_addons_rd_buff_picker
        local target = picker and picker.visible == 1 and picker or ui
        local b = key and switch(key) or target.children[k]
        for _, group in ipairs({"options", "settings", "review", "prompt"}) do
            local parent = target.children[group]
            if parent and parent.visible == 1 then b = b or parent.children[k] end
        end
        assert(b, k)
        assert(b.visible == 1 and b.enabled ~= 0, k)
        local previous = b.checked
        if previous then b.checked = 1 - previous end
        env[b.events[1]](target, b, b.args[1])
        if previous then assert(b.checked == 1 - previous, "Expected one toggle for " .. k) end
    end
    local function panel()
        env.MINI_ADDONS_RD_PANEL()
        assert(ui.layer == hud_layer)
    end
    local function check_size(pct)
        local labels = ({
            Japanese = {"表示サイズ", "小", "標準", "大"},
            English = {"UI size", "Small", "Standard", "Large"},
            kr = {"UI 크기", "작게", "기본", "크게"}
        })[locale]
        local controls = ui.children.settings.children
        assert(controls.hint.text:gsub("{[^}]*}", "") == labels[1])
        check_layout(ui)
        for i, n in ipairs({100, 115, 130}) do
            local name = "scale_" .. n
            assert(controls[name].text:gsub("{[^}]*}", "") == labels[i + 1])
            local c = controls[name .. "_fill"]
            assert((c.tone == "FFC6D6DF") == (n == pct) and c.hit == 0)
        end
    end
    local function scale(pct)
        press("gear")
        press("scale_" .. pct)
        check_size(pct)
        press("back")
        assert(options.visible == 1 and ui.children.settings.visible == 0)
        check_layout(ui)
    end
    local function pause()
        press("gear")
        press("pause")
        assert(ui.children.resume.visible == 1 and ui.children.headline.text ~= "")
        check_layout(ui)
    end
    local function check_switch(key, value, hint)
        local c = assert(switch(key), key)
        assert(c.checked == (value == "ON" and 1 or 0) and c.skin == "skillability_trait_switch")
        assert(c.visible == 1 and c.text:gsub("{[^}]*}", "") == value, key .. ": " .. c.text)
        if hint == true then
            assert(c.tip and c.tip:find("{nl}", 1, true), key)
        elseif hint then
            assert(c.tip and c.tip:find(hint, 1, true), key .. ": " .. tostring(c.tip))
        else
            assert(c.tip == "", key)
        end
        return c.tip
    end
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
    assert(ui.children.prompt.visible == 1 and not disk[saved])
    check_layout(ui)
    press("second") -- import
    check_layout(ui)
    press("first") -- original
    assert(not disk[saved] and not daily())
    check_layout(ui)
    press("cancel")
    assert(not disk[saved] and ui.children.prompt.visible == 1)
    press("second")
    press("first")
    failed_rename = true
    press("apply")
    assert(not disk[saved] and not daily() and ui.children.review.visible == 1)
    assert(ui.children.headline.text:find("保存失敗"))
    failed_rename = false
    press("apply")
    assert(ui.width == 366 and ui.height == 228)
    assert(ui.children.gear.text:find("option_icon 21 21"))
    assert(ui.children.gear.tip:find("RD Mini の共通設定"))
    check_layout(ui)
    assert(disk[saved] and vim.json.decode(disk[saved]).coin_use == false and not daily())
    assert(vim.json.decode(disk[saved]).ui_scale == 115)
    assert(vim.json.decode(disk[saved]).channel_scale == 115)
    scale(100)
    local wait_daily = check_switch("daily_quest", "ON", true)
    assert(check_switch("pt_info", "ON", true) ~= wait_daily)
    press("switch_daily_quest")
    check_switch("daily_quest", "OFF")
    press("switch_daily_quest")
    assert(check_switch("daily_quest", "ON", true) == wait_daily)
    local q = mkquest()
    local row = frame("partyinfo"):add("PTINFO_B")
    local player_name = row:add("name_text", "Player")
    row:add("lvbox").x = 76
    local sp = row:add("sp")
    sp.y, sp.height = 43, 22
    row:add("buffList").x = 232
    members = {remote}
    local box = frame("buff_separatedlist"):add("gbox")
    box.skin = "blackbox_op_80"
    if integration then env.Separate_buff_custom_frame_move() end
    local hud = frame("charbaseinfo1_my")
    hud:Resize(700, 200)
    do
        local function gauge(key, y, height, cur, max)
            local g = hud:add(key)
            g.x, g.y, g.width, g.height = 298, y, 104, height
            function g:GetCurPoint() return cur end
            function g:GetMaxPoint() return max end
        end
        gauge("pcHpGauge", 29, 11, 1000, 1000)
        gauge("pcSpGauge", 39, 8, 200, 200)
        gauge("pcStaGauge", 47, 11, 55, 55)
    end
    tick()
    assert(daily().children.rd_title.text:find("Daily"))
    assert(daily().layer == hud_layer and ui.layer == hud_layer)
    assert(daily().children.rd_count.text:find("34/150"))
    assert(daily().children.rd_area.text:find("Area"))
    assert(row.children.rd_location.text:find("CH 2  Area") and player_name.text == "Player")
    assert(box.skin == "None" and not hud.children.rd_relic)
    assert(hud.children.rd_gauges, errors[1])
    check_switch("daily_quest", "ON")
    check_switch("pt_info", "ON")
    local rp = hud.children.rd_gauges
    assert(rp.width == 104 and rp.x == 298 and rp.hit == 0)
    assert(rp.children.rp.width == 77 and rp.children.rp.y + rp.y == 51)
    assert(not rp.children.rp_value and not rp.children.hp)
    do
        local dims = {
            [100] = {318, 198, 14, 258, 62, 94, 28},
            [115] = {366, 228, 16, 297, 71, 108, 32},
            [130] = {413, 257, 18, 335, 81, 122, 36}
        }
        local controls = ui.children.options.children
        assert(ui.width == 318 and ui.height == 198 and not controls.scale_100)
        local pt = row.children.rd_location
        local pt_width, pt_height, pt_text = pt.width, pt.height, pt.text
        local rp_reader = env.shared_item_relic.get_rp
        env.shared_item_relic.get_rp = forbid
        ui:SetPos(1602, 882)
        env.MINI_ADDONS_RD_MOVED(ui)
        daily():SetPos(1662, 1018)
        env.MINI_ADDONS_RD_DAILY_MOVED(daily())
        for _, pct in ipairs({115, 130, 100, 130, 115, 100}) do
            scale(pct)
            local d = dims[pct]
            assert(ui.width == d[1] and ui.height == d[2])
            assert(ui.x + ui.width == 1920 and ui.y + ui.height == 1080)
            assert(daily().width == d[4] and daily().height == d[5])
            assert(daily().x + d[4] == 1920 and daily().y + d[5] == 1080)
            local size = "{s" .. d[3] .. "}"
            assert(open.text:find(size, 1, true) and daily().children.rd_area.text:find(size, 1, true))
            for i = 1, 6 do
                press("page_" .. i)
                check_layout(ui)
                assert(controls["caption_page_" .. i].text:find(size, 1, true))
                local shown = 0
                for k, c in pairs(controls) do
                    if c.visible == 1 and k:match("^toggle_") then
                        shown = shown + 1
                        assert(k:match("^toggle_" .. pct .. "_"))
                        assert(c.width == math.floor(74 * pct / 100 + 0.5) and c.text:find(size, 1, true))
                        if pct == 115 then assert(c.width == 85 and c.height == 26) end
                    end
                end
                assert(shown == ({4, 7, 5, 10, 10, 8})[i])
                if controls.channel_hint then
                    for name, c in pairs(controls) do
                        if name:match("^channel_") then assert(c.visible == (i == 2 and 1 or 0), name) end
                    end
                end
                assert(controls.buff_details.visible == (i == 1 and 1 or 0))
                local tab = controls["page_" .. i]
                assert(tab.skin == "None" and controls["caption_page_" .. i].text:find("#ffe198"))
                assert(controls.tab_line.x > tab.x and controls.tab_line.x + controls.tab_line.width < tab.x + tab.width)
                if pct == 115 then
                    local gear = ui.children.gear
                    assert(gear.width == 32 and gear.height == 32 and gear.text:find("option_icon 21 21"))
                    assert(gear.skin == "None" and gear.tip:find("RD Mini の共通設定"))
                end
            end
            press("page_1")
            check_layout(daily())
            env.MINI_ADDONS_RD_MOVED(ui)
            env.MINI_ADDONS_RD_DAILY_MOVED(daily())
            local settings = vim.json.decode(disk[saved])
            assert(settings.ui_scale == pct and settings.x == 1602 and settings.y == 882)
            assert(settings.daily_x == 1662 and settings.daily_y == 1018)
            assert(pt.width == pt_width and pt.height == pt_height and pt.text == pt_text)
            assert(rp.width == 104 and rp.children.rp.width == 77 and rp.x == 298 and rp.y == 27)
            assert(panel_settings.scale_pct == 100 and panel_settings.always_open == 1)
            panel()
            assert(ui.width == d[6] and ui.height == d[7])
            check_layout(ui)
            panel()
        end
        env.shared_item_relic.get_rp = rp_reader
        scale(130)
        init()
        assert(ui.width == 122 and daily().width == 335)
        panel()
        press("gear")
        press("import")
        press("second")
        check_layout(ui)
        assert(ui.children.settings.visible == 0 and ui.children.review.children.apply.visible == 1)
        env.MINI_ADDONS_RD_ACTION(nil, nil, "scale_100")
        assert(ui.width == 413 and not switch("daily_quest"))
        press("cancel")
        assert(ui.children.settings.visible == 1 and ui.children.review.visible == 0)
        check_layout(ui)
        env.MINI_ADDONS_RD_ACTION(nil, nil, "scale_999")
        assert(ui.width == 413)
        press("reset")
        check_layout(ui)
        press("first")
        assert(ui.x == 1920 - 413)
        press("reset")
        press("second")
        assert(ui.x == 16 and ui.y == 490 and daily().x == 1920 - 359)
        scale(100)
        assert(daily().x == 1920 - 276)
        local legacy_rd = vim.json.decode(disk[saved])
        for _, unexpected in ipairs({999, "130", false}) do
            legacy_rd.ui_scale = unexpected
            disk[saved] = vim.json.encode(legacy_rd)
            init()
            panel()
            assert(ui.width == 318 and daily().width == 258)
        end
        legacy_rd.ui_scale = nil
        disk[saved] = vim.json.encode(legacy_rd)
        init()
        panel()
        assert(ui.width == 318 and daily().visible == 1)
    end
    assert(row.children.rd_location.y == 65 and row.children.rd_location.height == 13)
    local offline = row:add("offline", "Offline")
    local title = hud:add("name", "Visible")
    title.y, title.height = 56, 24
    tick()
    assert(row.children.rd_location.visible == 0 and rp.x == 298 and rp.y == 27)
    assert(title.y == 60)
    offline.visible, title.visible = 0, 0
    do
        local function overhead(key, y, h)
            local c = hud:add(key, key)
            c.y, c.height = y, h
            return c
        end
        local spbar = hud.children.pcSpGauge
        local sta = hud.children.pcStaGauge
        tick()
        assert(rp.y == 27 and rp.visible == 1 and title.y == 56)
        local sptext = overhead("sptext", spbar.y + 19, spbar.height)
        tick()
        assert(rp.y == 27 and rp.x == 298 and sptext.y == 58)
        title.visible = 1
        tick()
        assert(rp.y == 27 and title.y == 78 and title.height == 24)
        title.visible = 0
        local guild = overhead("guildName", 68, 24)
        local emblem = overhead("guildEmblem", 58, 30)
        local edge = overhead("guildEmblem_edge", 57, 32)
        local badge = overhead("achieveImg", 90, 34)
        local text = overhead("achieveName", 93, 24)
        local family = overhead("familyName", 124, 24)
        local given = overhead("givenName", 124, 24)
        local rank = overhead("rankEmblem", 124, 23)
        given.x, family.x, emblem.x = 304, 355, 268
        local function check_group(delta)
            assert(guild.y == 68 + delta and emblem.y == 58 + delta and edge.y == 57 + delta)
            assert(badge.y == 90 + delta and text.y == 93 + delta and rank.y == 124 + delta)
            assert(given.y == 124 + delta and family.y == given.y)
            assert(given.x == 304 and family.x == 355 and emblem.x == 268)
            assert(spbar.y == 39 and sta.y == 47 and sptext.y == 58 and title.y == 56)
        end
        tick()
        check_group(10)
        assert(rp.y == 27 and rp.x == 298 and rp.visible == 1)
        -- Install the live callback when available. It can start after the
        -- first shift, with the stock guild text offset by two pixels.
        function guild:GetTopParentFrame() return hud end
        spbar.x, guild.y = 298, 66
        tick()
        assert(guild.y == 78 and emblem.y == 70)
        if env.TEST_INSTALL_GUILD_UPDATE then
            env.TEST_INSTALL_GUILD_UPDATE()
        else
            env.MINIGAUGETEXT_ON_UPDATE_GUILDINFO = function()
                edge.y = emblem.y - 1
                guild.y = emblem.y + emblem.height - 20
            end
        end
        env.MINIGAUGETEXT_ON_UPDATE_GUILDINFO(guild)
        tick()
        check_group(10)
        local writes = guild.margin_writes
        for _ = 1, 12 do
            env.MINIGAUGETEXT_ON_UPDATE_GUILDINFO(guild)
            tick()
            check_group(10)
        end
        assert(guild.margin_writes == writes)
        -- The callback still reads the emblem while the icon itself is hidden.
        emblem.visible = 0
        tick()
        env.MINIGAUGETEXT_ON_UPDATE_GUILDINFO(guild)
        check_group(10)
        emblem.visible = 1
        tick()
        check_group(10)
        sptext.text = "{s16}{ol}85796/85796"
        tick()
        assert(rp.y == 27)
        check_group(15)
        sptext.visible = 0
        tick()
        assert(rp.y == 27)
        check_group(0)
        sptext.visible, sptext.text = 1, "{s11}{ol}85796/85796"
        tick()
        check_group(10)
        hud:Resize(700, 154)
        tick()
        assert(rp.visible == 0)
        check_group(0)
        press("gauge_details")
        check_switch("relic_gauge", "ON", true)
        press("back")
        hud:Resize(700, 200)
        tick()
        assert(rp.visible == 1 and rp.y == 27)
        check_group(10)
        sptext.visible = 0
        press("gauge_details")
        press("switch_relic_gauge")
        press("back")
        check_group(0)
        assert(rp.visible == 0)
        sptext.visible = 1
        press("gauge_details")
        press("switch_relic_gauge")
        press("back")
        check_group(10)
        -- The client resets one label and replaces another on a title change.
        family.y = 124
        hud:RemoveChild("givenName")
        given = overhead("givenName", 124, 24)
        given.x = 304
        tick()
        check_group(10)
        -- A new external position must survive turning the feature off.
        sptext.visible = 0
        given.y = 131
        press("gauge_details")
        press("switch_relic_gauge")
        press("back")
        assert(given.y == 131 and family.y == 124)
        given.y, sptext.visible = 124, 1
        press("gauge_details")
        press("switch_relic_gauge")
        press("back")
        check_group(10)
        env[events.BARRACK_GOSELECT]()
        assert(rp.visible == 0)
        check_group(0)
        env[events.GAME_START]()
        panel()
        check_group(10)
        env.MINIGAUGETEXT_ON_UPDATE_GUILDINFO = nil
        for _, c in ipairs({sptext, badge, text, guild, emblem, edge, family, given, rank}) do
            c.visible = 0
        end
        title.visible = 1
        tick()
        assert(rp.y == 27 and rp.visible == 1 and rp.x == 298 and title.y == 60)
        assert(badge.y == 90 and guild.y == 68 and family.y == 124)
    end
    local other_gauge = hud:add("pcRelicGauge")
    tick()
    assert(row.children.rd_location.visible == 1 and not rp.children.rp)
    assert(title.y == 60)
    other_gauge.visible = 0
    tick()
    assert(rp.x == 298 and rp.y == 27 and rp.children.rp.visible == 1)
    press("gauge_details")
    check_switch("relic_gauge", "ON")
    press("back")
    account.RP = 210
    q.children.MON_1.text = "No progress"
    q.children.QUESTINFOMAP.text = "Single-line zone"
    members = {}
    tick()
    assert(row.children.rd_location.visible == 0 and rp.children.rp.width == 21)
    assert(not daily().children.rd_count.text:find("150"))
    assert(daily().children.rd_area.text:find("Single-line zone", 1, true))
    zone = "GuildColony_stadium"
    q.children.QUESTINFOMAP = nil
    tick()
    assert(daily().visible == 0 and rp.visible == 0)
    assert(title.y == 56)
    press("gauge_details")
    local colony_hint = check_switch("relic_gauge", "ON", true)
    press("back")
    scale(130)
    press("gauge_details")
    assert(check_switch("relic_gauge", "ON", true):find("{s18}", 1, true))
    press("back")
    scale(100)
    env.HEADSUPDISPLAY_OPTION.relic_equip = 0
    zone = "Field"
    tick()
    press("gauge_details")
    assert(check_switch("relic_gauge", "ON", true) ~= colony_hint)
    press("back")
    assert(title.y == 60 and not rp.children.rp and rp.children.sta.visible == 1)
    env.HEADSUPDISPLAY_OPTION.relic_equip = 1
    q = mkquest()
    zone = "Field"
    tick()
    assert(title.y == 60)
    pause()
    assert(title.y == 56)
    assert(daily().visible == 0 and box.skin == "blackbox_op_80" and rp.visible == 0)
    press("resume")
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
    local localized = {}
    for _, country in ipairs({"Japanese", "kr", "English"}) do
        locale = country
        init()
        tick()
        assert(daily().x == 0 and daily().y == 1018)
        panel()
        local hint = check_switch("pt_info", "ON", true)
        assert(not localized[hint])
        localized[hint] = true
        assert(rp.visible == 1)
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
    press("gauge_details")
    check_switch("relic_gauge", "ON", "Unavailable")
    press("back")
    assert(rp.visible == 0 and title.y == 56)
    env.shared_item_relic.get_rp = old
    press("gauge_details")
    press("switch_relic_gauge")
    press("back")
    press("gauge_details")
    press("switch_relic_gauge")
    press("back")
    assert(rp.visible == 1)
    press("gauge_details")
    check_switch("relic_gauge", "ON")
    press("back")
    press("gear")
    press("import")
    press("second")
    assert(daily().visible == 1)
    press("apply")
    assert(daily().visible == 0 and box.skin == "chat_window")
    assert(disk[pfile] == pjson and disk[legacy] == originals)

    -- A single import must include changes from other tabs and preserve missing values.
    local oldsettings = '{"version":1,"paused":false,"daily_quest":true,"pt_info":false,"relic_gauge":false,"separated_buff":false}'
    disk[saved] = oldsettings
    disk[legacy] = '{"auto_zoom":{"use":1,"zoom":450},"pc_name":1,"quest_hide":1,"party_info":1,"pet_ring":1,"coin_use":1}'
    local function wait_map()
        for _ = 1, 8 do tick() end
    end
    local zoom, zoom_calls = 0, 0
    local cast, cid = 0, "991"
    env.config = {
        GetEnableAutoCasting = function() return cast end,
        SetEnableAutoCasting = function(v) cast = v end
    }
    env.session.GetMySession = function()
        return {GetCID = function() return cid end, GetPCApc = function()
            return {GetName = function() return "Character" end} end}
    end
    env.session.GetMyHandle = zero
    env.info = {GetFamilyName = function() return "Family" end}
    env.camera = {CustomZoom = function(n) zoom = n zoom_calls = zoom_calls + 1 end}
    env.GetClass = function(_, name) return {MapType = name == "Town" and "City" or "Instance"} end
    local name = frame("headsupdisplay"):add("name_text", "{@st41}Family")
    local party = frames.partyinfo
    party.width, party.height = 468, 130
    party.GetOriginalWidth = function() return 468 end
    party.GetChildCount = function() return 1 end
    party.GetChildByIndex = function() return row end
    row.children.buffList.width = 90
    local pet = frame("petcommand")
    pet:SetUserValue("RINGCMD_TYPE", "COMPANION")
    init()
    wait_map()
    assert(daily().visible == 1 and zoom_calls == 0)
    panel()
    press("page_2")
    assert(not switch("daily_quest") and switch("auto_zoom"))
    press("gear")
    press("import")
    press("first")
    assert(ui.children.review.children.summary.text:find("(6)", 1, true))
    press("apply")
    tick()
    assert(name.text == "{@st41}Character" and zoom == 450 and zoom_calls == 1)
    assert(frames.questinfoset_2.visible == 0 and daily().visible == 1)
    assert(party.width == 334 and party.height == 130)
    assert(pet.visible == 0 and vim.json.decode(disk[saved]).coin_use == false)
    assert(vim.json.decode(disk[saved]).daily_quest and vim.json.decode(disk[saved]).pet_ring)
    press("page_3")
    press("switch_pet_ring")
    press("page_2")
    press("plus")
    assert(zoom == 460)
    press("minus")
    assert(zoom == 450)
    zoom = 313
    scale(115)
    scale(100)
    tick()
    assert(zoom == 313 and zoom_calls == 3)
    pause()
    assert(name.text == "{@st41}Family" and party.width == 468 and frames.questinfoset_2.visible == 1)
    press("resume")
    press("page_3")
    local cluster = frame("openingameshopbtn")
    local closed = frame("minimized_tp_button")
    closed.visible = 0
    local cupole = frame("cupole_external_addon")
    env.GET_CUPOLE_EQUIP_INFO = function() return {1} end
    env.GET_CUPOLE_CLASS_BY_INDEX = function() return {} end
    env.GET_CUPOLE_SPECIAL_ITEMS = function() return 0 end
    local shop = frame("minimized_market_button")
    local fold = frame("minimized_folding_button")
    frame("minimized_total_shop_button")
    frame("minimized_pvpmine_shop_button")
    frame("minimized_certificate_shop_button")
    local shop_calls = 0
    env.MINIMIZED_TOTAL_SHOP_BUTTON_CLICK = function()
        shop_calls = shop_calls + 1
        shop.visible, fold.visible = 1 - shop.visible, 1 - fold.visible
    end
    shop.visible, fold.visible = 0, 0
    for _, k in ipairs({"mini_btn","market_display","cupole_portion","pet_ring"}) do
        press("switch_" .. k)
    end
    assert(shop_calls == 0 and cluster.visible == 0 and cupole.visible == 0 and pet.visible == 0)
    pet:SetUserValue("RINGCMD_TYPE", "OTHER")
    pet:ShowWindow(1)
    tick()
    assert(pet.visible == 1)
    zone = "Town"
    init()
    wait_map()
    assert(cluster.visible == 1 and closed.visible == 0 and shop_calls == 1 and shop.visible == 1)
    shop.visible, fold.visible = 0, 0
    tick()
    assert(shop_calls == 1)
    panel()
    press("page_3")
    shop.visible, fold.visible = 1, 1
    press("switch_market_display")
    assert(shop_calls == 1 and shop.visible == 1)
    press("switch_cupole_portion")
    assert(cupole.visible == 1)

    local raid_name, notices = "Goddess_Raid_Laimara_Party", 0
    env.session.mgame = {GetCurrentMGameName = function() return raid_name end}
    env.session.GetInvItemByType = function(n) if n == 11200434 then return {count = 1} end end
    env.ui.SysMsg = function() notices = notices + 1 end
    local record = frame("raid_record")
    record:Resize(700, 500)
    record.skin, record.layer, record.visible = "test_pvp_skin", 102, 0
    record:SetPos(230, 290)
    record:SetEventScript(env.ui.LBUTTONUP, "ExistingHandler")
    local a, b = record:add("gboxRecordList"), record:add("gboxRecordList2")
    a.y, b.y, a.height, b.height = 170, 260, 80, 140
    local ribbon, banner = record:add("picribbon"), record:add("bgIndunClear")
    ribbon.y, ribbon.height, banner.y, banner.height = 6, 164, 65, 104
    record:add("indunRecordTitle").visible = 0
    local clear, best = banner:add("textRecord"), banner:add("textNewRecord")
    local personal = a:add("myInfo")
    local function record_row(c)
        c:add("name").font = "black_16"
        c:add("time").font = "black_16"
    end
    record_row(personal)
    for i = 1, 3 do
        local row = b:add("friendInfo" .. i)
        row.visible = 0
        record_row(row)
    end
    local function result(friends)
        if env.RAID_RECORD_SET_DATA then
            env.RAID_RECORD_SET_DATA(friends)
        else
            record.visible = 1
            for i = 1, 3 do b.children["friendInfo" .. i].visible = friends[i] and 1 or 0 end
        end
        tick()
    end
    local effects, requests = 0, 0
    if helpers then
        env.GetMyEtcObject = function() return {RepresentationClassID = 1} end
        env.info.GetJob = zero
        local by_type = env.GetClassByType
        env.GetClassByType = function(kind, key)
            if kind == "Job" then return {Icon = "mock"} end
            return by_type(kind, key)
        end
        env.StringSplit = function() return {"raid", "older", "latest"} end
        env.RAID_NEWRECORD_EFFECT = function() effects = effects + 1 end
        env.GetPlayerRecord = function() requests = requests + 1 end
        env.GetTimeRecodeFormat = tostring
        env.ui.CaptureModelHeadImage_IconInfo = noop
        local friend = {GetFamilyName = function() return "Friend" end,
            GetIconInfo = function() return {job = 1} end}
        env.session.friends = {GetFriendByAID = function()
            return {GetInfo = function() return friend end}
        end}
    end
    local restart = frame("restart_contents")
    restart.move = 0
    restart.IsMoveable = function(self) return self.move end
    restart.EnableMove = function(self, v) self.move = v end
    local moved, held = 0, 0
    env.IsJoyStickMode = zero
    env.GET_SCREEN_XY = function(obj)
        assert(obj == restart.children.btn_restart_1)
        return 500, 310
    end
    env.mouse = {IsLBtnPressed = function() return held end, SetPos = function(x, y)
        assert(x == 500 and y == 310)
        moved = moved + 1
    end}
    press("page_4")
    for _, k in ipairs({"multiple_item", "raid_record", "restart_move", "auto_cast"}) do
        press("switch_" .. k)
    end
    check_switch("raid_record", "ON", "raid record window")
    if helpers then env.REQ_PLAYER_CONTENTS_RECORD(record, nil, nil, 1) end
    result({})
    check_switch("raid_record", "ON")
    assert(record.width == 550 and record.height == 260 and a.y == 170 and b.y == 260)
    assert(record.skin == "shadow_box" and record.layer == 5 and b.visible == 0)
    scale(130)
    assert(record.width == 550 and record.height == 260 and a.y == 170)
    assert(vim.json.decode(disk[saved]).cast_991 == 0 and cast == 0)
    scale(100)
    assert(record.x == 960 and record.y == 144 and record.events[1] == "ExistingHandler")
    assert(personal.children.name.font == "white_16_ol" and personal.children.time.font == "white_16_ol")
    assert(a.y >= ribbon.y + ribbon.height and a.y >= banner.y + banner.height)
    assert(a.y + a.height <= record.height)
    held = 1
    record:SetPos(800, 230)
    tick()
    assert(not vim.json.decode(disk[saved]).record_x)
    held = 0
    record:SetPos(830, 240)
    tick()
    assert(vim.json.decode(disk[saved]).record_x == 830 and vim.json.decode(disk[saved]).record_y == 240)
    result({90, 70, 80})
    assert(b.visible == 1 and b.y >= a.y + a.height and b.y + b.height <= record.height)
    assert(record.height == 410 and record.x == 830 and record.y == 240)
    if helpers then
        assert(effects == 1 and requests == 1 and best.visible == 1 and clear.text == "latest")
        assert(personal.children.time.text == "latest" and b.children.friendInfo1.children.time.text == "70")
    end
    result({})
    assert(record.height == 260 and b.visible == 0)
    record:ShowWindow(0)
    tick()
    assert(record.width == 700 and record.height == 500 and record.skin == "test_pvp_skin")
    assert(record.x == 230 and record.y == 290 and record.layer == 102 and b.visible == 1)
    assert(personal.children.name.font == "black_16" and record.events[1] == "ExistingHandler")
    check_switch("raid_record", "ON", "raid record window")
    record.children.indunRecordTitle.visible = 1
    result({12})
    assert(record.x == 830 and record.y == 240 and record.layer == 102)
    record.children.indunRecordTitle.visible = 0
    tick()
    assert(record.layer == 5)
    assert(restart.move == 1 and moved == 0)
    restart:add("btn_restart_1")
    for _ = 1, 3 do env[events.REQ_PLAYER_CONTENTS_RECORD]() tick() end
    assert(moved == 1 and notices == 1)
    restart.visible = 0
    tick()
    restart.visible = 1
    env.IsJoyStickMode = function() return 1 end
    tick()
    env.IsJoyStickMode = zero
    tick()
    assert(moved == 1)
    press("switch_restart_move")
    press("switch_raid_record")
    assert(restart.move == 0 and record.width == 700 and a.y == 170 and b.y == 260)
    assert(record.height == 500 and record.layer == 102 and record.skin == "test_pvp_skin")
    check_switch("raid_record", "OFF")
    raid_name = "Unlisted"
    cid, cast = "992", 1
    init()
    wait_map()
    assert(cast == 1 and notices == 1)
    cid = "991"
    init()
    wait_map()
    assert(cast == 0 and notices == 1 and #errors == 1, errors[2])
    panel()
    press("page_4")
    press("switch_raid_record")
    assert(record.x == 830 and record.y == 240)
    press("gear")
    press("reset")
    press("second")
    assert(record.x == 960 and record.y == 144 and not vim.json.decode(disk[saved]).record_x)
    record:SetPos(801, 190)
    record:ShowWindow(0)
    tick()
    assert(vim.json.decode(disk[saved]).record_x == 801)
    record.skin = "another_layout"
    record:ShowWindow(1)
    tick()
    assert(record.width == 700 and record.skin == "another_layout")
    check_switch("raid_record", "ON", "priority")
    record.skin = "test_pvp_skin"
    tick()
    assert(record.x == 801 and record.y == 190)
    record:SetPos(1995, 1095)
    tick()
    assert(record.x + record.width == 1920 and record.y + record.height == 1080)
    pause()
    assert(record.skin == "test_pvp_skin" and record.width == 700)
    check_switch("raid_record", "ON", "Paused")
    press("resume")
    assert(record.skin == "shadow_box" and record.width == 550)
    press("switch_raid_record")
    press("switch_auto_cast")
    assert(cast == 1)
    press("switch_auto_cast")
    assert(cast == 0)
    cid = "993"
    init()
    wait_map()
    assert(cast == 0)
    assert(not next(denied))

    -- The modern HUD disables the legacy frames. Entry must never open a shop.
    local menu = frame("sysmenu")
    menu:add("hudMenuDock")
    local labels = menu:add("hudMenuLabels")
    labels:add("hudLabel_market", "{img market_shortcut_btn02 24 28} Market")
    labels:add("hudLabel_pvpShop", "{img pvpmine_shop_btn_total 24 28} PvP")
    local calls, integrated = {}, false
    env.MINIMIZED_MARKET_BUTTON_CLICK = function() calls[#calls + 1] = 1 end
    env.MINIMIZED_PVPMINE_SHOP_BUTTON_CLICK = function() calls[#calls + 1] = 2 end
    env.MINIMIZED_CERTIFICATE_SHOP_BUTTON_CLICK = function() calls[#calls + 1] = 3 end
    env.UI_CHECK_LEGACY_HUD_SHORTCUT = zero
    env.session.GetCurrentMapProp = function() return {type = 99} end
    env.session.world = {IsIntegrateServer = function() return integrated end}
    local lookup, by_type = env.GetClass, env.GetClassByType
    env.GetClass = function(kind, k)
        if kind ~= "Housing_Place" then return lookup(kind, k) end
    end
    env.GetClassByType = function(kind, k)
        if k == 99 then return {ClassName = zone, MapType = lookup(kind, zone).MapType} end
        return by_type(kind, k)
    end
    panel()
    press("page_3")
    press("switch_market_display")
    panel()
    tick()
    assert(not frames.mini_addons_rd_shops and #calls == 0)
    labels:add("hudLabel_certificateShop", "{img goddess6_shop_btn 24 28} Certificate")
    tick()
    local strip = assert(frames.mini_addons_rd_shops)
    local function check_shops(visible, count)
        assert(strip.visible == visible and strip.hit == visible and strip.layer == hud_layer)
        assert(strip.skin == "None" and strip.children.grip.hit == 0)
        assert(not strip.children.shop_close and not ui.children.shop_1)
        for i = 1, 3 do assert(strip.children["shop_" .. i].visible == 1) end
        assert(#calls == count and shop_calls == 1)
    end
    check_shops(1, 0)
    do
        local sprites = {"market_shortcut_btn02", "pvpmine_shop_btn_total", "goddess6_shop_btn"}
        local function check_icons(side, width)
            assert(strip.width == side + 14 and strip.height == side * 3 + 16)
            assert(strip.x + 14 + side/2 == width - 476 and strip.y + side/2 == 60)
            assert(strip.x + strip.width <= width - 444)
            for i, icon in ipairs(sprites) do
                local pic = strip.children["shop_" .. i]
                assert(pic.image == icon and pic.stretch == 1 and pic.hit == 1 and pic.tip:find(icon))
                for _, ev in ipairs({{env.ui.MOUSEON, "_cursoron"}, {env.ui.LBUTTONDOWN, "_clicked"}, {env.ui.MOUSEOFF, ""}}) do
                    env[pic.events[ev[1]]](strip, pic, pic.args[ev[1]])
                    assert(pic.image == icon .. ev[2] and pic.width == side and pic.height == side)
                    assert(pic.x == 14 and pic.y == (i - 1) * (side + 8))
                end
            end
            check_layout(strip)
            check_shops(1, 0)
        end
        check_icons(56, 1920)
        panel()
        local small, large = "shop_smaller", "shop_larger"
        local function check_size_row(side)
            check_layout(ui)
            local row = options.children
            assert(row.shop_value.text:find(side .. " px") and row.shop_value.visible == 1)
            assert(row[small].visible == (side == 44 and 0 or 1))
            assert(row[large].visible == (side == 64 and 0 or 1))
            check_icons(side, 1920)
        end
        for _, pct in ipairs({130, 115, 100}) do
            scale(pct)
            check_size_row(56)
            press(small)
            check_size_row(44)
            env.MINI_ADDONS_RD_ACTION(nil, nil, small)
            check_size_row(44)
            press(large)
            press(large)
            check_size_row(64)
            env.MINI_ADDONS_RD_ACTION(nil, nil, large)
            check_size_row(64)
            press(small)
            press("page_2")
            assert(options.children.shop_value.visible == 0 and options.children[large].visible == 0)
            env.MINI_ADDONS_RD_ACTION(nil, nil, large)
            press("page_3")
            check_size_row(56)
        end
        press(large)
        panel()
        init()
        wait_map()
        check_icons(64, 1920)
        env.FRAME_HUD_SCREEN_BOUNDS = function() return 4, 2560, 1080 end
        tick()
        check_icons(64, 2560)
        env.FRAME_HUD_SCREEN_BOUNDS = nil
        tick()
        check_icons(64, 1920)
        assert(not vim.json.decode(disk[saved]).shop_x)
        print("PASS vertical shop icons, native feedback, size limits, independent scaling and right anchor")
    end
    local function shortcut(key)
        local c = strip.children["shop_" .. key]
        env[c.events[1]](strip, c, c.args[1])
    end
    panel()
    shortcut(1)
    assert(strip.children.shop_1.image == "market_shortcut_btn02_cursoron")
    panel()
    for i = 2, 3 do shortcut(i) assert(#calls == i and calls[i] == i) end
    assert(calls[1] == 1)
    local previous = vim.json.decode(disk[saved])
    strip:SetPos(301, 202)
    env[strip.events[1]](strip)
    local moved = vim.json.decode(disk[saved])
    assert(moved.shop_x == 301 and moved.shop_y == 202 and moved.x == previous.x and moved.y == previous.y)
    assert(moved.shop_size == 64)
    env.FRAME_HUD_SCREEN_BOUNDS = function() return 4, 360, 300 end
    tick()
    assert(strip.x + strip.width == 360 and strip.y + strip.height == 300)
    env[strip.events[1]](strip)
    env.FRAME_HUD_SCREEN_BOUNDS = nil
    tick()
    assert(strip.x == 301 and strip.y == 202)
    integrated = true
    shortcut(1)
    tick()
    check_shops(0, 3)
    shortcut(2)
    assert(#calls == 3)
    integrated = false
    tick()
    check_shops(1, 3)
    panel()
    pause()
    panel()
    check_shops(0, 3)
    panel()
    press("resume")
    panel()
    wait_map()
    check_shops(1, 3)

    -- The saved switch is the only per-feature visibility choice.
    for _, enabled in ipairs({false, true}) do
        local visible = enabled and 1 or 0
        panel()
        press("page_3")
        press("switch_market_display")
        panel()
        assert(vim.json.decode(disk[saved]).market_display == enabled)
        assert(ui.width == 94 and open.visible == 1)
        check_shops(visible, 3)
        init()
        wait_map()
        check_shops(visible, 3)
        zone = "Field"
        tick()
        check_shops(0, 3)
        zone = "Town"
        env[events.GAME_START]()
        wait_map()
        check_shops(visible, 3)
        if enabled then assert(strip.x == 301 and strip.y == 202) end
    end

    -- The optional AC-Util entry must work alongside another registered addon.
    do
        local original = env.require
        local lib, registry, calls = {slashCommands = {}}, {cloverfinder_rd = {}}, 0
        env.require = function(name)
            if name == "acutil" then return lib end
            return original(name)
        end
        env.ACUTIL_sysmenuAddons = registry
        function lib.slashCommand(key, fn) lib.slashCommands[key] = fn end
        local dock = menu.children.hudMenuDock
        local function add(key, x, y, ox)
            local c = dock:add(key)
            c:SetPos(x, y)
            function c:GetClassName() return key:match("^hudGroup_") and "button" or "groupbox" end
            function c:GetOriginalMargin() return {left=ox, top=y, right=0, bottom=0} end
            return c
        end
        add("hudGroup_character", 50, 1, 0)
        local badge = add("hudNotice_character", 33, 3, 33)
        add("hudGroup_content", 100, 1, 50)
        local aligned = add("hudNotice_content", 133, 3, 83)
        add("hudGroup_community", 150, 1, 100)
        local custom = add("hudNotice_community", 133, 4, 133)
        custom.visible = 0
        if env.TEST_ACUTIL then
            env.TEST_ACUTIL(lib)
            dock.Invalidate = noop
            function dock:GetOriginalWidth() return 306 end
            function dock:GetOriginalHeight() return 55 end
            local create = dock.CreateOrGetControl
            function dock:CreateOrGetControl(...)
                local c = create(self, ...)
                c.CloneFrom = noop
                return c
            end
        end
        local register = lib.addSysIcon
        function lib.addSysIcon(key, icon, name, callback)
            calls = calls + 1
            assert(key == "mini_addons_rd" and name == "RD Mini Addons" and icon == "option_icon")
            if register then return register(key, icon, name, callback) end
            registry[key] = {functionString=callback}
            dock:add("acutiladdon")
        end
        menu.children.hudMenuDock = nil
        init()
        local command = assert(lib.slashCommands["/minird"])
        assert(calls == 0 and open.visible == 1 and open.text:find("RD Mini"))
        menu.children.hudMenuDock = dock
        local late = env[events.GAME_START_3SEC]
        late()
        local menu_open = env[registry.mini_addons_rd.functionString]
        assert(registry.cloverfinder_rd and calls == 1 and open.visible == 0 and ui.hit == 0)
        for key, c in pairs(ui.children) do assert(key == "refresh" or c.visible == 0, key) end
        if register then
            assert(dock.width == 356 and dock.children.acutiladdon.events[1] == "ACUTIL_OPEN_ADDON_SYSMENU")
            print("PASS installed AC-Util command and menu registration")
        end
        assert(badge.x == 83 and aligned.x == 133 and custom.x == 133 and custom.visible == 0)
        late()
        assert(calls == 1 and badge.x == 83)
        wait_map()
        check_shops(1, 3)
        local before = disk[saved]
        env.MINI_ADDONS_RD_MOVED(ui)
        assert(before == disk[saved])
        badge.x = 33
        menu_open()
        assert(options.visible == 1 and open.text:find("×") and ui.hit == 1)
        assert(badge.x == 83 and badge.margin_writes == 2 and not aligned.margin_writes)
        local x, y = ui.x, ui.y
        press("gear")
        command({})
        late()
        assert(ui.x == x and ui.y == y and calls == 1)
        assert(ui.children.settings.visible == 1 and before == disk[saved])
        press("back")
        press("buff_details")
        command({})
        assert(frames.mini_addons_rd_buff_picker.visible == 1)
        env[events.ESCAPE_PRESSED]()
        panel()
        assert(open.visible == 0 and ui.hit == 0)
        command({})
        pause()
        panel()
        assert(open.visible == 1 and open.text:find("Mini II") and strip.visible == 0)
        menu_open()
        press("resume")
        panel()
        assert(open.visible == 0 and strip.visible == 1)
        env.MINI_ADDONS_ON_INIT = noop
        tick()
        assert(open.visible == 1 and open.text:find("Mini !") and strip.visible == 0)
        menu_open()
        assert(ui.children.headline.visible == 1 and ui.children.gear.visible == 0)
        panel()
        env.MINI_ADDONS_ON_INIT = nil
        dock.children.acutiladdon = nil
        env[events.GAME_START]()
        assert(calls == 2 and dock.children.acutiladdon and open.visible == 0)
        registry.mini_addons_rd = nil
        late()
        assert(calls == 3 and registry.cloverfinder_rd and badge.x == 83 and open.visible == 0)
        if register then assert(dock.width == 356) end
        local old = vim.json.decode(disk[saved])
        old.x, old.y, old.shop_x, old.shop_y, old.shop_size = 411, 42, nil, nil, nil
        disk[saved] = vim.json.encode(old)
        local snapshot = disk[saved]
        init()
        wait_map()
        assert(strip.x == 1402 and strip.y == 32 and strip.width == 70 and disk[saved] == snapshot)
        command({})
        ui:SetPos(706, 500)
        env.MINI_ADDONS_RD_MOVED(ui)
        init()
        wait_map()
        assert(strip.x == 1402 and strip.y == 32)
        strip:SetPos(200, 30)
        env[strip.events[1]](strip)
        command({})
        assert(ui.x == 706 and ui.y == 500)
        press("gear")
        press("reset")
        press("second")
        assert(strip.x == 1402 and strip.y == 32)
        assert(not vim.json.decode(disk[saved]).shop_x)
        local top = ui.y
        press("page_4")
        assert(ui.y == top)
        panel()
        registry.mini_addons_rd = nil
        lib.addSysIcon = function() error("Menu unavailable") end
        late()
        assert(open.visible == 1 and open.text:find("RD Mini"))
        command({})
        assert(options.visible == 1)
        panel()
        env.require, env.ACUTIL_sysmenuAddons = original, nil
        print("PASS Addons, /minird, badge alignment, independent shops, status and fallback")
    end

    disk[legacy] = originals
    disk[saved] = oldsettings
    init()
    panel()
    press("switch_daily_quest")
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
    press("gear")
    check_size(100)
    press("back")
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
    press("gear")
    check_size(115)
    assert(ui.children.settings.children.import.enabled == 0)
    press("back")
    assert(not disk[root .. "456.json"])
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

    -- Exercise a dense, synthetic configuration without shipping any player settings.
    local fields = {
        "event_shout", "multiple_item", "keep_first", "auto_craft", "boss_rank", "enchant_tooltip",
        "pt_info", "chat_new_btn", "hair_enchant", "reroll_option", "inventory_mod", "auto_zoom",
        "restart_colony", "under_staff", "party_buff", "channel_display", "coin_count", "bgm",
        "icor_status_search", "velnice", "memberinfo", "chat_system", "group_chat", "baubas_call",
        "chat_recv", "chat_frame", "my_effect", "other_effect", "boss_effect", "auto_cast",
        "pc_name", "relic_gauge", "equip_info", "vakarine", "skill_cool_sound", "raid_record",
        "mini_btn", "market_display", "restart_move", "automatch_layer", "quest_hide", "channel_info",
        "auto_gacha", "party_info", "cupole_portion", "separated_buff", "pet_ring", "daily_quest",
        "coin_use", "skill_enchant", "weekly_boss_reward", "solodun_reward", "status_upgrade", "dialog_ctrl",
        "goodbye_ragana", "rp_charge",
    }
    local allowed = {
        daily_quest = true, pt_info = true, relic_gauge = true, separated_buff = true,
        auto_zoom = true, pc_name = true, quest_hide = true, party_info = true,
        mini_btn = true, market_display = true, cupole_portion = true, pet_ring = true,
        multiple_item = true, raid_record = true, restart_move = true, auto_cast = true,
        automatch_layer = true, bgm = true, chat_recv = true, velnice = true,
        equip_info = true, vakarine = true, enchant_tooltip = true, skill_enchant = true,
        inventory_mod = true, icor_status_search = true,
        reroll_option = true, auto_craft = true, boss_rank = true,
        chat_frame = true, memberinfo = true, chat_new_btn = true,
        channel_info = true, group_chat = true, chat_system = true, event_shout = true, baubas_call = true,
    }
    local sample, on = {}, 0
    for i, key in ipairs(fields) do
        sample[key] = (i - 1) % 4 == 0 and 0 or 1
        on = on + sample[key]
    end
    assert(#fields == 56 and on == 42)
    sample.auto_zoom = {use = sample.auto_zoom, zoom = 390}
    sample.baubas_call = {use = 1, guild_notice = 1}
    sample.event_shout = {use = 0, guild_notice = 1}
    local json = vim.json.encode(sample)
    aid = "789"
    local sources = {"../addons/mini_addons/789_1.json", "../addons/_nexus_addons_p/789/mini_addons.json"}
    for _, path in ipairs(sources) do disk[path] = json end
    init()
    panel()
    press("first") -- start fresh
    assert(vim.json.decode(disk[root .. "789.json"]).ui_scale == 115)
    init()
    panel()
    pause()
    assert(ui.width == 366)
    press("gear")
    check_size(115)
    press("import")
    press("second")
    assert(ui.children.review.children.apply.visible == 0)
    press("buff_everything")
    check_layout(ui)
    local changes = ui.children.review.children.changes
    assert(changes.scroll == 1 and changes.children.diff_7)
    press("apply")
    local migrated = vim.json.decode(disk[root .. "789.json"])
    assert(migrated.paused and migrated.zoom == 390 and migrated.ui_scale == 115)
    assert(migrated.guild_notice == nil and migrated.baubas_call and not migrated.event_shout)
    for _, k in ipairs(fields) do
        if k == "weekly_boss_reward" or k == "keep_first" or k == "auto_gacha"
            or k == "dialog_ctrl" or k == "goodbye_ragana" or k == "under_staff" or k == "coin_use" or k == "rp_charge" or k == "status_upgrade"
            or k == "hair_enchant" or k == "solodun_reward" then
            assert(migrated[k] == false)
        elseif k == "party_buff" then
            assert(migrated[k] == false and migrated.party_ids == "")
        elseif allowed[k] then
            local v = type(sample[k]) == "table" and sample[k].use or sample[k]
            assert(migrated[k] == (v == 1), k)
        else
            assert(migrated[k] == nil, k)
        end
    end
    -- A fresh account with a single usable source skips the source selector.
    do
        local path = root .. "790.json"
        local original = "../addons/mini_addons/790_1.json"
        local p = "../addons/_nexus_addons_p/790/mini_addons.json"
        aid = "790"
        disk[original] = '{"daily_quest":1}{}'
        disk[p] = '{"daily_quest":false,"pt_info":true,"auto_zoom":{"use":0,"zoom":"410"}}'
        init()
        panel()
        assert(ui.children.prompt.visible == 1 and not disk[path])
        press("second")
        local review = ui.children.review
        assert(review.visible == 1 and review.children.summary.text:find("Nexus P"))
        assert(review.children.changes.children.diff_2.text:find("336 → 410", 1, true))
        panel()
        assert(not disk[path] and ui.children.gear.visible == 0 and review.visible == 0)
        panel()
        assert(options.visible == 1)
        press("gear")
        press("import")
        press("apply")
        local imported = vim.json.decode(disk[path])
        assert(imported.pt_info and not imported.daily_quest and imported.zoom == 410)
        assert(not imported.auto_zoom and not imported.paused)
        init()
        panel()
        assert(options.visible == 1)
        press("gear")
        press("import")
        assert(review.visible == 1 and review.children.apply.visible == 0)
        assert(review.children.changes.children.same.visible == 1)
        local unchanged = disk[path]
        env.MINI_ADDONS_RD_ACTION(nil, nil, "apply")
        assert(disk[path] == unchanged and not disk[path .. ".bak"])
        press("back")
        press("back")
        disk[p] = nil
        disk[original] = '{"daily_quest":1,"pt_info":2,"auto_zoom":{"use":true,"zoom":701}}'
        press("gear")
        press("import")
        assert(review.visible == 1 and review.children.summary.text:find("(2)", 1, true))
        press("apply")
        imported = vim.json.decode(disk[path])
        assert(imported.daily_quest and imported.pt_info and imported.auto_zoom and imported.zoom == 410)
    end

    -- A full diff must scroll independently. Exercise every supported language,
    -- retained RD fields, cancel, a failed replacement of an existing file and retry.
    do
        aid = "791"
        local path = root .. "791.json"
        local original = "../addons/mini_addons/791_1.json"
        local all = {coin_use = 1, rp_charge = 1, status_upgrade = 1, hair_enchant = 1, solodun_reward = 1, ui_scale = 100, channel_scale = 115, cast_991 = 0, x = 0, paused = false}
        local existing = {paused = true, version = 2, zoom = 336, cast_991 = 1, x = 54, y = 52,
            daily_x = 777, daily_y = 660, record_x = 55, record_y = 77}
        for k in pairs(allowed) do all[k], existing[k] = 1, false end
        all.pt_info, existing.pt_info = 0, true
        all.auto_zoom = {use = 1, zoom = 510}
        disk[original] = vim.json.encode(all)
        for _, country in ipairs({"Japanese", "kr", "English"}) do
            locale = country
            for _, pct in ipairs({100, 115, 130}) do
                existing.ui_scale = pct
                existing.channel_scale = pct == 100 and 130 or 100
                disk[path] = vim.json.encode(existing)
                local before = disk[path]
                init()
                panel()
                assert(options.visible == 1)
                local centers = {}
                for _, i in ipairs({1, 2, 3, 4, 5, 6, 6, 1, 4}) do
                    press("page_" .. i)
                    check_layout(ui)
                    for j = 1, 6 do
                        local label = options.children["caption_page_" .. j]
                        local center = 2 * label.x + label.width
                        assert(not centers[j] or centers[j] == center)
                        assert((label.text:find("#ffe198") ~= nil) == (i == j))
                        centers[j] = center
                    end
                end
                press("gear")
                check_size(pct)
                if country == "Japanese" then
                    assert(ui.children.headline.text:find("共通設定"))
                    assert(ui.children.gear.tip:find("RD Mini の共通設定"))
                end
                press("import")
                local review = ui.children.review
                local list = review.children.changes
                assert(review.visible == 1 and review.children.summary.text:find("(38)", 1, true))
                assert(list.scroll == 1 and list.children.diff_38.y > list.height)
                assert(list.children.diff_2.text:gsub("{[^}]*}", "") == "ON → OFF")
                assert(list.children.diff_6.text:find("336 → 510", 1, true))
                check_layout(ui)
                list:SetScrollPos(13)
                tick()
                assert(list.scroll_pos == 13 and disk[path] == before)
                press("cancel")
                press("back")
                assert(switch("raid_record") and disk[path] == before)
                press("gear")
                press("import")
                assert(list.scroll_pos == 0)
                failed_rename = true
                press("apply")
                assert(disk[path] == before and review.visible == 1)
                failed_rename = false
                press("apply")
                assert(disk[path .. ".bak"] == before and switch("auto_cast").checked == 1)
                local now = vim.json.decode(disk[path])
                for k in pairs(existing) do
                    if allowed[k] then assert(now[k] ~= existing[k], k)
                    elseif k == "zoom" then assert(now.zoom == 510)
                    else assert(now[k] == existing[k], k) end
                end
                assert(not now.coin_use and not now.rp_charge and not now.status_upgrade and not now.hair_enchant and not now.solodun_reward)
                check_layout(ui)
            end
        end
    end
    aid = "789"
    init()
    panel()
    press("resume")
    wait_map()
    for _, path in ipairs(sources) do assert(disk[path] == json) end
    assert(panel_settings.always_open == 0 and panel_settings.scale_pct == 85)
    local test_context = {
        env = env, disk = disk, frames = frames, widget = widget, frameset = frame, errors = errors,
        events = events, ui = ui, init = init, panel = panel, tick = tick, press = press, pause = pause,
        check_switch = check_switch, layout = check_layout, root = root, allowed = allowed,
        login = function(a, country) aid, locale = a, country end,
        set_members = function(list) members = list end,
        fail = function(value) failed_rename = value end,
        nexus = nexus_state, forbid = forbid
    }
    dofile("language.lua")(test_context)
    dofile("party_buffs.lua")(test_context)
    dofile("adventure.lua")(test_context)
    dofile("inventory.lua")(test_context)
    dofile("helpers.lua")(test_context)
    dofile("channels.lua")(test_context)
    dofile("notices.lua")(test_context)
    dofile("rewards.lua")(test_context)
    dofile("town.lua")(test_context)
    dofile("goddess.lua")(test_context)
    dofile("understaff.lua")(test_context)
    -- Let the coin and RP suites verify that their own pending requests
    -- defer Velnice even after the relevant native window closes.
    function test_context.watch_velnice()
        local count = 0
        for _, k in ipairs({"indunenter", "induninfo", "relicmanager", "itemcraft", "goddess_equip_manager"}) do
            if frames[k] then frames[k]:ShowWindow(0) end
        end
        env.geTime = {GetServerSystemTime=function()
            return {wDayOfWeek=1, wHour=9, wMinute=0, wSecond=0}
        end}
        env.imcTime.AddSec = function() return {wYear=2026, wMonth=12, wDay=21, wDayOfWeek=1} end
        env.ui.GetFirstMsgBox = function() end
        env.soloDungeonClient = {ReqSoloDungeonReward=function() count = count + 1 end}
        env.SOLODUNGEON_RANKINGPAGE_GET_REWARD = env.SOLODUNGEON_RANKINGPAGE_GET_REWARD
            or function() env.soloDungeonClient.ReqSoloDungeonReward() end
        panel()
        press("page_4")
        press("switch_solodun_reward")
        return function() return count end
    end
    dofile("coins.lua")(test_context)
    dofile("rp_charge.lua")(test_context)
    dofile("status_upgrade.lua")(test_context)
    dofile("hair_enchant.lua")(test_context)
    dofile("solodun_reward.lua")(test_context)
    dofile("gauges.lua")(test_context)
    dofile("nexus_p.lua")(test_context)
    dofile("boss_entry.lua")(test_context)
    assert(#denied == 0 and #errors == 1, errors[2])
    print("PASS RD Mini Addons gear, tabs, all-tab import, switches, RP clearance, 100%, 115%, 130% UI scale: " .. (integration and (nexus_first and "Nexus first" or "RD first")
        or helpers and "client helpers" or "standalone"))
end
