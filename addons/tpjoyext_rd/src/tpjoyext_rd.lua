-- tpJoyExt RD by rinodrops, based on tpJoyExt v0.2.5 by TP＠黒猫亭
-- https://github.com/kuronekotei/ToSAddon/tree/master/tpJoyExt
local inventory, messages

local ADDON_NAME = "TPJOYEXT_RD"
_G[ADDON_NAME] = _G[ADDON_NAME] or {}
local rd = _G[ADDON_NAME]
rd.StgPath = rd.StgPath or "../addons/tpjoyext_rd/stg_tpjoyext_rd.lua"

local legacyPath = "../addons/tpjoyext/stg_tpjoyext.lua"
-- MsgBoxOK2 was disabled in v0.2.5 and is intentionally omitted.
local settings = { RideOverRide = true, MsgBoxOK1 = false, AutoDisOma = false }
rd.Stg = settings
local settingsLayout = {
  { name = "_", comm = "tpJoyExt RD 設定" },
  { name = "RideOverRide", comm = "肩ボタン4個と△/Yで騎乗、×/Aで下乗" },
  { name = "MsgBoxOK1", comm = "R1+R2 と決定ボタンで一部の確認ダイアログに応答" },
  { name = "AutoDisOma", comm = "ディスペラーまたはお守りを自動で有効化（ディスペラー優先）" },
}

-- Import only literal flags written by tpUtil. Never run or modify the old settings file.
local function readFlags(path)
  local file = io.open(path, "r")
  if not file then
    return false
  end
  for line in file:lines() do
    local code = line:gsub("%-%-.*$", "")
    local key, value = code:match('^%s*stg%["(%w+)"%]%s*=%s*(%a+)%s*;?%s*$')
    if settings[key] ~= nil and (value == "true" or value == "false") then
      settings[key] = value == "true"
    end
  end
  file:close()
  return true
end

local function loadSettings(util)
  if not readFlags(rd.StgPath) then
    readFlags(legacyPath)
    util.SaveStg(ADDON_NAME, rd.StgPath, settings, settingsLayout)
  end
end

-- The client already has all 40 slots. Keep both sets, including the client's
-- OpenScp, padUiKey, timers and deferred refresh path.
local groups = {
  -- original box name, key mask, upper-row label
  { "L1", 1 },
  { "L2", 4 },
  { "L1R1", 3 },
  { "R1", 2 },
  { "R2", 8 },
  { "L1", 5, "L1+L2" },
  { "L2", 6, "L2+R1" },
  { "L1R1", 12, "L2+R2" },
  { "R1", 10, "R1+R2" },
  { "R2", 9, "L1+R2" },
}
local offsets = {}
for i, group in ipairs(groups) do
  group.box = group[1] .. "_slot_Set" .. (i > 5 and "2" or "1")
  if i > 5 then
    group.label = (group[1] == "L1R1" and "L1+R1" or group[1]) .. "_Set2"
    offsets[group[2]] = (i - 1) * 4
  end
end
offsets[3] = 8

local function setUpperLabel(frame, group)
  local box = GET_CHILD_RECURSIVELY(frame, group.box, "ui::CGroupBox")
  if not box then
    return
  end
  -- The stock richtext has a fixed XML format. Give our caption its own
  -- control so a refresh can't restore the original single-button text.
  local label = box:CreateOrGetControl("richtext", "tpjoyext_rd_key_" .. group[1], 9, 11, 120, 24)
  if not label then
    return
  end
  tolua.cast(label, "ui::CRichText")
  label:EnableHitTest(0)
  label:SetFontName("yellow_14_ol")
  label:SetText(group[3])
  label:ShowWindow(1)
  local original = box:GetChild(group.label)
  if original then
    original:ShowWindow(0)
  end
end

local function layout()
  local frame = ui.GetFrame("joystickquickslot")
  if not frame then
    return false
  end
  local first = frame:GetChild("Set1")
  local second = frame:GetChild("Set2")
  if not first or not second then
    return false
  end
  frame:Resize(frame:GetWidth(), 270)
  first:SetMargin(0, 0, 0, 15)
  second:SetMargin(0, 0, 0, 115)
  first:ShowWindow(1)
  second:ShowWindow(1)
  for _, name in ipairs({ "L2R2", "L2R2_Set1", "L2R2_Set2" }) do
    local ctrl = frame:GetChild(name)
    if ctrl then
      ctrl:ShowWindow(0)
    end
  end
  for i = 6, 10 do
    setUpperLabel(frame, groups[i])
  end
  return true
end

