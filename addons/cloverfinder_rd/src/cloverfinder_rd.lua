-- SPDX-License-Identifier: GPL-3.0-only
-- Based on Clover Finder v2.0.1 by Toukibi. See LICENSE and README.md.
-- Modified by rinodrops on 2026-12-16: new scan, marker lifecycle and settings migration.
-- Modified by rinodrops on 2026-12-26: two maps and an Addons panel.
-- Modified by rinodrops on 2026-12-26: optional general map markers and scan timing diagnostics.
-- Modified by rinodrops on 2026-12-26: filter followers, inspect nearby classes and handle opaque base objects.
-- Modified by rinodrops on 2026-12-26: recognize numbered doll variants on both maps.
-- Modified by rinodrops on 2026-12-26: exact display name search and map highlights.
-- Modified by rinodrops on 2026-12-26: literal substring and quoted searches from the panel or /finder.
-- Modified by rinodrops on 2026-12-26: rename to ObjectFinder, isolate scan failures and flag legacy addons.
-- Modified by rinodrops on 2027-01-02: customizable marker colors and paired minimap samples.
local NAME, VERSION = "ObjectFinder", "v2.1.0"
local ID = "cloverfinder_rd"
local SETTINGS, LEGACY = "../addons/cloverfinder_rd/setting.json", "../addons/cloverfinder/setting.json"
local INTERVAL, RADIUS, MAP_RADIUS = 0.25, 200, 700
local acutil, json, settings, read_only
local tracked, preview, next_scan, next_wide, zone = {}, nil, 0, 0, nil
local stats, quiet, paused = {}, false, nil
-- A failed nearby scan cannot establish that an already announced enemy left.
local notified = {}
local order = {"gold", "silver", "blue", "red", "elite", "challenge"}
-- Priority, overhead icon, background, English/Japanese/Korean label and map border.
local types = {
  gold      = {1, "icon_item_jewelrybox", "gacha_01", "Gold", "金色", "금색", "FFFFC338"},
  silver    = {2, "icon_item_jewelrybox", "gacha_02", "Silver", "銀色", "은색", "FFDAEAFA"},
  blue      = {3, "icon_expup_total", "gacha_01", "Blue", "青色", "파란색", "FF58CAFF"},
  red       = {4, "icon_state_medium", "gacha_03", "Red", "赤色", "빨간색", "FFFF5965"},
  elite     = {5, "icon_fieldboss", "gacha_03", "Elite", "エリート", "엘리트", "FFFF9849"},
  challenge = {6, "minimap_indun", "gacha_03", "Challenge", "チャレンジ", "챌린지", "FFCD96FF"}
}
local buffs = {
  [5028] = types.silver, [5079] = types.blue, [5086] = types.red,
  [5087] = types.elite, [5105] = types.challenge
}

-- General categories are opt-in and never generate sound, overhead marks or chat.
local categories = {"monster", "boss", "npc", "crystal", "chest", "item", "player"}
local styles = {
  monster = {color="FFFF6361", size=7, label={"Monsters", "通常モンスター", "일반 몬스터"}},
  boss = {color="FFFF9A54", size=17, icon="icon_fieldboss", label={"Bosses", "ボス", "보스"}},
  npc = {color="FFFFDF78", size=8, label={"NPCs", "NPC", "NPC"}},
  crystal = {color="FFD592FF", size=9, label={"Root crystals", "ルーツクリスタル", "나무뿌리 수정"}},
  chest = {color="FF68F7C5", size=15, icon="icon_item_jewelrybox", label={"Chests", "宝箱", "보물 상자"}},
  item = {color="FFF2F5F7", size=6, label={"Drops", "ドロップ品", "드롭 아이템"}},
  player = {color="FF58C6FF", size=7, label={"Other players", "他プレイヤー", "다른 플레이어"}}
}
local general = {}
local followers = {active = {}}
-- The active search lives only in memory. The edit control owns the unsubmitted text.
local query
local page, previous_page = "special", "special"
local highlight = "FF49FFEC"
local palette, poll_palette, finish_palette

local function parse_rgb(text)
  if type(text) ~= "string" then return end
  local rgb = text:match("^#?(%x%x%x%x%x%x)$")
  if rgb then return rgb:upper() end
end

local function default_rgb(key)
  return (styles[key] and styles[key].color or types[key][7]):sub(3)
end

local function marker_tone(key)
  if palette and palette.key == key then return palette.tone end
  return "FF" .. settings["color_" .. key]
end

local function general_enabled()
  for _, key in ipairs(categories) do
    if settings["map_" .. key] then return true end
  end
  return false
end

local function say(message)
  CHAT_SYSTEM("[" .. NAME .. "] " .. message)
end

local function defaults()
  local country = option and option.GetCurrentCountry and option.GetCurrentCountry()
  local result = {
    Enabled = true, Lang = country == "Japanese" and "jp" or country == "Korean" and "kr" or "en",
    UsePartyChat = false, Minimap = true, AreaMap = true, Sound = true, Overhead = true,
    Size = 115, FinderVersion = 2
  }
  for _, key in ipairs(order) do
    result["alert_" .. key], result["map_" .. key] = true, true
    result["color_" .. key] = default_rgb(key)
  end
  for _, key in ipairs(categories) do
    result["map_" .. key], result["blink_" .. key] = false, false
    result["color_" .. key] = default_rgb(key)
  end
  return result
end

