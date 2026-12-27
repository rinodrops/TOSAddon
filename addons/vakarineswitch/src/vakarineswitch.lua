-- VakarineSwitch by rinodrops. Equipment changes are acknowledged by item identity.
local folder = "../addons/vakarineswitch/"
local version = "v1.0.23"
local notice_name, settings_name = "vakarineswitch_notice", "vakarineswitch_options"
local animus = "NECK04_103"
local slots = {"RH", "LH", "RH_SUB", "LH_SUB", "SHIRT", "PANTS", "GLOVES", "BOOTS",
    "SHOULDER", "BELT", "RING1", "RING2", "NECK"}
local weapon_sets = {RH = 1, LH = 1, RH_SUB = 2, LH_SUB = 2}
local other_wrist = {RING1 = "RING2", RING2 = "RING1"}
local unequip_order = {"NECK", "RING2", "RING1", "BELT", "SHOULDER", "BOOTS", "GLOVES", "PANTS",
    "SHIRT", "RH_SUB", "LH_SUB", "LH", "RH"}
local equip_order = {"SHIRT", "PANTS", "GLOVES", "BOOTS", "SHOULDER", "BELT", "RING1", "RING2",
    "RH", "LH", "RH_SUB", "LH_SUB", "NECK"}
local names = {
    RH = {"主武器1", "Main 1"}, LH = {"補助武器1", "Off-hand 1"},
    RH_SUB = {"主武器2", "Main 2"}, LH_SUB = {"補助武器2", "Off-hand 2"},
    SHIRT = {"上半身", "Top"}, PANTS = {"下半身", "Bottom"}, GLOVES = {"手袋", "Gloves"},
    BOOTS = {"靴", "Boots"}, SHOULDER = {"肩防具", "Shoulder"}, BELT = {"ベルト", "Belt"},
    RING1 = {"腕輪1", "Bracelet 1"}, RING2 = {"腕輪2", "Bracelet 2"}, NECK = {"ネックレス", "Necklace"}
}
local potions = {
    [4011] = "Drug_HealHP_Dot", [4139] = "Drug_Heal100HP_Dot",
    [4147] = "Drug_HealHP", [4148] = "Drug_DotHealHP", [4635] = "Drug_HealHP_MHP",
    [4724] = "Drug_Heal100HP_Dot2", [7544] = "Steam_Drug_Heal100HP_Dot"
}
local jp, bar, cid, prefs, zone, travel, auto, job, recovery
local layout = {x = 16, y = 320, lock = false, ui_scale = 115}
-- The settings window keeps its own width. The bar uses logical pixels.
local strip = {}
local scales = {100, 115, 130}
local placed_x, placed_y
local function px(n) return math.floor((n * layout.ui_scale + 50) / 100) end
-- The compact HUD uses the standard (115%) design as its reference.
local function hud(n) return math.floor(n * layout.ui_scale / 115 + 0.5) end
local notice, next_hp, next_scan, next_check, next_watch = nil, 0, 0, 0, 0
local set_count, revenge, last_label = 0, 0
local start_signal, tick_stage
local last_settings_press, menu
local pending_gear, release_gear
local leaving, broken, last_conflict, observe_until = false, false, nil, nil
local function t(ja, en) return jp and ja or en end
local function now() return imcTime.GetAppTime() end

-- Capture the stack before Lua unwinds it. Some clients omit the debug library.
local function trace(err)
    local detail = tostring(err)
    if type(debug) == "table" and type(debug.traceback) == "function" then
        local ok, stack = pcall(debug.traceback, detail, 2)
        if ok then return stack end
    end
    return detail
end

local function protected_call(fn)
    if type(xpcall) == "function" then return xpcall(fn, trace) end
    return pcall(fn)
end

local function current_action(plan)
    plan = plan or job
    if not plan then return end
    if plan.retry then return plan.retry.pending end
    return plan.steps[plan.index]
end

local recent_errors = {}
local function log_error(source, err)
    -- Diagnostics are best effort and must never interrupt recovery.
    local ok, fresh = pcall(function()
        local time = now()
        local detail = tostring(err):sub(1, 4096):gsub("%d%d%d%d%d%d%d%d%d%d+", "[id]")
        local known, map = pcall(session.GetMapName)
        if not known or not map or map == "" then map = zone and zone.map or "unknown" end
        local previous = recent_errors[source]
        if previous and previous.map == map and previous.detail == detail
            and time >= previous.at and time - previous.at < 30 then
            return false
        end
        recent_errors[source] = {at = time, detail = detail, map = map}
        -- Keep on-screen warnings and their duplicate suppression independent of logging.
        if layout.log_opt_in ~= true then return true end
        local action = current_action()
        local operation = action and (" step=" .. job.index .. " slot=" .. action.slot) or ""
        local stamp = os and os.date and os.date("%Y-%m-%d %H:%M:%S") or string.format("app %.2f", time)
        local line = string.format("[%s] VakarineSwitch %s map=%s event=%s%s\n%s\n",
            stamp, version, map, source, operation, detail)
        local f = io.open(folder .. "errors.log", "a")
        if f then
            local written = f:write(line)
            local closed = f:close()
            if written and closed then return true end
        end
        print(line)
        return true
    end)
    return not ok or fresh
end

-- Keep the two diagnostic files separate from errors.log and the recovery record.
local log_path = folder .. "diagnostic.log"
local previous_log = folder .. "diagnostic.previous.log"
local log_limit, sequence = 1000000, 0

local function append_diagnostic(row)
    local f = assert(io.open(log_path, "ab"))
    local size = f:seek("end")
    if not size then f:close(); error("Cannot measure diagnostic log") end
    if size + #row > log_limit then
        assert(f:close())
        -- Windows cannot rename a file over an existing destination.
        os.remove(previous_log)
        assert(os.rename(log_path, previous_log))
        f = assert(io.open(log_path, "ab"))
    end
    local written = f:write(row)
    local closed = f:close()
    assert(written and closed, "Cannot append diagnostic log")
end

