-- Run the built Lua in a mock UI, optionally with local Japanese client scripts.
local function test(tp, xml, base)
  local mode, visible = 0, 0
  local children, values = {}, {}
  local refreshed, assigned, used, keys, pressed = 0, 0, nil, 0, {}
  local noop = function() end
  local zero = function()
    return 0
  end
  local frame = { width = 1920 }
  function frame:GetWidth()
    return self.width
  end
  function frame:Resize(w, h)
    self.width = w
    self.height = h
  end
  function frame:GetChild(n)
    return children[n]
  end
  frame.GetChildRecursively = frame.GetChild
  function frame:IsVisible()
    return visible
  end
  function frame:GetUserIValue(k)
    return values[k] or 0
  end
  function frame:SetUserValue(k, v)
    values[k] = v
  end
  local added = 0
  local function control(n, parent)
    local c = { name = n, shown = 1, parent = parent }
    function c:GetChild(name)
      local child = children[name]
      if child and child.parent == self.name then
        return child
      end
    end
    function c:CreateOrGetControl(kind, name, x, y, w, h)
      assert(kind == "richtext")
      local existing = self:GetChild(name)
      if existing then
        return existing
      end
      assert(not children[name])
      local child = control(name, self.name)
      child.x, child.y, child.w, child.h = x, y, w, h
      added = added + 1
      return child
    end
    function c:SetFontName(font)
      self.font = font
    end
    function c:EnableHitTest(value)
      self.hitTest = value
    end
    function c:IsVisible()
      return self.shown
    end
    function c:ShowWindow(v)
      self.shown = v
    end
    function c:SetMargin(l, t, r, b)
      self.bottom = b
    end
    function c:SetText(s)
      self.text = s
    end
    function c:SetTextByKey(key, text)
      self.text = text
    end
    function c:SetSkinName(s)
      self.skin = s
    end
    children[n] = c
    return c
  end
  if xml then
    for n, attrs in xml:gmatch('<%w+%s+name="([^"]+)"([^>]*)>') do
      local c = control(n, attrs:match('parent="([^"]+)"'))
      c.format = attrs:match('format="([^"]+)"')
      c.text = c.format
      c.x = tonumber(attrs:match('margin="(%d+)'))
    end
  else
    for _, id in ipairs({ "Set1", "Set2", "L2R2", "L2R2_Set1", "L2R2_Set2", "padUiKey" }) do
      control(id)
    end
    for row = 1, 2 do
      local suffix = "_Set" .. row
      for i, key in ipairs({ "L1", "L2", "L1R1", "R2", "R1" }) do
        local box = control(key .. "_slot" .. suffix, "Set" .. row)
        box.x = (i - 1) * 135
        local title = key == "L1R1" and "L1+R1" or key
        local label = control(title .. suffix, box.name)
        label.format, label.text = title, title
      end
    end
    for i = 1, 40 do
      control("slot" .. i)
    end
  end
  local rides, rest, monster, restKey, switched = {}, 0, 0, nil, 0
  local e = {
    padslot_onskin = "on",
    padslot_offskin = "off",
    GetChangeUIMode = zero,
    JOYSTICK_INPUT = function()
      switched = switched + 1
    end,
    ON_RIDING_VEHICLE = function(v)
      rides[#rides + 1] = v
    end,
    REST_JOYSTICK_SLOT_USE = function(_, k)
      restKey = k
    end,
    GetTpUtil = function()
      return { Inv = {}, MBox = {} }
    end,
    IsJoyStickMode = function()
      return mode
    end,
    session = {
      GetSkillList = function()
        return { Count = zero }
      end,
      GetMyHandle = zero,
    },
    info = { GetJob = zero },
    GetClassString = noop,
    tolua = { cast = noop },
    MAX_QUICKSLOT_CNT = 40,
    GET_CHILD_RECURSIVELY = function(f, key)
      if key == "action_timer" then
        return { EnableHideUpdate = noop, SetUpdateScript = noop, Start = noop }
      end
      return f:GetChild(key)
    end,
    imcTime = { GetAppTime = zero },
    ui = {
      GetFrame = function(n)
        if n == "joystickquickslot" then
          return frame
        end
        if n == "joystickrestquickslot" then
          return {
            IsVisible = function()
              return rest
            end,
          }
        end
        if n == "monsterquickslot" then
          return {
            IsVisible = function()
              return monster
            end,
            GetChildRecursively = function(_, n)
              return { name = n, monster = true }
            end,
          }
        end
        return { IsVisible = zero }
      end,
    },
    joystick = {
      IsKeyPressed = function(k)
        return pressed[k] or 0
      end,
    },
    quickslot = {
      GetActiveSlotCnt = zero,
      GetInfoByIndex = function(i)
        return { type = i + 1, category = "Item", GetIESID = zero }
      end,
    },
    MODENOTICE_PAD_KEY = function()
      return "Pad"
    end,
    SET_QUICK_SLOT = function(_, slot, _, t)
      assert(slot.name == "slot" .. t)
      assigned = assigned + 1
    end,
    QUICKSLOTNEXPBAR_SLOT_USE = function(f, slot)
      used = slot.monster and ("monster-" .. slot.name) or slot.name
    end,
    GET_QUICKSLOT_CHANGE_SKILL_LIST = function()
      return {}
    end,
    math = math,
    table = table,
    string = string,
    ipairs = ipairs,
    pairs = pairs,
    pcall = pcall,
    tonumber = tonumber,
    tostring = tostring,
  }
  e._G = e
  if base then
    setfenv(assert(loadstring(base, "client")), e)()
  end
  setfenv(assert(loadstring(tp, "tpjoyext_rd")), e)()
  assert(e.TPJOYEXT == nil and e.TPJOYEXT_ON_INIT == nil)
  local registered = {}
  local addon = {
    RegisterMsg = function(_, event, callback)
      assert(e[callback], callback)
      registered[event] = callback
    end,
  }
  e.TPJOYEXT_RD_ON_INIT(addon, {})
  e.TPJOYEXT_RD_ON_INIT(addon, {})
  e[registered.GAME_START](nil, "GAME_START")
  e[registered.TPUTIL_START]()
  e.JOYSTICK_QUICKSLOT_SWAP()
  assert(switched == 1)
  e.QUICKSLOT_INIT(frame)
  if base then
    local update = e.JOYSTICK_QUICKSLOT_UPDATE_ALL_SLOT
    e.JOYSTICK_QUICKSLOT_UPDATE_ALL_SLOT = function()
      refreshed = refreshed + 1
      update()
    end
    e.DebounceScript = function(s)
      e[s]()
    end
    e.JOYSTICK_QUICKSLOT_ON_MSG(frame, "JOYSTICK_QUICKSLOT_LIST_GET")
    assert(assigned == 0 and values.NEED_UPDATE_ALL == 1)
    mode = 1
    visible = 1
    local open = xml:match('<script[^>]-OpenScp="([^"]+)"')
    if open then
      e[open](frame)
    end
    assert(assigned == 40 and refreshed == 1 and values.NEED_UPDATE_ALL == 0)
    e[open](frame)
    assert(assigned == 40)
    e.JOYSTICK_QUICKSLOT_ON_MSG(frame, "JOYSTICK_QUICKSLOT_LIST_GET")
    assert(assigned == 80)
    assert(children.padUiKey.text == "Pad")
    print("PASS deferred refresh with local client Lua/XML")
  else
    mode, visible = 1, 1
  end
  assert(children.Set1.shown == 1 and children.Set2.shown == 1)
  assert(children.Set2.bottom - children.Set1.bottom == 100 and frame.height == 270)
  assert(children.L2R2_Set1.shown == 0 and children.L2R2_Set2.shown == 0)
  -- Simulate a refresh of the XML-defined labels after repeated layout calls.
  for _, c in pairs(children) do
    if c.format and c.name:match("_Set[12]$") then
      c.text = c.format
    end
  end
  assert(added == 5)
  local upper = {
    { "L1", "L1+L2" },
    { "L2", "L2+R1" },
    { "L1R1", "L2+R2" },
    { "R2", "L1+R2" },
    { "R1", "R1+R2" },
  }
  for i, pair in ipairs(upper) do
    local key, caption = pair[1], pair[2]
    local stock = key == "L1R1" and "L1+R1" or key
    local box = children[key .. "_slot_Set2"]
    assert(box.x == (i - 1) * 135)
    assert(box:GetChild(stock .. "_Set2").shown == 0)
    local lower = children[stock .. "_Set1"]
    assert(lower.shown == 1 and lower.text == stock)
    local label = box:GetChild("tpjoyext_rd_key_" .. key)
    assert(label.shown == 1 and label.hitTest == 0 and label.text == caption)
    assert(label.font == "yellow_14_ol" and label.x == 9 and label.y == 11)
    assert(label.w == 120 and label.h == 24)
  end
  print("PASS 5 upper-row captions, original lower-row captions, repeated layout")
  local boxes = { "L1", "L2", "L1R1", "R1", "R2" }
  local combos = {
    { 1, 0 },
    { 4, 4 },
    { 3, 0 },
    { 2, 12 },
    { 8, 16 },
    { 5, 0 },
    { 6, 4 },
    { 12, 4 },
    { 10, 12 },
    { 9, 0 },
  }
  for version = 1, 2 do
    if version == 2 then
      e.joystick.IsKeyHeld = e.joystick.IsKeyPressed
      e.joystick.IsKeyPressed = function(k)
        if k == "JOY_BTN_5" or k == "JOY_BTN_6" then
          return 0
        end
        return pressed[k] or 0
      end
    end
    for i, row in ipairs(combos) do
      for j = 0, 3 do
        pressed["JOY_BTN_" .. (5 + j)] = math.floor(row[1] / 2 ^ j) % 2
      end
      e.UPDATE_JOYSTICK_INPUT(frame)
      for n = 1, 10 do
        local box = children[boxes[(n - 1) % 5 + 1] .. "_slot_Set" .. (n > 5 and "2" or "1")]
        assert(box.skin == (n == i and "on" or "off"))
      end
      for k = 0, 3 do
        used = nil
        e.JOYSTICK_QUICKSLOT_EXECUTE(row[2] + k)
        assert(used == "slot" .. ((i - 1) * 4 + k + 1))
        keys = keys + 1
      end
    end
  end
  assert(keys == 80)
  rest = 1
  e.JOYSTICK_QUICKSLOT_EXECUTE(4)
  assert(restKey == 4)
  rest, monster, visible = 0, 1, 0
  e.JOYSTICK_QUICKSLOT_EXECUTE(5)
  assert(used == "monster-slot6")
  monster, visible, used = 0, 1, nil
  for j = 5, 8 do
    pressed["JOY_BTN_" .. j] = 1
  end
  e.JOYSTICK_QUICKSLOT_EXECUTE(2)
  e.JOYSTICK_QUICKSLOT_EXECUTE(1)
  assert(rides[1] == 1 and rides[2] == 0 and used == nil)
  pressed.JOY_BTN_8 = 0
  e.JOYSTICK_QUICKSLOT_EXECUTE(3)
  assert(used == nil)
  print("PASS", keys, "slot mappings and highlights, rest, monster, riding")
end
return test
