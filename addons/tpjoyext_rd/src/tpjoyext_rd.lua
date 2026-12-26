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

-- The client rebuilds both rows and clears empty icons after a zone change.
-- Keep bindings outside quickslot.SetInfo and draw a non-interactive child.
local PAD = "joystickquickslot"
local EDITOR = "tpjoyext_rd"
local MARK = "tpjoyext_rd_mark"
local function newMap()
  return { bindings = {}, down = {}, pending = {}, conflicts = {} }
end
local game = newMap()
local edit
local function character()
  local me = session.GetMySession()
  local id = me and tostring(me:GetCID())
  if id and id:match("^%d+$") and id ~= "0" then return id end
end

local function path()
  return "../addons/tpjoyext_rd/bindings_" .. game.cid .. ".txt"
end

local function readText(file)
  local f, _, code = io.open(file, "rb")
  if not f then return nil, code end
  local text = f:read(4097)
  f:close()
  return text or ""
end

-- Parse only our own small data format. A truncated file is never an empty profile.
local function loadBindings()
  local file = path()
  local text, code = readText(file)
  if not text and code == 2 then
    text, code = readText(file .. ".bak")
    if not text and code == 2 then return {} end
    if text and not os.rename(file .. ".bak", file) then return end
  end
  if not text or #text > 4096 then return end
  local body = text:match("^TPJ1 " .. game.cid .. "\n(.*)END\n$")
  if not body then return end
  local result = {}
  while body ~= "" do
    local index, kind, id, paused, tail = body:match("^(%d+) (%a+) (%d+)(!?)\n(.*)$")
    index, id = tonumber(index), tonumber(id)
    if not index or index < 1 or index > 40 or result[index] or
       (kind ~= "pose" and kind ~= "macro") or id < 1 or id > (kind == "macro" and 10 or 2147483647) then
      return
    end
    result[index] = { kind = kind, id = id, paused = paused == "!" }
    body = tail
  end
  return result
end

local function saveBindings()
  if not game.ready or character() ~= game.cid then return false end
  local file = path()
  local text = "TPJ1 " .. game.cid .. "\n"
  for i = 1, 40 do
    local b = game.bindings[i]
    if b then
      text = text .. string.format("%d %s %d%s\n", i, b.kind, b.id, b.paused and "!" or "")
    end
  end
  text = text .. "END\n"
  local tmp, backup = file .. ".tmp", file .. ".bak"
  local f = io.open(tmp, "wb")
  if not f then return false end
  local written = f:write(text)
  if not f:close() or not written or readText(tmp) ~= text then return false end
  local current, code = readText(file)
  if current then
    os.remove(backup)
    if not os.rename(file, backup) then return false end
  elseif code ~= 2 then
    return false
  end
  if not os.rename(tmp, file) then
    if current then os.rename(backup, file) end
    return false
  end
  if current then os.remove(backup) end
  return true
end

local function available(cls)
  if not cls or not cls.Icon or cls.Icon == "None" or cls.Icon == "" then return false end
  if cls.PoseType == "Basic" then return true end
  if cls.PoseType == "Premium" then return session.loginInfo.IsPremiumState(ITEM_TOKEN) == true end
  if cls.PoseType == "Reward" then
    local account = GetMyAccountObj()
    return account and cls.RewardName and cls.RewardName ~= "None" and
      (tonumber(TryGetProp(account, cls.RewardName, 0)) or 0) >= (tonumber(cls.RewardCheckCount) or 1)
  end
  return false
end

local function poseName(cls)
  return dictionary.ReplaceDicIDInCompStr(cls.Name)
end

local function macroStatus(id)
  local row = GET_CHAT_MACRO(id)
  if row and row.macro and row.macro ~= "" then return "text" end
  if row and (tonumber(row.poseID) or 0) > 0 then return "pose" end
  return "empty"
end

local function slotAt(frame, i)
  return GET_CHILD_RECURSIVELY(frame, "slot" .. i, "ui::CSlot")
end

local function empty(slot, i)
  local data = quickslot.GetInfoByIndex(i - 1)
  if not data or data.type ~= 0 then return false end
  local icon = slot:GetIcon()
  local info = icon and icon:GetInfo()
  return not info or info.type == 0 or info:GetCategory() == "None"
end

local function current()
  return game.ready and character() == game.cid and session.GetMapName() == game.map
end

local function normal(frame)
  return frame and frame:GetUserIValue("SKL_MAX_CNT") <= 0 and frame:GetUserIValue("NEED_UPDATE_ALL") ~= 1
end

