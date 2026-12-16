-- SPDX-License-Identifier: GPL-3.0-only
-- Based on Clover Finder v2.0.1 by Toukibi. See LICENSE and README.md.
-- Modified by rinodrops on 2026-12-16: new scan, marker lifecycle and settings migration.
local NAME = "CloverFinder RD"
local SETTINGS = "../addons/cloverfinder_rd/setting.json"
local LEGACY = "../addons/cloverfinder/setting.json"
local INTERVAL, RADIUS = 0.25, 200
local acutil, settings
local tracked, preview, nextScan, zone = {}, nil, 0, nil
local stats = {}

-- The original ID 5028 represents both gold and silver. Preserve color priority
-- even when the client returns multiple effects in a different order.
local types = {
  gold      = {1, "icon_item_jewelrybox", "gacha_01", "Gold", "金色"},
  silver    = {2, "icon_item_jewelrybox", "gacha_02", "Silver", "銀色"},
  blue      = {3, "icon_expup_total",     "gacha_01", "Blue", "青色"},
  red       = {4, "icon_state_medium",    "gacha_03", "Red", "赤色"},
  elite     = {5, "icon_fieldboss",       "gacha_03", "Elite", "エリート"},
  challenge = {6, "minimap_indun",        "gacha_03", "Challenge", "チャレンジモード"}
}
local buffs = {
  [5028] = types.silver, [5079] = types.blue, [5086] = types.red,
  [5087] = types.elite, [5105] = types.challenge
}

local function say(message)
  CHAT_SYSTEM("[" .. NAME .. "] " .. message)
end

local function defaults()
  local jp = option and option.GetCurrentCountry and option.GetCurrentCountry() == "Japanese"
  return {Enabled = true, Lang = jp and "jp" or "en", UsePartyChat = false}
end

local function save()
  local ok, _, err = pcall(acutil.saveJSON, SETTINGS, settings)
  if not ok or err then say("Could not save settings. Check the addons/cloverfinder_rd folder.") end
end

local function loadSettings()
  local result = defaults()
  local ok, data = pcall(acutil.loadJSON, SETTINGS)
  local migrate = ok and data == nil
  if migrate then ok, data = pcall(acutil.loadJSON, LEGACY) end
  if ok and type(data) == "table" then
    if type(data.Enabled) == "boolean" then result.Enabled = data.Enabled end
    if type(data.UsePartyChat) == "boolean" then result.UsePartyChat = data.UsePartyChat end
    if data.Lang == "en" then result.Lang = "en" end
    if data.Lang == "jp" or data.Lang == "ja" then result.Lang = "jp" end
  elseif not ok or data ~= nil then
    say("Invalid settings. Using defaults for this session.")
    migrate = false
  end
  settings = result
  if migrate then save() end
end

local function removeMarker(entry)
  if not entry or not entry.frame then return end
  local name = entry.frame
  entry.frame = nil
  if ui.GetFrame(name) then ui.DestroyFrame(name) end
end

function CLOVERFINDER_RD_RESET()
  for _, entry in pairs(tracked) do removeMarker(entry) end
  removeMarker(preview)
  tracked, preview, nextScan, zone = {}, nil, 0, nil
  stats = {scans = 0, nearby = 0, hits = 0, errors = 0}
end

local function reportError(err)
  stats.errors = stats.errors + 1
  stats.lastError = tostring(err)
  if stats.errors == 1 then say("Scan error. Use /clover status for details.") end
end

local function placeMarker(entry, handle, kind, suffix)
  local name = "cloverfinder_rd_mark_" .. suffix
  entry.frame = name
  local frame = ui.GetFrame(name) or ui.CreateNewFrame("hair_gacha_popup", name, 0)
  if not frame then return false end
  local icon = GET_CHILD_RECURSIVELY(frame, "itemimg")
  local bg = GET_CHILD_RECURSIVELY(frame, "itembgimg")
  local bonus = GET_CHILD_RECURSIVELY(frame, "bonusimg")
  if not icon or not bg then
    removeMarker(entry)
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

local function findBuff(handle)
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

local function notify(kind, classID)
  imcSound.PlaySoundEvent("sys_levelup")
  if not settings.UsePartyChat then return end
  local monster = GetClassByType("Monster", classID)
  if not monster or not monster.Name then return end
  if settings.Lang == "jp" then
    ui.Chat("/p " .. kind[5] .. "の" .. monster.Name .. "を発見！")
  else
    ui.Chat("/p " .. kind[4] .. " " .. monster.Name .. " spotted!")
  end
end

