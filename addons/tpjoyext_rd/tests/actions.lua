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
    function w:EnableHitTest(v) self.hit = v end
    function w:EnableResizeByText(v) self.autoSize = v end
    function w:SetTextAlign(v) self.align = v end
    function w:SetTextMaxWidth(v) self.maxWidth = v end
    function w:EnableTextOmitByWidth(v) self.omit = v end
    function w:SetTextTooltip(v) self.tip = v end
    function w:SetImage(v) self.image = v end
    function w:SetEnableStretch(v) self.stretch = v end
    function w:SetColorTone(v) self.color = v end
    function w:SetOffset(x,y) self.x, self.y = x,y end
    function w:GetWidth() return self.width end
    function w:GetHeight() return self.height end
    w.SetTextFixWidth, w.SetSkinName = noop, noop
    w.EnableHideUpdate, w.Start, w.EnableHideProcess = noop, noop, noop
    function w:SetUpdateScript(s) self.update = s end
    function w:SetEnable(v) self.enabled = v end
    function w:GetIcon() return self.icon end
    function w:ClearIcon() self.icon = nil end
    function w:GetSlotIndex() return tonumber(self.name:match("^slot(%d+)")) - 1 end
    function w:SetEventScript(k,v) self.events[k] = v end
    function w:SetEventScriptArgString(k,v) self.args[k] = v end
    function w:ShowWindow(v) self.shown = v end
    function w:IsVisible() return self.shown end
    function w:CreateOrGetControl(kind, k, x, y, width, height)
      local c = self.children[k] or widget(k)
      assert(not c.kind or c.kind == kind)
      c.kind, c.x, c.y, c.width, c.height = kind, x, y, width, height
      self.children[k] = c
      return c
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
      pad:CreateOrGetControl("slot", "slot" .. i, 0, 0, 40, 40)
      stock[i] = { type = 0, category = "None", GetIESID = zero }
    end
  end
  local function at(i) return pad:GetChild("slot" .. i) end
  local function marked(i)
    local tag = at(i):GetChild("tpjoyext_rd_mark")
    if tag and tag.shown == 1 then return tag.image end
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
  for i = 1, 60 do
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
      IS_MACRO_UNVISIBLE_WEAPON_POSE = function(k) return k == "P51" end,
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
  local function plain(w) return (w.text:gsub("{[^}]+}", "")) end
  local shoulders = {"L1", "L2", "L1+R1", "R1", "R2", "L1+L2", "L2+R1", "L2+R2", "R1+R2", "L1+R2"}
  for group, shoulder in ipairs(shoulders) do
    for button, key in ipairs({"X", "A", "Y", "B"}) do
      local i = (group - 1) * 4 + button
      right(i)
      local grip, header = panel:GetChild("grip"), panel:GetChild("header")
      assert(grip.hit == 0 and plain(grip) == "||" and header.hit == 0)
      assert(grip.x + grip.width <= header.x and header.y + header.height <= 38)
      assert(plain(header):match("^RD tpJoyExt"))
      local expected = shoulder .. " " .. key .. "（枠" .. i .. "）"
      assert(plain(panel:GetChild("header")):find(expected, 1, true), expected)
      click("exit")
    end
  end
  for locale, suffix in pairs({en = " (Slot 22)", kr = " (슬롯 22)"}) do
    e.option.GetCurrentCountry = function() return locale end
    right(22)
    assert(plain(panel:GetChild("header")):find("L1+L2 A" .. suffix, 1, true))
    click("exit")
  end
  e.option.GetCurrentCountry = function() return "Japanese" end
  assert(writes == 0)
  print("PASS shoulder and face button labels for all 40 native slot indices")

  macro[1] = { macro = "/p → " .. string.rep("message ", 15) .. "{img icon 1 1}", poseID = 0 }
  macro[2] = { macro = "", poseID = 3 }
  macro[4] = { macro = "!! message", poseID = 4 }
  macro[5] = { macro = "", poseID = 0 }
  macro[10] = { macro = "", poseID = 5 }
  right(22)
  click("macros")
  for i = 1, 10 do
    local row = panel:GetChild("macro" .. i)
    assert(row.x == 16 and row.y == 80 + (i-1)*30 and row.width == 400 and row.height == 29)
    assert(row.hit == 1 and row.args.left == "pick" .. i)
    assert(row:GetChild("key").image == "key" .. (i % 10))
    local line = row:GetChild("body")
    assert(line.align == "left" and line.omit == 1 and line.maxWidth == 326 and line.autoSize == 0)
    assert(plain(line) == row.tip)
    for _, child in pairs(row.children) do assert(child.hit == 0) end
  end
  assert(panel:GetChild("macro1").tip == "/p → " .. string.rep("message ", 15) .. "｛img icon 1 1｝")
  assert(panel:GetChild("macro2").tip:find("ポーズのみ") and panel:GetChild("macro2"):GetChild("pose").image == "icon3")
  assert(panel:GetChild("macro4").tip == "!! message" and panel:GetChild("macro4"):GetChild("pose").image == "icon4")
  assert(panel:GetChild("macro5").tip == "空き" and panel:GetChild("macro6").tip == "空き")
  click("macro3")
  assert(plain(panel:GetChild("selection")):find("実行時に発言します"))
  assert(panel:GetChild("macro3"):GetChild("background").color == "FF256267")
  click("exit")
  assert(writes == 0 and #sent == 0)
  print("PASS ten F8 rows, long plain text, pose previews, empty rows and chat warning")

  macro[4] = { macro = "Updated text", poseID = 0 }
  setMacro()
  assert(panel:GetChild("macro4"):GetChild("pose").shown == 0)
  assert(panel:GetChild("macro4").tip == "Updated text")
  assert(marked(22) == "key3")
  right(1)
  assert(panel:GetChild("macro1").shown == 0 and plain(panel:GetChild("page")) == "1 / 2")
  for i = 1, 48 do
    local cell = panel:GetChild("pose" .. i)
    assert(cell.kind == "picture" and cell.width == 46 and cell.height == 46 and cell.hit == 1)
    assert(cell.x == 18 + (i-1)%8*50 and cell.y == 82 + math.floor((i-1)/8)*50)
    assert(cell.image == "icon" .. (i+2) and cell.tip == "Pose " .. (i+2))
  end
  click("next")
  assert(panel:GetChild("pose10").image == "icon60" and panel:GetChild("next").shown == 0)
  for i = 11, 48 do assert(panel:GetChild("pose" .. i).shown == 0) end
  click("pose1")
  assert(plain(panel:GetChild("selection")) == "Pose 51")
  click("save")
  assert(marked(1) == "icon51")
  for i, key in pairs({[1]="X", [22]="A"}) do
    local tag = at(i):GetChild("tpjoyext_rd_mark")
    assert(tag.x == 0 and tag.y == 0 and tag.width == 40 and tag.height == 40)
    assert(tag.stretch == 1 and tag.hit == 0 and tag:GetChild("face").hit == 0)
    assert(plain(tag:GetChild("face")) == key and not at(i):GetIcon())
  end
  right(1)
  local highlight = panel:GetChild("poseSelection")
  assert(plain(panel:GetChild("page")) == "2 / 2" and highlight.shown == 1)
  assert(highlight.x == 16 and highlight.y == 80 and highlight.hit == 0)
  click("prev")
  assert(highlight.shown == 0 and panel:GetChild("pose48").shown == 1)
  click("exit")
  assert(#sent == 0 and #poses == 0)
  pressed.JOY_BTN_5 = 1
  e.JOYSTICK_QUICKSLOT_EXECUTE(0)
  assert(poses[1][1] == "UnVisibleWeapon" and poses[1][2] == 51)
  press(true) press(true) tick() press()
  assert(#sent == 1 and sent[1][1] == 3)
  local before = writes
  local file = dir .. "/bindings_" .. cid .. ".txt"
  local f = assert(io.open(file,"rb"))
  local body = f:read("*a")
  f:close()
  assert(body:match("22 macro 3") and not body:match("message"))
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
    assert(marked(22) == "key3" and marked(1) == "icon51")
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

  right(4)
  click("macros")
  click("macro10")
  click("save")
  assert(marked(4) == "key0" and #sent == 6)
  e.JOYSTICK_QUICKSLOT_EXECUTE(3)
  assert(#sent == 7 and sent[7][1] == 10)
  print("PASS the 0 key executes F8 row 10")

  posesList[51] = nil
  login()
  start()
  assert(marked(1) == "m_question_mark")
  print("PASS unavailable pose retains a visible shortcut marker")

  local malformed = assert(io.open(file,"wb"))
  malformed:write("TPJ1 " .. cid .. "\n22 macro 3\n")
  malformed:close()
  before = writes
  login()
  start()
  press()
  assert(errors == 2 and writes == before and #sent == 7)
  print("PASS truncated settings stay untouched and inactive")
end
