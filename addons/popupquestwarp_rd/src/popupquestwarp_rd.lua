-- Popup Quest Warp v1.0.1 by Toukibi, licensed under GPL-3.0.
-- Modified by rinodrops on 2026-12-19 for the updated client. See ../LICENSE.
-- The bar and the popup share one inventory snapshot, timer and settings file.
local settings_path = "../addons/popupquestwarp_rd/setting.json"
local legacy = "../addons/popupquestwarp/"
local popup_name = "popupquestwarp_rd_list"
local towns = {
    {key = "Klaipeda", map = "c_Klaipe", ja = "クラペダ", stone = "EscapeStone_Klaipeda", scroll = "Scroll_Warp_Klaipe"},
    {key = "Orsha", map = "c_orsha", ja = "オルシャ", stone = "EscapeStone_Orsha", scroll = "Scroll_Warp_Orsha"},
    {key = "Fedimian", map = "c_fedimian", ja = "フェディミアン", stone = "EscapeStone_Fedimian", scroll = "Scroll_Warp_Fedimian"}
}
local stones = {
    {"Escape_Orb", "DisplayEscapeStone", "帰還石", "Return stone"},
    {"EscapeStone_Klaipeda", "DisplayEscapeStoneKlaipeda", "クラペダ帰還石", "Klaipeda stone"},
    {"EscapeStone_Orsha", "DisplayEscapeStoneOrsha", "オルシャ帰還石", "Orsha stone"}
}
local wanted, city = {Escape_Orb = true}, {}
for _, town in ipairs(towns) do
    wanted[town.stone], wanted[town.scroll], city[town.map] = true, true, town
end

local bar, prefs, read_only
local open, leaving, map, owner, last_hover, last_action, last_error
local inventory, destinations, shown, timers = {}, {}, {}, {}
local dirty_bag, dirty_quests, dirty_ui, next_scan, next_cd, start_until
local function now() return imcTime.GetAppTime() end
local function tr(ja, en) return prefs.Lang == "jp" and ja or en end
local function tell(message) ui.SysMsg("[Popup Quest Warp RD] " .. message) end
local function clamp(n, limit) return math.max(0, math.min(math.floor(n), limit)) end

local function defaults()
    local hud = ui.GetFrame("headsupdisplay")
    return {
        Lang = option.GetCurrentCountry() == "Japanese" and "jp" or "en",
        Horizontal = true, Movable = true, Visible = true,
        PosX = hud and hud:GetX() + 120 or 120, PosY = hud and hud:GetY() or 0,
        DisplayEscapeStone = true, DisplayEscapeStoneKlaipeda = true, DisplayEscapeStoneOrsha = false,
        DisplayKlaipeda = true, DisplayOrsha = true, DisplayFedimian = true, BookMarkList = {}
    }
end

local function read(path)
    local f, _, code = io.open(path, "r")
    if not f then return nil, code ~= 2 end
    local raw = f:read(65537)
    f:close()
    if not raw or #raw > 65536 or not raw:match("^%s*{") then return nil, true end
    local ok, data = pcall(require("json_imc").decode, raw)
    if ok and type(data) == "table" then return data end
    return nil, true
end

local function save()
    if read_only then return end
    local data = require("json_imc").encode(prefs)
    local f = io.open(settings_path, "w")
    if f then
        local written = f:write(data)
        if f:close() and written then return end
    end
    tell(tr("保存できません。addons/popupquestwarp_rd/ を確認してください。",
        "Cannot save settings. Check addons/popupquestwarp_rd/."))
end

local function import(source)
    if not source then return end
    for key, value in pairs(prefs) do
        if type(value) == "boolean" and type(source[key]) == "boolean" then prefs[key] = source[key] end
    end
    for _, key in ipairs({"PosX", "PosY"}) do
        local pos = source[key]
        if type(pos) == "number" and math.abs(pos) < math.huge then prefs[key] = math.floor(pos) end
    end
    if source.Lang == "jp" or source.Lang == "en" then prefs.Lang = source.Lang end
    if type(source.BookMarkList) == "table" then
        for name, flag in pairs(source.BookMarkList) do
            if type(name) == "string" and (flag == 1 or flag == true) then prefs.BookMarkList[name] = 1 end
        end
    end