local function closeEditor()
  if edit then
    edit = nil
    ui.GetFrame(EDITOR):ShowWindow(0)
  end
end

local function mark(slot, b)
  local child = slot:GetChild(MARK)
  if not b or b.paused then
    if child then child:ShowWindow(0) end
    return
  end
  local text
  if b.kind == "macro" then
    text = "{img button_chat_normal 21 21}{ol}{s15}{b}{#FFE2A2}" .. b.id
  else
    local cls = GetClassByType("Pose", b.id)
    text = cls and cls.Icon and ("{img " .. cls.Icon .. " 29 29}") or "{ol}?"
  end
  child = child or slot:CreateOrGetControl("richtext", MARK, 1, 9, 38, 30)
  AUTO_CAST(child)
  child:EnableHitTest(0)
  child:SetTextAlign("center", "center")
  child:SetText(text)
  child:ShowWindow(1)
end

-- Ignore an empty native list during teardown. Only a matching real icon and
-- slot record in the settled character can disarm a binding. Keep it for review.
local function reconcile(frame, dropped)
  local valid = current() and normal(frame)
  local changed = false
  local now = imcTime.GetAppTime()
  game.verify = nil
  for i = 1, 40 do
    local slot = slotAt(frame, i)
    if slot then
      local b = game.bindings[i]
      if valid and empty(slot, i) then
        game.conflicts[i] = nil
        slot:SetEventScript(ui.RBUTTONUP, "TPJOYEXT_RD_EDIT")
        mark(slot, b)
      else
        mark(slot, nil)
        if valid and b and not b.paused then
          local data = quickslot.GetInfoByIndex(i - 1)
          local icon = slot:GetIcon()
          local info = icon and icon:GetInfo()
          if data and data.type > 0 and info and info.type == data.type and
             info:GetCategory() == data.category then
            -- A recreated pad can briefly show the previous character's slots.
            -- A deliberate drop is conclusive, a passive refresh needs a recheck.
            local conflict = game.conflicts[i]
            if dropped == i or (conflict and conflict.kind == data.category and
                conflict.id == data.type and now >= conflict.after) then
              b.paused, changed = true, true
            else
              if not conflict or conflict.kind ~= data.category or conflict.id ~= data.type then
                game.conflicts[i] = { kind = data.category, id = data.type, after = now + 1 }
              end
              game.verify = true
            end
          else
            game.conflicts[i] = nil
          end
        end
      end
    end
  end
  if changed and not saveBindings() then ui.SysMsg("tpJoyExt RD: Failed to save suspended bindings.") end
end

-- Some HUD rebuilds replace controls without a list notification. Only inspect
-- bound slots here. Never infer removal from an empty frame or a missing child.
local function needsRepair(frame)
  if not normal(frame) then return false end
  for i, b in pairs(game.bindings) do
    if not b.paused then
      local slot = slotAt(frame, i)
      if slot then
        local tag = slot:GetChild(MARK)
        if empty(slot, i) ~= (tag ~= nil and tag:IsVisible() == 1) then return true end
      end
    end
  end
  return false
end

local function editable(i)
  local frame = ui.GetFrame(PAD)
  if not current() or not normal(frame) or quickslot.GetLockState() ~= 0 or
     IsJoyStickMode() == 0 or frame:IsVisible() ~= 1 then return false end
  local slot = slotAt(frame, i)
  return slot and empty(slot, i)
end