local function read_file(path)
  local file, err, code = io.open(path, "rb")
  if not file then
    if code == 2 then return nil end
    error(err or "Cannot open settings")
  end
  local raw = file:read("*a")
  file:close()
  assert(raw and #raw <= 1048576, "Invalid settings size")
  return raw
end

local function decode(raw)
  if not raw then return end
  assert(raw:match("^%s*{"), "Expected a settings object")
  local data = json.decode(raw)
  assert(type(data) == "table", "Invalid settings")
  return data
end

local function write_file(path, raw)
  local file = assert(io.open(path, "wb"))
  local ok = file:write(raw)
  local closed = file:close()
  assert(ok and closed and read_file(path) == raw, "Settings write failed")
end

-- Stage and verify a complete file before replacing the last known good copy on Windows.
local function persist(value)
  local raw = json.encode(value)
  assert(#raw <= 1048576, "Settings too large")
  local previous = read_file(SETTINGS)
  local prior = decode(previous)
  local tmp, backup = SETTINGS .. ".tmp", SETTINGS .. ".bak"
  if prior and not prior.FinderVersion and not read_file(SETTINGS .. ".v1.bak") then
    write_file(SETTINGS .. ".v1.bak", previous)
  end
  write_file(tmp, raw)
  if previous then
    if read_file(backup) then assert(os.remove(backup)) end
    assert(os.rename(SETTINGS, backup))
  end
  if not os.rename(tmp, SETTINGS) then
    if previous then assert(os.rename(backup, SETTINGS)) end
    error("Could not replace settings")
  end
end

local function save(value)
  if read_only or not pcall(persist, value) then
    say("Could not save settings. Check addons/cloverfinder_rd/setting.json.")
    return false
  end
  settings = value
  return true
end

local function load_settings()
  settings, read_only = defaults(), false
  local ok, data, migrate = pcall(function()
    local raw = read_file(SETTINGS)
    if raw then return decode(raw), false end
    assert(not read_file(SETTINGS .. ".bak"), "Restore the previous settings backup")
    return decode(read_file(LEGACY)), true
  end)
  if not ok then
    read_only = true
    say("Invalid or unreadable settings. Party alerts and saving are disabled.")
    return
  end
  for key, value in pairs(data or {}) do
    if not migrate or key == "Enabled" or key == "UsePartyChat" or key == "Lang" then
      if settings[key] and key:match("^color_") then
        settings[key] = parse_rgb(value) or settings[key]
      elseif settings[key] == nil or type(settings[key]) == type(value) then
        settings[key] = value
      end
    end
  end
  if settings.Lang == "ja" then settings.Lang = "jp" end
  if settings.Lang ~= "jp" and settings.Lang ~= "en" and settings.Lang ~= "kr" then
    settings.Lang = defaults().Lang
  end
  if settings.Size ~= 100 and settings.Size ~= 115 and settings.Size ~= 130 then settings.Size = 115 end
  settings.FinderVersion = 2
  if migrate then save(settings) end
end

local function lang()
  return settings.Lang == "jp" and 5 or settings.Lang == "kr" and 6 or 4
end

local function remove_marker(entry)
  if not entry or not entry.frame then return end
  local name = entry.frame
  entry.frame = nil
  if ui.GetFrame(name) then ui.DestroyFrame(name) end
end

local function report_error(err)
  stats.errors = stats.errors + 1
  stats.lastError = tostring(err)
  if stats.errors == 1 then say("Scan error. Use /finder status for details.") end
end

local function place_marker(entry, handle, kind, suffix)
  local name = "cloverfinder_rd_mark_" .. suffix
  entry.frame = name
  local frame = ui.GetFrame(name) or ui.CreateNewFrame("hair_gacha_popup", name, 0)
  if not frame then return false end
  local icon = GET_CHILD_RECURSIVELY(frame, "itemimg")
  local bg = GET_CHILD_RECURSIVELY(frame, "itembgimg")
  local bonus = GET_CHILD_RECURSIVELY(frame, "bonusimg")
  if not icon or not bg then
    remove_marker(entry)
    return false
  end
  if bonus then bonus:ShowWindow(0) end
  frame:EnableHitTest(0)
  icon:SetImage(kind[2])
  bg:SetImage(kind[3])
  icon:SetColorTone("CCFFFFFF")
  bg:SetColorTone("CCFFFFFF")
  frame:ShowWindow(1)
  FRAME_AUTO_POS_TO_OBJ(frame, handle, -frame:GetWidth() / 2, -150, 3, 1)
  return true
end

local function find_buff(handle)
  local count = info.GetBuffCount(handle) or 0
  local best
  for i = 0, count - 1 do
    local buff = info.GetBuffIndexed(handle, i)
    if buff then
      local kind = buffs[buff.buffID]
      if kind == types.silver and buff.arg2 == 1 then return types.gold end
      if kind and (not best or kind[1] < best[1]) then best = kind end
    end
  end
  return best
end

local function notify(kind, class_id)
  if settings.Sound then imcSound.PlaySoundEvent("sys_levelup") end
  if quiet or not settings.UsePartyChat then return end
  local monster = GetClassByType("Monster", class_id)
  if not monster or not monster.Name then return end
  local msg = kind[lang()] .. " " .. monster.Name
  if settings.Lang == "jp" then msg = kind[5] .. "の" .. monster.Name .. "を発見！"
  elseif settings.Lang == "kr" then msg = msg .. " 발견!"
  else msg = msg .. " spotted!" end
  ui.Chat("/p " .. msg)
end

-- The client's picture already includes the HUD scale and zoom. Its offset pans with the player.
local destinations = {minimap = "Minimap", map = "AreaMap"}
local drawn = {minimap = {}, map = {}}
local function control(parent, kind, name, x, y, w, h)
  local c = parent:CreateOrGetControl(kind, name, x, y, w, h)
  AUTO_CAST(c)
  c:Resize(w, h)
  c:SetOffset(x, y)
  c:ShowWindow(1)
  return c
end

local function picture(parent, name, image, x, y, w, h, color)
  local c = control(parent, "picture", name, x, y, w, h)
  c:EnableHitTest(0)
  c:SetEnableStretch(1)
  c:SetImage(image)
  c:SetColorTone(color or "FFFFFFFF")
  return c
end

local function drop_pin(frame, prefix)
  if not frame then return end
  for _, suffix in ipairs({"edge", "fill", "icon", "match"}) do
    local name = prefix .. suffix
    if frame:GetChild(name) then frame:RemoveChild(name) end
  end
end

local function clear_map(name)
  local frame = ui.GetFrame(name)
  for prefix in pairs(drawn[name]) do
    drop_pin(frame, prefix)
    drawn[name][prefix] = nil
  end
  local hint = frame and frame:GetChild("ofrd_hint")
  if hint then hint:ShowWindow(0) end
end

local function map_view(name)
  if not settings[destinations[name]] then return end
  local frame = ui.GetFrame(name)
  if not frame or frame:IsVisible() ~= 1 then return end
  local pic = frame:GetChild("map")
  if not pic or pic:GetWidth() < 2 or pic:GetHeight() < 2 then return end
  return {frame = frame, x = pic:GetX(), y = pic:GetY(), w = pic:GetWidth(), h = pic:GetHeight(),
          width = frame:GetWidth(), height = frame:GetHeight(), size = name == "map" and 24 or 18}
end

local function project(view, handle, size)
  local p
  if view.frame:GetName() == "map" then
    local pos, prop = world.GetActorPos(handle), session.GetCurrentMapProp()
    if pos and prop then p = prop:WorldPosToMinimapPos(pos.x, pos.z, view.w, view.h) end
  else
    p = info.GetPositionInMap(handle, view.w, view.h)
  end
  if not p or p.x < 0 or p.y < 0 or p.x >= view.w or p.y >= view.h then return end
  local half = size / 2
  local x = math.floor(view.x + p.x - half + 0.5)
  local y = math.floor(view.y + p.y - half + 0.5)
  if x >= 0 and y >= 0 and x + size <= view.width and y + size <= view.height then
    return x, y
  end
end

-- Share the translated hover name between both maps. Never compare internal class names.
local function display_name(entry)
  if entry.demo then return "TEST" end
  if entry.display then return entry.display end
  local name = entry.title
  if not entry.category then
    local monster = GetClassByType("Monster", entry.class_id)
    name = monster and monster.Name
  end
  if type(name) ~= "string" or name == "" or name == "None" then return end
  if dictionary and dictionary.ReplaceDicIDInCompStr then
    name = dictionary.ReplaceDicIDInCompStr(name)
  end
  if type(name) == "string" and name ~= "" then
    entry.display = name
    return name
  end
end

local function paint_marker(frame, prefix, x, y, size, color, icon, edge)
  picture(frame, prefix .. "edge", "fullwhite", x, y, size, size, edge or "FF14181E")
  picture(frame, prefix .. "fill", "fullwhite", x+1, y+1, size-2, size-2, color)
  if icon then picture(frame, prefix .. "icon", icon, x+3, y+3, size-6, size-6) end
end

local function draw_pin(view, pins, handle, entry)
  local frame, kind = view.frame, entry.kind
  local key = entry.category
  local size = view.size
  if key then size = kind.size + (view.size == 24 and 2 or 0) end
  local x, y = project(view, handle, size)
  if not x then return end
  local prefix = "ofrd_pin_" .. (entry.demo and "test" or handle) .. "_"
  local pin = pins[prefix]
  local icon = kind.icon or kind[2]
  local matched = false
  if query and not entry.demo then
    local ok, name = pcall(display_name, entry)
    if ok and name then
      if query.exact then matched = name == query.term
      else matched = name:find(query.term, 1, true) ~= nil end
    end
  end
  local pulse = key and settings["blink_" .. key] and view.dim
  local color = pulse and "FF464F5A" or entry.demo and kind[7] or marker_tone(key or order[kind[1]])
  -- Keep the original marker centered and clickable map space unchanged, even at the edge.
  local pad = matched and math.min(3, x, y, view.width-x-size, view.height-y-size) or 0
  if not pin or pin.kind ~= kind or pin.matched ~= matched or pin.pad ~= pad
      or (pad > 0 and not frame:GetChild(prefix .. "match")) or not frame:GetChild(prefix .. "edge")
      or not frame:GetChild(prefix .. "fill") or (icon and not frame:GetChild(prefix .. "icon")) then
    if pin then drop_pin(frame, prefix) end
    pin = {kind = kind, matched = matched, pad = pad, demo = entry.demo}
    pins[prefix] = pin
    if pad > 0 then
      picture(frame, prefix .. "match", "fullwhite", x-pad, y-pad, size+2*pad, size+2*pad, highlight)
    end
    paint_marker(frame, prefix, x, y, size, color, icon, matched and pad == 0 and highlight)
  else
    if x ~= pin.x or y ~= pin.y then
      if pad > 0 then frame:GetChild(prefix .. "match"):SetOffset(x-pad, y-pad) end
      frame:GetChild(prefix .. "edge"):SetOffset(x, y)
      frame:GetChild(prefix .. "fill"):SetOffset(x+1, y+1)
      if icon then frame:GetChild(prefix .. "icon"):SetOffset(x+3, y+3) end
    end
    if color ~= pin.color then frame:GetChild(prefix .. "fill"):SetColorTone(color) end
  end
  pin.x, pin.y, pin.seen, pin.color, pin.dim = x, y, true, color, pulse
  if view.mx and math.abs(view.mx - x - size/2) <= size/2 and math.abs(view.my - y - size/2) <= size/2 then
    if matched or not view.hover_match then view.hover, view.hover_match = entry, matched end
  end
end

local function hint_text(entry)
  local key = entry.category
  local kind = key and entry.kind.label[lang()-3] or entry.kind[lang()]
  local ok, name = pcall(display_name, entry)
  return "{ol}{b}{s15}{#FFE198}" .. kind .. "  {#FFFFFF}" .. (ok and name or "")
end

local function cursor(view)
  view.mx = ui.GetCursorPosX() * ui.GetClientInitialWidth() / ui.GetSceneWidth() - view.frame:GetGlobalX()
  view.my = ui.GetCursorPosY() * ui.GetClientInitialHeight() / ui.GetSceneHeight() - view.frame:GetGlobalY()
end

local function render(name, view, results, counted)
  if not view then clear_map(name) return 0 end
  local frame, pins = view.frame, drawn[name]
  for _, pin in pairs(pins) do pin.seen = false end
  if ui.GetCursorPosX then pcall(cursor, view) end
  view.dim = math.floor(imcTime.GetAppTime() * 2) % 2 == 1
  for handle, entry in pairs(general) do
    local enemy = tracked[handle]
    if settings["map_" .. entry.category] and not (enemy and enemy.kind) then
      local ok, err = pcall(draw_pin, view, pins, handle, entry)
      if not ok then report_error(err) end
    end
  end
  for handle, entry in pairs(tracked) do
    if entry.kind and settings["map_" .. order[entry.kind[1]]] then
      local ok, err = pcall(draw_pin, view, pins, handle, entry)
      if not ok then report_error(err) end
    end
  end
  if preview and preview.demo then
    local ok, err = pcall(draw_pin, view, pins, session.GetMyHandle(), preview)
    if not ok then report_error(err) end
  end
  local count = 0
  if results then results[name] = 0 end
  for prefix, pin in pairs(pins) do
    if pin.seen then
      count = count + 1
      if results and pin.matched then
        results[name] = results[name] + 1
        if not counted[prefix] then
          results.total = results.total + 1
          counted[prefix] = true
        end
      end
    else
      drop_pin(frame, prefix)
      pins[prefix] = nil
    end
  end
  local hint = frame:GetChild("ofrd_hint")
  if view.hover then
    local w = math.min(290, view.width)
    local x = math.max(0, math.min(view.width-w, math.floor(view.mx)-15))
    local y = math.floor(view.my) + (view.my < 40 and 16 or -34)
    hint = control(frame, "richtext", "ofrd_hint", x, y, w, 24)
    hint:EnableHitTest(0)
    hint:EnableResizeByText(0)
    hint:SetTextMaxWidth(w)
    hint:SetText(hint_text(view.hover))
  elseif hint then hint:ShowWindow(0) end
  return count
end

local function clear_tracking()
  for _, entry in pairs(tracked) do remove_marker(entry) end
  tracked, general, notified, next_wide = {}, {}, {}, 0
  followers = {active = {}}
  stats.source, stats.skipped = "off", 0
  for name in pairs(destinations) do
    clear_map(name)
    stats[name] = 0
  end
  stats.nearby, stats.wide_count, stats.matches = 0, 0, nil
end

function CLOVERFINDER_RD_RESET()
  if palette then finish_palette(false) end
  stats = {scans = 0, wide = 0, hits = 0, errors = 0, ms = 0, peak = 0, wide_errors = 0,
           ticks = 0, fallback = 0}
  clear_tracking()
  remove_marker(preview)
  preview, next_scan, zone, paused, quiet = nil, 0, nil, nil, false
end

-- Keep wide membership separate from a nearby visit. Only nearby visits may send alerts.
local function inspect(object, now, near, handle, actor)
  handle = handle or GetHandle(object)
  if not handle or handle == 0 then return end
  actor = actor or world.GetActor(handle)
  if not actor then return end
  if actor.IsDead and actor:IsDead() == 1 then
    remove_marker(tracked[handle])
    tracked[handle], notified[handle] = nil, nil
    return
  end
  local class_id = actor:GetType()
  if not class_id then return end
  local entry = tracked[handle]
  if not entry or entry.class_id ~= class_id then
    remove_marker(entry)
    entry = {class_id = class_id, attempts = 0, due = 0}
    tracked[handle] = entry
  end
  if near then
    if not entry.near then entry.due = 0 end
    entry.near = stats.scans
  else
    entry.wide = stats.wide
  end
  if now >= entry.due then
    entry.attempts = entry.attempts + 1
    local kind = find_buff(handle)
    if kind ~= entry.kind then
      remove_marker(entry)
      entry.kind = kind
    end
    entry.due = now + ((kind or entry.attempts >= 8) and 2 or INTERVAL)
  end
end

local function property(obj, key)
  if not obj then return nil end
  if TryGetProp then return TryGetProp(obj, key) end
  return obj[key]
end

local function yes(value)
  return value == 1 or value == true or value == "YES"
end

-- Match companion class names, never a translated NPC name or proximity to the player.
local function class_key(value)
  if type(value) ~= "string" or value == "" or value == "None" then return end
  local key = string.lower(value)
  key = key:gsub("^kupole_", "cupole_"):gsub("^premium_doll_", "doll_")
  return key
end

local function read_doll()
  local slot = ES_DOLL or (item and item.GetEquipSpotNum("DOLL"))
  if not slot or slot < 0 or not session.GetEquipItemBySpot then return end
  local equipped = session.GetEquipItemBySpot(slot)
  if not equipped then return end
  local ref = equipped:GetObject()
  return ref and GetIES(ref)
end

local function add_follower(names, cls, kind)
  for _, field in ipairs({"ClassName", "MonClassName", "MonsterClassName"}) do
    local key = class_key(property(cls, field))
    if key then names[key] = kind end
  end
end

local function cupole_classes()
  local list, count = GetClassList("cupole_list")
  if not list or not count or count == 0 then return end
  local names = {}
  for i = 0, count - 1 do
    add_follower(names, GetClassByIndexFromList(list, i), "kupole")
  end
  return names
end

local function equipped_doll(set)
  local doll = read_doll()
  if doll then
    set.doll = property(doll, "ClassName")
    add_follower(set.active, doll, "doll")
    -- Only the equipment gets an alias. NPC classes must still match exactly.
    local equipped = class_key(set.doll)
    local base = equipped and equipped:match("^(doll_.+)_%d+$")
    if base then set.active[base] = "doll" end
    local model = property(doll, "StringArg")
    if class_key(model) and GetClass and GetClass("Monster", model) then
      set.active[class_key(model)] = "doll"
    end
  end
end

local function equipped_cupoles(set)
  if not GET_EQUIP_CUPOLE_LIST then return end
  local slots = GET_EQUIP_CUPOLE_LIST()
  for i = 1, 3 do
    local index = tonumber(slots[i])
    if index and index >= 0 then
      local cls = GET_CUPOLE_CLASS_BY_INDEX and GET_CUPOLE_CLASS_BY_INDEX(index)
          or GetClassByType("cupole_list", index + 1)
      local name = property(cls, "ClassName")
      if class_key(name) then
        set.cupoles[#set.cupoles+1] = name
        add_follower(set.active, cls, "kupole")
      end
    end
  end
end

local function refresh_followers(now)
  if now and followers.due and now < followers.due then return end
  if not followers.known and GetClassList and GetClassByIndexFromList then
    local ok, names = pcall(cupole_classes)
    if ok then followers.known = names end
  end
  followers.due = (now or imcTime.GetAppTime()) + 1
  followers.doll, followers.active, followers.cupoles = nil, {}, {}
  -- Unavailable equipment data must not interrupt other map classifications.
  pcall(equipped_doll, followers)
  pcall(equipped_cupoles, followers)
end

local function follower_kind(model)
  local key = class_key(model)
  if not key then return end
  local kind = followers.active[key] or (followers.known and followers.known[key])
  if kind then return kind end
  if model:lower():find("^premium_doll_") then return "doll" end
  -- Other players' dolls can have the same suffix as the corresponding equipment.
  if key:find("^doll_") and GetClass then
    local ok, doll = pcall(GetClass, "Item", "Premium_Doll_" .. model:sub(6))
    if ok and doll then return "doll" end
  end
end

local function visible_player(handle, actor, target)
  if not actor or not target or not (target.IsDummyPC == 0 or target.IsDummyPC == false) then return end
  if yes(target.isHidden) or yes(target.isCloaking) or yes(target.isInvisible) then return end
  if actor.IsMyPC and yes(actor:IsMyPC()) then return end
  if actor.IsVisible and not yes(actor:IsVisible()) then return end
  local count = info.GetBuffCount(handle)
  if type(count) ~= "number" or count < 0 then return end
  for i = 0, count - 1 do
    local buff = info.GetBuffIndexed(handle, i)
    local cls = buff and buff.buffID and GetClassByType("Buff", buff.buffID)
    local keyword = property(cls, "Keyword")
    if not keyword then return end
    local tags = string.lower(keyword .. " " .. (property(cls, "ClassName") or ""))
    if tags:find("cloak") or tags:find("stealth") or tags:find("invisib") or tags:find("hiding") then return end
  end
  local name = info.GetPCName and info.GetPCName(handle) or target.name
  if name and name ~= "" and name ~= "None" then return "player", name end
end

-- The client exposes live properties on the IES object and rank on the monster class.
local function classify(obj, handle, actor)
  -- Ground items may have an IES record but no character actor or PC flag.
  local class = property(obj, "ClassName") or ""
  if settings.map_item and class ~= "PC" then
    local item_type = property(obj, "ItemType")
    if (item_type and item_type ~= "None" and item_type ~= "")
        or (property(obj, "GroupName") and GetClass and GetClass("Item", class)) then
      return "item", property(obj, "Name")
    end
  end
  if not actor then return end
  local is_pc = info.IsPC(handle)
  if yes(is_pc) then
    if settings.map_player then return visible_player(handle, actor, info.GetTargetInfo(handle)) end
    return
  end
  if is_pc ~= 0 and is_pc ~= false then return end
  if class == "PC" then return end
  local model = string.lower(class)
  local faction = property(obj, "Faction")
  if faction == "Pet" or faction == "Companion" or faction == "Summon" then return nil, nil, "companion" end
  local title = property(obj, "Name")
  if model:find("summon",1,true) or model:find("^pet_") then return nil, nil, "companion" end
  local target = info.GetTargetInfo and info.GetTargetInfo(handle)
  if target and (yes(target.isSummoned) or yes(target.IsDummyPC) or yes(target.isPet)) then
    return nil, nil, "summon"
  end
  local owner = info.GetOwner and tonumber(info.GetOwner(handle))
  if owner and owner > 0 and owner < 4294967295 and owner ~= handle then return nil, nil, "owned" end
  if model:find("rootcrystal",1,true) or faction == "RootCrystal" then return "crystal", title end
  if model:find("treasure",1,true) or model:find("treas_box",1,true) then return "chest", title end
  if faction == "NPC" or faction == "Neutral" then
    local kind = follower_kind(class)
    if kind then return nil, nil, kind end
    return "npc", title
  end
  if faction ~= "Monster" then return end
  local cls = GetClassByType("Monster", actor:GetType())
  local rank = property(obj, "MonRank") or property(cls, "MonRank")
  local boss = rank == "Boss" or (target and yes(target.isBoss))
  return boss and "boss" or "monster", title or property(cls, "Name")
end

local function enumerate_object(raw, base, me, now, matches)
  local obj = raw
  if base then obj = GetBaseObjectIES(raw) end
  if not obj then return false end
  -- Base entries are opaque userdata. Only the converted IES object exposes a handle.
  local handle = GetHandle(obj)
  if not handle or handle <= 0 then return false end
  if handle == me then return end
  local actor = world.GetActor(handle)
  if actor and actor.IsDead and yes(actor:IsDead()) then return end
  local key, title = classify(obj, handle, actor)
  if not key then return end
  if key == "monster" or key == "boss" then
    -- This also suppresses a general point when that special type was explicitly hidden.
    inspect(obj, now, false, handle, actor)
  end
  if settings["map_" .. key] then
    matches[handle] = {category=key, title=title, kind=styles[key]}
  end
end

local function base_objects()
  local actor = GetMyActor()
  if actor then return SelectBaseObject(actor, MAP_RADIUS, "ALL") end
end

local function classify_list(list, count, base, now)
  assert(type(count) == "number" and (count == 0 or list), "Invalid object list")
  local me, matches, skipped = session.GetMyHandle(), {}, 0
  for i = 1, count do
    if list[i] then
      local ok, result = pcall(enumerate_object, list[i], base, me, now, matches)
      if not ok or result == false then skipped = skipped + 1 end
      if not ok then stats.lastObjectError = tostring(result) end
    else skipped = skipped + 1 end
  end
  stats.source = base and "base" or "all"
  stats.wide_count, stats.skipped, general = count, skipped, matches
  return skipped < count
end

local function collect_general(pc, now)
  stats.wide = stats.wide + 1
  stats.lastObjectError = nil
  if settings.map_npc then refresh_followers(now) end
  -- Use one shared result for both maps. Fall back when the item selector is unavailable.
  if settings.map_item and SelectBaseObject and GetBaseObjectIES and GetMyActor then
    local ok, list, count = pcall(base_objects)
    if ok and list and type(count) == "number" and count > 0 and classify_list(list, count, true, now) then
      return
    end
  end
  local list, count = SelectObject(pc, MAP_RADIUS, "ALL")
  classify_list(list, count, false, now)
end

local function collect(pc, now, near)
  local list, count = SelectObject(pc, near and RADIUS or MAP_RADIUS, "ENEMY")
  assert(type(count) == "number" and count >= 0 and count % 1 == 0 and (count == 0 or list), "Invalid enemy list")
  if near then
    stats.first, stats.last = stats.first or now, now
    stats.scans, stats.nearby = stats.scans + 1, count
  else
    stats.source, stats.skipped = "enemies", 0
    stats.wide, stats.wide_count = stats.wide + 1, count
  end
  for i = 1, count do
    if list[i] then
      local ok, err = pcall(inspect, list[i], now, near)
      if not ok then report_error(err) end
    end
  end
end

local function visit(handle, entry)
  local kind = entry.kind
  if not kind or not entry.near then return end
  local enabled = settings["alert_" .. order[kind[1]]]
  if not enabled or not settings.Overhead then remove_marker(entry)
  elseif not entry.frame or not ui.GetFrame(entry.frame) then
    if not place_marker(entry, handle, kind, tostring(handle)) then
      stats.lastError = "Marker frame unavailable"
      return
    end
  end
  if notified[handle] ~= entry.class_id then
    notified[handle] = entry.class_id
    if enabled then
      stats.hits = stats.hits + 1
      notify(kind, entry.class_id)
    end
  end
end

local function allowed()
  local pvp = world.IsPVPMap()
  local colony = session.colonywar.GetIsColonyWarMap()
  return (pvp == false or pvp == 0) and (colony == false or colony == 0)
end

local function has_categories()
  if general_enabled() then return true end
  for _, key in ipairs(order) do
    if settings["map_" .. key] then return true end
  end
  return false
end

local function get_views()
  if has_categories() or (preview and preview.demo) then
    return map_view("minimap"), map_view("map")
  end
end

local function update_views(mini, area)
  local results, counted
  if query then results, counted = {total = 0}, {} end
  for name in pairs(destinations) do
    local view = mini
    if name == "map" then view = area end
    local ok, count = pcall(render, name, view, results, counted)
    if ok then stats[name] = count else report_error(count) end
  end
  stats.matches = results
end

local function scan(now, scheduled)
  local current = session.GetMapName()
  if zone and current ~= zone then CLOVERFINDER_RD_RESET() end
  zone = current
  if preview and now >= preview.expires then remove_marker(preview) preview = nil end
  if not settings.Enabled then return end
  local pc = GetMyPCObject()
  local ok, safe = pcall(allowed)
  if not current or not pc or not ok or not safe then
    if not paused then clear_tracking() end
    paused = ok and safe == false and "restricted" or "not ready"
    if not ok and not stats.lastError then report_error(safe) end
    return
  end
  paused = nil
  local near_ok, near_error = pcall(collect, pc, now, true)
  if not near_ok then
    stats.nearby = 0
    report_error(near_error)
  end
  local ready, mini, area = pcall(get_views)
  if not ready then report_error(mini) mini, area = nil, nil end
  local wide = mini or area
  if not wide then
    general, next_wide, stats.wide_count, stats.source, stats.skipped = {}, 0, 0, "off", 0
  elseif scheduled + 0.001 >= next_wide then
    next_wide = scheduled + 0.5
    local extras = general_enabled()
    if not extras then general = {} end
    local success, err = pcall(extras and collect_general or collect, pc, now, false)
    if success then
      stats.firstWide, stats.lastWide = stats.firstWide or now, now
    else
      stats.wide_errors = stats.wide_errors + 1
      report_error(err)
      wide, general, stats.wide_count, stats.source = nil, {}, 0, "failed"
    end
  end
  for handle, entry in pairs(tracked) do
    if not near_ok or entry.near ~= stats.scans then
      remove_marker(entry)
      entry.near = nil
    end
    if not wide or entry.wide ~= stats.wide then entry.wide = nil end
    if not entry.near and not entry.wide then
      tracked[handle] = nil
    elseif entry.near then
      local success, err = pcall(visit, handle, entry)
      if not success then report_error(err) end
    end
  end
  if near_ok then
    for handle, class_id in pairs(notified) do
      local entry = tracked[handle]
      if not entry or not entry.near or entry.class_id ~= class_id then notified[handle] = nil end
    end
    quiet = false
  end
  update_views(mini, area)
end

local function scan_clock()
  if os and os.clock then return os.clock() end
  return imcTime.GetAppTime()
end

-- Keep a stable deadline when timer callbacks jitter. Do not catch up after a long frame.
local function deadline(now, due, interval)
  if due == 0 or now - due >= interval * 0.8 then return now + interval end
  return due + interval
end

local refresh_search, refresh_samples
local function update(timer)
  if palette then
    local ok, err = pcall(poll_palette)
    if not ok then report_error(err) end
  end
  if not settings or (not settings.Enabled and not preview) then return 1 end
  local now = imcTime.GetAppTime()
  if timer then stats.ticks = stats.ticks + 1 end
  if now + 0.001 < next_scan then return 1 end
  local start = scan_clock()
  local next_time = deadline(now, next_scan, INTERVAL)
  local ok, err = pcall(scan, now, next_time - INTERVAL)
  next_scan = next_time
  if not ok then report_error(err) end
  if palette then refresh_samples() end
  if page == "search" then
    local refreshed, reason = pcall(refresh_search)
    if not refreshed then report_error(reason) end
  end
  if not timer then stats.fallback = stats.fallback + 1 end
  stats.ms = (scan_clock() - start) * 1000
  stats.peak = math.max(stats.peak, stats.ms)
  return 1
end

function CLOVERFINDER_RD_UPDATE() return update(true) end
function CLOVERFINDER_RD_FPS() return update(false) end

-- Only repair the observed one-slot AC-Util shift. The game owns visibility.
local callback = "CLOVERFINDER_RD_OPEN"
local groups = {"character", "content", "community"}
local function dock()
  local menu = ui.GetFrame("sysmenu")
  return menu and menu:GetChild("hudMenuDock")
end

local function registered()
  local item = ACUTIL_sysmenuAddons and ACUTIL_sysmenuAddons[ID]
  return item and item.functionString == callback
end

local function badge_offset(bar, key, repair)
  local button = bar and bar:GetChild("hudGroup_" .. key)
  local badge = bar and bar:GetChild("hudNotice_" .. key)
  if not button or not badge then return "?" end
  local x, y = button:GetX() + 33, button:GetY() + 2
  if repair and bar:GetChild("acutiladdon") and badge:GetX() == x - 50 and badge:GetY() == y then
    local origin, margin = button:GetOriginalMargin(), badge:GetOriginalMargin()
    if button:GetX() == origin.left + 50 and button:GetY() == origin.top
        and badge:GetX() == margin.left and badge:GetY() == margin.top then
      badge:SetMargin(x, y, margin.right, margin.bottom)
    end
  end
  return string.format("%d,%d", badge:GetX() - x, badge:GetY() - y)
end

local function check_badges(bar, repair)
  local offsets = {}
  for i, key in ipairs(groups) do
    local ok, result = pcall(badge_offset, bar, key, repair)
    offsets[i] = ok and result or "?"
  end
  return table.concat(offsets, " / ")
end

local function register()
  local bar = dock()
  if not bar or not acutil then return end
  if not registered() or not bar:GetChild("acutiladdon") then
    if not acutil.addSysIcon then return end
    acutil.addSysIcon(ID, "icon_item_jewelrybox", NAME, callback)
  end
  check_badges(bar, true)
end

-- Detect the original addons by their loaded entry points. Never call or disable them.
local warned = {}
local function warn_if_loaded(name, init)
  if not warned[name] and type(init) == "function" then
    warned[name] = true
    say(name .. " is also loaded. Disable it to avoid duplicate alerts or map markers.")
  end
end

function CLOVERFINDER_RD_REGISTER()
  pcall(register)
  warn_if_loaded("Clover Finder", CLOVERFINDER_ON_INIT)
  warn_if_loaded("Object Detector", OBJECTDETECTOR_ON_INIT)
end

function CLOVERFINDER_RD_START()
  CLOVERFINDER_RD_RESET()
  CLOVERFINDER_RD_REGISTER()
end

local function frequency(count, first, last)
  if count < 2 or not first or last <= first then return "-" end
  return string.format("%.1f", (count - 1) / (last - first))
end

local function status(details)
  say(string.format("%s | party %s | %s | scans %d | nearby %d | detections %d | errors %d",
    settings.Enabled and "ON" or "OFF", settings.UsePartyChat and "ON" or "OFF",
    settings.Lang, stats.scans, stats.nearby, stats.hits, stats.errors))
  if details then
    local bar = dock()
    say(string.format("%s | Addons %s | badges (character / content / community) %s", VERSION,
      (registered() and bar and bar:GetChild("acutiladdon")) and "OK" or "unavailable",
      check_badges(bar, false)))
    say(string.format("Wide scans %d | objects %d | failures %d | pins mini %d / area %d | %.2f ms (peak %.2f)",
      stats.wide, stats.wide_count, stats.wide_errors, stats.minimap, stats.map, stats.ms, stats.peak))
    say(string.format("Timer ticks %d | FPS scans %d | near %s Hz | wide %s Hz", stats.ticks, stats.fallback,
      frequency(stats.scans, stats.first, stats.last), frequency(stats.wide, stats.firstWide, stats.lastWide)))
    local matches = stats.matches
    if matches then
      say(string.format("Matches %d | mini %s / area %s", matches.total,
        tostring(matches.minimap or "-"), tostring(matches.map or "-")))
    end
    if general_enabled() then
      local counts, parts = {}, {}
      for handle, entry in pairs(general) do
        if not (tracked[handle] and tracked[handle].kind) then
          counts[entry.category] = (counts[entry.category] or 0) + 1
        end
      end
      for _, key in ipairs(categories) do
        if settings["map_" .. key] then parts[#parts+1] = key .. " " .. (counts[key] or 0) end
      end
      say(string.format("Source %s | skipped %d | %s", stats.source, stats.skipped, table.concat(parts, " / ")))
      if settings.map_item and stats.source == "all" then say("Base objects unavailable. Drops may be missing.") end
      if stats.lastObjectError then say(stats.lastObjectError) end
    end
    if paused then say("Detection paused: " .. paused) end
  end
  if stats.lastError then say(stats.lastError) end
end

local function test_marker(with_maps)
  local handle = session.GetMyHandle()
  if not handle or not world.GetActor(handle) then return say("Player unavailable.") end
  remove_marker(preview)
  preview = {expires = imcTime.GetAppTime() + 4, kind = types.gold, demo = with_maps}
  local ok, shown = pcall(place_marker, preview, handle, types.gold, "preview")
  if ok and shown then imcSound.PlaySoundEvent("sys_levelup")
  else say(ok and "Marker frame unavailable." or tostring(shown)) end
end

local words = {
  targets = {"Objects", "検出対象", "탐지 대상"},
  blink = {"Blink", "点滅", "깜박임"},
  target_note = {"Map only. No sound or party chat.", "地図にだけ表示し、通知はしません", "지도에만 표시합니다. 알림 없음"},
  special = {"Special monsters", "特殊モンスター", "특수 몬스터"},
  output = {"Display", "表示", "표시"},
  alerts = {"Alerts", "通知", "알림"},
  search = {"Search", "検索", "검색"},
  clear = {"Clear", "解除", "해제"},
  search_title = {'Part of a name or "exact name"', '表示名で検索（部分一致）　"名前" で完全一致', '이름 일부 검색 · "이름"으로 정확히 검색'},
  search_note = {"Searches enabled map categories only.", "地図表示が ON の種類だけを検索します", "지도 표시가 켜진 종류만 검색합니다"},
  idle = {"Enter a name to highlight matches", "名前を入力して検索してください", "이름을 입력하고 검색하세요"},
  pending = {"Press Enter to apply changes", "Enter で検索を更新します", "Enter 키로 검색을 갱신하세요"},
  waiting = {"Updating…", "更新中…", "갱신 중…"},
  hidden = {"Closed", "非表示", "닫힘"},
  no_types = {"Enable a map category first", "検索する種類の地図表示を ON にしてください", "먼저 탐지 대상의 지도 표시를 켜세요"},
  paused = {"Detection paused", "検出休止中", "탐지 일시 중지"},
  no_view = {"Open an enabled map", "表示先の地図を開いてください", "활성화된 지도를 여세요"},
  matches = {"Matches on either map  %d", "地図上の一致数　%d 件", "지도에서 일치하는 대상  %d개"},
  on_map = {"%d found", "%d 件", "%d개"},
  common = {"General settings", "共通設定", "공통 설정"},
  back = {"Back", "戻る", "뒤로"},
  close = {"Close", "閉じる", "닫기"},
  alert = {"Nearby alerts", "接近時の通知", "접근 시 알림"},
  pins = {"Map markers", "地図への表示", "지도에 표시"},
  type = {"Type", "種類", "종류"},
  colors = {"Marker color", "マーカーの色", "마커 색상"},
  edit_color = {"Change color", "色を変更", "색상 변경"},
  before = {"Before", "変更前", "변경 전"},
  after = {"After", "変更後", "변경 후"},
  hex = {"Color code", "カラーコード", "색상 코드"},
  invalid_rgb = {"Use #RRGGBB", "#RRGGBB で入力", "#RRGGBB 형식"},
  read_only = {"Read only", "読み取り専用", "읽기 전용"},
  restore_color = {"Default color", "初期色に戻す", "기본 색상"},
  cancel = {"Cancel", "キャンセル", "취소"},
  apply_color = {"Apply", "決定", "확인"},
  Minimap = {"Minimap", "ミニマップ", "미니맵"},
  AreaMap = {"Area map (M)", "エリアマップ（M）", "지역 지도 (M)"},
  Overhead = {"Overhead markers", "頭上マーク", "머리 위 표시"},
  Sound = {"Alert sound", "効果音", "알림음"},
  UsePartyChat = {"Send alerts to party chat", "PTチャットに通知", "파티 채팅으로 알림"},
  Enabled = {"Detection", "検出", "탐지"},
  test = {"Test markers & sound", "マークと音をテスト", "표시 및 소리 테스트"},
  personal = {"No party message", "PTへの発言なし", "파티 전송 없음"},
  stopped = {"Detection off", "検出停止中", "탐지 꺼짐"},
  both_off = {"Both maps are off", "両方の地図表示がOFF", "지도 표시 꺼짐"},
  error = {"Read only. Check settings.", "設定ファイルを確認してください", "설정 파일을 확인하세요"},
  size = {"UI size", "表示サイズ", "UI 크기"},
  language = {"Language", "言語", "언어"},
  [100] = {"Small", "小", "작게"}, [115] = {"Standard", "標準", "기본"}, [130] = {"Large", "大", "크게"},
  center = {"Center window", "位置を戻す", "화면 중앙으로"},
  note = {"Only nearby enemies trigger alerts.", "遠くの敵は地図にだけ表示します", "가까운 적만 알림을 보냅니다"}
}

local function tr(key) return words[key][lang()-3] end
local function px(n) return math.floor(n * settings.Size / 100 + 0.5) end
local function font(n, tone) return "{ol}{b}{s" .. px(n) .. "}{#" .. (tone or "FFFFFF") .. "}" end
local gold, muted = "FFE198", "CCD4DB"
local function label(f, id, x, y, w, h, value, align)
  local c = control(f, "richtext", id, px(x), px(y), px(w), px(h))
  c:EnableHitTest(0)
  c:EnableResizeByText(0)
  c:SetTextFixWidth(1)
  c:SetTextMaxWidth(px(w))
  c:SetTextAlign(align or "left", "center")
  c:SetText(value)
end

local function bind(c, key)
  c:SetEventScript(ui.LBUTTONUP, "CLOVERFINDER_RD_ACTION")
  c:SetEventScriptArgString(ui.LBUTTONUP, key)
end

local function action(f, id, key, x, y, w, text, style)
  local c = control(f, "button", id, px(x), px(y), px(w), px(25))
  c:SetSkinName(style or "None")
  c:SetText(text)
  bind(c, key)
  return c
end

local function toggle(f, i, key, x, y)
  local c = GET_CHILD_RECURSIVELY(f, string.format("sw_%d_%d", settings.Size, i))
  c:SetOffset(px(x), px(y))
  c:SetCheck(settings[key] and 1 or 0)
  c:SetText(settings[key] and font(13, "A1E7BE") .. "ON" or font(13, "D6DDE1") .. "OFF")
  bind(c, key)
  c:ShowWindow(1)
end

local function rule(f, id, x, y, width, active)
  picture(f, id, "fullwhite", px(x), px(y), px(width), active and 2 or 1,
    active and "FFF4CE7D" or "695D7883")
end

local function swatch(f, key, x, y, size, icon)
  picture(f, "swatch_" .. key, "fullwhite", px(x), px(y), px(size), px(size), marker_tone(key))
  if icon then
    local inset = size == 22 and 2 or 1
    picture(f, "icon_" .. key, icon, px(x+inset), px(y+inset), px(size-2*inset), px(size-2*inset))
  end
  -- A transparent button covers both the icon and the surrounding color.
  action(f, "pick_" .. key, "pick_" .. key, 13, y-math.floor((25-size)/2), 26, "")
    :SetTextTooltip(tr("edit_color") .. "  #" .. settings["color_" .. key])
end

local function special_page(f)
  label(f, "type", 16, 72, 122, 24, font(13, muted) .. tr("type"))
  label(f, "alert", 143, 72, 125, 24, font(13, muted) .. tr("alert"), "center")
  label(f, "pins", 268, 72, 124, 24, font(13, muted) .. tr("pins"), "center")
  for i, key in ipairs(order) do
    local y, kind = 98 + (i-1)*30, types[key]
    swatch(f, key, 16, y+1, 22, kind[2])
    label(f, "kind_" .. key, 45, y, 102, 24, font(14) .. kind[lang()])
    toggle(f, i, "alert_" .. key, 169, y)
    toggle(f, i+6, "map_" .. key, 293, y)
  end
end

local function targets_page(f)
  label(f, "type", 16, 72, 137, 24, font(13, muted) .. tr("type"))
  label(f, "pins", 150, 72, 121, 24, font(13, muted) .. tr("pins"), "center")
  label(f, "blink", 268, 72, 124, 24, font(13, muted) .. tr("blink"), "center")
  for i, key in ipairs(categories) do
    local style, y = styles[key], 97 + (i-1)*26
    swatch(f, key, 17, y+3, 18, style.icon)
    label(f, "kind_" .. key, 41, y, 126, 24, font(13) .. style.label[lang()-3])
    toggle(f, i, "map_" .. key, 174, y)
    toggle(f, i+7, "blink_" .. key, 293, y)
  end
end

local function output_page(f)
  local keys = page == "output" and {"Minimap","AreaMap","Overhead"} or {"Sound","UsePartyChat"}
  for i, key in ipairs(keys) do
    local y = 86 + (i-1)*36
    label(f, "out_" .. key, 18, y, 284, 24, font(14) .. tr(key))
    toggle(f, i, key, 305, y)
  end
  if page == "alerts" then
    action(f, "test", "test", 16, 178, 206, font(13) .. tr("test"), "test_gray_button")
    label(f, "private", 231, 178, 154, 25, font(12, muted) .. tr("personal"))
  end
end

local function search_input(f)
  local edit = f:GetChild("query")
  if edit then AUTO_CAST(edit) end
  return edit
end

local function trim(text)
  -- Lua's %s excludes ideographic spaces. Keep both kinds of space inside the name.
  local value = (text or ""):match("^%s*(.-)%s*$")
  while value:find("^　") or value:find("　$") do
    value = value:gsub("^　", ""):gsub("　$", ""):match("^%s*(.-)%s*$")
  end
  return value
end

local function query_text()
  return query and query.text or ""
end

local function search_status(f)
  local results = stats.matches
  local state
  if not settings.Enabled then state = "stopped"
  elseif paused then state = "paused"
  elseif not settings.Minimap and not settings.AreaMap then state = "both_off"
  elseif not has_categories() then state = "no_types"
  elseif trim(search_input(f):GetText()) ~= query_text() then state = "pending"
  elseif not query then state = "idle"
  elseif not results then state = "waiting"
  elseif not results.minimap and not results.map then state = "no_view" end
  local summary = state and tr(state) or string.format(tr("matches"), results.total)
  local function set(id, text)
    local c = f:GetChild(id)
    AUTO_CAST(c)
    if c:GetText() ~= text then c:SetText(text) end
  end
  set("summary", font(14, state and muted or highlight:sub(3)) .. summary)
  for name, key in pairs(destinations) do
    local text = ""
    if settings[key] and results and (not state or state == "no_view") then
      text = results[name] and string.format(tr("on_map"), results[name]) or tr("hidden")
    end
    set("count_" .. name, font(13, muted) .. text)
  end
end

-- Update only the result labels. Rebuilding the panel would interrupt typing and IME input.
refresh_search = function()
  local f = ui.GetFrame(ID)
  if f and f:IsVisible() == 1 then search_status(f) end
end

local function search_page(f)
  label(f, "search_title", 16, 77, 366, 23, font(13, muted) .. tr("search_title"))
  picture(f, "search_edge", "fullwhite", px(16), px(104), px(220), px(27), "FF80989F")
  picture(f, "search_bg", "fullwhite", px(16)+1, px(104)+1, px(220)-2, px(27)-2, "FF0D171B")
  local fresh = not f:GetChild("query")
  local edit = control(f, "edit", "query", px(21), px(105), px(210), px(25))
  edit:SetSkinName("None")
  edit:SetFontName("white_" .. px(14) .. "_ol")
  edit:SetTextAlign("left", "center")
  edit:SetMaxLen(128)
  edit:SetEventScript(ui.ENTERKEY, "CLOVERFINDER_RD_SEARCH")
  if fresh then edit:SetText(query_text()) end
  action(f, "submit", "submit", 242, 105, 70, font(13, gold) .. tr("search"), "test_gray_button")
  action(f, "clear", "clear", 318, 105, 66, font(13) .. tr("clear"), "test_gray_button")
  label(f, "summary", 16, 142, 368, 26, "")
  rule(f, "map_rule", 16, 178, 368)
  for i, name in ipairs({"minimap", "map"}) do
    local key, y = destinations[name], 191 + (i-1)*36
    label(f, "out_" .. key, 18, y, 182, 24, font(14) .. tr(key))
    label(f, "count_" .. name, 204, y, 84, 24, "", "right")
    toggle(f, i, key, 305, y)
  end
  search_status(f)
end

-- Parse once per submission. Keep the quotes in the edit control when an exact match is active.
local function apply_search(text)
  text = trim(text)
  local quoted = text:match('^"(.*)"$')
  local term = quoted or text
  query = trim(term) ~= "" and {text=text, term=term, exact=quoted~=nil} or nil
  stats.matches = nil
  local f = ui.GetFrame(ID)
  local edit = f and search_input(f)
  if edit then
    edit:SetText(query_text())
    if page == "search" and f:IsVisible() == 1 then search_status(f) end
  end
end

function CLOVERFINDER_RD_SEARCH()
  local f = ui.GetFrame(ID)
  if not f or page ~= "search" or f:IsVisible() ~= 1 then return end
  local edit = search_input(f)
  apply_search(edit:GetText())
  edit:ReleaseFocus()
end

local function common_page(f)
  label(f, "general", 16, 44, 300, 26, font(15, gold) .. tr("common"))
  toggle(f, 1, "Enabled", 305, 84)
  label(f, "enabled", 16, 84, 200, 25, font(14) .. tr("Enabled"))
  label(f, "size", 16, 122, 160, 25, font(14) .. tr("size"))
  if settings.Size > 100 then action(f, "smaller", "smaller", 235, 122, 30, font(16) .. "−", "test_gray_button") end
  label(f, "size_now", 265, 122, 88, 25, font(14, gold) .. tr(settings.Size), "center")
  if settings.Size < 130 then action(f, "larger", "larger", 353, 122, 30, font(16) .. "+", "test_gray_button") end
  label(f, "language", 16, 161, 115, 25, font(14) .. tr("language"))
  for i, item in ipairs({{"jp","日本語"},{"en","English"},{"kr","한국어"}}) do
    local x = 134 + 83*(i-1)
    local selected = settings.Lang == item[1]
    picture(f, "fill_" .. i, "fullwhite", px(x), px(161), px(82), px(25), selected and "FFC6D6DF" or "FF364751")
    action(f, "lang_" .. i, item[1], x, 161, 82, font(13, selected and "15232C" or "E3E9ED") .. item[2])
  end
  action(f, "center", "center", 16, 205, 170, font(13) .. tr("center"), "test_gray_button")
end

-- Samples never enter the scan, map counters, hover list, or the timed /finder test.
local sides = {"before", "after"}
local function clear_samples()
  local frame = ui.GetFrame("minimap")
  if frame then
    for _, side in ipairs(sides) do
      local prefix = "ofrd_sample_" .. side .. "_"
      drop_pin(frame, prefix)
      if frame:GetChild(prefix .. "label") then frame:RemoveChild(prefix .. "label") end
    end
  end
  palette.samples = nil
end

local function sample_position(view)
  local x, y = project(view, session.GetMyHandle(), 0)
  if not x then return end
  -- Fit both labels within the visible part of the panned map picture.
  local left, right = math.max(0, view.x)+2, math.min(view.width, view.x+view.w)-2
  local top, bottom = math.max(0, view.y)+2, math.min(view.height, view.y+view.h)-2
  local width, height = 120, 20 + (palette.kind.size or view.size)
  if right-left < width or bottom-top < height then return end
  local origin = x+20
  if origin+width > right then origin = x-20-width end
  origin = math.max(left, math.min(right-width, origin))
  if y-20-height >= top then return origin, y-20-height end
  if y+20+height <= bottom then return origin, y+20 end
end

local function position_samples()
  local view = settings.Enabled and not paused and GetMyPCObject() and allowed() and map_view("minimap")
  if not view then return end
  local x, y = sample_position(view)
  if not x then return end
  local f, kind = view.frame, palette.kind
  local last = palette.samples
  if last and last.x == x and last.y == y and last.tone == palette.tone
      and last.lang == settings.Lang and f:GetChild("ofrd_sample_after_fill") then return true end
  palette.samples = {x=x, y=y, tone=palette.tone, lang=settings.Lang}
  local size = kind.size or view.size
  for i, side in ipairs(sides) do
    local prefix = "ofrd_sample_" .. side .. "_"
    local column = x + (i-1)*60
    local text = control(f, "richtext", prefix .. "label", column, y, 60, 18)
    text:EnableHitTest(0)
    text:EnableResizeByText(0)
    text:SetTextAlign("center", "center")
    text:SetText("{ol}{b}{s12}{#FFFFFF}" .. tr(side))
    paint_marker(f, prefix, column+math.floor((60-size)/2), y+20, size,
      i == 1 and palette.original or palette.tone, kind.icon or kind[2])
  end
  return true
end

refresh_samples = function()
  local ok, visible = pcall(position_samples)
  if (not ok or not visible) and palette.samples then clear_samples() end
  if not ok then report_error(visible) end
end

-- Recolor only the visible fills. Keep blinking pins dim until their next bright phase.
local function repaint(kind, tone)
  for name, pins in pairs(drawn) do
    local frame = ui.GetFrame(name)
    if frame then
      for prefix, pin in pairs(pins) do
        if pin.kind == kind and not pin.demo and not pin.dim and pin.color ~= tone then
          local fill = frame:GetChild(prefix .. "fill")
          if fill then fill:SetColorTone(tone) pin.color = tone end
        end
      end
    end
  end
end

local presets = {}
for rgb in ([[
  FFACAF FFC29D FFD588 FFF092 CDEB8A 96E7A4 83EECD 8DE7EF 97CDFF B4A9FF D7A2FD FEA6D7
  FF6361 FF9047 FFB92F FFE047 A5D837 49D569 24D7A3 27D5E3 459FFF 8270FF C269F3 F35CA8
  B52238 D75319 D78706 C4A40D 6F9E14 209447 00976C 008D9E 1765CB 5244D5 9130BD C52E81
  74182C 893419 86510D 786314 405F11 115C31 005641 005364 123C80 302975 5C1B80 801854
  FFFFFF E9EEF1 D1D7DA B7BFC4 A2A9AF 8A9198 727A83 59616A 424953 2F343B 1B1E23 000000
]]):gmatch("%x+") do presets[#presets+1] = rgb end

local function cell(i)
  return 16 + ((i-1)%12)*31, 86 + math.floor((i-1)/12)*28 + (i > 48 and 5 or 0)
end

local function color_input(f)
  local edit = f and f:GetChild("color_input")
  if edit then AUTO_CAST(edit) end
  return edit
end

local function update_color(f, raw, set_text)
  palette.raw = raw
  if set_text then color_input(f):SetText(raw) end
  local rgb = parse_rgb(raw)
  f:GetChild("color_apply"):SetEnable(rgb and not read_only and 1 or 0)
  f:GetChild("color_error"):ShowWindow((not rgb or read_only) and 1 or 0)
  if not rgb then return end
  palette.tone = "FF" .. rgb
  f:GetChild("color_after"):SetColorTone(palette.tone)
  local outline, check = f:GetChild("color_selection"), f:GetChild("color_check")
  outline:ShowWindow(0)
  check:ShowWindow(0)
  for i, swatch_rgb in ipairs(presets) do
    if swatch_rgb == rgb then
      local x, y = cell(i)
      outline:SetOffset(px(x-2), px(y-2))
      check:SetOffset(px(x), px(y))
      outline:ShowWindow(1)
      check:ShowWindow(1)
      break
    end
  end
  repaint(palette.kind, palette.tone)
  refresh_samples()
end

local function palette_page(f)
  local kind = palette.kind
  local title = kind.label and kind.label[lang()-3] or kind[lang()]
  label(f, "color_title", 16, 45, 164, 26, font(14) .. title)
  for i, side in ipairs(sides) do
    local x = 180 + (i-1)*111
    label(f, "color_label_" .. side, x, 46, 60, 24, font(13, muted) .. tr(side), "right")
    picture(f, "color_" .. side, "fullwhite", px(x+67), px(46), px(24), px(24), palette.original)
  end
  label(f, "color_arrow", 273, 46, 24, 24, font(15, gold) .. "→", "center")
  rule(f, "color_rule", 12, 76, 376)
  picture(f, "color_selection", "fullwhite", 0, 0, px(30), px(27), "FFFFEAC0")
  for i, rgb in ipairs(presets) do
    local x, y = cell(i)
    local c = picture(f, "color_cell_" .. i, "fullwhite", px(x), px(y), px(26), px(23), "FF" .. rgb)
    c:EnableHitTest(1)
    bind(c, "preset_" .. i)
    c:SetTextTooltip("#" .. rgb)
  end
  label(f, "color_check", 0, 0, 26, 23, font(15) .. "✓", "center")
  label(f, "color_code", 16, 238, 108, 26, font(13, muted) .. tr("hex"))
  picture(f, "color_edge", "fullwhite", px(126), px(238), px(111), px(26), "FF80989F")
  picture(f, "color_bg", "fullwhite", px(126)+1, px(238)+1, px(111)-2, px(26)-2, "FF0D171B")
  local edit = control(f, "edit", "color_input", px(130), px(239), px(103), px(24))
  edit:SetSkinName("None")
  edit:SetFontName("white_" .. px(14) .. "_ol")
  edit:SetTextAlign("center", "center")
  edit:SetMaxLen(32)
  edit:SetEventScript(ui.ENTERKEY, "CLOVERFINDER_RD_COLOR_ENTER")
  label(f, "color_error", 244, 238, 145, 26, font(12, "FFAC9E") .. tr(read_only and "read_only" or "invalid_rgb"))
  rule(f, "color_actions", 12, 273, 376)
  action(f, "color_default", "color_default", 13, 281, 127, font(13, gold) .. tr("restore_color"))
  action(f, "color_cancel", "color_cancel", 164, 281, 111, font(13) .. tr("cancel"), "test_gray_button")
  action(f, "color_apply", "color_apply", 284, 281, 100, font(13, gold) .. tr("apply_color"), "test_gray_button")
  update_color(f, palette.raw, true)
end

local function draw(f, center)
  local w, h = px(400), px(316)
  local width, height = ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
  local x, y = f:GetX(), f:GetY()
  if center then x, y = math.floor((width-w)/2), math.floor((height-h)/2) end
  f:Resize(w, h)
  f:SetOffset(math.max(0, math.min(x, width-w)), math.max(0, math.min(y, height-h)))
  for i = 0, f:GetChildCount()-1 do
    local c = f:GetChildByIndex(i)
    if c:GetName() ~= "scan_timer" then c:ShowWindow(0) end
  end
  -- Keep the XML background behind the preallocated switches at every scale.
  local top = px(40)
  local bg = control(f, "groupbox", "body_bg", 0, top, w, h - top)
  bg:EnableHitTest(0)
  label(f, "grip", 3, 9, 14, 25, font(13, "9ADFFD") .. "||", "center")
  label(f, "title", 20, 9, 267, 25, font(16) .. NAME .. "  " .. font(12, muted) .. VERSION)
  action(f, "close", "close", 355, 9, 30, font(14) .. "X", "test_gray_button"):SetTextTooltip(tr("close"))
  if palette then
    label(f, "palette_header", 203, 9, 141, 25, font(13, gold) .. tr("colors"), "right")
    return palette_page(f)
  end
  local common = page == "common"
  local gear = action(f, "gear", "gear", 300, 9, 54,
    common and font(13, gold) .. tr("back") or "{img option_icon " .. px(18) .. " " .. px(18) .. "}")
  gear:SetTextTooltip(common and tr("back") or NAME .. "  " .. tr("common"))
  rule(f, "nav", 12, 69, 376)
  if common then common_page(f)
  else
    local left = 12
    for i, tab in ipairs({"output","targets","special","alerts","search"}) do
      local width = ({65, 70, 124, 56, 61})[i]
      action(f, "tab_" .. tab, tab, left, 41, width, "")
      label(f, "caption_" .. tab, left, 41, width, 25, font(13, page == tab and gold or muted) .. tr(tab), "center")
      if page == tab then rule(f, "underline", left+8, 68, width-16, true) end
      left = left + width
    end
    if page == "special" then special_page(f)
    elseif page == "targets" then targets_page(f)
    elseif page == "search" then search_page(f)
    else output_page(f) end
  end
  rule(f, "foot", 12, 281, 376)
  local warning = read_only and "error" or not settings.Enabled and "stopped"
      or (not settings.AreaMap and not settings.Minimap) and "both_off"
  local note = warning or page == "targets" and "target_note" or page == "search" and "search_note" or "note"
  label(f, "note", 16, 284, 275, 25, font(12, warning and "FFCE87" or muted) .. tr(note))
  label(f, "slash", 293, 284, 90, 25, font(12, gold) .. "/finder", "right")
end

local centered = false
function CLOVERFINDER_RD_OPEN()
  if not settings then return end
  pcall(check_badges, dock(), true)
  local f = ui.GetFrame(ID)
  if not f then return end
  if palette then poll_palette() end
  draw(f, not centered)
  centered = true
  f:ShowWindow(1)
end

local function change(key, value)
  if palette and (key == "reset" or key == "Enabled") then finish_palette(false) end
  local candidate = {}
  for k, v in pairs(settings) do candidate[k] = v end
  if key == "reset" then
    for k, v in pairs(defaults()) do candidate[k] = v end
  else
    candidate[key] = value
  end
  local was_enabled = settings.Enabled
  if save(candidate) then
    if key == "reset" then apply_search("") end
    if key == "reset" or was_enabled ~= settings.Enabled then
      CLOVERFINDER_RD_RESET()
      quiet = settings.Enabled
    else
      if key:match("^map_") then next_wide = 0 end
      if key:match("^map_") or key == "Minimap" or key == "AreaMap" then stats.matches = nil end
      for _, entry in pairs(tracked) do
        if entry.kind and (not settings.Overhead or not settings["alert_" .. order[entry.kind[1]]]) then
          remove_marker(entry)
        end
      end
      for name, flag in pairs(destinations) do
        if not settings[flag] then clear_map(name) stats[name] = 0 end
      end
    end
  end
  local f = ui.GetFrame(ID)
  if f and f:IsVisible() == 1 then draw(f, false) end
end

finish_palette = function(commit)
  local f, current = ui.GetFrame(ID), palette
  local visible = f and f:IsVisible() == 1
  local edit = color_input(f)
  local rgb
  if commit and visible and edit and current.zone == session.GetMapName() then
    -- Read the control again in case Apply arrived before the next timer tick.
    local raw = edit:GetText()
    rgb = parse_rgb(raw)
    if not rgb or read_only then return update_color(f, raw, false) end
  end
  clear_samples()
  palette = nil
  if edit then edit:ReleaseFocus() end
  if rgb and rgb ~= settings["color_" .. current.key] then
    change("color_" .. current.key, rgb)
  elseif visible then
    draw(f, false)
  end
  -- The saved settings remain authoritative even after a failed disk write.
  repaint(current.kind, marker_tone(current.key))
end

poll_palette = function()
  local f = ui.GetFrame(ID)
  local edit = color_input(f)
  if not edit or f:IsVisible() ~= 1 or palette.zone ~= session.GetMapName() then
    return finish_palette(false)
  end
  local raw = edit:GetText()
  if raw ~= palette.raw then update_color(f, raw, false) end
end

function CLOVERFINDER_RD_COLOR_ENTER()
  if palette then finish_palette(true) end
end

function CLOVERFINDER_RD_ACTION(parent, ctrl, key)
  local f = ui.GetFrame(ID)
  if not settings or not f then return end
  if palette then
    if key == "close" then
      finish_palette(false)
      return f:ShowWindow(0)
    end
    if key == "color_cancel" then return finish_palette(false) end
    if key == "color_apply" then return finish_palette(true) end
    local index = key:match("^preset_(%d+)$")
    local rgb = key == "color_default" and default_rgb(palette.key) or presets[tonumber(index)]
    if rgb then update_color(f, "#" .. rgb, true) end
    return
  end
  local pick = key:match("^pick_(%w+)$")
  local kind = page == "targets" and styles[pick] or page == "special" and types[pick]
  if kind then
    local rgb = settings["color_" .. pick]
    palette = {key=pick, kind=kind, original="FF" .. rgb, tone="FF" .. rgb, raw="#" .. rgb,
               zone=session.GetMapName()}
    return draw(f, false)
  end
  if page == "search" then
    local edit = search_input(f)
    if key == "clear" then edit:SetText("") end
    if key == "clear" or key == "submit" then return CLOVERFINDER_RD_SEARCH() end
    edit:ReleaseFocus()
  end
  if key == "close" then return f:ShowWindow(0) end
  if key == "test" then return test_marker(true) end
  if key == "center" then return draw(f, true) end
  if key == "special" or key == "output" or key == "targets" or key == "alerts" or key == "search" then page = key
  elseif key == "gear" then
    if page == "common" then page = previous_page
    else previous_page, page = page, "common" end
  elseif key == "smaller" or key == "larger" then
    return change("Size", math.min(130, math.max(100, settings.Size + (key == "larger" and 15 or -15))))
  elseif key == "jp" or key == "en" or key == "kr" then return change("Lang", key)
  elseif type(settings[key]) == "boolean" then return change(key, not settings[key]) end
  draw(f, false)
end

-- A single, local snapshot. Never emit character names, handles or player data.
local function describe_object(obj, me)
  local handle = GetHandle(obj)
  if not handle or handle <= 0 or handle == me then return end
  local pc = info.IsPC(handle)
  if pc ~= 0 and pc ~= false then return end
  local class = property(obj, "ClassName")
  if not class or class == "PC" then return end
  local actor = world.GetActor(handle)
  local key, _, reason = classify(obj, handle, actor)
  if key == "player" then return end
  local faction = property(obj, "Faction") or "-"
  local distance = info.GetDistance and tonumber(info.GetDistance(handle))
  return {
    distance = distance or 9999,
    text = string.format("%s  %s [%s] %s", distance and string.format("%.0f", distance) or "-",
      class, faction, reason and ("excluded " .. reason) or key or "unknown")
  }
end

local function inspect_nearby()
  if not settings.Enabled or not session.GetMapName() or not allowed() then
    return say("Inspection unavailable while detection is paused.")
  end
  local pc, me = GetMyPCObject(), session.GetMyHandle()
  if not pc or not me or me <= 0 then return say("Player unavailable.") end
  refresh_followers()
  local objects, count = SelectObject(pc, 120, "ALL")
  local rows = {}
  for i = 1, count do
    local ok, row = pcall(describe_object, objects[i], me)
    if ok and row then rows[#rows+1] = row end
  end
  table.sort(rows, function(a,b) return a.distance < b.distance end)
  local equipped = #followers.cupoles > 0 and table.concat(followers.cupoles, ", ") or "-"
  say(string.format("Doll %s | Kupole %s", followers.doll or "-", equipped))
  say(string.format("Nearby classes %d of %d | distance, class, faction, result", math.min(#rows, 6), #rows))
  for i = 1, math.min(#rows, 6) do say(rows[i].text) end
end

local function command(args, finder)
  local cmd = string.lower(args[1] or "")
  local arg = string.lower(args[2] or "")
  if cmd == "" then return CLOVERFINDER_RD_OPEN() end
  -- Only complete /finder commands take precedence over names such as "Reset Statue".
  -- AC-Util splits on whitespace. Rejoin the original tokens without changing their case.
  if cmd == "party" and (arg == "on" or arg == "off") and (not finder or #args == 2) then
    change("UsePartyChat", arg == "on")
  elseif finder and #args > 1 then return apply_search(table.concat(args, " "))
  elseif cmd == "status" then return status(finder)
  elseif cmd == "inspect" then
    if not pcall(inspect_nearby) then say("Unable to inspect nearby objects.") end
    return
  elseif cmd == "test" then return test_marker(finder)
  elseif cmd == "reset" then change("reset")
  elseif cmd == "on" or cmd == "off" then change("Enabled", cmd == "on")
  elseif cmd == "jp" or cmd == "ja" or cmd == "en" or cmd == "kr" then
    change("Lang", cmd == "ja" and "jp" or cmd)
  elseif finder and cmd == "clear" then return apply_search("")
  elseif finder and cmd ~= "?" and cmd ~= "help" then return apply_search(args[1])
  else
    say("Addons > " .. NAME .. ' | /finder | /finder name | /finder "exact name" | /finder clear')
    say("/clover on | off | party on/off | jp | ja | en | kr | status | inspect | test | reset")
    return
  end
  status(finder)
end

function CLOVERFINDER_RD_ON_INIT(addon, frame)
  local ok, lib = pcall(require, "acutil")
  local loaded, codec = pcall(require, "json")
  if not ok or type(lib) ~= "table" or not loaded or type(codec) ~= "table" then
    say("acutil.lua and json.lua are required. Check Addon Manager.")
    return
  end
  acutil, json = lib, codec
  frame:ShowWindow(0)
  CLOVERFINDER_RD_RESET()
  load_settings()
  acutil.slashCommand("/clover", function(args) command(args, false) end)
  acutil.slashCommand("/finder", function(args) command(args, true) end)
  addon:RegisterMsg("GAME_START", "CLOVERFINDER_RD_START")
  addon:RegisterMsg("GAME_START_3SEC", "CLOVERFINDER_RD_REGISTER")
  addon:RegisterMsg("FPS_UPDATE", "CLOVERFINDER_RD_FPS")
  local timer = GET_CHILD_RECURSIVELY(frame, "scan_timer")
  if timer then
    if frame.EnableHideProcess then frame:EnableHideProcess(1) end
    timer:EnableHideUpdate(1)
    timer:SetUpdateScript("CLOVERFINDER_RD_UPDATE")
    timer:Start(0.05)
  end
end