end

local function load_settings()
    prefs = defaults()
    local data, bad = read(settings_path)
    read_only = bad
    if data then import(data); return end
    if bad then
        tell(tr("設定を読み込めません。ファイルを保護します。", "Settings unreadable. Saving is disabled."))
        return
    end
    local main, main_error = read(legacy .. "setting.json")
    local sub, sub_error = read(legacy .. "setting_sub.json")
    import(sub)
    import(main)
    if main_error or sub_error then
        tell(tr("旧設定の一部を読み込めませんでした。", "Some legacy settings could not be read."))
    else
        save()
    end
end

local function translated(name)
    if not name or name == "None" then return "" end
    return dictionary.ReplaceDicIDInCompStr(name)
end

local function character()
    local pc = session.GetMySession()
    return pc and tostring(pc:GetCID())
end

local function ready()
    return not leaving and owner and owner ~= "0" and owner == character()
        and map and map ~= "" and map ~= "None" and map == session.GetMapName() and GetMyPCObject()
end

-- Retain only plain values. A stack may disappear, split or become locked while the list is open.
local function usable(inv, obj)
    return inv.isLockState ~= true and inv.isLockState ~= 1
        and (not IS_LIFETIME_OVER or IS_LIFETIME_OVER(obj) ~= 1)
end

local function scan_bag()
    local bag = session.GetInvItemList()
    local ids = bag and bag:GetGuidList()
    if not ids then return end
    local items = {}
    for i = 0, ids:Count() - 1 do
        local id = ids:Get(i)
        local inv = id and session.GetInvItemByGuid(id)
        local raw = inv and inv:GetObject()
        local obj = raw and GetIES(raw)
        local key = obj and obj.ClassName
        if wanted[key] and inv.count > 0 then
            local entry = items[key] or {count = 0, icon = obj.Icon, name = translated(obj.Name), type = inv.type}
            entry.count = entry.count + inv.count
            if not entry.id and usable(inv, obj) then entry.id = id end
            items[key] = entry
        end
    end
    return items
end

local function refresh_bag()
    local items = scan_bag()
    next_scan = now() + 0.3
    dirty_bag = (not items or not next(items)) and now() < start_until
    items = items or {}
    for key in pairs(wanted) do
        local a, b = items[key], inventory[key]
        if (a == nil) ~= (b == nil) or a and (a.count ~= b.count or a.id ~= b.id or a.icon ~= b.icon) then
            dirty_ui = true
        end
    end
    inventory = items
    return items
end

local function can_list_quests(pc)
    if not pc or GetLayer(pc) ~= 0 or world.GetLayer() ~= 0 or GetZoneName(pc) == "d_prison_62_1_event" then
        return false
    end
    local zone = GetClass("Map", map)
    local flags = zone and zone.Keyword or ""
    return zone and zone.Type ~= "MISSION" and flags ~= "WeeklyBossMap" and not flags:find("MythicMap", 1, true)
        and not session.colonywar.GetIsColonyWarMap() and not session.IsAutoChallengeMap()
        and not session.IsSoloChallengeMap() and not session.IsWarpDisabledRaidMap()
end

-- The client's third argument resolves special main quest starts even without POSSI_WARP.
local function destination(pc, quest)
    if not quest or quest.ClassName == "None" then return end
    local state = SCR_QUEST_CHECK_Q(pc, quest.ClassName)
    if state ~= "POSSIBLE" and state ~= "PROGRESS" and state ~= "SUCCESS" then return end
    local stage = GET_QUEST_NPC_STATE(quest, state, pc)
    if not stage then return end
    local target = quest[stage .. "Map"]
    local dialog = quest[stage .. "NPC"]
    if not target or not dialog or target == "None" or dialog == "None" then return end
    local prop = geMapTable.GetMapProp(target)
    local npc = prop and prop:GetNPCPropByDialog(dialog)
    local spawns = npc and npc.GenList
    if not spawns or spawns:Count() == 0 then return end
    local key = prop:GetClassName()
    return {key = key, map_name = translated(prop:GetName()), name = translated(quest.Name),
        npc = dialog, state = state, id = quest.ClassID, class = quest.ClassName,
        icon = GET_QUESTINFOSET_ICON_BY_STATE_MODE(state, quest), fid = GET_QUESTINFO_PC_FID()}
