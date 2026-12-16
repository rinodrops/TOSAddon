-- All objects, chat, sound, files and time are simulated, including in client helper tests.
return function(source, helpers)
  local now, zone, alerts, visits, reads = 0, "town", 0, 0, 0
  local objects, actors, buffs, frames = {}, {}, {}, {}
  local logs, party, events, timers = {}, {}, {}, {}
  local legacy = "../addons/cloverfinder/setting.json"
  local target = "../addons/cloverfinder_rd/setting.json"
  local files = {[legacy] = {Enabled = false, Lang = "ja", UsePartyChat = false}}
  local slash, missingUI, failSelect, skipTimer
  local function noop() end
  local function clone(t)
    if t then
      local copy = {}
      for k, v in pairs(t) do copy[k] = v end
      return copy
    end
  end
  local lib = {
    loadJSON = function(p)
      if files[p] == "invalid" then error("malformed JSON") end
      return clone(files[p])
    end,
    saveJSON = function(p, value)
      assert(p == target)
      files[p] = clone(value)
    end,
    slashCommand = function(cmd, fn) assert(cmd == "/clover") slash = fn end
  }
  local function frame(name)
    local function image()
      return {SetImage = function(self, value) self.value = value end,
              SetColorTone = noop, ShowWindow = noop}
    end
    local f = {
      itembgimg = image(), itemimg = image(), bonusimg = image(),
      GetChildRecursivelyCast = function(self, key) return self[key] end,
      SetUserValue = function(self, k, value) self[k] = value end,
      GetUserIValue = function(self, k) return self[k] end,
      GetWidth = function() return 120 end, EnableHitTest = noop,
      ShowWindow = function(self, shown) self.visible = shown end,
      SetFloatPosFrame = noop, RunUpdateScript = noop,
      ScreenPosToFramePos = function(_, x, y) return {x = x, y = y} end,
      MoveFrame = function(self, x, y) self.x, self.y = x, y end
    }
    frames[name] = f
    return f
  end
  local function add(id, effects, kind)
    objects[#objects + 1] = id
    actors[id] = {GetType = function() return kind or 123 end}
    buffs[id] = effects or {}
  end
  local env = {
    string = string, table = table, pairs = pairs, type = type, pcall = pcall,
    tostring = tostring, tonumber = tonumber, math = math, ipairs = ipairs,
    require = function(name) assert(name == "acutil") return lib end,
    CHAT_SYSTEM = function(msg) logs[#logs + 1] = msg end,
    option = {GetCurrentCountry = function() return "English" end},
    imcTime = {GetAppTime = function() return now end},
    session = {GetMyHandle = function() return 777 end, GetMapName = function() return zone end},
    GetMyPCObject = function() return "player" end,
    SelectObject = function(pc, distance, filter)
      visits = visits + 1
      assert(pc == "player" and distance == 200 and filter == "ENEMY")
      if failSelect then error("simulated zone load") end
      return objects, #objects
    end,
    GetHandle = function(obj) return obj end,
    world = {GetActor = function(id) return actors[id] end},
    GetClassByType = function(name) assert(name == "Monster") return {Name = "Target"} end,
    info = {
      GetBuffCount = function(id) reads = reads + 1 return #buffs[id] end,
      GetBuffIndexed = function(id, i) return buffs[id][i + 1] or nil end,
      GetPositionInScreen = function() return {x = 400, y = 350} end
    },
    imcSound = {PlaySoundEvent = function(name) assert(name == "sys_levelup") alerts = alerts + 1 end},
    ui = {
      GetFrame = function(name) return frames[name] end,
      CreateNewFrame = function(template, name)
        assert(template == "hair_gacha_popup")
        if not missingUI then return frame(name) end
      end,
      DestroyFrame = function(name) frames[name] = nil end,
      Chat = function(text) party[#party + 1] = text end
    },
    AUTO_CAST = noop,
    GET_CHILD_RECURSIVELY = function(f, k) return f[k] end,
    FRAME_AUTO_POS_TO_OBJ = function(f, id, dx, dy)
      assert(actors[id])
      f:MoveFrame(400 + dx, 350 + dy)
    end
  }
  if helpers then setfenv(assert(loadstring(helpers)), env)() end
  setfenv(assert(loadstring(source, "@cloverfinder_rd.lua")), env)()
  local function init()
    local ctrl = {GetChildRecursivelyCast = function(self, key) return self[key] end}
    if not skipTimer then
      ctrl.scan_timer = {
        SetUpdateScript = function(_, name) timers.callback = env[name] end,
        EnableHideUpdate = function(_, n) assert(n == 1) end,
        Start = function(_, dt) assert(dt == 0.25) end
      }
    end
    env.CLOVERFINDER_RD_ON_INIT({
      RegisterMsg = function(_, msg, name) events[msg] = assert(env[name]) end
    }, ctrl)
  end
  local function tick(n)
    for _ = 1, n or 1 do
      now = now + 0.25
      if not skipTimer then assert(timers.callback() == 1) end
      events.FPS_UPDATE()
    end
  end
  local function marker(id) return frames["cloverfinder_rd_mark_" .. id] end
  init()
  tick()
  assert(visits == 0 and files[target].Lang == "jp" and files[target].Enabled == false)
  slash({"on"})
  assert(files[target].Enabled and not files[legacy].Enabled)
  local cases = {
    {5028, 1, "icon_item_jewelrybox", "gacha_01"},
    {5028, 0, "icon_item_jewelrybox", "gacha_02"},
    {5079, 0, "icon_expup_total", "gacha_01"},
    {5086, 0, "icon_state_medium", "gacha_03"},
    {5087, 0, "icon_fieldboss", "gacha_03"},
    {5105, 0, "minimap_indun", "gacha_03"}
  }
  for i, c in ipairs(cases) do add(i, {{buffID = c[1], arg2 = c[2]}}) end
  tick(4)
  assert(visits == 4 and alerts == 6 and #party == 0 and reads == 6)
  for i, c in ipairs(cases) do
    local m = assert(marker(i))
    assert(m.itemimg.value == c[3] and m.itembgimg.value == c[4])
    assert(m.visible == 1 and m.x == 340 and m.y == 200)
  end
  frames.cloverfinder_rd_mark_2 = nil
  tick()
  assert(marker(2) and alerts == 6)
  objects = {}
  tick()
  assert(next(frames) == nil)
  print("PASS six target types, single notification and marker cleanup")

  -- A disappearing actor, a missing buff and a late effect must not block other enemies.
  add(10, {})
  actors[10] = nil
  add(11, {false})
  add(12, {{buffID = 9999}})
  add(13, {false, {buffID = 5087}, {buffID = 5028, arg2 = 1}})
  tick(10)
  assert(marker(13).itembgimg.value == "gacha_01" and alerts == 7)
  local before = reads
  tick(16)
  assert(reads - before == 4)
  buffs[11] = {{buffID = 5079}}
  tick(8)
  assert(marker(11) and alerts == 8 and not marker(12))
  slash({"status"})
  assert(logs[#logs]:find("errors 0"))
  actors[11] = nil
  tick()
  assert(not marker(11))
  zone = "field"
  objects = {}
  tick()
  assert(next(frames) == nil)
  print("PASS late buffs, nil entries, bounded polling and map change")

  slash({"party", "on"})
  slash({"en"})
  init()
  assert(files[target].Lang == "en" and files[target].UsePartyChat)
  add(20, {{buffID = 5086}})
  missingUI = true
  tick()
  assert(not marker(20) and #party == 0)
  missingUI = false
  tick(4)
  assert(marker(20) and #party == 1 and party[1]:match("^/p Red Target"))
  actors[777] = {}
  slash({"test"})
  assert(marker("preview") and #party == 1)
  tick(16)
  assert(not marker("preview") and #party == 1)
  events.GAME_START()
  assert(next(frames) == nil)
  slash({"off"})
  local count = visits
  tick(4)
  assert(visits == count)
  slash({"reset"})
  assert(files[target].Enabled and not files[target].UsePartyChat)
  files[target] = "invalid"
  init()
  assert(files[target] == "invalid")
  skipTimer, failSelect = true, true
  files[target], files[legacy] = nil, nil
  init()
  tick()
  failSelect = false
  tick()
  assert(marker(20) and #party == 1)
  slash({"status"})
  assert(logs[#logs]:find("simulated zone load"))
  print("PASS CloverFinder RD settings, preview, opt-in chat and recovery", helpers and "client" or "mock")
end