local labels = {
  Japanese = { "枠", "ポーズ", "チャットマクロ", "本文あり", "ポーズのみ", "空き", "解除", "登録",
    "選択して登録", "実行時に発言します", "停止中", "F8 で編集" },
  kr = { "슬롯", "포즈", "채팅 매크로", "메시지", "포즈만", "비어 있음", "해제", "등록",
    "선택 후 등록", "실행 시 채팅 전송", "중지됨", "F8 편집" },
  en = { "Slot", "Poses", "Chat macros", "Text", "Pose only", "Empty", "Clear", "Assign",
    "Select a shortcut", "Sends chat when used", "Paused", "Edit with F8" }
}
local function renderEditor()
  local t = labels[option.GetCurrentCountry()] or labels.en
  local f = ui.GetFrame(EDITOR)
  local function button(name, x, y, w, h, text, arg, active, tip)
    local c = f:CreateOrGetControl("button", name, x, y, w, h)
    AUTO_CAST(c)
    c:SetSkinName(active and "test_pvp_btn" or "test_gray_button")
    c:SetText("{ol}{s14}{b}" .. text)
    c:SetTextTooltip(tip or "")
    c:SetEventScript(ui.LBUTTONUP, "TPJOYEXT_RD_CHOOSE")
    c:SetEventScriptArgString(ui.LBUTTONUP, arg)
    c:ShowWindow(1)
    return c
  end
  local function caption(name, x, y, w, text)
    local c = f:CreateOrGetControl("richtext", name, x, y, w, 24)
    AUTO_CAST(c)
    c:EnableHitTest(0)
    c:SetTextMaxWidth(w)
    c:SetText("{ol}{s15}{b}" .. text)
  end
  caption("header", 16, 12, 340, "tpJoyExt RD    " .. t[1] .. " " .. edit.slot)
  button("exit", 366, 8, 28, 26, "×", "close")
  local pose = edit.kind == "pose"
  button("poses", 14, 43, 184, 30, t[2], "pose", pose)
  button("macros", 204, 43, 190, 30, t[3], "macro", not pose)
  for i = 1, 24 do
    local old = f:GetChild("pose" .. i)
    if old then old:ShowWindow(0) end
    local id = pose and edit.poses[(edit.page - 1) * 24 + i]
    if id then
      local cls = GetClassByType("Pose", id)
      button("pose" .. i, 14 + (i - 1) % 6 * 64, 81 + math.floor((i - 1) / 6) * 44,
        59, 41, "{img " .. cls.Icon .. " 31 31}", "pick" .. id, edit.id == id, poseName(cls))
    end
  end
  for i = 1, 10 do
    local old = f:GetChild("macro" .. i)
    if old then old:ShowWindow(0) end
    if not pose then
      local status = macroStatus(i)
      local label = status == "text" and t[4] or (status == "pose" and t[5] or t[6])
      button("macro" .. i, i <= 5 and 14 or 206, 81 + (i - 1) % 5 * 35, 188, 32,
        "{img button_chat_normal 20 20}  " .. i .. "   " .. label, "pick" .. i, edit.id == i)
    end
  end
  local pages = math.max(1, math.ceil(#edit.poses / 24))
  button("prev", 14, 261, 48, 25, "<", "prev"):ShowWindow(pose and edit.page > 1 and 1 or 0)
  button("next", 346, 261, 48, 25, ">", "next"):ShowWindow(pose and edit.page < pages and 1 or 0)
  caption("page", 148, 265, 190, pose and (edit.page .. " / " .. pages) or t[12])
  local summary = t[9]
  if edit.id then
    if pose then
      local cls = GetClassByType("Pose", edit.id)
      summary = cls and poseName(cls) or "?"
    else
      local status = macroStatus(edit.id)
      summary = "#" .. edit.id .. "   " .. (status == "text" and ("{#FFCC83}" .. t[10])
        or (status == "pose" and t[5] or t[6]))
    end
  end
  local old = game.bindings[edit.slot]
  caption("selection", 16, 295, 380, (old and old.paused and (t[11] .. "   ") or "") .. summary)
  button("clear", 14, 325, 120, 30, t[7], "clear"):SetEnable(old and 1 or 0)
  button("save", 260, 325, 134, 30, t[8], "save", true):SetEnable(edit.id and 1 or 0)
  f:ShowWindow(1)
end

function TPJOYEXT_RD_EDIT(frame, slot)
  AUTO_CAST(slot)
  local i = slot:GetSlotIndex() + 1
  if not empty(slot, i) then
    QUICKSLOTNEXPBAR_SLOT_USE(frame, slot, "None", 0)
    return
  end
  if not editable(i) then return end
  local b = game.bindings[i]
  edit = { slot = i, kind = b and b.kind or "pose", id = b and b.id, poses = {}, page = 1 }
  local list, count = GetClassList("Pose")
  for n = 0, count - 1 do
    local cls = GetClassByIndexFromList(list, n)
    if available(cls) then
      table.insert(edit.poses, cls.ClassID)
      if edit.kind == "pose" and edit.id == cls.ClassID then edit.page = math.ceil(#edit.poses / 24) end
    end
  end
  renderEditor()
end

function TPJOYEXT_RD_CHOOSE(frame, ctrl, action)
  if not edit or not editable(edit.slot) then closeEditor() return end
  if action == "close" then closeEditor() return end
  if action == "save" or action == "clear" then
    local index = edit.slot
    local old = game.bindings[index]
    if action == "save" then
      if not edit.id then return end
      if edit.kind == "pose" and not available(GetClassByType("Pose", edit.id)) then return end
      game.bindings[index] = { kind = edit.kind, id = edit.id }
    else
      game.bindings[index] = nil
    end
    if not saveBindings() then
      game.bindings[index] = old
      ui.SysMsg("tpJoyExt RD: Unable to save shortcuts. Check addons/tpjoyext_rd.")
      return
    end
    closeEditor()
    reconcile(ui.GetFrame(PAD))
    return
  elseif action == "pose" or action == "macro" then
    if edit.kind ~= action then edit.kind, edit.id = action, nil end
  elseif action == "next" and edit.page * 24 < #edit.poses then
    edit.page = edit.page + 1
  elseif action == "prev" and edit.page > 1 then
    edit.page = edit.page - 1
  else
    local id = tonumber(action:match("^pick(%d+)$"))
    if id and id > 0 and (edit.kind == "pose" or id <= 10) then edit.id = id end
  end
  renderEditor()
end

-- Match the client's confirmed event, including changes made outside the pad.
-- A delayed property refresh must not repaint an older state over a newer one.
local function refreshAbility(name, pending)
  local pad, bar = ui.GetFrame(PAD), ui.GetFrame("quickslotnexpbar")
  if not normal(pad) or not bar then return false end
  local cls = GetClass("Ability", name)
  if not cls then return true end
  local obj = GetAbilityIESObject(GetMyPCObject(), name)
  local state = obj and tonumber(TryGetProp(obj, "ActiveState"))
  local confirmed = pending.value
  local matched = state ~= nil and (confirmed == nil or state == confirmed)
  for i = 1, 40 do
    local slot = slotAt(pad, i)
    local icon = slot and slot:GetIcon()
    local info = icon and icon:GetInfo()
    if info and info:GetCategory() == "Ability" and info.type == cls.ClassID then
      if matched then
        SET_ABILITY_TOGGLE_COLOR(icon, cls.ClassID)
      elseif confirmed ~= nil then
        icon:SetColorTone(bar:GetUserConfig(confirmed == 1 and "COLOR_TOGGLE_ABILITY_ON" or "COLOR_TOGGLE_ABILITY_OFF"))
      end
    end
  end
  return matched and confirmed ~= nil
end

function TPJOYEXT_RD_ABILITY(frame, msg, name, value)
  if not current() or not name or name == "" then return end
  value = tonumber(value)
  if value ~= 0 and value ~= 1 then value = nil end
  local pending = { value = value, untilTime = imcTime.GetAppTime() + 0.6 }
  game.pending[name] = pending
  refreshAbility(name, pending)
end

local function isVisible(name)
  local f = ui.GetFrame(name)
  return f and f:IsVisible() == 1
end

local function blocked()
  if edit or IsJoyStickMode() == 0 or ui.CheckHoldedUI() == true or GetCraftState() == 1 or
     IsKeyboardSelectMode() == 1 or (QUICKACTIONBOARD and QUICKACTIONBOARD.joystickFocus) or
     isVisible("chat") or isVisible("chatmacro") or isVisible("monsterquickslot") or
     isVisible("joystickrestquickslot") then
    return true
  end
  local focus = ui.GetFocusObject()
  return focus and focus:GetClassString() == "ui::CEditControl"
end

local function useBinding(frame, slot, i, button)
  local b = game.bindings[i]
  if not b or b.paused then return false end
  AUTO_CAST(slot)
  if not empty(slot, i) then return false end
  if game.down[button] then return true end
  game.down[button] = true
  if not current() or not normal(frame) or frame:IsVisible() ~= 1 or blocked() then return true end
  local tag = slot:GetChild(MARK)
  if not tag or tag:IsVisible() ~= 1 then
    game.dirty = true
    return true
  end
  if b.kind == "pose" then
    local cls = GetClassByType("Pose", b.id)
    if available(cls) then
      local hide = IS_MACRO_UNVISIBLE_WEAPON_POSE(cls.ClassName)
      SOCIAL_POSE(frame, slot, hide and "UnVisibleWeapon" or "None", b.id)
    end
  elseif macroStatus(b.id) ~= "empty" then
    EXEC_CHATMACRO(b.id)
  end
  return true
end

local function releaseButtons()
  for button = 0, 3 do
    local key = "JOY_BTN_" .. (button + 1)
    if joystick.IsKeyPressed(key) ~= 1 and (not joystick.IsKeyHeld or joystick.IsKeyHeld(key) ~= 1) then
      game.down[button] = nil
    elseif (QUICKACTIONBOARD and QUICKACTIONBOARD.joystickFocus) or edit then
      game.down[button] = true
    end
  end
end

local function resetMap()
  closeEditor()
  game = newMap()
  local pad = ui.GetFrame(PAD)
  if pad then reconcile(pad) end
end

function TPJOYEXT_RD_ZONE(frame, msg)
  if msg == "START_LOADING" or msg == "MOVE_ZONE" then
    resetMap()
    return
  end
  if msg == "GAME_START" or (game.ready and not current()) then
    resetMap()
    layout()
  end
  if not game.ready and not game.failed and (msg == "GAME_START_3SEC" or not game.start) then
    game.start = imcTime.GetAppTime() + (msg == "GAME_START_3SEC" and 0 or 3)
  end
  game.dirty = true
end

function TPJOYEXT_RD_DIRTY()
  game.dirty = true
end

function TPJOYEXT_RD_TICK()
  local now = imcTime.GetAppTime()
  if game.ready and not game.dirty and not next(game.pending) and now < (game.check or 0) then return 1 end
  game.check = now + 0.5
  if game.ready and not current() then
    resetMap()
    game.start = now + 3
    return 1
  end
  if not game.ready and game.start and now >= game.start then
    local id, map = character(), session.GetMapName()
    if not id or not map or map == "" or map == "None" then return 1 end
    game.cid, game.map, game.start = id, map, nil
    local bindings = loadBindings()
    if not bindings then
      game.failed = true
      ui.SysMsg("tpJoyExt RD: Cannot load shortcuts. Original data preserved.")
      return 1
    end
    game.bindings, game.ready, game.dirty = bindings, true, true
    for i = 0, 3 do game.down[i] = true end
  end
  if not game.ready then return 1 end
  local pad = ui.GetFrame(PAD)
  if edit and not editable(edit.slot) then closeEditor() end
  if pad and (game.dirty or game.verify or pad:GetUserIValue("SKL_MAX_CNT") ~= game.transformed
      or (pad:IsVisible() == 1 and needsRepair(pad))) then
    game.transformed = pad:GetUserIValue("SKL_MAX_CNT")
    game.dirty = false
    reconcile(pad)
  end
  for name, pending in pairs(game.pending) do
    if refreshAbility(name, pending) or now >= pending.untilTime then game.pending[name] = nil end
  end
  return 1
end

-- Schedule after the stock function, including the deferred rebuild on pad open.
local function watchSlots(name, drop)
  local original = _G[name]
  if not original or rd[name] == original then return end
  local function finish(slot, ...)
    if drop and game.ready and slot then
      AUTO_CAST(slot)
      local index = slot:GetSlotIndex() + 1
      if game.bindings[index] then reconcile(ui.GetFrame(PAD), index) end
    end
    TPJOYEXT_RD_DIRTY()
    return ...
  end
  local function after(...)
    local _, slot = ...
    return finish(slot, original(...))
  end
  rd[name], _G[name] = after, after
end

local function startActions(addon, frame)
  for _, event in ipairs({ "START_LOADING", "MOVE_ZONE", "GAME_START", "ZONE_ENTER_COMPLETE", "GAME_START_3SEC" }) do
    addon:RegisterMsg(event, "TPJOYEXT_RD_ZONE")
  end
  for _, event in ipairs({ "QUICKSLOT_LIST_GET", "JOYSTICK_QUICKSLOT_LIST_GET" }) do
    addon:RegisterMsg(event, "TPJOYEXT_RD_DIRTY")
  end
  addon:RegisterMsg("RESET_ABILITY_ACTIVE", "TPJOYEXT_RD_ABILITY")
  watchSlots("JOYSTICK_QUICKSLOT_UPDATE_ALL_SLOT")
  watchSlots("CLEAR_QUICKSLOT_SLOT")
  watchSlots("JOYSTICK_QUICKSLOT_ON_DROP", true)
  watchSlots("QUICKSLOTNEXPBAR_ON_DROP", true)
  local timer = GET_CHILD_RECURSIVELY(frame, "action_timer", "ui::CAddOnTimer")
  if frame.EnableHideProcess then frame:EnableHideProcess(1) end
  timer:EnableHideUpdate(1)
  timer:SetUpdateScript("TPJOYEXT_RD_TICK")
  timer:Start(0.05)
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
  if slot and not useBinding(frame, slot, number + 1, button) then
    QUICKSLOTNEXPBAR_SLOT_USE(frame, slot, "None", 0)
  end
end

local function updateInput(frame)
  if not frame or IsJoyStickMode() == 0 then
    return
  end
  releaseButtons()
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
  startActions(addon, frame)
  addon:RegisterMsg("TPUTIL_START", "TPJOYEXT_RD_GAME_START")
  local util = GetTpUtil and GetTpUtil()
  if util and util.PCL then
    inventory, messages = util.Inv, util.MBox
    util.PCL(loadSettings, util)
  end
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
