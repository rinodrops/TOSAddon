-- SPDX-License-Identifier: GPL-3.0-only
-- Based on Clover Finder v2.0.1 by Toukibi. See LICENSE and README.md.
-- Modified by rinodrops on 2026-12-16: new scan, marker lifecycle and settings migration.
-- Modified by rinodrops on 2026-12-26: ObjectFinder RD trial, two maps and an Addons panel.
local NAME, VERSION = "ObjectFinder RD", "v1.9.0"
local ID = "cloverfinder_rd"
local SETTINGS, LEGACY = "../addons/cloverfinder_rd/setting.json", "../addons/cloverfinder/setting.json"
local INTERVAL, RADIUS, MAP_RADIUS = 0.25, 200, 700
local acutil, json, settings, read_only
local tracked, preview, next_scan, next_wide, zone = {}, nil, 0, 0, nil
local stats, quiet, paused = {}, false, nil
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
      if settings[key] == nil or type(settings[key]) == type(value) then settings[key] = value end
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
  for _, suffix in ipairs({"edge", "fill", "icon"}) do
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

local function project(view, handle)
  local p
  if view.frame:GetName() == "map" then
    local pos, prop = world.GetActorPos(handle), session.GetCurrentMapProp()
    if pos and prop then p = prop:WorldPosToMinimapPos(pos.x, pos.z, view.w, view.h) end
  else
    p = info.GetPositionInMap(handle, view.w, view.h)
  end
  if not p or p.x < 0 or p.y < 0 or p.x >= view.w or p.y >= view.h then return end
  local half = view.size / 2
  local x = math.floor(view.x + p.x - half + 0.5)
  local y = math.floor(view.y + p.y - half + 0.5)
  if x >= 0 and y >= 0 and x + view.size <= view.width and y + view.size <= view.height then
    return x, y
  end
end

local function draw_pin(view, pins, handle, entry)
  local x, y = project(view, handle)
  if not x then return end
  local frame, size, kind = view.frame, view.size, entry.kind
  local prefix = "ofrd_pin_" .. (entry.demo and "test" or handle) .. "_"
  local pin = pins[prefix]
  if not pin or pin.kind ~= kind or not frame:GetChild(prefix .. "icon")
      or not frame:GetChild(prefix .. "fill") or not frame:GetChild(prefix .. "edge") then
    pin = {kind = kind}
    pins[prefix] = pin
    picture(frame, prefix .. "edge", "fullwhite", x, y, size, size, "FF14181E")
    picture(frame, prefix .. "fill", "fullwhite", x+1, y+1, size-2, size-2, kind[7])
    picture(frame, prefix .. "icon", kind[2], x+3, y+3, size-6, size-6)
  elseif x ~= pin.x or y ~= pin.y then
    frame:GetChild(prefix .. "edge"):SetOffset(x, y)
    frame:GetChild(prefix .. "fill"):SetOffset(x+1, y+1)
    frame:GetChild(prefix .. "icon"):SetOffset(x+3, y+3)
  end
  pin.x, pin.y, pin.seen = x, y, true
  if view.mx and math.abs(view.mx - x - size/2) <= size/2 and math.abs(view.my - y - size/2) <= size/2 then
    view.hover = entry
  end
end

local function cursor(view)
  view.mx = ui.GetCursorPosX() * ui.GetClientInitialWidth() / ui.GetSceneWidth() - view.frame:GetGlobalX()
  view.my = ui.GetCursorPosY() * ui.GetClientInitialHeight() / ui.GetSceneHeight() - view.frame:GetGlobalY()
end

local function render(name, view)
  if not view then clear_map(name) return 0 end
  local frame, pins = view.frame, drawn[name]
  for _, pin in pairs(pins) do pin.seen = false end
  if ui.GetCursorPosX then pcall(cursor, view) end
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
  for prefix, pin in pairs(pins) do
    if pin.seen then count = count + 1
    else
      drop_pin(frame, prefix)
      pins[prefix] = nil
    end
  end
  local hint = frame:GetChild("ofrd_hint")
  if view.hover then
    local monster = not view.hover.demo and GetClassByType("Monster", view.hover.class_id)
    local w = math.min(290, view.width)
    local x = math.max(0, math.min(view.width-w, math.floor(view.mx)-15))
    local y = math.floor(view.my) + (view.my < 40 and 16 or -34)
    hint = control(frame, "richtext", "ofrd_hint", x, y, w, 24)
    hint:EnableHitTest(0)
    hint:EnableResizeByText(0)
    hint:SetTextMaxWidth(w)
    hint:SetText("{ol}{b}{s15}{#FFE198}" .. view.hover.kind[lang()] .. "  {#FFFFFF}" ..
      (view.hover.demo and "TEST" or (monster and monster.Name or "")))
  elseif hint then hint:ShowWindow(0) end
  return count
end