end

local function quest_list()
    local rows = {}
    local pc = SCR_QUESTINFO_GET_PC()
    if not can_list_quests(pc) then return rows end
    local classes, count = GetClassList("QuestProgressCheck")
    if not classes then return rows end
    for index = 0, count - 1 do
        local q = GetClassByIndexFromList(classes, index)
        local row = destination(pc, q)
        if row then rows[#rows + 1] = row end
    end
    table.sort(rows, function(a, b)
        if a.map_name ~= b.map_name then return a.map_name < b.map_name end
        if a.key ~= b.key then return a.key < b.key end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return rows
end

local function hide()
    open, shown = false, {}
    local panel = ui.GetFrame(popup_name)
    if panel then panel:ShowWindow(0) end
    local icon = bar:GetChild("quests")
    if icon then AUTO_CAST(icon); icon:SetAngleLoop(0) end
end

local function use_item(key)
    if not wanted[key] then return end
    local entry = refresh_bag()[key]
    local inv = entry and entry.id and session.GetInvItemByGuid(entry.id)
    local raw = inv and inv:GetObject()
    local obj = raw and GetIES(raw)
    if not obj or obj.ClassName ~= key or inv.count <= 0 or not usable(inv, obj) then
        tell(tr("使用できるアイテムがありません。", "No usable item available."))
        return
    end
    if item.GetCoolDown(inv.type) > 0 then return end
    last_action = now()
    dirty_bag = true
    hide()
    INV_ICON_USE(inv)
end

local function warp(frame, ctrl, id)
    local previous = shown[id]
    if not open or not previous then return end
    local pc = SCR_QUESTINFO_GET_PC()
    local current = can_list_quests(pc) and destination(pc, GetClassByType("QuestProgressCheck", id))
    if not current or current.class ~= previous.class or current.state ~= previous.state
        or current.key ~= previous.key or current.npc ~= previous.npc or current.fid ~= previous.fid then
        dirty_quests = true
        tell(tr("移動先が変わりました。一覧を確認してください。", "Destinations changed. Check the list again."))
        return
    end
    last_action = now()
    hide()
    -- Retain all native confirmations and checks, including the high-level destination prompt.
    QUESTION_QUEST_WARP(frame, ctrl, "", id)
end

local function bounds()
    if FRAME_HUD_SCREEN_BOUNDS then
        local _, w, h = FRAME_HUD_SCREEN_BOUNDS()
        return w, h
    end
    return ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
end

local function position_bar()
    local w, h = bounds()
    if w <= 0 or h <= 0 then return end
    bar:SetPos(clamp(prefs.PosX, w - bar:GetWidth()), clamp(prefs.PosY, h - bar:GetHeight()))
end

local function place(c, x, y, w, h)
    c:SetGravity(ui.LEFT, ui.TOP)
    c:Resize(w, h)
    c:SetMargin(x, y, 0, 0)
    c:SetOffset(x, y)
end

local function control(parent, kind, name, x, y, w, h)
    local c = parent:CreateOrGetControl(kind, name, x, y, w, h)
    AUTO_CAST(c)
    place(c, x, y, w, h)
    c:ShowWindow(1)
    return c
end

local function pic(parent, name, x, y, w, h, sprite, tone, action, key, number)
    local c = control(parent, "picture", name, x, y, w, h)
    c:SetImage(sprite)
    c:SetEnableStretch(1)
    c:SetColorTone(tone or "FFFFFFFF")
    place(c, x, y, w, h)
    c:EnableHitTest(action and 1 or 0)
    if action then
        c:SetEventScript(ui.LBUTTONUP, action)
        if key then c:SetEventScriptArgString(ui.LBUTTONUP, key) end
        if number then c:SetEventScriptArgNumber(ui.LBUTTONUP, number) end
    end
    return c
end

local function text(parent, name, x, y, w, value, color, size)
    local c = control(parent, "richtext", name, x, y, w, 20)
    c:EnableHitTest(0)
    c:SetText("{ol}{s" .. (size or 13) .. "}{#" .. (color or "FFFFFF") .. "}" .. value)
    c:AdjustFontSizeByWidth(w)
    return c
end

local function item_icon(parent, key, x, y, size, count)
    local entry = inventory[key]
    local cls = entry or GetClass("Item", key)
    if not cls then return end
    local name = "item_" .. key
    local icon = pic(parent, name, x, y, size, size, entry and entry.icon or cls.Icon,
        entry and entry.id and "FFFFFFFF" or "AA804040", "POPUPQUESTWARP_RD_USE", key)
    icon:SetTextTooltip(entry and entry.name or translated(cls.Name))
    if count then
        local n = text(parent, name .. "_count", x, y + size - 17, size, tostring(entry and entry.count or 0))
        n:SetTextAlign("right", "top")
    end
    if entry then
        local label = text(parent, name .. "_cd", x, y + 2, size, "", "FFE38A", 12)
        label:SetTextAlign("center", "top")
        timers[#timers + 1] = {parent = parent:GetName(), name = name, type = entry.type,
            size = size, enabled = entry.id ~= nil}
    end
    return icon
end

local function cooldowns()
    local panel = open and ui.GetFrame(popup_name)
    for _, row in ipairs(timers) do
        local parent
        if row.parent == bar:GetName() then parent = bar
        elseif panel then parent = panel:GetChild(row.parent) end
        local label = parent and parent:GetChild(row.name .. "_cd")
        if label then
            AUTO_CAST(label)
            local secs = math.ceil(item.GetCoolDown(row.type) / 1000)
            local value = secs >= 60 and string.format("%d:%02d", math.floor(secs / 60), secs % 60) or tostring(secs)
            label:SetText("{ol}{s12}{#FFE38A}" .. value)
            label:AdjustFontSizeByWidth(row.size)
            label:ShowWindow(secs > 0 and 1 or 0)
            local icon = parent:GetChild(row.name)
            icon:SetColorTone(secs > 0 and "FF545454" or row.enabled and "FFFFFFFF" or "AA804040")
        end
    end
    next_cd = now() + 0.25
end

local function draw_bar()
    for i = 0, bar:GetChildCount() - 1 do
        local c = bar:GetChildByIndex(i)
        if c:GetName():find("^item_") then c:ShowWindow(0) end
    end
    local h = prefs.Horizontal
    text(bar, "handle", h and 1 or 6, h and 4 or 0, h and 11 or 18, h and "||" or "=", "BACBD4", 11)
    local button = pic(bar, "quests", h and 13 or 1, h and 1 or 13, 26, 26, "questinfo_return", nil,
        "POPUPQUESTWARP_RD_OPEN")
    button:SetEventScript(ui.MOUSEMOVE, "POPUPQUESTWARP_RD_OPEN")
    button:SetEventScript(ui.RBUTTONDOWN, "POPUPQUESTWARP_RD_MENU")
    button:SetAngleLoop(open and -4 or 0)
    local offset = 42
    for _, spec in ipairs(stones) do
        if prefs[spec[2]] and inventory[spec[1]] then
            local icon = item_icon(bar, spec[1], h and offset or 1, h and 1 or offset, 26)
            icon:SetEventScript(ui.RBUTTONDOWN, "POPUPQUESTWARP_RD_MENU")
            offset = offset + 28
        end
    end
    bar:Resize(h and offset or 28, h and 28 or offset)
    bar:EnableMove(prefs.Movable and 1 or 0)
    position_bar()
    bar:ShowWindow(prefs.Visible and 1 or 0)
end

local function popup_position(panel)
    local w, h = bounds()
    local x, y = bar:GetX(), bar:GetY()
    if prefs.Horizontal then
        x = x - 32
        if y + bar:GetHeight() + panel:GetHeight() <= h then y = y + bar:GetHeight()
        else y = y - panel:GetHeight() end
    else
        y = y - 32
        if x + bar:GetWidth() + panel:GetWidth() <= w then x = x + bar:GetWidth()
        else x = x - panel:GetWidth() end
    end
    panel:SetPos(clamp(x, w - panel:GetWidth()), clamp(y, h - panel:GetHeight()))
end

local function group(panel, name, x, width, height, reset)
    local box = control(panel, "groupbox", name, x, 33, width, height)
    local pos = reset and 0 or box:GetScrollCurPos()
    box:SetSkinName("None")
    box:EnableScrollBar(1)
    box:SetScrollBarSkinName("tos_renewal_vscroll")
    box:EnableHitTest(1)
    box:RemoveAllChild()
    return box, pos
end

-- Match the HUD menu without tinting the labels, item icons or scrollbars.
local menu_tones = {
    header = "613D3024", divider = "76BFA47A", hover = "FF756542",
    section = "303D3024", clear = "00000000"
}

function POPUPQUESTWARP_RD_ROW_TONE(parent, ctrl, tone)
    ctrl:SetColorTone(tone)
end

local function menu_row(box, name, y, height, base, action, key, number)
    local row = pic(box, name, 3, y, box:GetWidth() - 24, height, "fullwhite", base, action, key, number)
    row:SetEventScript(ui.MOUSEON, "POPUPQUESTWARP_RD_ROW_TONE")
    row:SetEventScriptArgString(ui.MOUSEON, menu_tones.hover)
    row:SetEventScript(ui.MOUSEOFF, "POPUPQUESTWARP_RD_ROW_TONE")
    row:SetEventScriptArgString(ui.MOUSEOFF, base)
    return row
end

local function quest_row(box, q, y)
    local width = box:GetWidth() - 24
    local key = "quest_" .. q.id
    local button = menu_row(box, key, y, 25, menu_tones.clear, "POPUPQUESTWARP_RD_USE", "quest", q.id)
    button:SetUserValue("PC_FID", q.fid)
    button:SetUserValue("RETURN_QUEST_NAME", q.class)
    button:SetTextTooltip(q.map_name .. "  " .. q.name)
    if q.icon and q.icon ~= "" then pic(box, key .. "_icon", 6, y + 2, 20, 20, q.icon) end
    text(box, key .. "_title", 30, y + 4, width - 32, q.name)
    shown[q.id] = q
    return y + 27
end

local function heading(box, q, y)
    if city[q.key] then
        text(box, "label_" .. q.key, 6, y + 5, box:GetWidth() - 32, q.map_name, "FFDA89")
        return y + 27
    end
    local favorite = prefs.BookMarkList[q.key]
    local button = pic(box, "map_" .. q.key, 3, y + 4, 19, 19,
        favorite and "star_in_arrow" or "star_out_arrow", nil, "POPUPQUESTWARP_RD_STAR", q.key)
    button:SetTextTooltip(favorite and tr("お気に入りから外す", "Remove from favorites")
        or tr("お気に入りに追加", "Add to favorites"))
    text(box, "label_" .. q.key, 29, y + 5, box:GetWidth() - 51, q.map_name, "FFDA89")
    return y + 27
end

-- A collapsed town moves its quest destinations back to the regular list.
local function in_town_section(q)
    local town = city[q.key]
    return town and prefs["Display" .. town.key]
end

local function draw_popup(reset)
    local panel = ui.GetFrame(popup_name) or ui.CreateNewFrame("notice_on_pc", popup_name, 0, 0, 0, 0)
    AUTO_CAST(panel)
    panel:SetSkinName("None")
    panel:SetTitleBarSkin("None")
    panel:SetGravity(ui.LEFT, ui.TOP)
    panel:SetLayerLevel(100)
    panel:EnableMove(0)
    panel:EnableHitTest(1)
    panel:EnableHittestFrame(1)
    local sw, sh = bounds()
    local width = math.min(626, sw - 4)
    local split = math.floor(width * 0.47)
    local left_height, right_height, last, last_star = 0, 0
    for _, town in ipairs(towns) do
        left_height = left_height + 28 + (prefs["Display" .. town.key] and 38 or 0)
    end
    for _, q in ipairs(destinations) do
        if in_town_section(q) then
            left_height = left_height + 27
        else
            right_height = right_height + (last == q.key and 27 or 54)
            last = q.key
            if not city[q.key] and prefs.BookMarkList[q.key] then
                if not last_star then left_height = left_height + 28 end
                left_height = left_height + (last_star == q.key and 27 or 54)
                last_star = q.key
            end
        end
    end
    local height = math.min(596, sh - (prefs.Horizontal and bar:GetHeight() or 0) - 4,
        50 + math.max(118, left_height, right_height))
    panel:Resize(width, height)
    local bg = control(panel, "groupbox", "back", 0, 0, width, height)
    bg:EnableDrawFrame(1)
    bg:EnableScrollBar(0)
    bg:EnableHitTest(0)
    bg:SetSkinName("blackbox_op_50")
    pic(panel, "headerBg", 5, 5, width - 10, 24, "fullwhite", menu_tones.header)
    pic(panel, "headerLine", 14, 29, width - 28, 1, "fullwhite", menu_tones.divider)
    text(panel, "towns", 13, 7, split - 15, tr("街・お気に入り", "Towns and favorites"), "F2EFE6", 14)
    text(panel, "title", split + 9, 7, width - split - 16, tr("クエストワープ", "Quest warp"), "F2EFE6", 14)
    local left, left_pos = group(panel, "town_list", 6, split - 9, height - 39, reset)
    local right, right_pos = group(panel, "quest_list", split + 2, width - split - 7, height - 39, reset)
    local y = 0
    shown = {}
    for _, town in ipairs(towns) do
        local key = "Display" .. town.key
        local expanded = prefs[key]
        menu_row(left, key, y, 26, menu_tones.section, "POPUPQUESTWARP_RD_TOWN", key)
        pic(left, key .. "_icon", 7, y + 4, 18, 18, expanded and "friend_team" or "friend_team_off")
        local name = tr(town.ja, town.key)
        text(left, key .. "_name", 30, y + 4, left:GetWidth() - 64, name)
        text(left, key .. "_arrow", left:GetWidth() - 40, y + 4, 14, expanded and "-" or "+")
        y = y + 28
        if expanded then
            item_icon(left, town.scroll, 10, y, 34, true)
            if inventory[town.stone] then item_icon(left, town.stone, 53, y, 34) end
            y = y + 38
            for _, q in ipairs(destinations) do
                if q.key == town.map then y = quest_row(left, q, y) end
            end
        end
    end
    local ry = 0
    last, last_star = nil, nil
    for _, q in ipairs(destinations) do
        if not in_town_section(q) then
            if last ~= q.key then ry = heading(right, q, ry); last = q.key end
            ry = quest_row(right, q, ry)
            if not city[q.key] and prefs.BookMarkList[q.key] then
                if not last_star then
                    text(left, "favorites", 6, y + 5, left:GetWidth() - 26, tr("お気に入り", "Favorites"), "A2DBEA")
                    y = y + 28
                end
                if last_star ~= q.key then y = heading(left, q, y); last_star = q.key end
                y = quest_row(left, q, y)
            end
        end
    end
    if ry == 0 then
        text(right, "empty", 6, 6, right:GetWidth() - 26,
            #destinations > 0 and tr("左の街一覧をご覧ください", "See the town list on the left")
                or tr("移動できるクエストはありません", "No quest destinations here"), "C3CDD1")
    end
    left:SetScrollPos(left_pos)
    right:SetScrollPos(right_pos)
    popup_position(panel)
    panel:ShowWindow(1)
end

local function redraw(reset)
    timers = {}
    draw_bar()
    if open then draw_popup(reset) end
    cooldowns()
    dirty_ui = false
end

local function refresh(reset)
    if not ready() then return end
    if dirty_bag and now() >= next_scan then refresh_bag() end
    if open and dirty_quests then
        destinations = quest_list()
        dirty_quests, dirty_ui = false, true
    end
    if dirty_ui then redraw(reset)
    elseif now() >= next_cd then cooldowns() end
end

local function enter()
    hide()
    map, owner = session.GetMapName(), character()
    inventory, destinations, timers = {}, {}, {}
    dirty_bag, dirty_quests, dirty_ui = true, true, true
    leaving, last_action, next_scan, next_cd, start_until = false, nil, 0, 0, now() + 5
    redraw(true)
    refresh(true)
end

local function inside(frame)
    if not frame then return false end
    local x, y = mouse.GetX() / ui.GetRatioWidth(), mouse.GetY() / ui.GetRatioHeight()
    return x >= frame:GetX() and y >= frame:GetY()
        and x < frame:GetX() + frame:GetWidth() and y < frame:GetY() + frame:GetHeight()
end

local function tick()
    if leaving then return end
    if owner ~= character() or map ~= session.GetMapName() then enter(); return end
    if not ready() then return end
    if prefs.Visible and bar:IsVisible() == 0 then dirty_ui = true end
    if open then
        local panel = ui.GetFrame(popup_name)
        if not panel or panel:IsVisible() == 0 then hide()
        elseif inside(panel) or inside(bar) then last_hover = now()
        elseif now() - last_hover > 0.35 then hide() end
    end
    if mouse.IsLBtnPressed() ~= 1 then refresh(false) end
end

local function guarded(fn)
    local ok, err = pcall(fn)
    if not ok then
        open = false
        pcall(hide)
        local detail = tostring(err)
        if detail ~= last_error then
            last_error = detail
            print("[Popup Quest Warp RD] " .. detail)
            tell(tr("更新できませんでした。右クリックで再読み込みしてください。",
                "Update failed. Right-click to refresh."))
        end
    end
end

function POPUPQUESTWARP_RD_TICK()
    guarded(tick)
    return 1
end

function POPUPQUESTWARP_RD_USE(frame, ctrl, key, id)
    guarded(function()
        if not ready() or last_action and now() - last_action < 3 then return end
        if key == "quest" then warp(frame, ctrl, tonumber(id)) else use_item(key) end
    end)
end

function POPUPQUESTWARP_RD_OPEN()
    if not prefs.Visible or not ready() or mouse.IsLBtnPressed() == 1 then return end
    last_hover = now()
    if open then return end
    open, dirty_bag, dirty_quests, dirty_ui, next_scan = true, true, true, true, 0
    guarded(function() refresh(true) end)
end

function POPUPQUESTWARP_RD_TOWN(frame, ctrl, key)
    if not open or not ready() then return end
    for _, town in ipairs(towns) do
        if key == "Display" .. town.key then
            prefs[key] = not prefs[key]
            dirty_ui = true
            save()
            return
        end
    end
end

function POPUPQUESTWARP_RD_STAR(frame, ctrl, key)
    if not open or not ready() or city[key] then return end
    for _, q in pairs(shown) do
        if q.key == key then
            if prefs.BookMarkList[key] then prefs.BookMarkList[key] = nil
            else prefs.BookMarkList[key] = 1 end
            dirty_ui = true
            save()
            return
        end
    end
end

function POPUPQUESTWARP_RD_DRAG_END()
    if not prefs.Movable then position_bar(); return end
    local w, h = bounds()
    if w <= 0 or h <= 0 then return end
    local x, y = clamp(bar:GetX(), w - bar:GetWidth()), clamp(bar:GetY(), h - bar:GetHeight())
    if prefs.PosX ~= x or prefs.PosY ~= y then
        prefs.PosX, prefs.PosY = x, y
        position_bar()
        hide()
        save()
    end
end

local last_menu
function POPUPQUESTWARP_RD_MENU()
    local time = now()
    if last_menu and time - last_menu < 0.12 then return end
    last_menu = time
    hide()
    local menu = ui.CreateContextMenu("POPUPQUESTWARP_RD_CONTEXT", "Popup Quest Warp RD", 0, 0, 228, 0)
    local function add(action, label, checked)
        local mark = ""
        if checked ~= nil then mark = checked and "[ON]  " or "[OFF] " end
        ui.AddContextMenuItem(menu, mark .. label, "POPUPQUESTWARP_RD_OPTION('" .. action .. "')")
    end
    add("update", tr("今すぐ更新する", "Refresh now"))
    for _, spec in ipairs(stones) do add(spec[2], tr(spec[3], spec[4]), prefs[spec[2]]) end
    add("Horizontal", tr("横表示", "Horizontal"), prefs.Horizontal)
    add("Movable", tr("位置を固定する", "Lock position"), not prefs.Movable)
    add("resetpos", tr("位置をリセット", "Reset position"))
    ui.AddContextMenuItem(menu, tr("閉じる", "Close"), "None")
    ui.OpenContextMenu(menu)
end

function POPUPQUESTWARP_RD_OPTION(key)
    if key == "resetpos" or key == "rspos" then
        local d = defaults()
        prefs.PosX, prefs.PosY = d.PosX, d.PosY
    elseif key == "reset" then
        prefs = defaults()
    elseif key == "jp" or key == "ja" or key == "en" then
        prefs.Lang = key == "en" and "en" or "jp"
    elseif type(prefs[key]) == "boolean" then
        prefs[key] = not prefs[key]
    elseif key ~= "update" and key ~= "refresh" and key ~= "updatepos" then
        tell("/ppqw [update | resetpos | reset | jp | en]")
        return
    end
    if key ~= "update" and key ~= "refresh" and key ~= "updatepos" then save() end
    hide()
    dirty_bag, dirty_quests, dirty_ui, next_scan = true, true, true, 0
    guarded(function()
        if ready() then refresh(true) else redraw(true) end
    end)
end

function POPUPQUESTWARP_RD_EVENT(frame, msg)
    if msg == "MOVE_ZONE" then
        leaving = true
        hide()
    elseif msg == "GAME_START" or msg == "ZONE_ENTER_COMPLETE" or msg == "GAME_START_3SEC" then
        if leaving or owner ~= character() or map ~= session.GetMapName() then
            guarded(enter)
        else
            dirty_bag, dirty_quests, dirty_ui, next_scan = true, true, true, 0
        end
    elseif msg == "CHANGE_RESOLUTION" then
        dirty_ui = true
    elseif msg:find("^INV_ITEM_") then
        dirty_bag = true
        if msg == "INV_ITEM_LIST_GET" then next_scan = 0 end
    else
        dirty_quests = true
    end
end

function POPUPQUESTWARP_RD_ON_INIT(addon, frame)
    bar = frame
    if not prefs then
        load_settings()
        local ok, lib = pcall(require, "acutil")
        if ok and type(lib) == "table" and lib.slashCommand then
            lib.slashCommand("/ppqw", function(args) POPUPQUESTWARP_RD_OPTION(args[1] or "Visible") end)
            lib.slashCommand("/puqwsub", function(args)
                if args[1] == "reset" then
                    prefs.BookMarkList = {}
                    for _, town in ipairs(towns) do prefs["Display" .. town.key] = true end
                    save()
                end
                POPUPQUESTWARP_RD_OPTION("update")
                POPUPQUESTWARP_RD_OPEN()
            end)
        else
            prefs.Visible = true
        end
    end
    for _, msg in ipairs({"GAME_START", "ZONE_ENTER_COMPLETE", "GAME_START_3SEC", "MOVE_ZONE",
        "CHANGE_RESOLUTION", "QUEST_UPDATE", "SESSIONOBJ_QUEST_ADD", "LAYER_CHANGE",
        "INV_ITEM_LIST_GET", "INV_ITEM_ADD", "INV_ITEM_REMOVE", "INV_ITEM_CHANGE_COUNT"}) do
        addon:RegisterMsg(msg, "POPUPQUESTWARP_RD_EVENT")
    end
    bar:SetEventScript(ui.RBUTTONDOWN, "POPUPQUESTWARP_RD_MENU")
    bar:SetEventScript(ui.LBUTTONUP, "POPUPQUESTWARP_RD_DRAG_END")
    local timer = GET_CHILD(bar, "refresh", "ui::CAddOnTimer")
    timer:EnableHideUpdate(1)
    timer:SetUpdateScript("POPUPQUESTWARP_RD_TICK")
    timer:Start(0.1)
    guarded(enter)
end