local function inspect(object, now)
  local handle = GetHandle(object)
  if not handle or handle == 0 then return end
  local entry = tracked[handle]
  local actor = world.GetActor(handle)
  if not actor then return end
  local classID = actor:GetType()
  if entry and entry.classID ~= classID then
    removeMarker(entry)
    entry = nil
  end
  if not entry then
    entry = {classID = classID, attempts = 0, due = now}
    tracked[handle] = entry
  end
  entry.seen = stats.scans
  if now < entry.due then return end
  if entry.detected and entry.frame and ui.GetFrame(entry.frame) then return end

  -- Retry promptly at spawn, then check once every two seconds for late buffs.
  entry.attempts = entry.attempts + 1
  entry.due = now + (entry.attempts < 8 and INTERVAL or 2)
  local kind = entry.detected or findBuff(handle)
  if not kind then return end
  if not placeMarker(entry, handle, kind, tostring(handle)) then
    stats.lastError = "Marker frame unavailable"
    return
  end
  if not entry.detected then
    entry.detected = kind
    stats.hits = stats.hits + 1
    notify(kind, classID)
  end
end

local function scan(now)
  local current = session.GetMapName()
  if zone and current ~= zone then CLOVERFINDER_RD_RESET() end
  zone = current
  if preview and now >= preview.expires then
    removeMarker(preview)
    preview = nil
  end
  if not settings.Enabled then return end
  local pc = GetMyPCObject()
  if not pc then return end
  local objects, count = SelectObject(pc, RADIUS, "ENEMY")
  stats.scans = stats.scans + 1
  stats.nearby = count or 0
  for i = 1, stats.nearby do
    if objects and objects[i] then
      local ok, err = pcall(inspect, objects[i], now)
      if not ok then reportError(err) end
    end
  end
  for handle, entry in pairs(tracked) do
    if entry.seen ~= stats.scans then
      removeMarker(entry)
      tracked[handle] = nil
    end
  end
end

function CLOVERFINDER_RD_UPDATE()
  if not settings or (not settings.Enabled and not preview) then return 1 end
  local now = imcTime.GetAppTime()
  if now >= nextScan then
    nextScan = now + INTERVAL
    local ok, err = pcall(scan, now)
    if not ok then reportError(err) end
  end
  return 1
end

local function status()
  local msg = string.format("%s | party %s | %s | scans %d | nearby %d | detections %d | errors %d",
    settings.Enabled and "ON" or "OFF", settings.UsePartyChat and "ON" or "OFF",
    settings.Lang, stats.scans, stats.nearby, stats.hits, stats.errors)
  say(msg)
  if stats.lastError then say(stats.lastError) end
end

local function command(args)
  local cmd = string.lower(args[1] or "")
  local arg = string.lower(args[2] or "")
  if cmd == "status" then return status() end
  if cmd == "test" then
    local handle = session.GetMyHandle()
    if not handle or not world.GetActor(handle) then return say("Player unavailable.") end
    removeMarker(preview)
    preview = {expires = imcTime.GetAppTime() + 4}
    local ok, shown = pcall(placeMarker, preview, handle, types.gold, "preview")
    if ok and shown then
      imcSound.PlaySoundEvent("sys_levelup")
    else
      say(ok and "Marker frame unavailable." or tostring(shown))
    end
    return
  end
  if cmd == "reset" then
    settings = defaults()
    CLOVERFINDER_RD_RESET()
  elseif cmd == "on" or cmd == "off" then
    settings.Enabled = cmd == "on"
    if not settings.Enabled then CLOVERFINDER_RD_RESET() end
  elseif cmd == "party" and (arg == "on" or arg == "off") then
    settings.UsePartyChat = arg == "on"
  elseif cmd == "jp" or cmd == "ja" or cmd == "en" then
    settings.Lang = cmd == "ja" and "jp" or cmd
  else
    say("/clover on | off | party on/off | jp | ja | en | status | test | reset")
    return
  end
  save()
  status()
end

function CLOVERFINDER_RD_ON_INIT(addon, frame)
  local ok, lib = pcall(require, "acutil")
  if not ok or type(lib) ~= "table" then
    say("acutil.lua and json.lua are required. Check Addon Manager.")
    return
  end
  acutil = lib
  CLOVERFINDER_RD_RESET()
  loadSettings()
  acutil.slashCommand("/clover", command)
  addon:RegisterMsg("GAME_START", "CLOVERFINDER_RD_RESET")
  addon:RegisterMsg("FPS_UPDATE", "CLOVERFINDER_RD_UPDATE")
  local timer = GET_CHILD_RECURSIVELY(frame, "scan_timer")
  if timer then
    timer:SetUpdateScript("CLOVERFINDER_RD_UPDATE")
    timer:EnableHideUpdate(1)
    timer:Start(INTERVAL)
  end
end