local function clear_tracking()
  for _, entry in pairs(tracked) do remove_marker(entry) end
  tracked, next_wide = {}, 0
  for name in pairs(destinations) do
    clear_map(name)
    stats[name] = 0
  end
  stats.nearby, stats.wide_count = 0, 0
end

function CLOVERFINDER_RD_RESET()
  stats = {scans = 0, wide = 0, hits = 0, errors = 0, ms = 0, peak = 0, wide_errors = 0}
  clear_tracking()
  remove_marker(preview)
  preview, next_scan, zone, paused, quiet = nil, 0, nil, nil, false
end

-- Keep wide membership separate from a nearby visit. Only nearby visits may send alerts.
local function inspect(object, now, near)
  local handle = GetHandle(object)
  if not handle or handle == 0 then return end
  local actor = world.GetActor(handle)
  if not actor then return end
  if actor.IsDead and actor:IsDead() == 1 then
    remove_marker(tracked[handle])
    tracked[handle] = nil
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

local function collect(pc, now, near)
  local list, count = SelectObject(pc, near and RADIUS or MAP_RADIUS, "ENEMY")
  assert(type(count) == "number" and (count == 0 or list), "Invalid enemy list")
  if near then
    stats.scans, stats.nearby = stats.scans + 1, count
  else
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
  if not entry.notified then
    entry.notified = true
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

local function get_views()
  for _, key in ipairs(order) do
    if settings["map_" .. key] then return map_view("minimap"), map_view("map") end
  end
end

local function update_views(mini, area)
  for name in pairs(destinations) do
    local view = mini
    if name == "map" then view = area end
    local ok, count = pcall(render, name, view)
    if ok then stats[name] = count else report_error(count) end
  end
end

local function scan(now)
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
  collect(pc, now, true)
  local ready, mini, area = pcall(get_views)
  if not ready then report_error(mini) mini, area = nil, nil end
  local wide = mini or area
  if not wide then
    next_wide, stats.wide_count = 0, 0
  elseif now >= next_wide then
    next_wide = now + 0.5
    local success, err = pcall(collect, pc, now, false)
    if not success then
      stats.wide_errors = stats.wide_errors + 1
      report_error(err)
      wide, stats.wide_count = nil, 0
    end
  end
  for handle, entry in pairs(tracked) do
    if entry.near ~= stats.scans then
      remove_marker(entry)
      entry.near, entry.notified = nil, nil
    end
    if not wide or entry.wide ~= stats.wide then entry.wide = nil end
    if not entry.near and not entry.wide then
      tracked[handle] = nil
    elseif entry.near then
      local success, err = pcall(visit, handle, entry)
      if not success then report_error(err) end
    end
  end
  quiet = false
  update_views(mini, area)
end

local function scan_clock()
  if os and os.clock then return os.clock() end
  return imcTime.GetAppTime()
end

function CLOVERFINDER_RD_UPDATE()
  if not settings or (not settings.Enabled and not preview) then return 1 end
  local now = imcTime.GetAppTime()
  if now >= next_scan then
    local start = scan_clock()
    local ok, err = pcall(scan, now)
    next_scan = now + INTERVAL
    if not ok then report_error(err) end
    stats.ms = (scan_clock() - start) * 1000
    stats.peak = math.max(stats.peak, stats.ms)
  end
  return 1
end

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

function CLOVERFINDER_RD_REGISTER()
  pcall(register)
end

function CLOVERFINDER_RD_START()
  CLOVERFINDER_RD_RESET()
  CLOVERFINDER_RD_REGISTER()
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
    say(string.format("Wide scans %d | enemies %d | failures %d | pins mini %d / area %d | %.2f ms (peak %.2f)",
      stats.wide, stats.wide_count, stats.wide_errors, stats.minimap, stats.map, stats.ms, stats.peak))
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
  special = {"Special monsters", "特殊モンスター", "특수 몬스터"},
  output = {"Display & alerts", "表示・通知", "표시 및 알림"},
  common = {"General settings", "共通設定", "공통 설정"},
  back = {"Back", "戻る", "뒤로"},
  close = {"Close", "閉じる", "닫기"},
  alert = {"Nearby alerts", "接近時の通知", "접근 시 알림"},
  pins = {"Map markers", "地図への表示", "지도에 표시"},
  type = {"Type", "種類", "종류"},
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
local page, previous_page = "special", "special"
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

local function special_page(f)
  label(f, "type", 16, 72, 122, 24, font(13, muted) .. tr("type"))
  label(f, "alert", 143, 72, 125, 24, font(13, muted) .. tr("alert"), "center")
  label(f, "pins", 268, 72, 124, 24, font(13, muted) .. tr("pins"), "center")
  for i, key in ipairs(order) do
    local y, kind = 98 + (i-1)*30, types[key]
    picture(f, "swatch_" .. key, "fullwhite", px(16), px(y+1), px(22), px(22), kind[7])
    picture(f, "icon_" .. key, kind[2], px(18), px(y+3), px(18), px(18))
    label(f, "kind_" .. key, 45, y, 102, 24, font(14) .. kind[lang()])
    toggle(f, i, "alert_" .. key, 169, y)
    toggle(f, i+6, "map_" .. key, 293, y)
  end