local function keyMask()
  -- As of patch 417723 only L1/R1 use the held state.
  local held = joystick.IsKeyHeld or joystick.IsKeyPressed
  local l1, r1 = held("JOY_BTN_5"), held("JOY_BTN_6")
  local l2, r2 = joystick.IsKeyPressed("JOY_BTN_7"), joystick.IsKeyPressed("JOY_BTN_8")
  return l1 + 2 * r1 + 4 * l2 + 8 * r2
end

local function execute(index)
  local frame = ui.GetFrame("joystickquickslot")
  if not frame then
    return
  end
  if frame:IsVisible() == 0 then
    local monster = ui.GetFrame("monsterquickslot")
    if monster and monster:IsVisible() == 1 then
      local slot = monster:GetChildRecursively("slot" .. (index + 1))
      if slot then
        QUICKSLOTNEXPBAR_SLOT_USE(monster, slot, "None", 0)
      end
      return
    end
  end
  local rest = ui.GetFrame("joystickrestquickslot")
  if rest and rest:IsVisible() == 1 then
    REST_JOYSTICK_SLOT_USE(rest, index)
    return
  end
  local mask, button = keyMask(), index % 4
  if mask == 15 then
    if settings.RideOverRide and (button == 2 or button == 1) then
      ON_RIDING_VEHICLE(button == 2 and 1 or 0)
    end
    return
  end
  if mask == 7 or mask == 11 or mask == 13 or mask == 14 then
    return
  end
  if mask == 10 and settings.MsgBoxOK1 and messages and messages.CheckMsg and messages.CheckMsg() then
    messages.BtnOK()
    return
  end
  local number = offsets[mask] and (offsets[mask] + button) or index
  local slot = frame:GetChildRecursively("slot" .. (number + 1))
  if slot then
    QUICKSLOTNEXPBAR_SLOT_USE(frame, slot, "None", 0)
  end
end

local function updateInput(frame)
  if not frame or IsJoyStickMode() == 0 then
    return
  end
  if not settings.RideOverRide and joystick.IsKeyPressed("JOY_L1L2") == 1 then
    if joystick.IsKeyPressed("JOY_UP") == 1 then
      ON_RIDING_VEHICLE(1)
    end
    if joystick.IsKeyPressed("JOY_DOWN") == 1 then
      ON_RIDING_VEHICLE(0)
    end
  end
  local mask = keyMask()
  for _, group in ipairs(groups) do
    local box = frame:GetChildRecursively(group.box)
    if box then
      box:SetSkinName(mask == group[2] and padslot_onskin or padslot_offskin)
    end
  end
end

local function swap()
  if GetChangeUIMode and GetChangeUIMode() == 0 and IsJoyStickMode() == 0 and JOYSTICK_INPUT then
    JOYSTICK_INPUT()
  end
  layout()
end

function TPJOYEXT_RD_ON_INIT(addon, frame)
  JOYSTICK_QUICKSLOT_EXECUTE = execute
  UPDATE_JOYSTICK_INPUT = updateInput
  JOYSTICK_QUICKSLOT_SWAP = swap
  QUICKSLOT_INIT = layout
  CHECK_SLOT_ON_ACTIVEJOYSTICKSLOTSET = function()
    return true
  end
  addon:RegisterMsg("GAME_START", "TPJOYEXT_RD_LAYOUT")
  addon:RegisterMsg("TPUTIL_START", "TPJOYEXT_RD_GAME_START")
  local util = GetTpUtil and GetTpUtil()
  if util and util.PCL then
    inventory, messages = util.Inv, util.MBox
    util.PCL(loadSettings, util)
  end
end

function TPJOYEXT_RD_LAYOUT()
  layout()
end

function TPJOYEXT_RD_GAME_START()
  if inventory and inventory.MyLst then
    local ok, message = pcall(rd.TPJOYEXT_RD_AUTOEXE)
    if not ok then
      CHAT_SYSTEM(message)
    end
  end
end

function rd.TPJOYEXT_RD_AUTOEXE()
  if settings.AutoDisOma == true then
    local itm = inventory.MyLst["Dispeller_1"]
    if itm ~= nil then
      local invItem = GET_PC_ITEM_BY_GUID(itm.Guid)
      if invItem ~= nil then
        INV_ICON_USE(invItem)
        return
      end
    end
    local itm = inventory.MyLst["Bujeok_1"]
    if itm ~= nil then
      local invItem = GET_PC_ITEM_BY_GUID(itm.Guid)
      if invItem ~= nil then
        INV_ICON_USE(invItem)
        return
      end
    end
  end
end
