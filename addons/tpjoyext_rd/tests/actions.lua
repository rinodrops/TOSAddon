-- Run the packaged Lua against isolated files, a replaceable HUD and fake input.
return function(source, dir, client)
  local function noop() end
  local function zero() return 0 end
  local function widget(name)
    local w = { name = name, children = {}, shown = 1, events = {}, args = {}, values = {} }
    function w:GetChild(k) return self.children[k] end
    w.GetChildRecursively = w.GetChild
    function w:GetUserIValue(k) return self.values[k] or 0 end
    function w:SetUserValue(k,v) self.values[k] = v end
    function w:SetText(t) self.text = t end
    w.SetTextByKey = function(self, _, t) self.text = t end
    w.EnableHitTest, w.SetTextAlign, w.SetTextMaxWidth, w.SetTextTooltip = noop, noop, noop, noop
    w.SetSkinName, w.EnableHideUpdate, w.Start, w.EnableHideProcess = noop, noop, noop, noop
    function w:SetUpdateScript(s) self.update = s end
    function w:SetEnable(v) self.enabled = v end
    function w:GetIcon() return self.icon end
    function w:ClearIcon() self.icon = nil end
    function w:GetSlotIndex() return tonumber(self.name:match("^slot(%d+)")) - 1 end
    function w:SetEventScript(k,v) self.events[k] = v end
    function w:SetEventScriptArgString(k,v) self.args[k] = v end
    function w:ShowWindow(v) self.shown = v end
    function w:IsVisible() return self.shown end
    function w:CreateOrGetControl(_, k)
      self.children[k] = self.children[k] or widget(k)
      return self.children[k]
    end
    return w
  end
  local cid, map, time = "1200000000123", "town", 0
  local frames, pressed, stock, macro, skins, props = {}, {}, {}, {}, {}, {}
  local pad, panel, timer, e, events
  local writes, failRename, lock, sent, poses, native, errors = 0, false, 0, {}, {}, 0, 0
  local function path(filename)
    local basename = assert(filename:match("^%.%./addons/tpjoyext_rd/(bindings_%d+%.txt.*)$"))
    assert(basename:match("^bindings_%d+%.txt$") or basename:match("%.bak$") or basename:match("%.tmp$"))
    return dir .. "/" .. basename
  end
  local function rebuild()
    pad = widget("joystickquickslot")
    frames.joystickquickslot = pad
    pad:CreateOrGetControl("richtext", "padUiKey")
    stock = {}
    for i = 1, 40 do
      pad:CreateOrGetControl("slot", "slot" .. i)
      stock[i] = { type = 0, category = "None", GetIESID = zero }
    end
  end
  local function at(i) return pad:GetChild("slot" .. i) end
  local function marked(i)
    local tag = at(i):GetChild("tpjoyext_rd_mark")
    if tag and tag.shown == 1 then return tag.text end
  end
  local function assign(i, category, id)
    stock[i] = { type = id, category = category, GetIESID = zero }
    if id == 0 then at(i):ClearIcon() return end
    local info = { type = id, GetCategory = function() return category end }
    at(i).icon = {
      GetInfo = function() return info end,
      SetColorTone = function(_, color) skins[i] = color end
    }
  end
  local posesList = {}
  for i = 1, 27 do
    posesList[i] = { ClassID = i, Name = "Pose " .. i, ClassName = "P" .. i, Icon = "icon" .. i,
      PoseType = i == 1 and "Premium" or (i == 2 and "Reward" or "Basic") }
  end
  local function login()
    events = {}
    rebuild()
    panel = widget("tpjoyext_rd")
    panel.shown = 0
    timer = panel:CreateOrGetControl("timer", "action_timer")
    frames.tpjoyext_rd = panel
    frames.quickslotnexpbar = { GetUserConfig = function(_, key) return key end }
    for _, name in ipairs({"chat", "monsterquickslot", "joystickrestquickslot", "modenotice"}) do
      frames[name] = widget(name)
      frames[name].shown = 0
    end
    e = {
      string = string, table = table, math = math, tonumber = tonumber, tostring = tostring, next = next,
      ipairs = ipairs, pairs = pairs, pcall = pcall, type = type,
      io = { open = function(file, mode)
        if mode == "wb" then writes = writes + 1 end
        return io.open(path(file), mode)
      end },
      os = {
        rename = function(a,b)
          if failRename and a:match("%.tmp$") then return nil end
          return os.rename(path(a), path(b))
        end,
        remove = function(a) return os.remove(path(a)) end,
      },
      ui = {
        RBUTTONUP = "right", LBUTTONUP = "left", CheckHoldedUI = function() return false end,
        GetFrame = function(name) return frames[name] end, GetFocusObject = noop,
        SysMsg = function(s) errors = errors + 1 end,
      },
      option = { GetCurrentCountry = function() return "Japanese" end },
      dictionary = { ReplaceDicIDInCompStr = function(s) return s end },
      session = {
        GetMySession = function() return { GetCID = function() return cid end } end,
        GetMapName = function() return map end, loginInfo = { IsPremiumState = function() return false end },
      },
      imcTime = { GetAppTime = function() return time end },
      quickslot = { GetInfoByIndex = function(i) return stock[i + 1] end, GetLockState = function() return lock end },
      joystick = { IsKeyPressed = function(key) return pressed[key] or 0 end },
      IsJoyStickMode = function() return 1 end, GetCraftState = zero, IsKeyboardSelectMode = zero,
      GET_CHILD_RECURSIVELY = function(f, k) return f:GetChild(k) end,
      QUICKACTIONBOARD = {}, AUTO_CAST = noop, tolua = { cast = noop }, MAX_QUICKSLOT_CNT = 40,
      GET_QUICKSLOT_CHANGE_SKILL_LIST = function() return {} end,
      SET_QUICK_SLOT = function(_, slot, kind, id) assign(slot:GetSlotIndex()+1, kind, id) end,
      QUICKSLOT_SET_GAUGE_VISIBLE = noop, SET_QUICKSLOT_OVERHEAT = noop, MODENOTICE_PAD_KEY = noop,
      CLEAR_QUICKSLOT_SLOT = function(slot) assign(slot:GetSlotIndex()+1,"None",0) end,
      JOYSTICK_QUICKSLOT_ON_DROP = function(_,slot) assign(slot:GetSlotIndex()+1,"Skill",72) end,
      QUICKSLOTNEXPBAR_SLOT_USE = function(_,slot) if slot.icon then native = native + 1 end end,
      JOYSTICK_QUICKSLOT_UPDATE_ALL_SLOT = function()
        for i = 1, 40 do if stock[i].type == 0 then at(i):ClearIcon() end end
      end,
      GetClassList = function() return posesList, #posesList end,
      GetClassByIndexFromList = function(list,i) return list[i+1] end,
      GetClassByType = function(_,i) return posesList[i] end,
      GetMyAccountObj = noop,
      GET_CHAT_MACRO = function(i) return macro[i] end,
      EXEC_CHATMACRO = function(i) sent[#sent+1] = {i, macro[i].macro} end,
      SOCIAL_POSE = function(_,_,arg,id) poses[#poses+1] = {arg,id} end,
      IS_MACRO_UNVISIBLE_WEAPON_POSE = function(k) return k == "P27" end,
      GetClass = function(_,name) return { ClassID = name == "SkillA" and 42 or 47 } end,
      GetMyPCObject = noop, GetAbilityIESObject = function() return props end,
      TryGetProp = function(o,k) return o[k] end,
      SET_ABILITY_TOGGLE_COLOR = function(icon)
        icon:SetColorTone(props.ActiveState == 1 and "COLOR_TOGGLE_ABILITY_ON" or "COLOR_TOGGLE_ABILITY_OFF")
      end
    }
    e._G = e
    if client then
      setfenv(assert(loadstring(client, "client")), e)()
      e.JOYSTICK_QUICKSLOT_ON_DROP = function(_,slot) assign(slot:GetSlotIndex()+1,"Skill",72) end
    end
    setfenv(assert(loadstring(source, "tpjoyext_rd")), e)()
    local addon = {RegisterMsg = function(_, k,v) assert(e[v]) events[k] = v end}
    e.TPJOYEXT_RD_ON_INIT(addon, panel)
    e.TPJOYEXT_RD_ON_INIT(addon, panel)
  end
  local function fire(name, arg, n) e[events[name]](panel,name,arg,n) end
  local function tick(dt)
    time = time + (dt or 0.05)
    assert(e[timer.update]() == 1)
    e.UPDATE_JOYSTICK_INPUT(pad)
  end
  local function start()
    fire("GAME_START")
    fire("ZONE_ENTER_COMPLETE")
    fire("GAME_START_3SEC")
    tick()
  end
  local function right(i)
    local slot = at(i)
    e[slot.events.right](pad,slot)
  end
  local function click(key)
    local w = assert(panel:GetChild(key),key)
    assert(panel.shown == 1 and w.shown == 1 and w.enabled ~= 0, key)
    e[w.events.left](panel,w,w.args.left)
  end
  local function setMacro()
    right(22)
    click("macros")
    click("macro3")
    click("save")
  end
  local function press(hold)
    pressed.JOY_BTN_5, pressed.JOY_BTN_7, pressed.JOY_BTN_2 = 1,1,1
    e.JOYSTICK_QUICKSLOT_EXECUTE(1)
    if not hold then
      pressed.JOY_BTN_2 = 0
      e.UPDATE_JOYSTICK_INPUT(pad)
    end
  end

  login()
  start()
  macro[3] = { macro = "test-message", poseID = 0 }
  lock = 1
  right(22)
  assert(panel.shown == 0)
  lock = 0
  setMacro()
  assert(marked(22):match("button_chat_normal.*3$"))
  right(1)
  click("next")
  click("pose1")
  click("save")
  assert(marked(1):match("icon27 "))
  assert(#sent == 0 and #poses == 0)
  pressed.JOY_BTN_5 = 1
  e.JOYSTICK_QUICKSLOT_EXECUTE(0)
  assert(poses[1][1] == "UnVisibleWeapon" and poses[1][2] == 27)
  press(true) press(true) tick() press()
  assert(#sent == 1 and sent[1][1] == 3)
  local before = writes
  local file = dir .. "/bindings_" .. cid .. ".txt"
  local f = assert(io.open(file,"rb"))
  local body = f:read("*a")
  f:close()
  assert(body:match("22 macro 3") and not body:match("test%-message"))
  print("PASS slot 22 macro 3, pose paging and eligibility, no stored chat, one action per press")

  for n = 1, 3 do
    right(22)
    fire("MOVE_ZONE")
    fire("START_LOADING")
    assert(panel.shown == 0 and not marked(22))
    press()
    rebuild()
    map = "field" .. n
    fire("GAME_START")
    fire("JOYSTICK_QUICKSLOT_LIST_GET")
    e.JOYSTICK_QUICKSLOT_UPDATE_ALL_SLOT()
    tick(0.25)
    press()
    assert(#sent == n and not marked(22))
    if n == 1 then
      local real = cid
      cid = "0"
      fire("GAME_START_3SEC")
      tick()
      assert(not marked(22))
      cid = real
    elseif n == 2 then
      fire("ZONE_ENTER_COMPLETE")
      tick(3.2)
    else
      fire("GAME_START_3SEC")
    end
    tick()
    assert(marked(22) and marked(1))
    for pass = 1, 2 do
      rebuild()
      if client and pass == 1 then
        pad.values.NEED_UPDATE_ALL = 1
        e.JOYSTICK_QUICKSLOT_OPEN(pad)
      else
        e.JOYSTICK_QUICKSLOT_UPDATE_ALL_SLOT()
      end
      tick()
      assert(marked(22) and marked(1) and writes == before)
    end
    macro[3].macro = map
    press()
    assert(#sent == n+1 and sent[#sent][2] == map)
  end
  print("PASS 3 map changes, late CID, staggered arrivals, deferred pad open and 6 HUD rebuilds without file writes")

  rebuild()
  press()
  assert(not marked(22) and #sent == 4)
  tick(0.6)
  assert(marked(22) and writes == before)
  rebuild()
  tick(0.6)
  assert(marked(1) and marked(22) and writes == before)
  assign(22,"Skill",94)
  fire("QUICKSLOT_LIST_GET")
  tick()
  assert(not marked(22))
  assign(22,"None",0)
  tick(1.1)
  assert(marked(22) and writes == before)
  local validCid = cid
  cid = "0"
  tick(0.6)
  assert(not marked(22))
  cid = validCid
  tick(3.1)
  assert(marked(22) and writes == before)
  print("PASS missing marker blocks input, silent HUD replacement, transient native slots and temporary CID loss")

  frames.chatmacro = widget("chatmacro")
  frames.chatmacro.shown = 0
  for _,name in ipairs({"chat","chatmacro","monsterquickslot","joystickrestquickslot"}) do
    frames[name].shown = 1
    e.REST_JOYSTICK_SLOT_USE = noop
    press()
    frames[name].shown = 0
  end
  e.QUICKACTIONBOARD.joystickFocus = true
  press(true)
  e.QUICKACTIONBOARD.joystickFocus = false
  press()
  e.IsKeyboardSelectMode = function() return 1 end
  press()
  e.IsKeyboardSelectMode = zero
  e.GetCraftState = function() return 1 end
  press()
  e.GetCraftState = zero
  e.ui.CheckHoldedUI = function() return true end
  press()
  e.ui.CheckHoldedUI = function() return false end
  macro[3].macro = ""
  press()
  macro[3].macro = "updated"
  pad.values.SKL_MAX_CNT = 5
  tick(1)
  press()
  pad.values.SKL_MAX_CNT = 0
  tick(1)
  right(22)
  press()
  click("exit")
  assert(#sent == 4 and writes == before and marked(22))
  cid = "4343"
  press()
  start()
  assert(not marked(22))
  press()
  assert(#sent == 4 and writes == before)
  cid = "1200000000123"
  login()
  start()
  assert(marked(22) and marked(1))
  press()
  assert(#sent == 5)
  print("PASS no activation on load, character change, empty text, UI selection, chat, transform or held board confirm")

  failRename = true
  right(22)
  click("clear")
  assert(errors == 1 and marked(22))
  failRename = false
  login()
  start()
  assert(marked(22))
  e.JOYSTICK_QUICKSLOT_ON_DROP(pad,at(22))
  tick()
  press()
  assert(not marked(22) and #sent == 5 and native == 1)
  e.CLEAR_QUICKSLOT_SLOT(at(22))
  tick()
  press()
  assert(not marked(22) and #sent == 5)
  login()
  start()
  press()
  assert(not marked(22) and #sent == 5)
  right(22)
  click("save")
  press()
  assert(#sent == 6)
  right(22)
  click("clear")
  assert(not marked(22))
  login()
  start()
  assert(not marked(22) and marked(1))
  print("PASS failed save rollback, native priority, persistent suspension, explicit rearm and removal")

  setMacro()
  assign(22,"Skill",73)
  tick(0.6)
  tick(1.1)
  assign(22,"None",0)
  login()
  start()
  press()
  assert(not marked(22) and #sent == 6)
  assert(os.rename(file,file .. ".bak"))
  login()
  start()
  assert(marked(1) and not marked(22))
  print("PASS persistent native conflict and recovery after interrupted file replacement")

  local on, off = "COLOR_TOGGLE_ABILITY_ON", "COLOR_TOGGLE_ABILITY_OFF"
  assign(2,"Ability",42)
  assign(24,"Ability",42)
  assign(25,"Ability",47)
  props.ActiveState = 0
  fire("RESET_ABILITY_ACTIVE","SkillA",1)
  assert(skins[2] == on and skins[24] == on and skins[25] == nil)
  tick()
  assert(skins[2] == on)
  fire("RESET_ABILITY_ACTIVE","SkillA",0)
  tick()
  assert(skins[2] == off and skins[24] == off)
  fire("RESET_ABILITY_ACTIVE","SkillA",1)
  assign(24,"Skill",12)
  props.ActiveState = 1
  skins[24] = nil
  tick()
  assert(skins[24] == nil and skins[2] == on)
  props.ActiveState = 0
  fire("RESET_ABILITY_ACTIVE","SkillA",nil)
  assert(skins[2] == off)
  props.ActiveState = 1
  tick()
  assert(skins[2] == on)
  tick(1)
  pressed.JOY_BTN_7 = 0
  local sentBefore = native
  e.JOYSTICK_QUICKSLOT_EXECUTE(1)
  assert(native == sentBefore + 1 and skins[2] == on)
  print("PASS confirmed ability tones on both rows, stale state, newer event, replaced slot and rejected input")

  local malformed = assert(io.open(file,"wb"))
  malformed:write("TPJ1 " .. cid .. "\n22 macro 3\n")
  malformed:close()
  before = writes
  login()
  start()
  press()
  assert(errors == 2 and writes == before and #sent == 6)
  print("PASS truncated settings stay untouched and inactive")
end