end

local function output_page(f)
  for i, key in ipairs({"Minimap","AreaMap","Overhead","Sound","UsePartyChat"}) do
    local y = 82 + (i-1)*31
    label(f, "out_" .. key, 18, y, 284, 24, font(14) .. tr(key))
    toggle(f, i, key, 305, y)
  end
  action(f, "test", "test", 16, 244, 206, font(13) .. tr("test"), "test_gray_button")
  label(f, "private", 231, 244, 154, 25, font(12, muted) .. tr("personal"))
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
  label(f, "title", 15, 9, 272, 25, font(16) .. NAME .. "  " .. font(12, muted) .. VERSION)
  local common = page == "common"
  local gear = action(f, "gear", "gear", 300, 9, 54,
    common and font(13, gold) .. tr("back") or "{img option_icon " .. px(18) .. " " .. px(18) .. "}")
  gear:SetTextTooltip(common and tr("back") or NAME .. "  " .. tr("common"))
  action(f, "close", "close", 355, 9, 30, font(14) .. "X", "test_gray_button"):SetTextTooltip(tr("close"))
  rule(f, "nav", 12, 69, 376)
  if common then common_page(f)
  else
    for i, tab in ipairs({"special","output"}) do
      local left = 12 + (i-1)*188
      action(f, "tab_" .. tab, tab, left, 41, 188, "")
      label(f, "caption_" .. tab, left, 41, 188, 25, font(14, page == tab and gold or muted) .. tr(tab), "center")
      if page == tab then rule(f, "underline", left+8, 68, 172, true) end
    end
    if page == "special" then special_page(f) else output_page(f) end
  end
  rule(f, "foot", 12, 281, 376)
  local note = read_only and "error" or not settings.Enabled and "stopped"
      or (not settings.AreaMap and not settings.Minimap) and "both_off" or "note"
  label(f, "note", 16, 284, 275, 25, font(12, note == "note" and muted or "FFCE87") .. tr(note))
  label(f, "slash", 293, 284, 90, 25, font(12, gold) .. "/finder", "right")
end

local centered = false
function CLOVERFINDER_RD_OPEN()
  if not settings then return end
  pcall(check_badges, dock(), true)
  local f = ui.GetFrame(ID)
  if not f then return end
  draw(f, not centered)
  centered = true
  f:ShowWindow(1)
end

local function change(key, value)
  local candidate = {}
  for k, v in pairs(settings) do candidate[k] = v end
  if key == "reset" then
    for k, v in pairs(defaults()) do candidate[k] = v end
  else
    candidate[key] = value
  end
  local was_enabled = settings.Enabled
  if save(candidate) then
    if key == "reset" or was_enabled ~= settings.Enabled then
      CLOVERFINDER_RD_RESET()
      quiet = settings.Enabled
    else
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

function CLOVERFINDER_RD_ACTION(parent, ctrl, key)
  local f = ui.GetFrame(ID)
  if not settings or not f then return end
  if key == "close" then return f:ShowWindow(0) end
  if key == "test" then return test_marker(true) end
  if key == "center" then return draw(f, true) end
  if key == "special" or key == "output" then page = key
  elseif key == "gear" then
    if page == "common" then page = previous_page
    else previous_page, page = page, "common" end
  elseif key == "smaller" or key == "larger" then
    return change("Size", math.min(130, math.max(100, settings.Size + (key == "larger" and 15 or -15))))
  elseif key == "jp" or key == "en" or key == "kr" then return change("Lang", key)
  elseif type(settings[key]) == "boolean" then return change(key, not settings[key]) end
  draw(f, false)
end

local function command(args, details)
  local cmd = string.lower(args[1] or "")
  local arg = string.lower(args[2] or "")
  if cmd == "" then return CLOVERFINDER_RD_OPEN() end
  if cmd == "status" then return status(details) end
  if cmd == "test" then return test_marker(details) end
  if cmd == "reset" then change("reset")
  elseif cmd == "on" or cmd == "off" then change("Enabled", cmd == "on")
  elseif cmd == "party" and (arg == "on" or arg == "off") then change("UsePartyChat", arg == "on")
  elseif cmd == "jp" or cmd == "ja" or cmd == "en" or cmd == "kr" then
    change("Lang", cmd == "ja" and "jp" or cmd)
  else
    say("Addons > ObjectFinder RD | /finder | /clover on | off | party on/off | jp | ja | en | kr | status | test | reset")
    return
  end
  status(details)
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
  addon:RegisterMsg("FPS_UPDATE", "CLOVERFINDER_RD_UPDATE")
  local timer = GET_CHILD_RECURSIVELY(frame, "scan_timer")
  if timer then
    timer:SetUpdateScript("CLOVERFINDER_RD_UPDATE")
    timer:EnableHideUpdate(1)
    timer:Start(INTERVAL)
  end
end