-- Keep all diagnostic work best effort, including the clock and file operations.
local function diagnostic(plan, event, detail, missing)
    if not plan or layout.log_opt_in ~= true then return end
    local ok = pcall(function()
        local time = now()
        if not plan.trace then
            sequence = sequence + 1
            plan.trace = {start = time, id = os.time() .. "-" .. sequence,
                character = cid:sub(-4), map = zone and zone.map or "unknown"}
        end
        local trace = plan.trace
        local elapsed = math.max(0, math.floor((time - trace.start) * 1000 + 0.5))
        local stamp = os.date and os.date("%Y-%m-%d %H:%M:%S") or os.time()
        local row = string.format("[%s] %s id=%s char=%s map=%s ms=%d mode=%s event=%s",
            stamp, version, trace.id, trace.character, trace.map:gsub("[^%w_%-]", "_"):sub(1, 80),
            elapsed, plan.mode or "check", event)
        local action = plan.steps and current_action(plan)
        if action and (event == "start" or event == "stop" or event == "combat_wait"
            or event == "combat_resume" or event == "recovery_start") then
            row = row .. " slot=" .. action.slot .. " action=" .. (action.target == "" and "unequip" or "equip")
            if plan.retry then row = row .. " round=" .. plan.retry.round end
        end
        if plan.combat_start and (event == "combat_resume" or event == "stop"
            or event == "queue_ready" or event == "cancel") then
            row = row .. " wait_ms=" .. math.floor((time - plan.combat_start) * 1000 + 0.5)
        end
        if detail then row = row .. " " .. detail end
        if event == "stop" and plan.watch then
            row = row .. " notice_event=" .. (plan.watch.event or "none")
                .. " notice_frame=" .. (plan.watch.frame or "none")
        end
        if missing then
            row = row .. " missing=" .. (#missing == 0 and "none" or table.concat(missing, ","))
        end
        append_diagnostic(row .. "\n")
    end)
    if not ok then log_error("diagnostic/write", "Cannot write or rotate the diagnostic log") end
end

local function bound(x, limit) return math.max(0, math.min(x, limit)) end
local function child(frame, key, class) return GET_CHILD(frame, key, "ui::" .. class) end
local function prop(obj, key, fallback)
    if not obj then return fallback end
    return TryGetProp(obj, key, fallback)
end

local function identity()
    local me = session.GetMySession()
    local id = me and tostring(me:GetCID())
    if id and id:match("^%d+$") and id ~= "0" then return id end
end

local function valid_id(id)
    return type(id) == "string" and id ~= "0" and id ~= "None" and id:match("^[%w_%-]+$") and #id <= 80
end

local function path(kind)
    if kind == "layout" then return folder .. "layout.json" end
    return folder .. kind .. "_" .. cid .. ".json"
end
local function read_file(kind)
    local f, _, code = io.open(path(kind), "r")
    if not f then return nil, code ~= 2 end
    local data = f:read(32769)
    f:close()
    if not data or #data > 32768 or not data:match("^%s*{.*}%s*$") then return nil, true end
    local ok, value = pcall(require("json_imc").decode, data)
    if not ok then log_error("read/" .. kind, value) end
    if not ok or type(value) ~= "table" then return nil, true end
    if kind ~= "layout" and value.cid ~= cid then return nil, true end
    return value, false
end

local function write_file(kind, value)
    if kind ~= "layout" then value.cid = cid end
    local data = require("json_imc").encode(value)
    local f = io.open(path(kind), "w")
    if not f then return false end
    local written = f:write(data)
    local closed = f:close()
    if not written or not closed then return false end
    local check = io.open(path(kind), "r")
    if not check then return false end
    local saved = check:read("*a")
    check:close()
    return saved == data
end

local function save(kind, value)
    local ok, result = pcall(write_file, kind, value)
    if not ok or not result then
        log_error("save/" .. kind, ok and "Write or verification failed" or result)
        ui.SysMsg(t("保存できません。addons/vakarineswitch/ を確認してください。",
            "Cannot save. Check addons/vakarineswitch/."))
        return false
    end
    return true
end

local function load_layout(legacy)
    local saved, bad = read_file("layout")
    local source = saved or legacy
    if bad or not source then return end
    local point = type(source.x) == "number" and type(source.y) == "number"
        and math.abs(source.x) < math.huge and math.abs(source.y) < math.huge
    if not saved and not point and source.lock ~= true then
        layout.ui_scale = 100
        return
    end
    layout = {x = point and math.floor(source.x) or 16, y = point and math.floor(source.y) or 320,
        ui_scale = (source.ui_scale == 115 or source.ui_scale == 130) and source.ui_scale or 100,
        lock = source.lock == true}
    if point and type(source.right) == "boolean" then layout.right = source.right end
    -- The old diagnostics flag did not cover error logs. Require a new opt-in.
    if saved and saved.log_opt_in == true then layout.log_opt_in = true end
    if saved and saved.confirm_always == true then layout.confirm_always = true end
    if saved and saved.confirm_combat == false then layout.confirm_combat = false end
    -- Only import an old character position until the shared file exists.
    if not saved then save("layout", layout) end
end

-- Dynamic frames can be destroyed while the Lua state survives the barracks.
-- Look up the current frame on each use. Never create a frame just to hide it.
local function hide_surface(name)
    local ok, err = protected_call(function()
        local frame = ui.GetFrame(name)
        if frame then frame:ShowWindow(0) end
    end)
    if not ok then log_error("ui/hide/" .. name, err) end
end

local function load_character(id)
    release_gear("character_change")
    diagnostic(job, "stop", "reason=character_change missing=unknown")
    cid, auto, job, travel, zone, notice, recovery = id
    last_settings_press, menu = nil, nil
    leaving, broken, last_conflict, observe_until = false, false, nil, nil
    -- Missing or unreadable settings must not inherit the previous session's consent.
    layout.log_opt_in = nil
    local settings, bad = read_file("settings")
    load_layout(settings)
    prefs = {skip = {}}
    if settings then
        for _, key in ipairs({"gearAuto", "neckAuto", "pot", "sound"}) do
            prefs[key] = settings[key] == true
        end
        if valid_id(settings.normal) then prefs.normal = settings.normal end
        if type(settings.skip) == "table" then
            for _, slot in ipairs(slots) do prefs.skip[slot] = settings.skip[slot] == true end
        end
    elseif bad then
        ui.SysMsg(t("設定を読み込めません。自動操作は OFF です。", "Settings unreadable. Switches are off."))
    end
    local record, invalid = read_file("recovery")
    broken = invalid
    if record and record.active == true then
        if type(record.original) ~= "table" or not next(record.original) then broken = true
        else
            for slot, guid in pairs(record.original) do
                if not names[slot] or not valid_id(guid) then broken = true end
            end
            if record.original.RING1 and record.original.RING1 == record.original.RING2 then broken = true end
            if record.temporary and not valid_id(record.temporary) then broken = true end
            if not broken then recovery = record end
        end
    elseif record and record.active ~= false then broken = true end
    set_count, revenge, next_scan, next_hp, next_check, last_label = 0, 0, 0, 0, 0, nil
    hide_surface(settings_name)
    hide_surface(notice_name)
end

-- The two affected features have separate conflict checks. Never edit other addons.
local function conflict(potion)
    local all = _G.ADDONS or {}
    local nexus = (all.yomae or {})._NEXUS_ADDONS
    local ve = nexus and nexus.settings and nexus.settings.vakarine_equip
    if ve and tonumber(ve.use) == 1 then return "New Nexus / Vakarine Equip" end
    if (all.Rakka or {}).VAKARINE_HELPER then return "Vakarine Helper" end
    local keeper = (all.Yomae or {}).auto_keeper
    local s = keeper and keeper.settings
    local c = s and s.vk and s.vk.chars and s.vk.chars[cid]
    if s and ((potion and s.potion == 1) or (not potion and c and c.auto == 1)) then return "Auto Keeper" end
end

local function check_conflicts()
    local equipment, potion = conflict(false), conflict(true)
    local reason = equipment or potion
    if reason and reason ~= last_conflict then
        ui.SysMsg("[VS] " .. reason .. t(" が有効です。重複する操作を停止します。", " is active. Conflicting actions paused."))
    end
    last_conflict = reason
    return equipment, potion
end

local function item_id(e)
    if not e then return "" end
    local guid = e:GetIESID()
    if guid == nil then return nil end
    local id = tostring(guid)
    if id == "0" or id == "None" then return "" end
    if valid_id(id) then return id end
end

local function worn(slot)
    local spot = item.GetEquipSpotNum(slot)
    if not spot or spot < 0 then return nil end
    local e = session.GetEquipItemBySpot(spot)
    return item_id(e), e
end

local function object(e)
    if not e then return end
    local obj = e:GetObject()
    if obj then return GetIES(obj) end
end

local function is_animus(e) return prop(object(e), "ClassName", "") == animus end

local function can_equip(e)
    local obj = object(e)
    if not obj or not e.invIndex or CHECK_EQUIPABLE(e.type) ~= "OK" then return false end
    local action = prop(obj, "EquipActionType", "")
    -- Do not start a transaction that could open a binding confirmation.
    return not ((action == "EquipCharacterBelonging" and prop(obj, "CharacterBelonging", 0) == 0)
        or (action == "EquipTeamBelonging" and prop(obj, "TeamBelonging", 0) == 0)
        or (prop(obj, "IsPrivate", "") == "YES" and prop(obj, "Equiped", 0) == 0))
end

local function necklace(e, want_animus)
    local obj = object(e)
    local matches = obj and (prop(obj, "ClassName", "") == animus) == want_animus
    return matches and prop(obj, "DefaultEqpSlot", "") == "NECK" and can_equip(e), matches
end

local function necklaces(want_animus)
    local result, found = {}, false
    local bag = session.GetInvItemList()
    local list = bag and bag:GetGuidList()
    if not list then return end
    for i = 0, list:Count() - 1 do
        local id = tostring(list:Get(i))
        if valid_id(id) then
            local e = session.GetInvItemByGuid(id)
            local usable, matches = necklace(e, want_animus)
            if matches then found = true end
            if usable then
                local level = not want_animus and tonumber(prop(object(e), "UseLv", -1)) or -1
                result[#result + 1] = {id = id, level = level >= 0 and level or nil}
            end
        end
    end
    return result, found
end

-- Only rank regular necklaces. Never break a level tie with a GUID or item grade.
-- A registered item is authoritative even if it is currently unavailable.
local function regular_choice(preview)
    local choice = {items = {}}
    local pinned = prefs.normal
    if pinned then
        local id, current = worn("NECK")
        if preview and id == pinned and object(current) and not is_animus(current) then
            choice.id, choice.equipped = pinned, true
        elseif necklace(session.GetInvItemByGuid(pinned), false) then
            choice.id = pinned
        end
        choice.mode = choice.id and "manual" or "missing"
        if not preview then return choice end
    end
    local items = necklaces(false)
    if not items then return {mode = "loading", items = {}} end
    choice.items = items
    table.sort(items, function(a, b)
        if a.level == b.level then return a.id < b.id end
        return (a.level or -1) > (b.level or -1)
    end)
    if pinned then return choice end
    if #items == 0 then choice.mode = "none"
    elseif #items > 1 and not items[#items].level then choice.mode = "unknown"
    elseif #items > 1 and items[1].level == items[2].level then choice.mode = "tie"
    else choice.mode, choice.id = "auto", items[1].id end
    return choice
end

local function select_neck(want_animus)
    if not want_animus then
        local choice = regular_choice(false)
        if choice.id then return choice.id end
        if choice.mode == "missing" then
            return nil, t("登録したネックレスが使えません", "Registered necklace unavailable")
        elseif choice.mode == "none" then
            return nil, t("交換用のネックレスがありません", "No alternate necklace")
        elseif choice.mode ~= "loading" then
            return nil, t("右クリックで通常のネックレスを登録", "Right-click to register a necklace")
        end
        return nil, t("所持品を読み込み中です", "Loading inventory")
    end
    local ids, found = necklaces(true)
    if not ids then return nil, t("所持品を読み込み中です", "Loading inventory") end
    if #ids == 1 then return ids[1].id end
    if #ids == 0 then
        if found then return nil, t("アニマスを装着できません", "Cannot equip Animus") end
        return nil, t("アニマスが見つかりません", "Animus not found")
    end
    return nil, t("使うアニマスを先に装着してください", "Equip the desired Animus first")
end

local function has_items(ids)
    if not ids then return false end
    for i = 0, ids:Count() - 1 do
        local id = ids:Get(i)
        if id and valid_id(tostring(id)) then return true end
    end
    return false
end

local function scan_options()
    local pc = GetMyPCObject()
    local count = 0
    local limit = shared_item_goddess_icor and shared_item_goddess_icor.get_max_option_count()
        or MAX_OPTION_EXTRACT_COUNT or 10
    local list = session.GetEquipItemList()
    if not list or not pc then return end
    local ids = list:GetGuidList()
    if not has_items(ids) then
        set_count, revenge = 0, 0
        return
    end
    for i = 0, ids:Count() - 1 do
        local id = ids:Get(i)
        if id and valid_id(tostring(id)) then
            local obj = object(list:GetItemByGuid(id))
            for j = 1, limit do
                local key = prop(obj, "RandomOption_" .. j, "None")
                if key ~= "None" and key ~= "" and (key:find("vakarine_bless", 1, true)
                    or tostring(ScpArgMsg(key)):find("vakarine_bless", 1, true)) then
                    count = count + 1
                    break
                end
            end
        end
    end
    set_count = count
    revenge = tonumber((GET_SPECIAL_OPTION_VALUE(pc, "revenge"))) or 0
    return true
end

local function display_hp(stat)
    local hp, max = stat and stat.HP, stat and stat.maxHP
    local text, active, fraction = "--%", false, 0
    if hp and max and hp >= 0 and max > 0 then
        local pct = hp * 100 / max
        fraction = math.min(1, hp / max)
        text = (pct > 0 and pct < 1 and "<1" or pct > 45 and pct < 46 and ">45" or math.floor(pct)) .. "%"
        -- Some clients omit hidden buffs. The four-piece bonus raises the threshold by 10 points.
        local effect = info.GetBuff(session.GetMyHandle(), 552)
        local direct = effect and prop(GetClassByType("Buff", 552), "ClassName", "") == "RevengeState_buff"
        -- Use the unrounded ratio. The four-piece condition excludes exactly 45%.
        local low_hp = hp * 100 <= max * 35 or (set_count >= 4 and hp * 100 < max * 45)
        active = hp > 0 and (direct or revenge > 0 and low_hp)
    end
    local label = "{ol}{s" .. hud(15) .. "}" .. (active and "{#ff9926}" or "{#ffffff}") .. text
    local amount = fraction > 0 and math.max(1, math.floor(strip.track * fraction + 0.5)) or 0
    local key = label .. "/" .. amount
    if key ~= last_label then
        local value = child(bar, "hp", "CRichText")
        value:SetText(label)
        value:AdjustFontSizeByWidth(value:GetWidth())
        local fill = child(bar, "hpFill", "CPicture")
        fill:Resize(math.max(1, amount), hud(3))
        fill:ShowWindow(amount > 0 and 1 or 0)
        last_label = key
    end
end

local function update_hp()
    local handle = session.GetMyHandle()
    display_hp(handle and handle ~= 0 and info.GetStat(handle) or nil)
end

local function refresh_hp()
    local ok, err = protected_call(update_hp)
    if not ok then
        log_error("tick/hp", err)
        pcall(display_hp, nil)
    end
end

function VAKARINESWITCH_BUFF(frame, msg, arg, id)
    id = tonumber(id)
    if not potions[id] or not prefs or not prefs.pot or leaving or cid ~= identity() or conflict(true) then return end
    local cls = GetClassByType("Buff", id)
    if cls and cls.ClassName == potions[id] and cls.UserRemove == "YES"
        and info.GetBuff(session.GetMyHandle(), id) then
        packet.ReqRemoveBuff(id)
    end
end

local function surface(name, interactive)
    local f = ui.GetFrame(name) or ui.CreateNewFrame("notice_on_pc", name, 0, 0, 0, 0)
    AUTO_CAST(f)
    f:SetSkinName("None")
    f:SetTitleBarSkin("None")
    -- Keep settings and click-through notices between the HUD and character window.
    f:SetLayerLevel(93)
    f:SetGravity(ui.LEFT, ui.TOP)
    f:EnableMove(0)
    f:EnableHittestFrame(interactive and 1 or 0)
    f:EnableHitTest(interactive and 1 or 0)
    return f
end

local function control(f, kind, name, x, y, w, h)
    local c = f:CreateOrGetControl(kind, name, x, y, w, h)
    AUTO_CAST(c)
    return c
end

local function image(pic, key, color, hit)
    pic:SetEnableStretch(1)
    pic:SetImage(key)
    pic:SetColorTone(color)
    pic:EnableHitTest(hit and 1 or 0)
end

-- Picture controls can be realigned to the frame origin when their texture is loaded.
local function place(c, x, y, w, h)
    c:SetGravity(ui.LEFT, ui.TOP)
    c:Resize(w, h)
    c:SetMargin(x, y, 0, 0)
    c:SetOffset(x, y)
end

-- Round adjacent edges together so icons and switches never share a pixel.
local function fit(c, x, y, w, h)
    place(c, px(x), px(y), px(x + w) - px(x), px(y + h) - px(y))
end

local function fill(f, name, x, y, w, h, color)
    local pic = control(f, "picture", name, x, y, w, h)
    image(pic, "fullwhite", color, false)
    place(pic, x, y, w, h)
    return pic
end

local function paint_bar()
    local gear_conflict, pot_conflict = check_conflicts()
    for _, key in ipairs({"gearAuto", "neckAuto"}) do
        local on = prefs[key]
        local x = strip[key]
        local text = key == "gearAuto" and t("全装備の自動着脱（入場後）", "Auto re-equip after entry")
            or t("アニマス自動（入場後・退場後）", "Auto Animus after entry and exit")
        text = text .. (on and "  ON" or "  OFF")
        if gear_conflict then
            text = text .. "{nl}" .. gear_conflict .. t(" を OFF にすると使用できます。", " must be disabled first.")
        end
        local target = child(bar, key, "CButton")
        target:SetTextTooltip(text)
        local width = (key == "gearAuto" and hud(83) or strip.width - strip.top) - x
        place(target, x, strip.bottom, width, strip.side)
        for _, scale in ipairs(scales) do
            local c = child(bar, key .. scale, "CCheckBox")
            if scale == layout.ui_scale then
                -- Center the native sprite inside the larger click target.
                local w, h = scale == 130 and 50 or px(38), px(22)
                place(c, x + math.floor((width - w) / 2), strip.bottom + math.floor((strip.side - h) / 2), w, h)
                c:SetCheck(on and 1 or 0)
                c:SetText("")
                c:EnableHitTest(0)
                c:ShowWindow(1)
            else
                c:ShowWindow(0)
            end
        end
        local mark = bar:GetChild(key .. "Conflict")
        if gear_conflict and on then
            mark = mark or fill(bar, key .. "Conflict", 0, 0, 1, 1, "FFFFCE87")
            place(mark, x + math.floor((width - px(28)) / 2), strip.bottom + strip.side - px(2), px(28), px(2))
            mark:ShowWindow(1)
        elseif mark then
            mark:ShowWindow(0)
        end
    end
    child(bar, "slash", "CPicture"):ShowWindow(prefs.pot and not pot_conflict and 1 or 0)
    bar:EnableMove(layout.lock and 0 or 1)
end

local function screen_size()
    local w, h = ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
    if not w or not h or w <= 0 or h <= 0 then return end
    if FRAME_HUD_SCREEN_BOUNDS then
        local _, width, height = FRAME_HUD_SCREEN_BOUNDS()
        w, h = width, height
    end
    -- Do not persist a transient window size during a resolution change.
    if w and h and w >= px(320) and h >= hud(75) then return w, h end
end

local function position(x, y)
    local w, h = screen_size()
    if not w then return end
    local dragged = x ~= nil and (x ~= placed_x or y ~= placed_y)
    local right = w - strip.width
    -- Retain right alignment for both earlier single-row layouts.
    if layout.right == nil then
        layout.right = layout.x == w - px(320) or layout.x == w - px(258) or layout.x == right
    end
    x = bound(math.floor(x or (layout.right and right or layout.x)), right)
    y = bound(math.floor(y or layout.y), h - strip.height)
    if bar:GetX() ~= x or bar:GetY() ~= y then bar:SetPos(x, y) end
    placed_x, placed_y = x, y
    if dragged and (layout.x ~= x or layout.y ~= y or layout.right ~= (x == right)) then
        layout.x, layout.y, layout.right = x, y, x == right
        save("layout", layout)
    end
end

local function near_bar(f, x, h, is_notice)
    local width, height = screen_size()
    if not width then return end
    local top, bottom = bar:GetY(), bar:GetY() + bar:GetHeight()
    local w = f:GetWidth()
    x = bound(x, width - w)
    local above, below = top - h - 4, bottom + 4
    local y = (is_notice and above >= 0 or below + h > height) and above or below
    y = bound(y, height - h)
    -- The notice and settings share a layer. Prefer the free side of the
    -- bar, then the outside edge of the panel when the bar is at the top.
    local panel = is_notice and menu and ui.GetFrame(settings_name)
    if panel and panel:IsVisible() == 1 then
        local left, right = panel:GetX(), panel:GetX() + panel:GetWidth()
        local first, last = panel:GetY(), panel:GetY() + panel:GetHeight()
        if x < right and x + w > left and y < last and y + h > first then
            local up = math.min(top, first) - h - 4
            local down = math.max(bottom, last) + 4
            if down + h <= height then y = down
            elseif up >= 0 then y = up
            elseif left >= w + 4 then x = left - w - 4
            elseif right + w + 4 <= width then x = right + 4
            elseif notice.sticky and not notice.extra_until and menu.view.missing then
                -- The full-height settings panel already shows the warning.
                if f:IsVisible() == 1 then f:ShowWindow(0) end
                return
            end
        end
    end
    f:SetPos(x, y)
    if is_notice and f:IsVisible() == 0 then f:ShowWindow(1) end
end

local function position_settings()
    local panel = ui.GetFrame(settings_name)
    if panel and panel:IsVisible() == 1 then near_bar(panel, bar:GetX(), panel:GetHeight(), false) end
end

local function place_settings()
    local ok, err = protected_call(position_settings)
    if not ok then log_error("ui/settings", err) end
end

local function outline(red)
    local x, y, side, d = strip.neck, strip.bottom, strip.side, px(2)
    for i, rect in ipairs({{x, y, side, d}, {x, y + side - d, side, d},
        {x, y + d, d, side - 2 * d}, {x + side - d, y + d, d, side - 2 * d}}) do
        local edge = bar:GetChild("alert" .. i)
        if red and not edge then
            edge = fill(bar, "alert" .. i, rect[1], rect[2], rect[3], rect[4], "FFFF534C")
        end
        if edge then
            if red then place(edge, rect[1], rect[2], rect[3], rect[4]) end
            edge:ShowWindow(red and 1 or 0)
        end
    end
end

local function clear_notice()
    notice = nil
    hide_surface(notice_name)
    local ok, err = pcall(outline, false)
    if not ok then log_error("ui/outline", err) end
end

local function draw_notice()
    local red, green = notice.kind == "red", notice.kind == "green"
    local tone = red and "FF792729" or green and "FF243930" or "FF41331E"
    local ink = red and "FFF3F0" or green and "ABF5B6" or "FFDB7E"
    local label = (green and "✓ " or "! ") .. notice.message
    local length = #label - select(2, label:gsub("[\128-\191]", ""))
    local width = math.min(screen_size() or px(320), px(math.max(116, 20 + length * (jp and 13 or 8))))
    local popup = surface(notice_name, false)
    popup:Resize(width, px(26))
    fill(popup, "background", 0, 0, width, px(26), tone)
    local line = control(popup, "richtext", "result", px(7), px(4), width - px(14), px(20))
    place(line, px(7), px(4), width - px(14), px(20))
    line:EnableHitTest(0)
    line:SetText("{ol}{s" .. px(13) .. "}{#" .. ink .. "}" .. label)
    line:AdjustFontSizeByWidth(width - px(14))
    outline(notice.outline)
    notice.w = width
    popup:ShowWindow(1)
    return popup
end

local function position_notice()
    local popup = ui.GetFrame(notice_name)
    if not notice.w or not popup or not popup:GetChild("result") then popup = draw_notice() end
    local anchor = (pending_gear or job and job.manual_gear and job.combat_until) and strip.gear or strip.neck
    local offset = math.min(bar:GetWidth() - notice.w, anchor + math.floor((strip.side - notice.w) / 2))
    near_bar(popup, bar:GetX() + offset, popup:GetHeight(), true)
end

local function place_notice()
    if not notice or notice.retry and now() < notice.retry then return end
    local ok, err = protected_call(position_notice)
    if not ok then
        -- Retry only the display, never the equipment change.
        notice.w, notice.retry = nil, now() + 0.5
        log_error("ui/notice", err)
        if not notice.reported then
            notice.reported = true
            pcall(ui.SysMsg, "[VS] " .. notice.message)
        end
    end
end

local function notify(text, kind, sticky)
    if notice and notice.sticky and not sticky then
        ui.SysMsg("[VS] " .. text)
        return
    end
    notice = {text = text, message = text, kind = kind, sticky = sticky,
        until_time = now() + (kind == "green" and 1.5 or 2)}
    notice.outline = kind == "red" and sticky and recovery and recovery.original.NECK
        and worn("NECK") ~= recovery.original.NECK
    place_notice()
end

local function necklace_notice(text)
    if not notice or not notice.sticky then notify(text); return end
    -- Keep the recovery warning visible while showing feedback for the button.
    local warning = notice.text
    notify(warning .. " / " .. text, "red", true)
    notice.text, notice.extra_until = warning, now() + 2
end

local function combat_notice()
    notify(t("戦闘中のため着脱できません", "Cannot change gear in combat"))
end

-- Follow the initiating action through pauses and recovery, even when a
-- full gear swap is equipping the necklace. A queued swap is still cancelable.
local function active_button()
    if not job or not job.sent then return end
    if job.manual_gear then return "gear", job.combat_until ~= nil end
    if job.manual_neck then return "neck" end
end

local function manual_tip(key, active, waiting)
    if key == "neck" then
        if active then return t("アニマス着脱中（取消不可）", "Swapping Animus. Cannot cancel.") end
        return t("アニマスを装着し直す", "Equip or re-equip Animus now")
    end
    if active and waiting then
        return t("戦闘解除後に装着を再開（取消不可）", "Equipping will resume after combat. Cannot cancel.")
    end
    if active then return t("全身着脱中（取消不可）", "Re-equipping gear. Cannot cancel.") end
    if pending_gear then
        if waiting then return t("戦闘解除待ち。鎧を押して予約を取り消す", "Waiting for combat to end. Click armor to cancel.") end
        return t("鎧をもう一度押して確定", "Click armor again to confirm")
    end
    return t("全装備を着直し、ネックレスが対象なら最後にアニマスを装着",
        "Re-equip gear and finish with Animus if the necklace is included")
end

-- Only the transparent button receives input, including over its corner badge.
local function manual_face(key, state)
    local button, paused = active_button()
    local active = key == button
    local x, down = strip[key], not active and state == "down"
    local icon = child(bar, key == "pot" and "bottle" or key .. "Icon", "CPicture")
    local rim = child(bar, key .. "Rim", "CPicture")
    local y = key == "pot" and strip.top or strip.bottom
    local pending = key == "gear" and pending_gear
    local waiting = pending and pending.combat_start or active and paused
    local inset = px((active or pending) and 4 or 2)
    local inside = strip.side - 2 * inset
    local normal = down and "FF8B672D" or state == "over" and "FFFFDF83" or "FFC5A269"
    rim:SetColorTone(waiting and "FF49E3EE" or active and "FFD08AFF" or pending and "FFFFD52E" or normal)
    icon:SetColorTone(down and "FFCDCDCD" or "FFFFFFFF")
    if key ~= "pot" then
        local bg = child(bar, key .. "bg", "CPicture")
        bg:SetColorTone(waiting and "FF247487" or active and "FF58327E" or pending and "FFFF9426" or "FFFAF6EC")
        -- Leave a dark inner edge even behind opaque item icons.
        local edge = active and inset - 1 or inset
        place(bg, x + edge, y + edge, strip.side - 2 * edge, strip.side - 2 * edge)
        child(bar, key, "CButton"):SetTextTooltip(manual_tip(key, active, waiting))
    end
    local w, h = key == "pot" and hud(18) or inside, key == "pot" and hud(23) or inside
    place(icon, x + math.floor((strip.side - w) / 2), y + math.floor((strip.side - h) / 2) + (down and 1 or 0), w, h)
end

-- Redraw only on transitions. A missing UI control must not abort an equip.
local function sync_manual_face()
    local active, paused = active_button()
    local previous = strip.active
    if active == previous and paused == strip.paused then return end
    local ok, err = protected_call(function()
        if previous and previous ~= active then manual_face(previous) end
        if active then manual_face(active) end
    end)
    if ok then strip.active, strip.paused = active, paused else log_error("ui/manual_face", err) end
end

function VAKARINESWITCH_MANUAL_FACE(frame, ctrl, state)
    manual_face(ctrl:GetName(), state)
end

local function layout_icons()
    local inset, side, column = hud(4), px(26), hud(90)
    strip = {width = hud(172), height = hud(75), top = inset, bottom = hud(75) - inset - side,
        side = side, gear = inset, gearAuto = inset + side, neck = column, neckAuto = column + side,
        pot = column, track = hud(79) - hud(22)}
    strip.active, strip.paused = active_button()
    bar:Resize(strip.width, strip.height)
    local grip = child(bar, "grip", "CRichText")
    place(grip, inset, inset, hud(12), side)
    grip:SetText("{ol}{s" .. px(12) .. "}{#9adffd}||")
    place(child(bar, "rowLine", "CPicture"), inset, hud(37), strip.width - 2 * inset, 1)
    place(child(bar, "colLine", "CPicture"), hud(86), strip.bottom + hud(6), 1, side - 2 * hud(6))
    place(child(bar, "hpBg", "CPicture"), hud(18), hud(6), hud(83) - hud(18), hud(26))
    place(child(bar, "hpTrack", "CPicture"), hud(22), hud(26), strip.track, hud(3))
    place(child(bar, "hpFill", "CPicture"), hud(22), hud(26), 1, hud(3))
    local label = child(bar, "hpLabel", "CRichText")
    place(label, hud(22), hud(7), hud(40) - hud(22), hud(18))
    label:SetText("{ol}{s" .. hud(11) .. "}{#d6c6a5}HP")
    place(child(bar, "hp", "CRichText"), hud(40), hud(7), hud(79) - hud(40), hud(18))
    for _, key in ipairs({"gear", "neck", "pot"}) do
        local x, y = strip[key], key == "pot" and inset or strip.bottom
        local d = px(2)
        place(child(bar, key, "CButton"), x, y, side, side)
        place(child(bar, key .. "Rim", "CPicture"), x, y, side, side)
        place(child(bar, key .. "bg", "CPicture"), x + d, y + d, side - 2 * d, side - 2 * d)
        if key == "pot" then
            place(child(bar, "slash", "CPicture"), x + 1, y + 1, side - 2, side - 2)
        else
            local badge = px(14)
            place(child(bar, key .. "Arrow", "CPicture"), x + side - badge, y + side - badge, badge, badge)
        end
        manual_face(key)
    end
    local settings = child(bar, "settings", "CButton")
    place(settings, strip.neckAuto, inset, strip.width - inset - strip.neckAuto, side)
    settings:SetText("{img option_icon " .. px(18) .. " " .. px(18) .. "}")
end

local function setup_bar()
    local right = ui.RBUTTONDOWN or ui.RBUTTONUP
    local tip = {
        gear = "", neck = "",
        gearAuto = "", neckAuto = "",
        settings = t("VakarineSwitch の共通設定", "VakarineSwitch settings"),
        pot = t("HPポーションの継続回復を付与・更新時に解除。即時回復は残ります。",
            "Cancel HP potion regeneration on application and refresh. The initial heal remains."),
        hp = t("オレンジは復讐の条件成立。右クリックで設定", "Orange indicates Revenge conditions. Right-click for settings.")
    }
    tip.hpLabel = tip.hp
    for key, text in pairs(tip) do
        local c = bar:GetChild(key)
        c:SetTextTooltip(text)
        c:SetEventScript(right, "VAKARINESWITCH_SETTINGS")
        if key == "settings" then c:SetEventScript(ui.LBUTTONUP, "VAKARINESWITCH_SETTINGS")
        elseif key ~= "hp" and key ~= "hpLabel" then c:SetEventScript(ui.LBUTTONUP, "VAKARINESWITCH_CLICK") end
    end
    local function pic(key, sprite, color, hit) image(child(bar, key, "CPicture"), sprite, color, hit) end
    pic("hpBg", "fullwhite", "FF191C1D")
    pic("hpTrack", "fullwhite", "FF433A37")
    pic("hpFill", "fullwhite", "FFEF5828")
    pic("rowLine", "fullwhite", "FF776748")
    pic("colLine", "fullwhite", "FF776748")
    for key, sprite in pairs({gear = "indun_armour", neck = "item_necklace_07", pot = "potionhud"}) do
        pic(key .. "Rim", "fullwhite", "FFC5A269")
        pic(key .. "bg", "fullwhite", key == "pot" and "FF40484C" or "FFFAF6EC")
        pic(key == "pot" and "bottle" or key .. "Icon", sprite, "FFFFFFFF")
        if key ~= "pot" then pic(key .. "Arrow", "goldf_reset_button", "FFFFFFFF") end
        local button = child(bar, key, "CButton")
        for event, state in pairs({[ui.MOUSEON] = "over", [ui.MOUSEOFF] = "out", [ui.LBUTTONDOWN] = "down"}) do
            button:SetEventScript(event, "VAKARINESWITCH_MANUAL_FACE")
            button:SetEventScriptArgString(event, state)
        end
    end
    pic("slash", "impossible_yellow", "FFFFFFFF")
    layout_icons()
    bar:SetEventScript(right, "VAKARINESWITCH_SETTINGS")
    bar:SetEventScript(ui.LBUTTONUP, "VAKARINESWITCH_DRAG_END")
end



function VAKARINESWITCH_DRAG_END()
    if not prefs or leaving or cid ~= identity() then return end
    if layout.lock then position(); return end
    position(bar:GetX(), bar:GetY())
    place_settings()
    place_notice()
end

-- Each operation has one request in flight. Only a matching update advances it.
local function state_error(allow_combat)
    if leaving or cid ~= identity() or not zone or zone.map ~= session.GetMapName() then return "zone" end
    local pc = GetMyPCObject()
    if not pc then return "wait" end
    if not IsBattleState then return "unknown" end
    local fighting = tonumber(IsBattleState(pc))
    if fighting ~= 0 and fighting ~= 1 then return "unknown" end
    -- Manual preflight must still check trade, conflicts and life while in combat.
    if fighting == 1 and not allow_combat then return "combat" end
    if BEING_TRADING_STATE and BEING_TRADING_STATE() == true then return "busy" end
    if conflict(false) then return "conflict" end
    local handle = session.GetMyHandle()
    local stat = handle and handle ~= 0 and info.GetStat(handle)
    if not stat or not stat.HP or stat.HP <= 0 or not stat.maxHP or stat.maxHP <= 0
        or not session.GetEquipItemList() or not session.GetInvItemList() then return "wait" end
    return nil, fighting == 1
end

-- The server can still prohibit equipment changes after the PC flag clears.
-- Only the manual armor command uses these additional signals.
local function actor_fighting()
    local actor = world.GetActor(session.GetMyHandle())
    local active = actor and actor:IsBattleState()
    return active == true or tonumber(active) == 1
end

local function gear_combat(fighting, time)
    if fighting then return "pc" end
    if zone.lock_until and time < zone.lock_until then return "notice" end
    if zone.damage_until and time < zone.damage_until then return "damage" end
    if world and world.GetActor then
        local ok, active = pcall(actor_fighting)
        if ok and active then return "actor" end
    end
end

-- Match the equipment lock specifically, including the translated center notice.
-- Generic battle messages and unacknowledged item requests do not allow a retry.
local function lock_seconds(value)
    if type(value) ~= "string" or #value > 2048 then return end
    if dic and dic.getTranslatedStr then
        local ok, text = pcall(dic.getTranslatedStr, value)
        if ok and type(text) == "string" then value = text end
    end
    local text = value:gsub("{[^}]*}", ""):gsub("%s+", ""):lower()
    local seconds = tonumber(text:match("キャラクターが現在%[戦闘中%]です。(%d+)秒後、アイテムの着脱")
        or text:match("characteriscurrentlyin%[battle%]%.youcanequiporremoveitemin(%d+)second")
        or text:match("캐릭터가현재%[전투중%]입니다%.(%d+)초후아이템을장착및탈착")
        or text:match("角色目前正在%[战斗中%]。(%d+)秒后可配戴及卸下道具"))
    if seconds and seconds >= 0 and seconds <= 30 then return seconds end
end

local function visible_lock(name)
    local frame = ui.GetFrame(name)
    if not frame or frame:IsVisible() ~= 1 then return end
    local text = frame:GetChild("text")
    if text then
        AUTO_CAST(text)
        return lock_seconds(text:GetText()), true
    end
end

local function watch_lock(plan, baseline)
    local watch = plan.watch
    for _, name in ipairs({"notice", "notice_screen"}) do
        local ok, seconds, visible = pcall(visible_lock, name)
        if not ok then watch.frame = "unreadable"
        elseif visible then watch.frame = name end
        if baseline then
            -- If the baseline is unreadable, only an explicit message can authorize a retry.
            if ok then watch[name] = seconds or false end
        elseif ok and seconds and watch[name] ~= nil and seconds ~= watch[name] then
            watch.seconds, watch.source = seconds, name
            return
        end
    end
end

function VAKARINESWITCH_LOCK_NOTICE(frame, msg, text)
    local watch = job and job.watch
    if not watch or watch.seconds or now() > job.deadline then return end
    watch.event = msg
    local seconds = lock_seconds(text)
    if seconds then watch.seconds, watch.source, watch.seen = seconds, "event", now() end
end

-- Scope a visible notice to the current request, including recovery passes.
local function track_request(plan)
    plan.sent, plan.deadline = true, now() + 3
    if plan.manual_gear then
        plan.watch = {}
        watch_lock(plan, true)
    end
end

local function reason_text(reason)
    if reason == "locked" then return t("着脱制限が続いているため中止しました", "Gear is still locked. Swap canceled.") end
    if reason == "combat_limit" then return t("戦闘解除待ちが30秒を超えました", "Still in combat after 30 seconds") end
    if reason == "combat" then return t("戦闘中のため着脱できません", "Cannot change gear in combat") end
    if reason == "busy" then return t("取引中です", "Trade in progress") end
    if reason == "conflict" then return t("重複機能を OFF にしてください", "Disable conflicting addons") end
    if reason == "timeout" then return t("装備変更を確認できません", "Gear change not confirmed") end
    if reason == "changed" then return t("装備が変わったため中断", "Equipment changed. Stopped.") end
    if reason == "line" then return t("使用中の武器セットが変わったため中断", "Active weapon set changed. Stopped.") end
    if reason == "selector" then return t("武器セットを選択できません", "Cannot select the weapon set") end
    if reason == "missing" then return t("対象の装備が使えません", "Gear unavailable") end
    if reason == "space" then return t("所持品の空きが足りません", "Not enough inventory space") end
    return t("装備変更の条件を確認できません", "Cannot verify equipment conditions")
end

-- Match both original items in either order. A single tracked wrist keeps its
-- slot, so a skipped bracelet cannot satisfy recovery or become a target.
local function bracelet_order(original)
    local a, b = original.RING1, original.RING2
    if not valid_id(a) or not valid_id(b) or a == b then return false, false end
    local left, right = worn("RING1"), worn("RING2")
    local reversed = left ~= right and (left == b or right == a)
    return reversed, (left == a and right == b) or (left == b and right == a)
end

local function missing_slots(order)
    local missing = {}
    local reversed = bracelet_order(recovery.original)
    for _, slot in ipairs(order or slots) do
        local target = recovery.original[reversed and other_wrist[slot] or slot]
        if target and worn(slot) ~= target then
            missing[#missing + 1] = slot
        end
    end
    return missing, reversed
end

local function missing_summary(missing, short)
    local function label(slot)
        local name = t(names[slot][1], names[slot][2])
        if not other_wrist[slot] then return name end
        local id = worn(slot)
        if not id then return name .. t(" 読込中", " loading") end
        return name .. (id == "" and t(" 空き", " empty") or t(" 別の品", " changed"))
    end
    local text = label(missing[1])
    if #missing == 2 and other_wrist[missing[1]] then
        return text .. " / " .. label(missing[2])
    end
    if #missing > 1 then
        text = text .. string.format(t(" ほか%d件", short and " + %d more" or " and %d more"), #missing - 1)
    end
    return text
end

-- F1 uses a one-based equipment target independent of the active combat line.
local function weapon_frame()
    return INV_EQUIP_FRAME_NAME and ui.GetFrame(INV_EQUIP_FRAME_NAME)
end

local function select_set(plan, index)
    local frame = weapon_frame()
    if not frame or not DO_WEAPON_SLOT_CHANGE then return false end
    local current = frame:GetUserIValue("CURRENT_WEAPON_INDEX")
    if plan.selected and current ~= plan.selected then return false end
    plan.selected = index
    if current ~= index then DO_WEAPON_SLOT_CHANGE(frame, index) end
    return frame:GetUserIValue("CURRENT_WEAPON_INDEX") == index
end

local function reset_set(plan)
    if not plan or not plan.previous_set or plan.selected == plan.previous_set then return end
    -- Leave a user's intervening selection alone, including during error handling.
    local ok, err = protected_call(function()
        if cid == identity() then select_set(plan, plan.previous_set) end
    end)
    if not ok then log_error("gear/reset_set", err) end
end

local function prepare_sets(plan)
    local frame = weapon_frame()
    if not frame then return false end
    local index = frame:GetUserIValue("CURRENT_WEAPON_INDEX")
    if index ~= 1 and index ~= 2 then index = plan.line == 1 and 2 or 1 end
    plan.previous_set = index
    -- Check the selector before removing anything. This never swaps the combat line.
    for i = 1, 2 do
        if plan.sets[i] and not select_set(plan, i) then return false end
    end
    return select_set(plan, index)
end

local function finish_record()
    if recovery and not save("recovery", {active = false}) then return false end
    recovery, observe_until = nil, nil
    clear_notice()
    return true
end

local function reconcile()
    if not recovery or job or pending_gear or leaving or cid ~= identity() or not session.GetEquipItemList() then return end
    local missing = missing_slots()
    if #missing == 0 then
        if observe_until and now() < observe_until then return end
        local changed = not observe_until
        if finish_record() and changed then
            diagnostic({}, "reconciled", "missing=none")
            notify(t("装備を復元しました", "Equipment restored"), "green")
        end
        return
    end
    observe_until = nil
    local text
    if recovery.animus and recovery.original.NECK and worn("NECK") ~= recovery.original.NECK then
        text = t("アニマス未復帰", "Animus not restored")
    else
        text = t("装備未復帰　", "Missing gear  ") .. missing_summary(missing)
    end
    if not notice or notice.text ~= text then
        notify(text, "red", true)
    end
end

local function clear_progress()
    if notice and notice.progress then clear_notice() end
end

local function progress(text)
    if notice and notice.progress and notice.text == text then return end
    notify(text, "amber", true)
    notice.progress = true
end

-- The safety timeout is not an estimate of when combat will end.
local function gear_wait(plan, time)
    local resume = plan.combat_until
    local estimate = math.max(zone.damage_until or 0, zone.lock_until or 0)
    local duration = ""
    if estimate > time and estimate < (resume or plan.limit) then
        -- Do not round the half-second lock margin up to another full second.
        local seconds = math.max(1, math.ceil(estimate - time - 0.5))
        duration = string.format(t("　約%d秒", " ~%ds"), seconds)
    end
    if resume then
        progress(t("装着再開待ち", "Waiting to resume") .. duration .. t("　取消不可", ". Cannot cancel."))
    else
        progress(t("開始待ち", "Waiting to start") .. duration .. t("　鎧で取消", ". Click armor to cancel."))
        plan.notice = notice
    end
end

local function stop(reason, slot)
    local stopped = job
    local sent = job and job.deadline
    local action = current_action()
    if job and (reason == "timeout" or reason == "changed" or reason == "selector" or reason == "missing") then
        log_error("gear/stop", "Reason: " .. reason .. (slot and " at " .. slot or ""))
    end
    reset_set(job)
    job, auto = nil, nil
    clear_progress()
    next_scan = 0
    local missing = recovery and not leaving and cid == identity() and session.GetEquipItemList() and missing_slots()
    diagnostic(stopped, "stop", "reason=" .. reason .. (slot and " changed_slot=" .. slot or "")
        .. (missing and "" or " missing=unknown"), missing)
    if missing then
        if #missing > 0 then
            if slot or action then
                local label = names[slot or action.slot]
                ui.SysMsg("[VS] " .. t(label[1], label[2]) .. "  " .. reason_text(reason))
            end
            reconcile()
            return
        end
        -- A late reply can still change the slot after combat starts or the UI times out.
        -- Keep the original identity during the client's acknowledgment window.
        if sent then observe_until = sent + 12 else finish_record() end
    end
    if reason == "combat" then combat_notice() else notify(reason_text(reason)) end
end

local function play_success()
    local ok, err = protected_call(function() imcSound.PlaySoundEvent("quest_ui_alarm_2") end)
    if not ok then log_error("sound/play", err) end
end

local function success()
    local done = job
    reset_set(done)
    job, next_scan = nil, 0
    if not finish_record() then
        diagnostic(done, "stop", "reason=record_write missing=none")
        return
    end
    local result = done.neck_warning and "neck_fallback" or done.animus and "animus"
        or done.restore and "restored" or "ok"
    diagnostic(done, "finish", "result=" .. result .. " missing=none")
    if done.neck_warning then
        notify(done.neck_warning)
    elseif done.animus then
        local text = done.refresh and t("アニマス再装着", "Animus re-equipped")
            or t("アニマス装着", "Animus equipped")
        if done.manual_gear then text = t("装備着脱完了・", "Gear re-equipped. ") .. text end
        notify(text, "green")
        if prefs.sound then play_success() end
    elseif done.restore then notify(t("装備を復元しました", "Equipment restored"), "green")
    elseif done.normal then notify(t("通常のネックレスを装着", "Necklace equipped"), "green")
    else notify(t("装備着脱完了", "Gear re-equipped"), "green") end
end

local function add_step(plan, slot, target)
    local set = weapon_sets[slot]
    if set then
        plan.sets = plan.sets or {}
        plan.sets[set] = true
    end
    plan.steps[#plan.steps + 1] = {slot = slot, target = target, set = set}
end

local function plan_swap(full, use_animus, command, selected_animus)
    local plan = {steps = {}, expected = {}, animus = use_animus,
        normal = command == "returnNormal", manual_gear = command == "gear"}
    local record = {original = {}, active = true, line = quickslot.GetActiveWeaponLine()}
    local original = record.original
    local neck, current = worn("NECK")
    if neck == nil then return nil, reason_text("wait") end
    local target, err
    if plan.manual_gear and not prefs.skip.NECK then
        -- Choose before removing gear. Keep the original in the recovery record
        -- and equip the chosen Animus directly in the final necklace step.
        if neck ~= "" and not object(current) then return nil, reason_text("wait") end
        plan.refresh = neck ~= "" and is_animus(current)
        if plan.refresh then target = neck
        else target, plan.neck_warning = select_neck(true) end
        plan.animus = target ~= nil
    elseif use_animus then
        plan.refresh = neck ~= "" and is_animus(current)
        if plan.refresh then
            target, record.animus = neck, true
            if not full or prefs.skip.NECK then
                record.temporary, err = select_neck(false)
                if not record.temporary then return nil, err end
            end
        else
            target = selected_animus
            if not target then target, err = select_neck(true) end
            if not target then return nil, err end
        end
    elseif plan.normal then
        target, err = select_neck(false)
        if not target then return nil, err end
    end
    if full then
        if plan.manual_gear then plan.initial = {} end
        for _, slot in ipairs(slots) do
            if not prefs.skip[slot] then
                local id = worn(slot)
                if id == nil then return nil, reason_text("wait") end
                if plan.initial then plan.initial[slot] = id end
                if id ~= "" then original[slot] = id end
            end
        end
        -- Either slot can detach both weapons. Never risk removing an excluded item.
        if (original.RH_SUB or original.LH_SUB) and not (original.RH_SUB and original.LH_SUB) then
            local other = original.RH_SUB and "LH_SUB" or "RH_SUB"
            if worn(other) ~= "" then
                return nil, t("主武器2と補助武器2の ON/OFF を揃えてください",
                    "Set Main 2 and Off-hand 2 both ON or both OFF.")
            end
            plan.expected[other] = ""
        end
        for _, slot in ipairs(unequip_order) do
            if original[slot] then add_step(plan, slot, "") end
        end
        local used = session.GetInvItemList():Count()
        if GET_TOTAL_MONEY_STR and (tonumber(GET_TOTAL_MONEY_STR()) or 0) > 0 then used = used - 1 end
        if not INV_USER_SLOT_LIMIT or used + #plan.steps > INV_USER_SLOT_LIMIT then
            return nil, reason_text("space")
        end
        for _, slot in ipairs(equip_order) do
            if original[slot] and slot ~= "NECK" then add_step(plan, slot, original[slot]) end
        end
    end
    if target or original.NECK then
        if neck ~= "" then original.NECK = neck end
        if record.temporary then add_step(plan, "NECK", record.temporary) end
        add_step(plan, "NECK", target or neck)
        plan.expected.NECK = neck
    end
    if #plan.steps == 0 then return nil, plan.neck_warning or t("対象の装備がありません", "No gear selected") end
    for slot, id in pairs(original) do plan.expected[slot] = id end
    plan.record = record
    return plan
end

-- An interrupted regular-to-Animus swap can leave the original registered
-- necklace pending. Only an explicit return to that exact item can replace
-- the worn Animus. Generic recovery still preserves all manual changes.
local function pending_regular()
    if recovery.animus or recovery.temporary or not prefs.normal
        or recovery.original.NECK ~= prefs.normal then return false end
    for slot in pairs(recovery.original) do
        if slot ~= "NECK" then return false end
    end
    local id, current = worn("NECK")
    return valid_id(id) and is_animus(current)
end

local function plan_restore(regular)
    local plan = {steps = {}, expected = {}, restore = true, record = recovery}
    local missing, reversed = missing_slots(equip_order)
    for _, slot in ipairs(missing) do
        local id, current = worn(slot)
        if id == "" or (slot == "NECK" and (id == recovery.temporary or regular and is_animus(current))) then
            local original = recovery.original[reversed and other_wrist[slot] or slot]
            if regular and not necklace(session.GetInvItemByGuid(original), false) then
                return nil, t("登録したネックレスが使えません", "Registered necklace unavailable")
            end
            if can_equip(session.GetInvItemByGuid(original)) then
                plan.expected[slot] = id
                add_step(plan, slot, original)
                if slot == "NECK" and recovery.animus then plan.animus, plan.refresh = true, true end
            end
        end
    end
    if #plan.steps == 0 then return nil, t("元の装備を手動で戻してください", "Restore the original gear manually") end
    return plan
end

local function in_bag(id)
    return item_id(session.GetInvItemByGuid(id)) == id
end

-- Count only confirmed changes. Set two can return both items for one request.
-- Keep the same deadline while equipment and inventory notifications catch up.
local function confirmed_steps(plan, action)
    local following = plan.steps[plan.index + 1]
    local other = other_wrist[action.slot]
    if other and action.target ~= "" and plan.record.original[other] then
        local _, complete = bracelet_order(plan.record.original)
        local paired = following and following.slot == other and following.target ~= ""
        if complete then return paired and 2 or 1, true end
        -- The client may use the opposite empty wrist for the first item.
        -- Only redirect the unsent step when both wrists were empty.
        if paired and plan.expected[other] == "" and plan.expected[action.slot] == ""
            and worn(action.slot) == "" and worn(other) == action.target then
            action.slot, following.slot = other, action.slot
            return 1
        end
    end
    if worn(action.slot) ~= action.target then return 0 end
    if action.target ~= "" then return 1 end
    if not in_bag(plan.expected[action.slot]) then return 0 end
    if action.slot ~= "RH_SUB" or not following or following.slot ~= "LH_SUB"
        or following.target ~= "" then return 1 end
    local other = worn("LH_SUB")
    if other == "" then return in_bag(plan.expected.LH_SUB) and 2 or 0 end
    if other ~= plan.expected.LH_SUB then return 1 end
    -- If the off-hand stays equipped, issue its own removal after a brief grace period.
    action.settle = action.settle or now() + 0.15
    return now() >= action.settle and 1 or 0
end

-- Only the current transaction can initiate recovery. Saved records from a
-- different login or map always require an explicit restore.
local max_rounds = 3

local function retry_status(plan)
    progress(string.format(t("空き枠を復元中　%d/%d", "Restoring empty slots  %d/%d"), plan.retry.round, max_rounds))
end

local function start_retries(plan, reason, slot)
    if plan.sent and plan.can_restore and recovery and recovery == plan.record then
        for _, key in ipairs(equip_order) do
            if plan.expected[key] ~= nil and recovery.original[key] and worn(key) == "" then
                plan.watch = nil
                -- Give late inventory notifications a chance to arrive before the first pass.
                diagnostic(plan, "recovery_start", "reason=" .. reason .. (slot and " changed_slot=" .. slot or ""))
                plan.retry = {round = 1, tried = {}, ready = now() + 0.5}
                local last = plan.steps[plan.index]
                if reason == "timeout" and last and last.slot == "NECK" and plan.animus
                    and plan.index == #plan.steps and last.target ~= recovery.original.NECK then
                    plan.retry.late_animus = last.target
                end
                plan.deadline, plan.ready = nil, nil
                retry_status(plan)
                return
            end
        end
    end
    stop(reason, slot)
end

local function ready_for_set(plan, set)
    if not set then return true end
    local changed = plan.selected ~= set
    if not select_set(plan, set) then stop("selector"); return false end
    if changed then plan.ready = now() + 0.1 end
    return not plan.ready or now() >= plan.ready
end

-- Re-read both wrists and every slot before choosing the next original item.
-- A failed item cannot block other slots for the rest of this pass.
local function retry_empty(plan, time)
    local retry = plan.retry
    if retry.pending then
        local action = retry.pending
        local confirmed = worn(action.slot) == action.target
        if not confirmed then
            local other = other_wrist[action.slot]
            confirmed = other and recovery.original[other] and worn(other) == action.target
            if not confirmed and time < plan.deadline then return end
        end
        diagnostic(plan, "retry_result", "slot=" .. action.slot .. " round=" .. retry.round
            .. " result=" .. (confirmed and "confirmed" or "timeout"))
        retry.pending, plan.deadline, plan.watch = nil, nil, nil
    end
    if time < retry.ready then return end
    local missing, reversed = missing_slots(equip_order)
    -- The requested Animus can arrive just after the normal deadline.
    if retry.late_animus and #missing == 1 and missing[1] == "NECK" and worn("NECK") == retry.late_animus then
        success()
        return
    end
    if #missing == 0 then
        plan.restore, plan.animus, plan.neck_warning = true, false, nil
        success()
        return
    end
    local empty = false
    for _, slot in ipairs(missing) do
        if plan.expected[slot] ~= nil and worn(slot) == "" then
            empty = true
            local target = recovery.original[reversed and other_wrist[slot] or slot]
            if retry.tried[target] ~= retry.round then
                local e = session.GetInvItemByGuid(target)
                if item_id(e) == target and can_equip(e) then
                    if not ready_for_set(plan, weapon_sets[slot]) then return end
                    if worn(slot) ~= "" then return end
                    retry.tried[target] = retry.round
                    retry.pending = {slot = slot, target = target}
                    diagnostic(plan, "retry", "slot=" .. slot .. " round=" .. retry.round)
                    track_request(plan)
                    ITEM_EQUIP(e.invIndex, slot)
                    return
                end
            end
        end
    end
    if empty and retry.round < max_rounds then
        retry.round, retry.ready = retry.round + 1, time + 1
        retry_status(plan)
        return
    end
    if empty then
        log_error("gear/recovery", "Unrestored slots after three recovery passes: " .. table.concat(missing, ", "))
    end
    diagnostic(plan, "finish", "result=partial rounds=" .. retry.round, missing)
    reset_set(plan)
    job, next_scan = nil, 0
    clear_progress()
    reconcile()
end

-- Once a request has been sent, resume only the remaining equip steps.
-- An outstanding request keeps its original deadline.
local function wait_for_combat(plan, time)
    if plan.combat_until and time >= plan.combat_until then
        stop("combat_limit")
        return true
    end
    local reason = state_error(false)
    if reason and reason ~= "combat" then stop(reason); return true end
    local source
    if plan.manual_gear then source = gear_combat(reason == "combat", time)
    elseif reason == "combat" then source = "pc" end
    if source then
        if not plan.combat_until then
            plan.combat_start, plan.combat_until = time, time + 30
            diagnostic(plan, "combat_wait", "source=" .. source)
            if not plan.manual_gear then
                progress(t("戦闘解除待ち　解除後に装着を再開します", "Waiting for combat to end before equipping gear"))
            end
        end
        if plan.manual_gear then gear_wait(plan, time) end
        plan.probe = time + 0.2
        return true
    end
    if plan.combat_until then
        diagnostic(plan, "combat_resume")
        plan.combat_start, plan.combat_until, plan.probe = nil, nil, nil
        plan.no_more_removals = true
        clear_progress()
        if plan.retry then retry_status(plan) end
    end
    return false
end

local hold_rejected
local function step()
    local plan = job
    local action = plan.steps[plan.index]
    if cid ~= identity() or leaving or session.GetMapName() ~= zone.map then
        diagnostic(plan, "stop", "reason=zone missing=unknown")
        reset_set(plan)
        job = nil
        clear_progress()
        return
    end
    if plan.line ~= quickslot.GetActiveWeaponLine() then stop("line"); return end
    local time = now()
    if plan.watch then
        if not plan.watch.seconds and time <= plan.deadline then watch_lock(plan, false) end
        if plan.watch.seconds then
            local watch, sent = plan.watch, current_action(plan)
            plan.watch = nil
            zone.lock_until = (watch.seen or time) + watch.seconds + 0.5
            diagnostic(plan, "equip_lock", "slot=" .. sent.slot .. " seconds=" .. watch.seconds .. " source=" .. watch.source)
            -- Only a rejected first removal can return to the cancelable queue.
            if not plan.retry and plan.index == 1 and sent.target == "" then
                hold_rejected(plan, sent, time)
                return
            end
        end
    end
    if plan.probe and time < plan.probe and time < plan.combat_until then return end
    if not session.GetEquipItemList() or not session.GetInvItemList() then stop("wait"); return end
    -- Account for the last reply even when a buff has just started combat.
    if plan.deadline and not plan.retry then
        local count, paired = confirmed_steps(plan, action)
        if count > 0 then
            plan.watch = nil
            for i = plan.index, plan.index + count - 1 do
                local done = plan.steps[i]
                plan.expected[done.slot] = done.target
            end
            if paired then
                plan.expected.RING1, plan.expected.RING2 = worn("RING1"), worn("RING2")
            end
            plan.index, plan.deadline = plan.index + count, nil
            action = plan.steps[plan.index]
        end
    end
    if plan.retry or action then
        if plan.sent and plan.can_pause then
            if wait_for_combat(plan, time) then return end
        else
            local reason = state_error(plan.manual_neck)
            if reason then stop(reason); return end
        end
    end
    if plan.retry then retry_empty(plan, time); return end
    if plan.deadline then
        if time >= plan.deadline then start_retries(plan, "timeout") end
        return
    end
    for slot, id in pairs(plan.expected) do
        if worn(slot) ~= id then
            local _, complete = bracelet_order(plan.expected)
            if not other_wrist[slot] or not complete or action and action.target == "" then
                start_retries(plan, "changed", slot)
                return
            end
        end
    end
    if not action then
        local missing = plan.restore and missing_slots()
        if missing and #missing > 0 then
            diagnostic(plan, "finish", "result=partial", missing)
            reset_set(plan)
            job = nil
            reconcile()
            return
        end
        success()
        return
    end
    if plan.no_more_removals and action.target == "" then
        start_retries(plan, "combat")
        return
    end
    if plan.expected[action.slot] == action.target then stop("changed"); return end
    if not ready_for_set(plan, action.set) then return end
    if action.target == "" then
        track_request(plan)
        item.UnEquip(item.GetEquipSpotNum(action.slot))
    else
        local e = session.GetInvItemByGuid(action.target)
        if item_id(e) ~= action.target or not can_equip(e) then
            -- If the chosen Animus became unavailable during the swap, only
            -- the original necklace can replace it before the request is sent.
            local original = plan.record.original.NECK
            if not (plan.manual_gear and action.slot == "NECK" and plan.animus and original
                and original ~= action.target) then start_retries(plan, "missing"); return end
            e = session.GetInvItemByGuid(original)
            if item_id(e) ~= original or not can_equip(e) then start_retries(plan, "missing"); return end
            action.target, plan.animus = original, false
            plan.neck_warning = t("アニマスを装着できません", "Cannot equip Animus")
        end
        track_request(plan)
        ITEM_EQUIP(e.invIndex, action.slot)
    end
end

-- A rejected first removal keeps its recovery record until the request settles.
-- A regular pending click has not touched any equipment.
release_gear = function(reason)
    local request = pending_gear
    if not request then return end
    pending_gear = nil
    pcall(manual_face, "gear")
    if reason and request.rejected then
        observe_until = request.rejected.deadline + 12
        next_check = 0
    end
    if reason then diagnostic(request, "cancel", "reason=" .. reason) end
    if notice == request.notice then clear_progress() end
end

local function gear_changed(request)
    if request.line ~= quickslot.GetActiveWeaponLine() then return "line" end
    for slot, id in pairs(request.worn) do
        if worn(slot) ~= id then
            local _, same_pair = bracelet_order(request.worn)
            if not other_wrist[slot] or not same_pair then return "changed" end
        end
    end
end

local function gear_prompt(request, fighting)
    local text = fighting and t("戦闘解除後に全身着脱　鎧をもう一度押して確定", "Re-equip after combat? Click armor again")
        or t("全身着脱　鎧をもう一度押して確定", "Re-equip gear? Click armor again")
    if not request.notice then manual_face("gear") end
    progress(text)
    request.notice = notice
end

local function queue_gear(request, time, source)
    request.limit = request.limit or time + 30
    request.combat_start, request.expires = time, request.limit
    manual_face("gear")
    diagnostic(request, "queue_wait", "source=" .. source)
    gear_wait(request, time)
end

local function prompt_gear(request, time, source)
    request.expires = time + 3
    diagnostic(request, "prompt", source and "combat=1 source=" .. source or "combat=0")
    gear_prompt(request, source)
end

-- An empty slot takes precedence over a rejection. Never issue a second
-- removal in that case, even when the inventory notification is still late.
local function recover_late(plan)
    release_gear()
    job = plan
    local slot = plan.steps[1].slot
    -- Only the originally requested slot and its linked weapon can be ours.
    plan.expected = {[slot] = plan.initial[slot]}
    if slot == "RH_SUB" then plan.expected.LH_SUB = plan.initial.LH_SUB end
    diagnostic(plan, "late_removal", "slot=" .. slot)
    start_retries(plan, "late_removal")
end

hold_rejected = function(plan, action, time)
    local reason = state_error(true)
    if reason then stop(reason); return end
    if worn(action.slot) == "" then recover_late(plan); return end
    if plan.reattempt then stop("locked"); return end
    if plan.limit and time >= plan.limit then stop("combat_limit"); return end
    local request = {mode = plan.mode, trace = plan.trace, line = plan.line, worn = plan.initial,
        probe = time + 0.2, rejected = plan, limit = plan.limit, confirmed = plan.confirmed}
    reason = gear_changed(request)
    if reason then stop(reason); return end
    reset_set(plan)
    clear_progress()
    job, pending_gear = nil, request
    if not request.confirmed and (layout.confirm_always or layout.confirm_combat ~= false) then
        prompt_gear(request, time, "notice")
    else
        queue_gear(request, time, "notice")
    end
end

local function gear_ready(fighting, polling, time)
    local request = pending_gear
    if polling and not request then return false end
    if request then
        local reason = gear_changed(request)
        if reason then release_gear(reason); notify(reason_text(reason)); return false end
        request.probe = time + 0.2
        if request.combat_start then
            if fighting then gear_wait(request, time); return false end
            diagnostic(request, "queue_ready")
            request.combat_start = nil
            return true
        end
        if polling then
            gear_prompt(request, fighting)
            return false
        end
        -- A lost or hidden prompt cannot authorize a second click.
        local popup = ui.GetFrame(notice_name)
        if notice ~= request.notice or not notice.w or not popup or popup:IsVisible() == 0 then
            release_gear("prompt_lost")
            return false
        end
        request.confirmed = true
        diagnostic(request, "confirm")
        if not fighting then return true end
    else
        local confirm = layout.confirm_always or (fighting and layout.confirm_combat ~= false)
        if not confirm and not fighting then return true end
        request = {mode = "manual_gear", line = quickslot.GetActiveWeaponLine(), worn = {}, probe = time + 0.2}
        if request.line == nil then notify(reason_text("line")); return false end
        for _, slot in ipairs(slots) do
            if not prefs.skip[slot] then
                local id = worn(slot)
                if not id then notify(reason_text("wait")); return false end
                request.worn[slot] = id
            end
        end
        hide_surface(settings_name)
        menu, pending_gear = nil, request
        if confirm then
            prompt_gear(request, time, fighting)
            return false
        end
    end
    queue_gear(request, time, fighting)
    return false
end

local function begin(full, use_animus, command, polling)
    if job then return end
    auto = nil
    local time = now()
    local rejected = pending_gear and pending_gear.rejected
    if rejected and rejected.record == recovery and zone and zone.map == session.GetMapName()
        and rejected.line == quickslot.GetActiveWeaponLine() and session.GetEquipItemList()
        and worn(rejected.steps[1].slot) == "" and not state_error(true) then
        recover_late(rejected)
        return
    end
    if pending_gear then
        if command ~= "gear" then
            release_gear("other_action")
        elseif time >= pending_gear.expires then
            if pending_gear.combat_start then
                release_gear("combat_limit")
                notify(reason_text("combat_limit"))
            else release_gear("expired") end
            return
        elseif not polling and pending_gear.combat_start then
            release_gear("user")
            notify(t("全身着脱の予約を取り消しました", "Canceled queued gear swap"))
            return
        end
    end
    local normal, restore = command == "returnNormal", command == "recover"
    local manual_neck = command == "neck" and use_animus and not full
    local reason, fighting = state_error(command == "gear" or manual_neck)
    local selected_animus
    if use_animus and not full and (not reason or reason == "combat" or reason == "conflict") then
        local id, current = worn("NECK")
        if id == "" or (id and object(current) and not is_animus(current)) then
            local err
            selected_animus, err = select_neck(true)
            if not selected_animus then
                if recovery then reconcile() end
                necklace_notice(err)
                return
            end
        end
    end
    local retrying = pending_gear and rejected and rejected.record == recovery
    if broken or (recovery and not retrying) then release_gear("recovery") end
    if broken then
        notify(t("復元記録を確認してください", "Check recovery data"), "red", true)
        return
    end
    if reason then
        release_gear(reason)
        if retrying then notify(reason_text(reason)) else stop(reason) end
        return
    end
    if recovery and not retrying then
        reconcile()
        if observe_until then notify(t("装備の反映を確認中です", "Waiting for equipment update")); return end
        if recovery and not restore then
            if pending_regular() then
                if not normal then
                    ui.SysMsg(t("右クリック → 通常のネックレスに戻す", "Right-click and select Equip regular necklace."))
                    return
                end
                restore = true
            else
                ui.SysMsg(t("右クリック → 復元する", "Right-click and select Restore gear."))
                return
            end
        end
    end
    if command == "gear" and not gear_ready(gear_combat(fighting, time), polling, time) then return end
    local plan, err
    if restore then
        if not recovery then notify(t("未復帰の装備はありません", "No missing equipment")); return end
        plan, err = plan_restore(normal)
    else
        plan, err = plan_swap(full, use_animus, command, selected_animus)
    end
    if not plan then release_gear("unavailable"); notify(err); return end
    plan.manual_neck = manual_neck
    plan.can_restore = full or restore
    plan.can_pause = plan.can_restore or (use_animus and not manual_neck)
    -- A saved recovery can belong to an earlier session with another active line.
    plan.line = quickslot.GetActiveWeaponLine()
    if plan.sets then
        local ok, ready = protected_call(function() return prepare_sets(plan) end)
        if not ok then log_error("gear/prepare_sets", ready) end
        if not ok or not ready then
            release_gear("selector")
            reset_set(plan)
            ui.SysMsg("[VS] " .. reason_text("selector"))
            if not restore then return end
            -- Recovery never strips gear. Still return the other items if F1 is unavailable.
            local other = {}
            for _, action in ipairs(plan.steps) do
                if not action.set then other[#other + 1] = action end
            end
            if #other == 0 then return end
            plan.steps, plan.previous_set = other, nil
        end
    end
    if not restore and next(plan.record.original) then
        if not save("recovery", plan.record) then release_gear("record_write"); return end
        recovery = plan.record
    end
    if pending_gear then
        plan.trace = pending_gear.trace
        plan.confirmed, plan.limit = pending_gear.confirmed, pending_gear.limit
        plan.reattempt = retrying and true or false
        release_gear()
    end
    hide_surface(settings_name)
    menu = nil
    plan.index, job = 1, plan
    plan.mode = command == "gear" and "manual_gear" or command == "neck" and "manual_neck"
        or command or full and (use_animus and "auto_gear_animus" or "auto_gear") or "auto_neck"
    diagnostic(plan, "start", plan.reattempt and "retry=1 source=notice" or plan.manual_gear and "source=clear" or nil)
    step()
end

local function report_error(source, err)
    local fresh = log_error(source, err)
    release_gear("exception")
    diagnostic(job, "stop", "reason=exception missing=unknown")
    reset_set(job)
    job, auto = nil, nil
    clear_progress()
    if fresh then
        ui.SysMsg(t("VS の処理を中断しました。装備を確認してください。",
            "VakarineSwitch stopped. Check your gear."))
    end
end

local function toggle(key)
    if not prefs[key] and conflict(key == "pot") then
        ui.SysMsg("[VS] " .. conflict(key == "pot") .. t(" を先に OFF にしてください。", " must be disabled first."))
        return
    end
    prefs[key] = not prefs[key]
    if auto and not prefs[key] then
        if key == "gearAuto" then auto.full = false end
        if key == "neckAuto" then auto.neck = false end
        if not auto.full and not auto.neck then auto = nil end
    end
    if not save("settings", prefs) and prefs[key] then prefs[key] = false end
    paint_bar()
end

function VAKARINESWITCH_CLICK(frame, ctrl)
    if not prefs or cid ~= identity() or leaving then return end
    local key = ctrl:GetName()
    if key == "gear" or key == "neck" then
        manual_face(key, "over")
        local ok, err = protected_call(function() begin(key == "gear", key == "neck", key) end)
        if not ok then report_error("click/" .. key, err) end
        sync_manual_face()
    elseif key == "gearAuto" or key == "neckAuto" or key == "pot" then
        release_gear("other_action")
        if key == "pot" then manual_face(key, "over") end
        toggle(key)
    end
end

-- Keep only plain values while the panel is open. Item and control objects
-- may no longer be valid after changing equipment or visiting the barracks.
local function item_view(e)
    local obj = object(e)
    if not obj then return end
    local name, icon = prop(obj, "Name", ""), prop(obj, "Icon", "")
    local ok, translated = pcall(function() return dic.getTranslatedStr(name) end)
    if ok and type(translated) == "string" and translated ~= "" then name = translated end
    if GET_ITEM_ICON_IMAGE then
        local read, image_name = pcall(GET_ITEM_ICON_IMAGE, obj)
        if read and image_name and image_name ~= "" then icon = image_name end
    end
    return {name = name ~= "" and name ~= "None" and name or t("名称不明", "Unknown item"),
        icon = icon ~= "" and icon ~= "None" and icon or "unknown_item"}
end

local function read_menu()
    local view = {mode = "loading", items = {}}
    if not zone or not zone.started or job or leaving or not session.GetEquipItemList() then return view end
    local id, current = worn("NECK")
    if not id or id ~= "" and not object(current) then return view end
    view = regular_choice(true)
    view.worn = id
    if id ~= "" then
        view.current = item_view(current)
        view.regular = not is_animus(current)
    end
    if view.equipped then view.selected = view.current end
    for _, entry in ipairs(view.items) do
        entry.item = item_view(session.GetInvItemByGuid(entry.id))
        if entry.id == view.id then view.selected = entry.item end
    end
    if prefs.normal and view.mode == "missing" then
        view.selected = item_view(session.GetInvItemByGuid(prefs.normal))
        if view.selected then view.mode = "unusable" end
    end
    if recovery then
        local missing = missing_slots()
        if #missing > 0 then
            view.missing = missing_summary(missing, true)
            view.detailed = other_wrist[missing[1]] and #missing > 1
            view.return_only = pending_regular()
        end
    end
    return view
end

local function update_menu()
    local ok, view = protected_call(read_menu)
    if not ok then
        log_error("settings/necklace", view)
        view = {mode = "loading", items = {}}
    end
    menu.view, menu.page = view, 1
end

function VAKARINESWITCH_ROW_HOVER(parent, ctrl, state)
    ctrl:SetSkinName(state == "on" and "context_select" or "None")
end

local function menu_controls(panel)
    -- Reuse existing controls, including the one handling the current click.
    for i = 0, panel:GetChildCount() - 1 do panel:GetChildByIndex(i):ShowWindow(0) end
    local c = {}
    local function make(kind, key, x, y, w, h)
        local field = control(panel, kind, key, px(x), px(y), px(w), px(h))
        fit(field, x, y, w, h)
        field:ShowWindow(1)
        return field
    end
    function c.text(key, x, y, w, text, tone, size)
        local label = make("richtext", key, x, y, w, 18)
        label:EnableHitTest(0)
        label:SetText("{ol}{s" .. px(size or 13) .. "}{#" .. (tone or "FFFFFF") .. "}" .. text)
        label:AdjustFontSizeByWidth(px(w))
    end
    function c.pic(key, x, y, w, h, sprite, tone)
        local p = make("picture", key, x, y, w, h)
        image(p, sprite, tone or "FFFFFFFF", false)
        fit(p, x, y, w, h)
        return p
    end
    function c.box(key, x, y, w, h, tone)
        return c.pic(key, x, y, w, h, "fullwhite", tone)
    end
    function c.row(key, x, y, w, h)
        -- A zero-alpha fullwhite picture can still render opaque in this client.
        local row = make("button", key, x, y, w, h)
        row:SetSkinName("None")
        row:SetText("")
        row:EnableHitTest(1)
        row:SetEventScript(ui.LBUTTONUP, "VAKARINESWITCH_OPTION")
        row:SetEventScript(ui.MOUSEON, "VAKARINESWITCH_ROW_HOVER")
        row:SetEventScriptArgString(ui.MOUSEON, "on")
        row:SetEventScript(ui.MOUSEOFF, "VAKARINESWITCH_ROW_HOVER")
        row:SetEventScriptArgString(ui.MOUSEOFF, "off")
        return row
    end
    function c.button(key, x, y, w, text, enabled)
        local b = make("button", key, x, y, w, 25)
        b:SetSkinName("test_gray_button")
        b:SetText("{ol}{s" .. px(12) .. "}" .. (enabled and "{#FFFFFF}" or "{#A5ABB2}") .. text)
        b:SetEnable(enabled and 1 or 0)
        b:SetEventScript(ui.LBUTTONUP, "VAKARINESWITCH_OPTION")
        menu.enabled[key] = enabled
    end
    function c.icon(key, x, y, size, item)
        c.box(key .. "Bg", x, y, size, size, item and "FFE7E1D1" or "FF4B5157")
        c.pic(key, x + 1, y + 1, size - 2, size - 2, item and item.icon or "unknown_item")
    end
    function c.section(key, y, h)
        local opened = menu.section == key
        local button = c.row(key, 7, y, 306, h)
        c.box(key .. "Line", 10, y + h - 1, 300, 1, "76BFA47A")
        c.pic(key .. "Arrow", 293, y + math.floor((h - 12) / 2), 12, 12,
            opened and "guild_arrow_down" or "grey_arrow_right")
        return button
    end
    function c.switch(key, x, y, caption, on, tip, width)
        width = width or 150
        c.row(key, x, y, width, 30):SetTextTooltip(tip)
        c.text(key .. "Label", x + 4, y + 6, width - 78, caption, "FFFFFF", jp and 14 or 12)
        local track = make("checkbox", key .. "Track", x + width - 72, y + 4, 38, 22)
        track:SetSkinName("skillability_trait_switch")
        track:EnableHitTest(0)
        track:SetCheck(on and 1 or 0)
        c.text(key .. "State", x + width - 30, y + 6, 30, on and "ON" or "OFF", on and "99EDB4" or "D6DDE1")
    end
    function c.sizes()
        local labels = jp and {"小", "標準", "大"} or {"Small", "Standard", "Large"}
        local i = layout.ui_scale == scales[1] and 1 or layout.ui_scale == scales[3] and 3 or 2
        menu.resize = {}
        local function zoom(key, x, target, sprite, fallback, caption)
            if not scales[target] then return end
            menu.resize[key] = scales[target]
            local b = c.row(key, x, 2, 28, 25)
            local exists = ui.IsImageExist and ui.IsImageExist(sprite)
            local n = px(20)
            if exists and exists ~= 0 then
                b:SetText("{img " .. sprite .. " " .. n .. " " .. n .. "}")
            else
                b:SetText("{ol}{s" .. px(15) .. "}" .. fallback)
            end
            b:SetTextTooltip(caption .. "  " .. labels[i] .. " → " .. labels[target]
                .. t("{nl}全キャラクター共通", "{nl}Shared by all characters"))
        end
        zoom("smaller", 223, i - 1, "btn_worldmap_zoomout", "−", t("縮小", "Zoom out"))
        zoom("larger", 254, i + 1, "btn_worldmap_zoomin", "+", t("拡大", "Zoom in"))
    end
    return c
end

local function draw_necklaces(c, y)
    local view = menu.view
    local labels = {
        none = t("所持品に候補なし", "No candidates in inventory"),
        tie = t("必要Lvが同じです", "Highest required levels match"),
        unknown = t("必要Lvを比較できません", "Cannot compare required levels"),
        missing = t("登録品が見つかりません", "Registered item not found"),
        loading = t("読み込み中", "Loading")
    }
    local title = view.selected and view.selected.name or labels[view.mode] or labels.loading
    local needs_pin = view.mode == "tie" or view.mode == "unknown"
    local pinned = prefs.normal ~= nil
    local method, tone = t("未登録", "Unregistered"), "C5CDD2"
    if pinned then
        method, tone = t("手動登録", "Manual"), "FFDA89"
        if view.mode == "unusable" then method = t("使用不可", "Unavailable") end
    elseif view.mode == "auto" then method, tone = t("自動選択", "Auto"), "86E8EF"
    elseif needs_pin then method, tone = t("要登録", "Register"), "FFBA89" end
    c.section("necklaces", y, 43):SetTextTooltip(title)
    c.icon("registeredIcon", 13, y + 6, 30, view.selected)
    c.text("regularLabel", 49, y + 3, 105, t("通常のネックレス", "Regular necklace"), "D8E0E6")
    if pinned then
        c.box("bookmark", 158, y + 6, 9, 10, "FFFFDA89")
        c.box("bookmarkL", 158, y + 16, 3, 2, "FFFFDA89")
        c.box("bookmarkR", 164, y + 16, 3, 2, "FFFFDA89")
    elseif view.mode == "auto" then
        c.pic("automatic", 155, y + 4, 14, 14, "ps_icon_refresh", "FF86E8EF")
    end
    c.text("method", 171, y + 3, 68, method, tone)
    local count = #view.items
    if count > 1 then
        c.text("count", 240, y + 3, 51, string.format(t("候補%d個", "%d items"), count), "D0D9E0", 11)
    end
    c.text("registered", 49, y + 20, 239, title, view.selected and "FFFFFF" or "D0D9E0", 13)
    y = y + 46
    if menu.section ~= "necklaces" then return y end
    local per_page = 4
    local first = (menu.page - 1) * per_page + 1
    for i = first, math.min(count, first + per_page - 1) do
        local entry, key = view.items[i], "candidate" .. (i - first + 1)
        local picked = entry.id == view.id
        if picked then c.pic(key .. "Check", 12, y + 4, 16, 16, "f1_settings_check") end
        c.icon(key .. "Icon", 33, y + 1, 21, entry.item)
        c.text(key, 60, y + 3, 165, entry.item and entry.item.name or labels.loading)
        c.text(key .. "Level", 230, y + 3, 80, t("必要Lv ", "Req. Lv ") .. (entry.level or "?"), "CBD6DC")
        y = y + 24
    end
    local pages = math.ceil(count / per_page)
    if pages > 1 then
        c.button("prev", 84, y, 40, "<", menu.page > 1)
        c.text("page", 143, y + 4, 54, menu.page .. " / " .. pages)
        c.button("next", 196, y, 40, ">", menu.page < pages)
        y = y + 27
    end
    c.button("register", 8, y, 196, t("装着中のネックレスを登録", "Register equipped necklace"),
        view.regular and view.worn ~= prefs.normal and not view.return_only)
    c.button("forget", 208, y, 104, t("登録解除", "Unregister"), pinned and not view.return_only)
    return y + 30
end

local function draw_slots(c, y)
    local count = 0
    for _, slot in ipairs(slots) do if not prefs.skip[slot] then count = count + 1 end end
    c.section("slots", y, 29):SetTextTooltip(t("チェックした部位を着脱します", "Checked slots are re-equipped"))
    c.text("slotLabel", 15, y + 6, 192, t("全身着脱の対象", "Full gear slots"), "FFFFFF", 13)
    c.text("slotCount", 231, y + 6, 56, count .. " / " .. #slots, "D8E0E6")
    y = y + 32
    if menu.section ~= "slots" then return y end
    for _, group in ipairs({{t("武器", "Weapons"), 1, 4}, {t("防具", "Armor"), 5, 10},
        {t("装飾品", "Accessories"), 11, 13}}) do
        c.text("group" .. group[2], 13, y, 160, group[1], "A4BBCB")
        y = y + 18
        -- Keep the main and off-hand members of each weapon set side by side.
        local cols = group[2] == 1 and 2 or 3
        local stride = math.floor(303 / cols)
        for i = group[2], group[3] do
            local slot, name = slots[i], names[slots[i]]
            local col = (i - group[2]) % cols
            local x = 9 + col * stride
            local on = not prefs.skip[slot]
            c.row(slot, x, y, stride - 1, 23)
            c.pic(slot .. "Check", x + 3, y + 3, 17, 17, on and "hero_btn_check_on" or "hero_btn_check_off")
            c.text(slot .. "Label", x + 23, y + 3, stride - 25, t(name[1], name[2]), on and "FFFFFF" or "ADB3B8")
            if col == cols - 1 or i == group[3] then y = y + 24 end
        end
        y = y + 3
    end
    return y
end

local function show_settings()
    local panel = surface(settings_name, true)
    local c, view = menu_controls(panel), menu.view
    menu.enabled = {}
    -- The notice frame has no frame drawing. Keep the skin behind the controls.
    local bg = control(panel, "groupbox", "background", 0, 0, 320, 170)
    bg:EnableDrawFrame(1)
    bg:EnableScrollBar(0)
    bg:EnableHitTest(0)
    bg:SetSkinName("blackbox_op_80")
    bg:ShowWindow(1)
    c.box("headerLine", 14, 27, 292, 1, "68D0C8B6")
    c.text("header", 10, 5, 210, "VakarineSwitch", "B9D9EF", 15)
    c.sizes()
    c.button("close", 285, 2, 28, "X", true)
    local _, height = screen_size()
    local extra = menu.section == "slots" and 183 or menu.section == "necklaces" and 153 or 0
    local y, padding = 30, 6
    if view.missing then
        local compact = view.detailed and height and px(y + 62 + 46 + 32 + extra + padding) > height
        local button = compact and 225 or 191
        local width = compact and 210 or view.detailed and 296 or 176
        c.box("warningBg", 7, y, 306, 29, "FF792729")
        c.text("warning", 12, y + 6, width, compact and view.missing or t("未復帰　", "Missing  ") .. view.missing)
        if view.detailed and not compact then y = y + 30 end
        c.button("recover", button, y + 2, 311 - button, t("復元する", compact and "Restore" or "Restore gear"), not view.return_only)
        y = y + 32
    end
    local current = view.current and view.current.name
        or (view.worn == "" and t("未装着", "Empty") or t("読み込み中", "Loading"))
    local wide = #current - select(2, current:gsub("[\128-\191]", "")) > (jp and 8 or 15)
    -- On short screens give the open detail list priority over the equipment
    -- summary. Keep the recovery warning and both section headers accessible.
    local summary = wide and 67 or 41
    if not height or extra == 0 or px(y + summary + 46 + 32 + extra + 30 + padding) <= height then
        c.icon("currentIcon", 13, y + 4, 30, view.current)
        c.text("wornLabel", 49, y + 1, 104, t("装着中", "Equipped"), "C5CDD2")
        c.text("current", 49, y + 18, wide and 260 or 109, current, "FFFFFF", 13)
        local can_return = view.id and view.selected and not view.regular and (not view.missing or view.return_only) and not broken
        c.button("returnNormal", wide and 8 or 161, y + (wide and 38 or 6), wide and 304 or 151,
            view.regular and t("通常のネックレス装着中", "Regular equipped")
                or t("通常のネックレスに戻す", "Equip regular necklace"), can_return)
        y = y + summary
    end
    y = draw_necklaces(c, y)
    y = draw_slots(c, y)
    -- Keep both choices reachable together when the detail lists are closed.
    if not height or px(y + 60 + padding) <= height then
        c.switch("confirm_always", 7, y, t("全身着脱を毎回確認", "Always confirm gear swaps"),
            layout.confirm_always, t("全キャラクター共通。3秒以内に鎧をもう一度押すと確定します",
                "All characters. Click the armor button again within 3 seconds to confirm."), 306)
        y = y + 30
        if not layout.confirm_always then
            c.switch("confirm_combat", 7, y, t("戦闘中のみ確認", "Confirm only in combat"),
                layout.confirm_combat ~= false, t("全キャラクター共通。戦闘中は3秒以内に鎧をもう一度押すと解除後に全身着脱します",
                    "All characters. In combat, click armor again within 3 seconds to re-equip after combat."), 306)
            y = y + 30
        end
    end
    if not height or px(y + 30 + padding) <= height then
        c.switch("lock", 7, y, t("位置固定", "Lock bar"), layout.lock,
            t("全キャラクター共通", "Shared by all characters"))
        c.switch("sound", 163, y, t("成功音", "Sound"), prefs.sound,
            t("ON にすると成功音を1回再生します", "Turn on to preview the sound once"))
        y = y + 30
    end
    if not height or px(y + 30 + padding) <= height then
        c.switch("diagnostics", 7, y, t("診断ログ（全キャラ共通）", "Diagnostic log (all characters)"),
            layout.log_opt_in == true, t("ON にすると着脱・戦闘解除待ち・復元の結果とエラーを記録します（初期 OFF）",
                "Log gear swaps, combat waits, recovery and errors for all characters. Off by default."), 306)
        y = y + 30
    end
    local h = px(y + padding)
    panel:Resize(px(320), h)
    local top = px(28)
    place(bg, 0, top, px(320), h - top)
    near_bar(panel, bar:GetX(), h, false)
    panel:ShowWindow(1)
    place_notice()
end

local function refresh_settings()
    if not menu then return end
    local ok, err = protected_call(function()
        update_menu()
        show_settings()
    end)
    if not ok then
        log_error("settings/draw", err)
        hide_surface(settings_name)
        menu = nil
    end
end

function VAKARINESWITCH_SETTINGS()
    if not prefs or leaving or cid ~= identity() then return end
    release_gear("settings")
    -- A child and the bar can both receive the same right-button press.
    local time = now()
    if last_settings_press and time >= last_settings_press and time - last_settings_press < 0.12 then return end
    last_settings_press = time
    local panel = ui.GetFrame(settings_name)
    if panel and panel:IsVisible() == 1 then
        menu = nil
        hide_surface(settings_name)
    elseif not job then
        menu = {}
        refresh_settings()
    end
end

-- Restoring the HUD is independent of travel, queued swaps and recovery.
local function refresh_bar()
    layout_icons()
    position()
    paint_bar()
    last_label, next_hp = nil, 0
    if zone and zone.started then refresh_hp() else display_hp(nil) end
    bar:ShowWindow(1)
    place_settings()
    if notice then
        notice.w = nil
        place_notice()
    end
end

local function option_action(key)
    if not menu then return end
    if key == "close" then menu = nil; hide_surface(settings_name); return end
    if job then return end
    if menu.resize[key] then
        local old = layout.ui_scale
        layout.ui_scale = menu.resize[key]
        if not save("layout", layout) then layout.ui_scale = old; return end
        refresh_bar()
        show_settings()
        return
    end
    if key == "necklaces" or key == "slots" then
        if menu.section == key then menu.section = nil else menu.section = key end
        menu.page = 1
        show_settings()
        return
    elseif key == "prev" or key == "next" then
        if not menu.enabled[key] then return end
        menu.page = menu.page + (key == "next" and 1 or -1)
        show_settings()
        return
    elseif key == "returnNormal" or key == "recover" then
        if not menu.enabled[key] then return end
        if key == "returnNormal" then
            local shown = menu.view
            update_menu()
            if not menu.view.selected or menu.view.id ~= shown.id or menu.view.worn ~= shown.worn then
                show_settings()
                ui.SysMsg(t("ネックレスの候補が変わりました。再確認してください。",
                    "Necklace selection changed. Check the updated list."))
                return
            end
        end
        menu = nil
        hide_surface(settings_name)
        begin(false, false, key)
        return
    elseif key == "diagnostics" then
        -- A failed attempt to opt in must not log the save failure itself.
        local updated = {}
        for field, value in pairs(layout) do updated[field] = value end
        updated.log_opt_in = not layout.log_opt_in
        if save("layout", updated) then layout = updated end
        show_settings()
        return
    elseif key == "lock" or key == "confirm_always" or key == "confirm_combat" then
        if key == "confirm_combat" and layout.confirm_always then return end
        local old = layout[key]
        if key == "confirm_combat" then layout[key] = old == false
        else layout[key] = not old end
        if not save("layout", layout) then layout[key] = old end
        if key == "lock" then paint_bar() end
        show_settings()
        return
    end
    local target, field, value
    if key == "sound" then
        target, field, value = prefs, "sound", not prefs.sound
    elseif key == "register" or key == "forget" then
        if not menu.enabled[key] then return end
        target, field = prefs, "normal"
        if key == "register" then
            local id, e = worn("NECK")
            if not valid_id(id) or id ~= menu.view.worn or is_animus(e) or not object(e) then
                ui.SysMsg(t("装着中のネックレスを確認してください。", "Check the equipped necklace."))
                refresh_settings()
                return
            end
            value = id
        end
    elseif names[key] and menu.section == "slots" then
        target, field, value = prefs.skip, key, not prefs.skip[key]
    else return end
    local old = target[field]
    target[field] = value
    if not save("settings", prefs) then
        target[field] = old
    elseif key == "sound" and value then
        play_success()
    end
    if field == "normal" then update_menu() end
    show_settings()
end

function VAKARINESWITCH_OPTION(frame, ctrl)
    if not prefs or cid ~= identity() or leaving then return end
    local key = ctrl:GetName()
    local ok, err = protected_call(function() option_action(key) end)
    if not ok then
        if key == "returnNormal" or key == "recover" then report_error("option/" .. key, err)
        else log_error("option/" .. key, err) end
    end
end

-- Use map metadata, never a hard-coded map number or a per-raid policy.
local function map_info()
    local name = session.GetMapName()
    if not name or name == "" or name == "None" then return end
    local m = GetClass("Map", name)
    if not m then return end
    local kind = m.MapType
    if kind == "City" or kind == "Field" then return {map = name, kind = "outside"} end
    if kind == "Instance" then
        local keywords = ";" .. prop(m, "Keyword", "") .. ";"
        local raid = keywords:find(";IsRaidField;", 1, true) or keywords:find(";WeeklyBossMap;", 1, true)
            or keywords:find(";FieldBossMap;", 1, true)
        if not raid and GetClassByStrProp then
            local dungeon = GetClassByStrProp("Indun", "MapName", name)
            raid = prop(dungeon, "DungeonType", ""):find("Raid", 1, true)
        end
        if raid then return {map = name, kind = "raid"} end
    end
    return {map = name, kind = "other"}
end

local function depart()
    release_gear("zone")
    start_signal, menu = nil, nil
    if not zone or leaving then return end
    diagnostic(job, "stop", "reason=zone missing=unknown")
    reset_set(job)
    clear_progress()
    auto, job, leaving = nil, nil, true
    travel = {map = zone.map, kind = zone.kind, at = os.time(), clock = now()}
    -- Some loading screens recreate the Lua state. Only a real departure arms a transfer.
    if (prefs.gearAuto or prefs.neckAuto) and cid == identity() then save("travel", travel) end
    hide_surface(settings_name)
end

local function enter_zone(destination)
    release_gear("zone")
    diagnostic(job, "stop", "reason=zone missing=unknown")
    reset_set(job)
    local previous = travel or zone
    if not previous then previous = read_file("travel") end
    if previous and previous.at and (type(previous.at) ~= "number" or type(previous.clock) ~= "number") then previous = nil end
    if previous and previous.at then
        local age = os.time() - previous.at
        local elapsed = now() - previous.clock
        if age < 0 or age > 90 or elapsed < 0 or elapsed > 95 then previous = nil end
        if not save("travel", {consumed = true}) then previous = nil end
    end
    zone, travel, leaving, auto, job, menu = destination, nil, false, nil, nil, nil
    set_count, revenge = 0, 0
    hide_surface(settings_name)
    clear_notice()
    refresh_bar()
    next_scan, next_hp, next_check = 0, 0, 0
    if not previous or previous.map == zone.map or broken or recovery then return end
    local entry = previous.kind == "outside" and zone.kind == "raid"
    local exit = previous.kind == "raid" and zone.kind == "outside"
    if not entry and not exit then return end
    local full, neck = entry and prefs.gearAuto, prefs.neckAuto
    if (full or neck) and not conflict(false) then
        auto = {full = full, neck = neck, tries = 0}
    end
end

local function arrive(msg)
    local id = identity()
    if msg == "GAME_START_3SEC" and not start_signal then
        -- The character or the map class may become available one frame later.
        start_signal = {at = now(), id = id, map = session.GetMapName()}
    end
    local destination = map_info()
    if not id or not destination then return end
    if id ~= cid then load_character(id) end
    if zone and destination.map == zone.map and not leaving then
        refresh_bar()
    else
        enter_zone(destination)
    end
    if start_signal then
        local signal = start_signal
        start_signal = nil
        local map = signal.map
        if not zone.started and (not signal.id or signal.id == id)
            and (not map or map == "" or map == "None" or map == zone.map) then
            zone.started = signal.at
            next_check, next_hp, next_scan = 0, 0, 0
            refresh_settings()
        end
    end
end

local function attempt_auto(time)
    local deadline = zone.started + 5
    if time >= deadline or auto.tries >= 25 then auto = nil; return end
    if auto.next_probe and time < auto.next_probe then return end
    auto.tries, auto.next_probe = auto.tries + 1, time + 0.2
    local reason = state_error()
    if reason == "wait" then return end
    if reason then auto = nil; if reason == "combat" then combat_notice() end; return end
    if not has_items(session.GetEquipItemList():GetGuidList())
        or not has_items(session.GetInvItemList():GetGuidList()) then return end
    local full, neck = auto.full and prefs.gearAuto, auto.neck and prefs.neckAuto
    if neck then
        local id, e = worn("NECK")
        if id == nil or id ~= "" and not object(e) then return end
        if time < deadline - 0.35 then
            if is_animus(e) then
                if (not full or prefs.skip.NECK) and not select_neck(false) then return end
            elseif not select_neck(true) then return end
        end
    end
    auto = nil
    if full or neck then begin(full, neck) end
end

local function tick()
    tick_stage = "watch"
    local time = now()
    if time >= next_watch then
        next_watch = time + 0.25
        local id = identity()
        if not id then
            release_gear("character_change")
            diagnostic(job, "stop", "reason=character_change missing=unknown")
            job = nil
            clear_progress()
            if not start_signal then auto = nil end
            return
        end
        if start_signal or id ~= cid or not zone or (not leaving and session.GetMapName() ~= zone.map) then arrive() end
        if leaving and travel and time > travel.clock + 90 then arrive() end
    end
    if not prefs or not zone or leaving or cid ~= identity() or session.GetMapName() ~= zone.map then
        if pending_gear then release_gear(cid ~= identity() and "character_change" or "zone") end
        return
    end
    if job then
        tick_stage = "gear"
        step()
    elseif pending_gear then
        if time >= pending_gear.probe or time >= pending_gear.expires then
            tick_stage = "manual"
            begin(true, false, "gear", true)
        end
    elseif auto and zone.started then
        tick_stage = "auto"
        attempt_auto(time)
    end
    tick_stage = "bar"
    if notice then
        if notice.extra_until and time >= notice.extra_until then notify(notice.text, "red", true)
        elseif not notice.sticky and time >= notice.until_time then clear_notice()
        else place_notice() end
    end
    if time >= next_check then
        next_check = time + 0.5
        if bar:IsVisible() == 0 then
            refresh_bar()
        elseif not mouse or mouse.IsLBtnPressed() ~= 1 then
            position()
            place_settings()
        end
        if broken and not notice then notify(t("復元記録を確認してください", "Check recovery data"), "red", true) end
        if zone.started and recovery and not job then
            tick_stage = "recovery"
            reconcile()
            tick_stage = "bar"
        end
        if (conflict(false) or conflict(true)) ~= last_conflict then paint_bar() end
    end
    if not zone.started then return end
    if time >= next_scan and not job then
        next_scan = time + 5
        local ok, scanned = protected_call(scan_options)
        if not ok then
            set_count, revenge = 0, 0
            log_error("tick/scan_options", scanned)
        elseif not scanned and time < zone.started + 5 then
            next_scan = time + 0.2
        end
    end
    if time >= next_hp then
        next_hp = time + 0.2
        refresh_hp()
    end
end

function VAKARINESWITCH_TICK()
    local ok, err = protected_call(tick)
    if not ok then report_error("tick/" .. tick_stage, err) end
    sync_manual_face()
    return 1
end

local function on_event(msg)
    if msg == "TAKE_DAMAGE" then
        if zone and not leaving and cid == identity() and session.GetMapName() == zone.map then
            zone.damage_until = now() + 10.25
        end
        return
    end
    if msg == "EQUIP_ITEM_LIST_GET" then
        next_scan, next_check = 0, 0
        if menu and not job and not leaving and cid == identity() then refresh_settings() end
        return
    end
    if msg == "CHANGE_RESOLUTION" then
        if prefs and not leaving and cid == identity() then
            refresh_bar()
            if menu then show_settings() end
        end
        return
    end
    if msg == "MOVE_ZONE" then depart() else arrive(msg) end
end

function VAKARINESWITCH_EVENT(frame, msg)
    local ok, err = protected_call(function() on_event(msg) end)
    if not ok then report_error(msg, err) end
    sync_manual_face()
end

function VAKARINESWITCH_ON_INIT(addon, frame)
    bar = frame
    local ok, country = pcall(function() return option.GetCurrentCountry() end)
    jp = ok and country == "Japanese"
    setup_bar()
    if prefs and zone and not leaving and cid == identity() and zone.map == session.GetMapName() then
        refresh_bar()
    else
        bar:ShowWindow(0)
    end
    for _, msg in ipairs({"GAME_START", "ZONE_ENTER_COMPLETE", "GAME_START_3SEC", "MOVE_ZONE",
        "EQUIP_ITEM_LIST_GET", "CHANGE_RESOLUTION"}) do
        addon:RegisterMsg(msg, "VAKARINESWITCH_EVENT")
    end
    addon:RegisterMsg("TAKE_DAMAGE", "VAKARINESWITCH_EVENT")
    for _, msg in ipairs({"NOTICE_Dm_!", "NOTICE_Dm_information", "NOTICE_Dm_ResBuff", "NOTICE_SCREEN"}) do
        addon:RegisterMsg(msg, "VAKARINESWITCH_LOCK_NOTICE")
    end
    addon:RegisterMsg("BUFF_ADD", "VAKARINESWITCH_BUFF")
    addon:RegisterMsg("BUFF_UPDATE", "VAKARINESWITCH_BUFF")
    local timer = child(bar, "addontimer", "CAddOnTimer")
    timer:EnableHideUpdate(1)
    timer:SetUpdateScript("VAKARINESWITCH_TICK")
    timer:Start(0.05)
end
