-- All objects, chat, sound, files and time are simulated, including in client helper tests.
return function(source, helpers, switches, codec)
  local now, zone, alerts, visits, reads = 0, "town", 0, 0, 0
  local objects, actors, buffs, frames = {}, {}, {}, {}
  local logs, party, events, timers = {}, {}, {}, {}
  local legacy = "../addons/cloverfinder/setting.json"
  local target = "../addons/cloverfinder_rd/setting.json"
  local slash, finder, missingUI, failSelect, skipTimer, failRename
  local lib = {
    slashCommand = function(cmd, fn)
      if cmd == "/clover" then slash = fn else assert(cmd == "/finder") finder = fn end
    end
  }
  -- Use the installed JSON codec when available. Keep every write in memory.
  local stored = {}
  local json = codec and assert(loadstring(codec))() or {
    encode = function(t)
      local copy = {}
      for k,v in pairs(t) do copy[k] = v end
      stored[#stored+1] = copy
      return "{" .. #stored .. "}"
    end,
    decode = function(s)
      local copy = {}
      for k,v in pairs(assert(stored[tonumber(s:match("%d+"))])) do copy[k] = v end
      return copy
    end
  }
  local files = {[legacy] = json.encode({Enabled = false, Lang = "ja", UsePartyChat = false})}
  local function saved(p) return json.decode(files[p or target]) end
  local function noop() end
  local disk = {
    open = function(p, mode)
      if mode == "rb" and not files[p] then return nil, "No such file", 2 end
      return {read = function() return files[p] end, close = function() return true end,
        write = function(_, raw) assert(p ~= legacy) files[p] = raw return true end}
    end,
    remove = function(p) files[p]=nil return true end,
    rename = function(from, to)
      if failRename and from == target .. ".tmp" then return nil end
      assert(not files[to])
      files[to], files[from] = assert(files[from]), nil
      return true
    end
  }
  local restricted, colony = false, false
  local far, wide_calls, failWide = {}, 0, false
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
    require = function(name) if name == "json" then return json end assert(name == "acutil") return lib end,
    assert = assert, error = error, io = disk, os = disk,
    CHAT_SYSTEM = function(msg) logs[#logs + 1] = msg end,
    option = {GetCurrentCountry = function() return "English" end},
    imcTime = {GetAppTime = function() return now end},
    session = {colonywar = {GetIsColonyWarMap = function() return colony end}, GetMyHandle = function() return 777 end, GetMapName = function() return zone end},
    GetMyPCObject = function() return "player" end,
    SelectObject = function(pc, distance, filter)
      if distance == 700 then
        assert(filter == "ENEMY")
        wide_calls = wide_calls + 1
        if failWide then error("wide failure") end
        return far, #far
      end
      visits = visits + 1
      assert(pc == "player" and distance == 200 and filter == "ENEMY")
      if failSelect == "invalid" then return nil, 1 end
      if failSelect then error("simulated zone load") end
      return objects, #objects
    end,
    GetHandle = function(obj) return obj end,
    world = {IsPVPMap = function() return restricted end, GetActor = function(id) return actors[id] end},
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
    GET_CHILD_RECURSIVELY = function(f, k) return f:GetChildRecursivelyCast(k) end,
    FRAME_AUTO_POS_TO_OBJ = function(f, id, dx, dy)
      assert(actors[id])
      f:MoveFrame(400 + dx, 350 + dy)
    end
  }
  if helpers then setfenv(assert(loadstring(helpers)), env)() end
  setfenv(assert(loadstring(source, "@cloverfinder_rd.lua")), env)()
  local function init()
    local ctrl = {ShowWindow = noop, GetChildRecursivelyCast = function(self, key) return self[key] end,
      EnableHideProcess = function(_, n) timers.hidden=n end}
    if not skipTimer then
      ctrl.scan_timer = {
        SetUpdateScript = function(_, name) timers.callback = env[name] end,
        EnableHideUpdate = function(_, n) assert(n == 1) end,
        Start = function(_, dt) assert(dt == 0.05 and timers.hidden==1) end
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
  assert(visits == 0 and saved().Lang == "jp" and saved().Enabled == false)
  slash({"on"})
  assert(saved().Enabled and not saved(legacy).Enabled)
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
  assert(reads - before == 6)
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
  assert(saved().Lang == "en" and saved().UsePartyChat)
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
  assert(saved().Enabled and not saved().UsePartyChat)
  files[target] = "invalid"
  init()
  assert(files[target] == "invalid")
  skipTimer, failSelect = true, true
  files[target], files[legacy], files[target .. ".bak"] = nil, nil, nil
  init()
  tick()
  failSelect = false
  tick()
  assert(marker(20) and #party == 1)
  slash({"status"})
  assert(logs[#logs]:find("simulated zone load"))
  -- Model the UI primitives used by switches, map pins and AC-Util.
  local C = {}
  function C:GetName() return self.name end
  function C:GetX() return self.x end
  function C:GetY() return self.y end
  C.GetGlobalX, C.GetGlobalY = C.GetX, C.GetY
  function C:GetWidth() return self.w end
  function C:GetHeight() return self.h end
  function C:Resize(w,h) self.w,self.h=w,h end
  function C:ShowWindow(v) self.visible=v end
  function C:IsVisible() return self.visible end
  function C:SetOffset(x,y) self.x,self.y=x,y end
  function C:SetMargin(x,y) self.x,self.y=x,y self.writes=(self.writes or 0)+1 end
  function C:GetOriginalMargin() return {left=self.ox,top=self.oy,right=0,bottom=0} end
  function C:GetChild(name) return self.by_name[name] end
  C.GetChildRecursivelyCast=C.GetChild
  function C:GetChildByIndex(i) return self.children[i+1] end
  function C:GetChildCount() return #self.children end
  function C:RemoveChild(name)
    for i,c in ipairs(self.children) do
      if c.name==name then table.remove(self.children,i) self.by_name[name]=nil return end
    end
    error("Attempt to remove a missing control")
  end
  function C:EnableHitTest(v) self.hit=v end
  function C:SetEnable(v) self.enabled=v end
  function C:SetImage(v) self.img=v end
  function C:SetText(v) self.caption=v end
  function C:GetText() return self.caption end
  function C:ReleaseFocus() self.focused=false end
  function C:SetMaxLen(n) self.limit=n end
  function C:SetFontName(name) self.font=name end
  function C:SetCheck(v) self.checked=v end
  function C:SetEventScript(event,v)
    if event==env.ui.ENTERKEY then self.enter=v else self.callback=v end
  end
  function C:SetEventScriptArgString(_,v) self.arg=v end
  function C:SetColorTone(value) self.color=value end
  C.SetEnableStretch=noop C.SetTextTooltip=noop C.SetSkinName=noop
  C.EnableResizeByText=noop C.SetTextFixWidth=noop C.SetTextMaxWidth=noop C.SetTextAlign=noop
  C.SetUserValue=noop C.Invalidate=noop
  function C:GetUserIValue() return -1 end
  local function widget(name,x,y,w,h)
    return setmetatable({name=name,x=x,y=y,ox=x,oy=y,w=w,h=h,visible=1,children={},by_name={}}, {__index=C})
  end
  function C:CreateOrGetControl(t,name,x,y,w,h)
    if not self.by_name[name] then
      local c=widget(name,x,y,w,h)
      self.by_name[name]=c
      self.children[#self.children+1]=c
    end
    return self.by_name[name]
  end
  local panel=widget("cloverfinder_rd",0,0,460,363)
  env.ui.ENTERKEY,env.ui.LBUTTONUP=1,2
  frames.cloverfinder_rd=panel
  for _,name in ipairs(switches) do
    local scale=tonumber(name:match("sw_(%d+)"))
    panel:CreateOrGetControl("checkbox",name,0,0,math.floor(74*scale/100+0.5),math.floor(23*scale/100+0.5))
  end
  env.ui.GetClientInitialWidth=function() return 1920 end
  env.ui.GetClientInitialHeight=function() return 1080 end
  local function click(name)
    local c=assert(panel:GetChild(name),name)
    assert(c.visible==1,name.." hidden")
    env[c.callback](panel,c,c.arg,0)
  end
  local function action(key) env.CLOVERFINDER_RD_ACTION(panel,nil,key,0) end
  local function check_panel()
    local bg,grip,title=panel:GetChild("body_bg"),panel:GetChild("grip"),panel:GetChild("title")
    assert(bg.visible==1 and bg.hit==0 and bg.w==panel.w and bg.y+bg.h==panel.h)
    assert(grip.visible==1 and grip.hit==0 and grip.x+grip.w<=title.x)
    assert(title.hit==0 and title.y+title.h<=bg.y and bg.y==math.floor(saved().Size*0.4+0.5))
    for _,c in ipairs(panel.children) do
      if c.visible==1 then
        assert(c.x>=0 and c.y>=0 and c.x+c.w<=panel.w and c.y+c.h<=panel.h, c.name)
      end
    end
  end
  for _,enabled in ipairs({true,false}) do
    for _,language in ipairs({"en","jp","ja"}) do
      for _,pt in ipairs({true,false}) do
        local seed=json.encode({Enabled=enabled,Lang=language,UsePartyChat=pt})
        files[target],files[target..".v1.bak"]=seed,nil
        init()
        assert(files[target]==seed and not files[target..".v1.bak"])
        action("Sound")
        local updated=saved()
        assert(updated.Enabled==enabled and updated.UsePartyChat==pt)
        assert(updated.Lang==(language=="ja" and "jp" or language))
        assert(files[target..".v1.bak"]==seed and updated.AreaMap and updated.Minimap)
        assert(updated.map_player==false and updated.map_gold and updated.alert_gold)
      end
    end
  end
  print("PASS all 12 v1 detection, language and party chat combinations with deferred backup")
  files[target]=json.encode({Enabled=true,Lang="jp",UsePartyChat=false,Unknown="preserved"})
  files[target..".v1.bak"]=nil
  objects,far={},{}
  local old=files[target]
  init()
  -- Command search can run before the panel or edit control has ever been shown.
  panel:ShowWindow(0)
  finder({"ポポ"})
  assert(panel.visible==0 and not panel:GetChild("query"))
  finder({})
  assert(files[target]==old)
  for i=1,12 do assert(panel:GetChild("sw_115_"..i).checked==1) end
  click("tab_search")
  assert(panel:GetChild("query"):GetText()=="ポポ")
  finder({"clear"})
  assert(panel:GetChild("query"):GetText()=="" and files[target]==old)
  click("tab_targets")
  for i=1,14 do assert(panel:GetChild("sw_115_"..i).checked==0) end
  click("tab_alerts")
  assert(panel:GetChild("sw_115_1").checked==1 and panel:GetChild("sw_115_2").checked==0)
  click("tab_output")
  assert(panel:GetChild("sw_115_1").checked==1 and panel:GetChild("sw_115_2").checked==1)
  click("gear")
  click("larger")
  assert(files[target..".v1.bak"]==old and saved().Unknown=="preserved")
  for _,locale in ipairs({"jp","en","kr"}) do
    action(locale)
    for _,size in ipairs({130,115,100}) do
      assert(saved().Size==size)
      check_panel()
      click("gear")
      click("tab_special")
      check_panel()
      click("tab_targets")
      check_panel()
      click("tab_alerts")
      check_panel()
      click("tab_search")
      check_panel()
      assert(panel:GetChild("query").enter=="CLOVERFINDER_RD_SEARCH")
      assert(panel:GetChild("query").x+panel:GetChild("query").w<panel:GetChild("submit").x)
      click("tab_output")
      check_panel()
      click("gear")
      if size>100 then click("smaller") end
    end
    click("larger")
    click("larger")
  end
  click("smaller")
  click("gear")
  assert(panel:GetChild("out_AreaMap").visible==1)
  click("close")
  slash({})
  assert(panel.visible==1)
  failRename=true
  click("sw_115_1")
  failRename=false
  assert(saved().Minimap and panel:GetChild("sw_115_1").checked==1)
  click("sw_115_1")
  init()
  finder({})
  assert(not saved().Minimap and panel:GetChild("sw_115_1").checked==0)
  click("sw_115_1")
  files[target]="{bad json"
  init()
  slash({"party","on"})
  assert(files[target]=="{bad json")
  files[target]=old
  init()
  print("PASS 12 defaults, 3 sizes and languages, legacy backup, explicit off, corrupt settings and rollback")

  local bar=widget("hudMenuDock",0,0,306,55)
  frames.sysmenu=widget("sysmenu",0,0,1920,55)
  frames.sysmenu.by_name.hudMenuDock=bar
  local ids={"character","content","community"}
  for i,k in ipairs(ids) do
    local b=bar:CreateOrGetControl("button","hudGroup_"..k,5+50*i,1,46,53)
    local badge=bar:CreateOrGetControl("groupbox","hudNotice_"..k,b.x+33,3,8,8)
    b.x=b.x+50
    if i==2 then badge.x=badge.x+50 end
    if i==3 then badge.visible=0 end
  end
  local registry={other={}}
  env.ACUTIL_sysmenuAddons=registry
  local registrations=0
  lib.addSysIcon=function(name,icon,title,callback)
    registrations=registrations+1
    assert(title=="ObjectFinder" and name=="cloverfinder_rd")
    registry[name]={functionString=callback}
    bar:CreateOrGetControl("button","acutiladdon",5,1,46,53)
  end
  events.GAME_START()
  finder({"status"})
  assert(logs[#logs-2]:find("0,0 / 0,0 / 0,0",1,true))
  events.GAME_START_3SEC()
  env[registry.cloverfinder_rd.functionString]()
  assert(registrations==1 and registry.other and panel.visible==1)
  for i,k in ipairs(ids) do
    local badge=bar:GetChild("hudNotice_"..k)
    assert((badge.writes or 0)==(i==2 and 0 or 1))
    assert(badge.visible==(i==3 and 0 or 1))
  end
  local shifted=bar:GetChild("hudNotice_character")
  shifted.x=shifted.ox
  finder({"status"})
  assert(shifted.x==shifted.ox)
  events.GAME_START_3SEC()
  assert(shifted.x==shifted.ox+50)
  registry.cloverfinder_rd=nil
  lib.addSysIcon=function() error("unsupported") end
  events.GAME_START()
  finder({})
  assert(panel.visible==1)
  print("PASS Addons registration, delayed alignment, visibility, fallback and read-only status")
  do
    local before, original = #logs, files[target]
    local function legacy_init() error("Unexpected call to an old addon") end
    events.GAME_START_3SEC()
    assert(#logs==before)
    env.CLOVERFINDER_ON_INIT=legacy_init
    events.GAME_START()
    assert(#logs==before+1 and logs[#logs]:find("Clover Finder is also loaded",1,true))
    env.OBJECTDETECTOR_ON_INIT=legacy_init
    events.GAME_START_3SEC()
    events.GAME_START()
    assert(#logs==before+2 and logs[#logs]:find("Object Detector is also loaded",1,true))
    assert(files[target]==original and env.CLOVERFINDER_ON_INIT==legacy_init and env.OBJECTDETECTOR_ON_INIT==legacy_init)
    env.CLOVERFINDER_ON_INIT,env.OBJECTDETECTOR_ON_INIT=nil,nil
    print("PASS one local warning per loaded legacy addon without changing its code or settings")
  end

  local mini=widget("minimap",0,0,310,230)
  local area=widget("map",0,0,1920,1080)
  frames.minimap,frames.map=mini,area
  local m=mini:CreateOrGetControl("picture","map",-345,-135,1000,500)
  local a=area:CreateOrGetControl("picture","map",460,290,1000,500)
  local function pin(parent,id) return parent:GetChild("ofrd_pin_"..id.."_edge") end
  local bad_pos
  env.info.GetPositionInMap=function(id,w,h)
    if id==bad_pos then error("missing position") end
    return {x=w*(id==777 and 0.5 or 0.55),y=h*0.5}
  end
  env.session.GetCurrentMapProp=function() return {WorldPosToMinimapPos=function(_,x,z,w,h) return {x=w*x,y=h*z} end} end
  env.world.GetActorPos=function(id) return {x=id==777 and 0.5 or 0.55, z=0.5} end
  env.ui.GetCursorPosX=function() return 205 end
  env.ui.GetCursorPosY=function() return 115 end
  env.ui.GetSceneWidth=env.ui.GetClientInitialWidth
  env.ui.GetSceneHeight=env.ui.GetClientInitialHeight
  env.GET_CHILD=function(parent,k) return parent:GetChild(k) end
  env.UPDATE_QUEST_INDICATOR=noop
  env.mini_frame_hw,env.mini_frame_hh=155,115
  mini:CreateOrGetControl("picture","map_bg",0,0,1,1)
  mini:CreateOrGetControl("groupbox","npclist",0,0,1,1)
  local function zoom(w,h)
    m:Resize(w,h)
    if helpers then env.MINIMAP_CHAR_UDT(mini,nil,nil,nil,true)
    else m:SetOffset(155-w/2,115-h/2) end
  end
  local start, messages=alerts,#party
  add(123,{{buffID=5028,arg2=1}})
  add(1234,{{buffID=5087}})
  add(700,{})
  objects,far={}, {123,1234,700}
  tick(4)
  assert(wide_calls==2 and alerts==start and #party==messages)
  assert(pin(mini,123).x==196 and pin(mini,123).y==106 and pin(mini,123).hit==0)
  assert(pin(area,123).x==998 and pin(area,123).y==528 and not pin(area,700))
  assert(mini:GetChild("ofrd_hint").visible==1)
  for _,w in ipairs({800,1000,1200,2000,4000,1000}) do
    zoom(w,w/2)
    tick()
    if w==4000 then assert(not pin(mini,123))
    else assert(pin(mini,123).x==155+w/20-9) end
    assert(pin(area,123).x==998)
  end
  slash({"party","on"})
  objects={123}
  tick(4)
  assert(alerts==start+1 and #party==messages+1 and marker(123))
  for i=1,5 do
    area.visible=1-area.visible
    finder({})
    events.GAME_START_3SEC()
    tick()
  end
  area.visible=1
  tick()
  assert(alerts==start+1 and #party==messages+1)
  assert(wide_calls==10)
  action("map_gold")
  tick()
  assert(marker(123) and not pin(mini,123) and not pin(area,123) and pin(mini,1234))
  action("alert_gold")
  tick()
  assert(not marker(123) and not pin(mini,123))
  action("map_gold")
  tick()
  assert(pin(mini,123) and not marker(123))
  objects={}
  tick()
  objects={123}
  tick()
  assert(alerts==start+1 and #party==messages+1 and not marker(123))
  action("alert_gold")
  tick()
  assert(marker(123) and alerts==start+1 and #party==messages+1)
  objects={}
  tick()
  objects={123}
  tick()
  assert(alerts==start+2 and #party==messages+2)
  action("Minimap")
  area.visible=0
  local scans=wide_calls
  tick(4)
  assert(wide_calls==scans and not pin(mini,123) and not pin(area,123))
  action("AreaMap")
  area.visible=1
  tick(4)
  assert(wide_calls==scans)
  action("AreaMap")
  tick()
  assert(pin(area,123) and not pin(mini,123))
  action("Minimap")
  action("AreaMap")
  tick()
  assert(not pin(area,123) and pin(mini,123))
  action("AreaMap")
  tick()
  assert(alerts==start+2 and #party==messages+2)
  print("PASS both maps, zoom, clipping, shared scan, four settings combinations and nearby entry")

  finder({"test"})
  tick()
  assert(pin(area,"test") and pin(mini,"test") and #party==messages+2)
  tick(16)
  assert(not pin(area,"test") and not pin(mini,"test"))
  bad_pos=123
  tick()
  assert(not pin(mini,123) and pin(mini,1234))
  bad_pos=nil
  buffs[700]={{buffID=5086}}
  tick(10)
  assert(pin(area,700))
  far={1234,700}
  objects={}
  tick(3)
  assert(not pin(area,123) and pin(area,1234))
  failWide=true
  objects={123}
  tick(3)
  assert(marker(123) and not pin(mini,1234))
  failWide=false
  tick(3)
  assert(pin(mini,1234))
  for i=1,3 do
    if i==1 then colony=true elseif i==2 then restricted=true else restricted=nil end
    scans=wide_calls
    tick(3)
    assert(not marker(123) and not pin(area,1234) and scans==wide_calls)
    colony,restricted=false,false
    tick(3)
    assert(marker(123) and pin(area,1234))
  end
  slash({"off"})
  assert(not pin(area,123) and not marker(123))
  scans=wide_calls
  tick(4)
  assert(wide_calls==scans)
  local sent=#party
  slash({"on"})
  tick(2)
  assert(#party==sent)
  objects,far={},{}
  zone="new"
  tick()
  assert(not pin(mini,123) and not pin(area,1234))
  print("PASS local preview, map recovery, late buffs, precise cleanup, suppression and map changes")
  objects,far={},{}
  for i,c in ipairs(cases) do add(i,{{buffID=c[1],arg2=c[2]}}) end
  tick(3)
  local previous, announced=alerts,#party
  local keys={"gold","silver","blue","red","elite","challenge"}
  for i,key in ipairs(keys) do
    for _,flag in ipairs({"map_","alert_","map_","alert_"}) do
      action(flag..key)
      tick()
      local state=saved()
      for id,other in ipairs(keys) do
        assert((marker(id)~=nil)==state["alert_"..other])
        assert((pin(mini,id)~=nil)==state["map_"..other])
        assert((pin(area,id)~=nil)==state["map_"..other])
        if id~=i then assert(state["alert_"..other] and state["map_"..other]) end
      end
      assert(alerts==previous and #party==announced)
    end
  end
  for _,key in ipairs(keys) do action("map_"..key) end
  scans=wide_calls
  tick(5)
  assert(wide_calls==scans and marker(1) and not pin(area,1) and not pin(mini,1))
  print("PASS all four choices for each type, independent neighbors and no unwanted scans or alerts")
  -- Exercise timer jitter, a frame that arrives too early, and the FPS-only recovery path.
  objects, far = {}, {}
  skipTimer=false
  init()
  slash({"reset"})
  local t0, firstVisit, firstWide = now, visits, wide_calls
  for step=0,199 do
    now=t0+step*0.05+(step%2==1 and -0.003 or 0)
    assert(timers.callback()==1)
    if step%20==0 then events.FPS_UPDATE() end
  end
  assert(visits-firstVisit==40 and wide_calls-firstWide==20)
  finder({"status"})
  assert(logs[#logs]:match("Timer ticks 200 | FPS scans 0 | near 4.0 Hz | wide 2.0 Hz"),logs[#logs])
  now=now+5
  firstVisit=visits
  events.FPS_UPDATE()
  timers.callback()
  timers.callback()
  assert(visits-firstVisit==1)
  finder({"status"})
  assert(logs[#logs]:match("FPS scans 1"))
  print("PASS timer jitter, 40 near / 20 wide scans over 10 s, FPS fallback and no catch-up burst")

  local group,classes,targets,owners,pc,props={},{},{},{},{},{}
  local enemy_selector=env.SelectObject
  local broad, bases, base_error, bad_obj=0,0,false,nil
  local function entity(id, faction, class, rank)
    local obj={id=id, Faction=faction, ClassName=class, Name="Object "..id, MonRank=rank}
    group[#group+1]=obj
    props[id]=obj
    actors[id]={GetType=function() return id*10 end, IsDead=function() return obj.dead and 1 or 0 end}
    buffs[id]={}
    targets[id]={IsDummyPC=0, name="PC "..id}
    return obj
  end
  env.GetHandle=function(obj) if type(obj)=="table" then return obj.id end return obj end
  env.TryGetProp=function(obj,k,default) return obj[k] or default end
  env.SelectObject=function(player,dist,mask)
    if mask=="ENEMY" then return enemy_selector(player,dist,mask) end
    assert(mask=="ALL" and (dist==700 or dist==120) and player=="player")
    broad=broad+1
    return group,#group
  end
  env.GetMyActor=function() return actors[777] end
  local raw_objects = {}
  env.SelectBaseObject=function(actor,dist,mask)
    assert(mask=="ALL" and dist==700 and actor==actors[777])
    if base_error then error("unavailable") end
    local list={}
    raw_objects={}
    for _,obj in ipairs(group) do
      -- Base objects are opaque, even when testing for an optional method.
      local raw=newproxy()
      raw_objects[raw]=obj
      list[#list+1]=raw
    end
    bases=bases+1
    return list,#list
  end
  env.GetBaseObjectIES=function(raw)
    local obj=assert(raw_objects[raw])
    if obj.id==bad_obj then error("stale object") end
    return obj
  end
  env.info.IsPC=function(id) return pc[id] or 0 end
  env.info.GetTargetInfo=function(id) return targets[id] end
  env.info.GetOwner=function(id) return owners[id] or 0 end
  env.GetClassByType=function(class,id)
    if class=="Buff" then return classes[id] end
    assert(class=="Monster")
    return {Name="Target"}
  end
  env.dictionary={ReplaceDicIDInCompStr=function(s) return "Localized "..s end}
  entity(301,"Monster","onion","Normal")
  entity(302,"Monster","boss_test","Boss")
  local merchant=entity(303,"NPC","merchant")
  entity(304,"Neutral","rootcrystal_01")
  entity(305,"Neutral","treasurebox")
  entity(306,nil,"coin").ItemType="Consume"
  actors[306]=nil
  entity(307,"PC","PC")
  pc[307]=1
  entity(308,"Pet","pet_dog")
  entity(309,"Monster","boss_copy","Boss")
  targets[309].isSummoned=1
  entity(310,"Monster","pet_boss","Boss")
  owners[310]=777
  entity(311,"PC","PC")
  pc[311]=1
  targets[311]=nil
  entity(312,"PC","PC")
  pc[312]=1
  targets[312].IsDummyPC=1
  entity(313,"Unknown","mystery")
  entity(777,"PC","PC")
  pc[777]=1
  local all_keys={"monster","boss","npc","crystal","chest","item","player"}
  start,messages=alerts,#party
  finder({})
  click("tab_targets")
  for i,key in ipairs(all_keys) do
    click("sw_115_"..i)
    assert(saved()["map_"..key] and not saved()["blink_"..key])
  end
  tick(4)
  if broad~=0 then finder({"status"}) end
  assert(bases==2 and broad==0,logs[#logs])
  for i=301,307 do
    assert(pin(mini,i) and pin(area,i) and pin(area,i).hit==0,i)
  end
  for i=308,313 do assert(not pin(mini,i) and not pin(area,i)) end
  assert(not pin(mini,777) and not pin(area,777))
  assert(pin(mini,301).w<pin(mini,302).w and pin(mini,305).w>pin(mini,303).w)
  assert(mini:GetChild("ofrd_pin_302_icon").img=="icon_fieldboss")
  assert(mini:GetChild("ofrd_pin_305_icon").img=="icon_item_jewelrybox")
  assert(not mini:GetChild("ofrd_pin_301_icon"))
  assert(mini:GetChild("ofrd_hint").caption:find("Localized"))
  finder({"status"})
  assert(logs[#logs]:find("Source base | skipped 0",1,true),logs[#logs])
  for _,key in ipairs(all_keys) do assert(logs[#logs]:find(key.." 1",1,true)) end
  click("sw_115_8")
  local fill=mini:GetChild("ofrd_pin_301_fill")
  tick(2)
  local tone=fill.color
  tick(2)
  assert(fill.color~=tone)
  init()
  tick(2)
  assert(saved().blink_monster and pin(area,301))
  for i,key in ipairs(all_keys) do
    action("map_"..key)
    tick(2)
    assert(not pin(mini,300+i) and not pin(area,300+i))
    for j=301,307 do if j~=300+i then assert(pin(mini,j),j) end end
    action("map_"..key)
    tick(2)
    assert(pin(mini,300+i) and pin(area,300+i))
  end
  assert(alerts==start and #party==messages and broad>0)
  print("PASS seven independent opt-in categories, both selectors, icon sizes, blink and silent map-only points")

  classes[8]={Keyword="Buff;Cloaking;Other"}
  buffs[307]={{buffID=8}}
  tick(2)
  assert(not pin(area,307))
  classes[8]=nil
  tick(2)
  assert(not pin(mini,307))
  classes[8]={Keyword="None",ClassName="Regular"}
  tick(2)
  assert(pin(area,307))
  targets[307].isHidden=1
  tick(2)
  assert(not pin(mini,307))
  targets[307].isHidden=0
  props[302].dead=true
  bad_obj=303
  tick(2)
  assert(not pin(area,302) and not pin(area,303) and pin(area,304))
  finder({"status"})
  assert(logs[#logs-1]:find("Source base | skipped 1",1,true))
  bad_obj=nil
  merchant.Faction="Monster"
  merchant.MonRank="Boss"
  tick(2)
  assert(mini:GetChild("ofrd_pin_303_icon").img=="icon_fieldboss")
  merchant.Faction="NPC"
  tick(2)
  assert(not mini:GetChild("ofrd_pin_303_icon") and pin(mini,303))
  base_error=true
  tick(3)
  assert(pin(area,301) and pin(area,303))
  finder({"status"})
  assert(logs[#logs]:find("Base objects unavailable",1,true))
  base_error=false
  local resolver=env.GetBaseObjectIES
  env.GetBaseObjectIES=noop
  tick(2)
  assert(pin(area,303) and pin(mini,301))
  env.GetBaseObjectIES=resolver
  buffs[301]={{buffID=5028,arg2=1}}
  tick(10)
  assert(mini:GetChild("ofrd_pin_301_icon").img=="icon_item_jewelrybox")
  assert(not marker(301) and alerts==start)
  action("map_gold")
  tick(3)
  assert(not pin(mini,301) and not pin(area,301))
  objects={301}
  tick(3)
  assert(marker(301) and alerts==start+1 and not pin(mini,301))
  action("map_gold")
  tick(4)
  assert(alerts==start+1 and pin(area,301))
  buffs[301]={}
  tick(10)
  assert(not marker(301) and not mini:GetChild("ofrd_pin_301_icon") and pin(mini,301))
  restricted=true
  local previousBases=bases
  tick(4)
  assert(not pin(mini,301) and not pin(area,303) and bases==previousBases)
  restricted=false
  tick(3)
  assert(pin(area,303))
  action("Minimap")
  action("AreaMap")
  previousBases=bases
  tick(4)
  assert(bases==previousBases and not pin(area,303) and not pin(mini,303))
  action("Minimap")
  action("AreaMap")
  tick(2)
  assert(pin(area,303) and pin(mini,303))
  group,objects={},{}
  tick(3)
  assert(not pin(area,301) and not pin(area,303) and not pin(mini,307))
  print("PASS hidden and unknown PCs, ownership, dead and stale objects, special priority, fallback and PvP")
  -- Neither translated names nor sharing the player's location identifies a follower.
  local doll={ClassName="Premium_Doll_Kitten",StringArg="FlyingKitten"}
  local roster={{ClassName="Kupole_Sky"},{ClassName="Kupole_Moon"}}
  local equips={"0","-1","-1"}
  local original_class=env.GetClassByType
  env.ES_DOLL=42
  env.session.GetEquipItemBySpot=function(slot)
    assert(slot==42)
    if doll then return {GetObject=function() return doll end} end
  end
  env.GetIES=function(ref) return ref end
  if helpers then
    env.GetMyEtcObject=function() return {Cupole_Equip=table.concat(equips,";")} end
    env.StringSplit=function(value,delim)
      assert(delim==";")
      local result={}
      for token in value:gmatch("[^;]+") do result[#result+1]=token end
      return result
    end
    -- Simulate the full list becoming available after equipped slots.
    env.GetClassList=function() return roster,0 end
    env.GetClassByIndexFromList=function(list,i) return list[i+1] end
  else
    env.GET_EQUIP_CUPOLE_LIST=function() return equips end
  end
  env.GetClassByType=function(kind,index)
    if kind=="cupole_list" then assert(not helpers) return roster[index] end
    return original_class(kind,index)
  end
  env.GetClass=function(kind,key)
    if kind=="Monster" and key=="FlyingKitten" then return {ClassName=key} end
    if kind=="Item" and key=="Premium_Doll_Rabbit" then return {ClassName=key} end
  end
  env.info.GetDistance=function(id) return id-400 end
  local function inspect_report()
    local old=#logs
    finder({"inspect"})
    return table.concat(logs,"\n",old+1)
  end
  entity(401,"Neutral","Doll_Kitten").Name="Kitten"
  entity(402,"NPC","Cupole_Sky")
  entity(403,"NPC","Doll_Shop").Name="Kitten"
  entity(404,"Neutral","Kupole_QuestGiver")
  entity(405,"NPC","FlyingKitten")
  entity(406,"NPC","Doll_Rabbit")
  entity(407,"Neutral","Premium_Doll_Lamb")
  entity(408,"NPC","Kupole_Moon")
  entity(409,"PC","PC")
  pc[409]=1
  targets[409].name="PrivatePlayer"
  entity(410,"Unknown","Secret_Character")
  pc[410]=1
  entity(777,"PC","PC")
  messages,start=#party,alerts
  events.GAME_START()
  tick(4)
  for _,id in ipairs({401,402,405,406,407}) do
    assert(not pin(mini,id) and not pin(area,id),id)
  end
  for _,id in ipairs({403,404,408}) do assert(pin(mini,id) and pin(area,id),id) end
  local prior=files[target]
  local report=inspect_report()
  assert(report:find("Doll Premium_Doll_Kitten | Kupole Kupole_Sky",1,true),report)
  assert(report:find("Doll_Kitten [Neutral] excluded doll",1,true),report)
  assert(report:find("Cupole_Sky [NPC] excluded kupole",1,true),report)
  assert(report:find("Doll_Shop [NPC] npc",1,true),report)
  assert(report:find("6 of 8",1,true) and not report:find("PrivatePlayer") and not report:find("Secret_Character"))
  assert(#party==messages and alerts==start and prior==files[target] and pin(mini,403))
  -- The live client reported Doll_tiny_2 in the equipment slot and doll_tiny on the map.
  local previous_group=group
  group={}
  entity(421,"NPC","doll_tiny")
  entity(422,"Neutral","Doll_tiny_2")
  entity(423,"NPC","doll_tiny_20")
  entity(424,"NPC","doll_tiny_shop")
  entity(425,"Neutral","Board1")
  tick(4)
  assert(pin(mini,421) and pin(area,421))
  doll={ClassName="Doll_tiny_2"}
  tick(6)
  report=inspect_report()
  assert(report:find("doll_tiny [NPC] excluded doll",1,true),report)
  for _,id in ipairs({421,422}) do assert(not pin(mini,id) and not pin(area,id),id) end
  for _,id in ipairs({423,424,425}) do assert(pin(mini,id) and pin(area,id),id) end
  doll={ClassName="Doll_tiny_2_10"}
  tick(6)
  assert(pin(mini,421) and not pin(mini,422) and pin(area,423))
  doll={ClassName="Doll_tiny_blue"}
  tick(6)
  assert(pin(mini,421) and pin(area,422))
  group=previous_group
  print("PASS numbered doll equipment, exact NPC matching and refresh on equipment change")
  doll=nil
  equips={"1","-1","-1"}
  tick(6)
  assert(pin(area,401) and pin(area,402) and pin(mini,405) and not pin(mini,408))
  env.GetClassList=function(key) assert(key=="cupole_list") return roster,#roster end
  env.GetClassByIndexFromList=function(list,i) return list[i+1] end
  env.GET_EQUIP_CUPOLE_LIST=function() error("equipment unavailable") end
  env.session.GetEquipItemBySpot=function() error("slot unavailable") end
  tick(6)
  assert(not pin(mini,402) and not pin(area,408) and pin(area,403) and pin(mini,404))
  local prior_broad=broad
  restricted=true
  assert(inspect_report():find("unavailable") and prior_broad==broad)
  restricted=false
  colony=true
  assert(inspect_report():find("unavailable") and prior_broad==broad)
  colony=false
  slash({"off"})
  assert(inspect_report():find("unavailable") and prior_broad==broad)
  print("PASS opaque base userdata, doll and Kupole filtering, class inspection, privacy and restrictions")
  -- Search operates on visible pins only and must never feed the nearby alert pipeline.
  group,objects,far={},{},{}
  slash({"reset"})
  action("map_monster")
  action("map_npc")
  action("map_item")
  action("map_player")
  action("blink_monster")
  slash({"party","on"})
  local names={Onion="ポポリオン",Coin="傭兵団のコイン",Target="ポポリオン"}
  env.dictionary.ReplaceDicIDInCompStr=function(s)
    if s=="Broken" then error("Missing translation") end
    return names[s] or s
  end
  entity(501,"Monster","Popolion_Blue").Name="Onion"
  entity(502,"Monster","Popolion_Red").Name="赤いポポリオン"
  entity(503,"NPC","Board1").Name="掲示板　A"
  entity(504,nil,"Coin").ItemType="Material"
  props[504].Name="Coin"
  actors[504]=nil
  entity(505,"Monster","Popolion_Gold").Name="Onion"
  buffs[505]={{buffID=5028,arg2=1}}
  entity(506,"PC","PC")
  pc[506],targets[506].name=1,"Player_01"
  entity(507,"NPC","none").Name="Broken"
  entity(508,"NPC","Kupole_Sky").Name="Onion"
  objects={505}
  events.GAME_START()
  tick(4)
  assert(pin(mini,501) and pin(area,505) and marker(505) and not pin(area,508))
  local function ring(map,id) return map:GetChild("ofrd_pin_"..id.."_match") end
  local function results(total,small,large)
    local summary=panel:GetChild("summary").caption
    assert(summary:find("Matches on either map  "..total,1,true),summary)
    for id,n in pairs({count_minimap=small,count_map=large}) do
      local txt=panel:GetChild(id).caption
      assert(txt:find(type(n)=="number" and n.." found" or n,1,true),txt)
    end
  end
  finder({})
  click("tab_search")
  local input=panel:GetChild("query")
  local function search(term,enter)
    input:SetText(term)
    input.focused=true
    if enter then env[input.enter](panel,input) else click("submit") end
    assert(not input.focused)
    tick()
  end
  messages,start=#party,alerts
  local disk_before,wide_before,near_before,log_before=files[target],bases,visits,#logs
  search('　 "ポポリオン"  ',true)
  results(2,2,2)
  for _,map in ipairs({mini,area}) do
    for _,id in ipairs({501,505}) do
      local border=assert(ring(map,id))
      local p=pin(map,id)
      assert(border.hit==0 and border.w==p.w+6 and border.x==p.x-3 and border.y==p.y-3)
      assert(border.color=="FF49FFEC")
    end
    assert(map:GetChild("ofrd_pin_505_icon").img=="icon_item_jewelrybox")
    assert(not ring(map,502) and pin(map,502) and pin(map,507))
  end
  assert(mini:GetChild("ofrd_hint").caption:find("ポポリオン",1,true))
  local ring_before=ring(mini,501)
  tick(3)
  assert(ring_before==ring(mini,501) and bases==wide_before+2 and visits==near_before+4)
  input:SetText("掲示板　A")
  tick()
  assert(panel:GetChild("summary").caption:find("Press Enter") and ring(mini,501))
  click("gear")
  click("gear")
  click("close")
  tick()
  slash({})
  assert(input:GetText()=="掲示板　A" and ring(area,505))
  click("submit")
  tick()
  results(1,1,1)
  assert(ring(mini,503) and not ring(area,505) and not ring(mini,501))
  for _,term in ipairs({"掲示板 A",'"ポポ"',"Onion","Popolion_Blue",".*","%","player_01"}) do
    search(term)
    results(0,0,0)
  end
  search("傭兵団のコイン")
  assert(ring(area,504) and ring(mini,504))
  click("clear")
  tick()
  assert(input:GetText()=="" and not ring(mini,504) and not ring(area,504) and pin(area,504))
  search("Player_01")
  results(1,1,1)
  targets[506].isHidden=1
  tick(2)
  results(0,0,0)
  assert(not pin(mini,506) and not ring(area,506))
  search("  　 ",true)
  assert(input:GetText()=="" and panel:GetChild("summary").caption:find("Enter a name"))
  assert(files[target]==disk_before and #logs==log_before and #party==messages and alerts==start)
  print("PASS translated exact names, Enter, clear, pending edits, special types, drops and private searches")

  search("ポポ")
  results(3,3,3)
  assert(ring(mini,501) and ring(mini,502) and ring(area,505))
  search("リオ",true)
  results(3,3,3)
  click("close")
  finder({'"ポポリオン"'})
  tick()
  assert(panel.visible==0 and input:GetText()=='"ポポリオン"')
  assert(ring(mini,501) and not ring(mini,502) and ring(area,505))
  finder({"clear"})
  tick()
  assert(panel.visible==0 and not ring(mini,501) and input:GetText()=="")
  finder({"ポポ"})
  tick()
  assert(panel.visible==0 and ring(mini,502))
  finder({})
  results(3,3,3)
  assert(input:GetText()=="ポポ")
  click("tab_targets")
  finder({"コイン"})
  tick()
  assert(input.visible==0 and input:GetText()=="コイン" and ring(mini,504))
  click("tab_search")
  results(1,1,1)
  entity(509,"NPC","Merchant").Name="Blue Kepa Vendor"
  entity(510,"NPC","Board2").Name="특별 게시판"
  entity(511,"NPC","Special").Name="100% [A].*"
  entity(512,"NPC","Guard").Name="status"
  tick(2)
  for _,case in ipairs({
    {{"Blue","Kepa"},509},{{'"Blue','Kepa','Vendor"'},509},{{"게시"},510},
    {{"%"},511},{{"["},511},{{".*"},511},{{'"status"'},512}
  }) do
    finder(case[1])
    tick()
    results(1,1,1)
    assert(input:GetText()==table.concat(case[1]," ") and ring(area,case[2]))
  end
  for _,args in ipairs({{"blue","Kepa"},{'"Blue','Kepa"'},{"reset","statue"},{"off","guard"},
      {"party","off","vendor"},{"party"},{"status","board"},{"clear","sky"},{"en","route"}}) do
    finder(args)
    tick()
    assert(input:GetText()==table.concat(args," "))
    results(0,0,0)
  end
  finder({'""'})
  tick()
  assert(input:GetText()=="" and panel:GetChild("summary").caption:find("Enter a name"))
  assert(files[target]==disk_before and #logs==log_before and #party==messages and alerts==start)
  finder({"ポポ"})
  tick()
  finder({"status"})
  assert(logs[#logs-1]:find("Matches 3 | mini 3 / area 3",1,true))
  assert(not table.concat(logs,"\n",log_before+1):find("ポポ",1,true))
  finder({"inspect"})
  slash({"clear"})
  slash({"コイン"})
  finder({"?"})
  assert(input:GetText()=="ポポ" and files[target]==disk_before)
  results(3,3,3)
  finder({"party","off"})
  assert(not saved().UsePartyChat and input:GetText()=="ポポ")
  finder({"party","on"})
  assert(saved().UsePartyChat)
  print("PASS partial and quoted names, literal punctuation, slash syntax, closed panel and legacy commands")

  search('"ポポリオン"')
  local get_pos=env.info.GetPositionInMap
  env.info.GetPositionInMap=function(id,w,h)
    if id==501 then return {x=0,y=0} end
    return get_pos(id,w,h)
  end
  tick()
  results(2,1,2)
  assert(not ring(mini,501) and ring(area,501))
  area.visible=0
  tick()
  results(1,1,"Closed")
  assert(not ring(area,501))
  finder({"status"})
  assert(logs[#logs-1]:find("Matches 1 | mini 1 / area -",1,true))
  assert(not table.concat(logs,"\n",log_before+1):find("ポポリオン",1,true))
  -- A pin touching the viewport must keep its original footprint and stay highlighted.
  env.info.GetPositionInMap=function(id,w,h)
    if id==501 then return {x=348,y=250} end
    return get_pos(id,w,h)
  end
  tick()
  results(2,2,"Closed")
  assert(pin(mini,501).x==0 and pin(mini,501).color=="FF49FFEC" and not ring(mini,501))
  click("sw_115_1")
  tick()
  assert(panel:GetChild("summary").caption:find("Open an enabled map"))
  click("sw_115_2")
  area.visible=1
  wide_before=bases
  tick(4)
  assert(bases==wide_before and not ring(mini,505) and not ring(area,505))
  assert(panel:GetChild("summary").caption:find("Both maps are off"))
  click("sw_115_2")
  tick(2)
  results(2,nil,2)
  env.info.GetPositionInMap=get_pos
  click("sw_115_1")
  tick(2)
  results(2,2,2)
  action("map_gold")
  tick(2)
  results(1,1,1)
  assert(not ring(area,505) and not pin(area,505) and marker(505))
  action("map_monster")
  tick(2)
  results(0,0,0)
  action("map_gold")
  tick(2)
  results(1,1,1)
  assert(#party==messages and alerts==start)
  for k,v in pairs(saved()) do assert(not tostring(v):find("ポポリオン",1,true) and k~="query") end
  -- A broken nearby selector must not freeze the other player's last known location.
  targets[506].isHidden=0
  tick(2)
  search("Player_01")
  results(1,1,1)
  assert(ring(mini,506) and ring(area,506) and marker(505))
  targets[506].isHidden=1
  wide_before=bases
  failSelect=true
  tick(12)
  assert(bases==wide_before+6, "Nearby failures blocked the map scans")
  results(0,0,0)
  for _,map in ipairs({mini,area}) do
    assert(not pin(map,506) and not ring(map,506) and pin(map,505))
  end
  assert(not marker(505))
  finder({"status"})
  assert(logs[#logs]:find("simulated zone load"))
  search('"ポポリオン"')
  results(1,1,1)
  -- No map can vouch for the monster now. Retain only its notification history.
  failSelect="invalid"
  mini.visible,area.visible=0,0
  wide_before=bases
  tick(3)
  assert(not pin(mini,505) and not pin(area,505) and bases==wide_before)
  mini.visible,area.visible=1,1
  failSelect=false
  tick(2)
  results(1,1,1)
  assert(marker(505) and #party==messages and alerts==start)
  objects={}
  tick()
  objects={505}
  tick(2)
  assert(marker(505) and #party==messages+1 and alerts==start+1)
  print("PASS map refresh and hidden player cleanup during nearby errors, recovery and true reentry")
  restricted=true
  tick()
  assert(not ring(mini,505) and not ring(area,505) and panel:GetChild("summary").caption:find("paused"))
  restricted=false
  group,objects={},{}
  zone="field2"
  tick()
  results(0,0,0)
  entity(505,"Monster","Popolion_Gold")
  buffs[505]={{buffID=5028,arg2=1}}
  tick(3)
  results(1,1,1)
  assert(ring(area,505))
  slash({"off"})
  assert(not ring(mini,505) and not ring(area,505) and panel:GetChild("summary").caption:find("Detection off"))
  slash({"reset"})
  tick(2)
  assert(input:GetText()=="" and not ring(area,505))
  for _,key in ipairs(keys) do action("map_"..key) end
  wide_before=wide_calls
  search('"ポポリオン"')
  tick(3)
  assert(wide_calls==wide_before and panel:GetChild("summary").caption:find("Enable a map category"))
  action("map_gold")
  far={505}
  tick(2)
  results(1,1,1)
  search("TEST")
  finder({"test"})
  tick()
  results(0,0,0)
  assert(pin(area,"test") and not ring(area,"test"))
  print("PASS unique counts, clipped markers, map selection, category changes, no new notifications and cleanup")
  local function test_palette()
    local function sample(side, part)
      return mini:GetChild("ofrd_sample_"..side.."_"..(part or "fill"))
    end
    local function samples_absent()
      for _,map in ipairs({mini,area}) do
        for _,c in ipairs(map.children) do assert(not c.name:match("^ofrd_sample_"),c.name) end
      end
    end
    local function pair(old,new,size,icon)
      local left,right=sample("before","edge"),sample("after","edge")
      assert(left and right and left.x+size<right.x and left.y==right.y)
      assert(left.w==size and right.w==size)
      assert(sample("before").color=="FF"..old and sample("after").color=="FF"..new)
      for _,side in ipairs({"before","after"}) do
        local image=sample(side,"icon")
        assert((image and image.img)==icon)
        local label=sample(side,"label")
        assert(label.caption and label.y+label.h<=left.y)
      end
      for _,c in ipairs(mini.children) do
        if c.name:match("^ofrd_sample_") then
          assert(c.hit==0 and c.x>=0 and c.y>=0 and c.x+c.w<=mini.w and c.y+c.h<=mini.h)
        end
      end
      assert(not area:GetChild("ofrd_sample_before_fill"))
    end
    local function input_color(text)
      local edit=panel:GetChild("color_input")
      edit.focused=true
      edit:SetText(text)
      timers.callback()
      assert(edit.focused and edit.caption==text)
    end
    objects,group,far={},{},{}
    slash({"reset"})
    zoom(1000,500)
    for _,key in ipairs(keys) do action("map_"..key) end
    tick(2)
    finder({})
    local untouched,scans,scans_all,sounds,chats=files[target],wide_calls,bases,alerts,#party
    local cases={
      {"monster","FF6361",7},{"boss","FF9A54",17,"icon_fieldboss"},{"npc","FFDF78",8},
      {"crystal","D592FF",9},{"chest","68F7C5",15,"icon_item_jewelrybox"},
      {"item","F2F5F7",6},{"player","58C6FF",7},
      {"gold","FFC338",18,"icon_item_jewelrybox"},{"silver","DAEAFA",18,"icon_item_jewelrybox"},
      {"blue","58CAFF",18,"icon_expup_total"},{"red","FF5965",18,"icon_state_medium"},
      {"elite","FF9849",18,"icon_fieldboss"},{"challenge","CD96FF",18,"minimap_indun"}
    }
    for i,c in ipairs(cases) do
      click(i<=7 and "tab_targets" or "tab_special")
      click("pick_"..c[1])
      check_panel()
      pair(c[2],c[2],c[3],c[4])
      click("color_cell_25")
      tick()
      pair(c[2],"B52238",c[3],c[4])
      click("color_cancel")
      samples_absent()
      assert(panel:GetChild("swatch_"..c[1]).color=="FF"..c[2])
    end
    click("tab_targets")
    click("pick_monster")
    local used={}
    for i=1,60 do
      local cell=panel:GetChild("color_cell_"..i)
      assert(cell.hit==1 and not used[cell.color])
      used[cell.color]=true
      click(cell.name)
      assert(panel:GetChild("color_check").x==cell.x and panel:GetChild("color_check").y==cell.y)
      assert(panel:GetChild("color_input").caption=="#"..cell.color:sub(3))
      assert(sample("after").color==cell.color and panel:GetChild("color_after").color==cell.color)
    end
    tick(20)
    assert(scans==wide_calls and scans_all==bases and alerts==sounds and #party==chats)
    finder({"status"})
    assert(logs[#logs-1]:find("pins mini 0 / area 0"),logs[#logs-1])
    assert(files[target]==untouched)
    input_color("2a0b9c")
    assert(panel:GetChild("color_selection").visible==0)
    for _,invalid in ipairs({"","#","fff","ff00ff00","#ab12345","#gg1100"," #123456","##123456"}) do
      input_color(invalid)
      assert(panel:GetChild("color_apply").enabled==0 and panel:GetChild("color_error").visible==1)
      click("color_apply")
      pair("FF6361","2A0B9C",7)
      assert(files[target]==untouched)
    end
    input_color("#aBcD01")
    assert(panel:GetChild("color_apply").enabled==1 and panel:GetChild("color_error").visible==0)
    pair("FF6361","ABCD01",7)
    local edit=panel:GetChild("color_input")
    edit:SetText("bEef02")
    env[edit.enter]()
    assert(not edit.focused and saved().color_monster=="BEEF02" and not saved().map_monster)
    samples_absent()
    init()
    tick()
    finder({})
    click("tab_targets")
    click("pick_monster")
    pair("BEEF02","BEEF02",7)
    click("color_default")
    pair("BEEF02","FF6361",7)
    click("close")
    samples_absent()
    assert(saved().color_monster=="BEEF02" and panel.visible==0)
    print("PASS all 13 colors, 60 swatches, RGB validation, paired samples without scans or alerts, reload and close")

    finder({})
    for _,language in ipairs({"jp","kr","en"}) do
      slash({language})
      click("gear")
      action("smaller")
      for scale=100,130,15 do
        click("gear")
        click("pick_crystal")
        check_panel()
        input_color("##")
        check_panel()
        click("color_cancel")
        click("gear")
        if scale<130 then click("larger") end
      end
      click("smaller")
      click("gear")
    end
    click("pick_boss")
    local before=sample("before","edge")
    zoom(1500,750)
    tick()
    assert(before==sample("before","edge"))
    for _,point in ipairs({{5,5},{305,5},{5,225},{305,225}}) do
      m:SetOffset(point[1]-m.w/2,point[2]-m.h/2)
      tick()
      pair("FF9A54","FF9A54",17,"icon_fieldboss")
      local label=sample("before","label")
      assert(label.y>point[2]+15 or sample("before","edge").y+17<point[2]-15)
    end
    zoom(1000,500)
    mini.visible=0
    tick()
    samples_absent()
    mini.visible=1
    mini.w=110
    tick()
    samples_absent()
    mini.w=310
    tick()
    pair("FF9A54","FF9A54",17,"icon_fieldboss")
    restricted=true
    tick()
    samples_absent()
    restricted=false
    tick()
    click("color_cell_1")
    zone="palette_field"
    tick()
    samples_absent()
    assert(saved().color_boss=="FF9A54" and panel:GetChild("pick_boss").visible==1)
    action("Minimap")
    click("pick_boss")
    tick()
    samples_absent()
    click("color_cancel")
    action("Minimap")
    click("pick_boss")
    slash({"off"})
    samples_absent()
    click("pick_boss")
    input_color("123456")
    samples_absent()
    slash({"on"})
    assert(saved().color_boss=="FF9A54")
    print("PASS localized layouts, arrows, edges, zoom, visibility, restrictions, disable and map changes")

    entity(601,"Monster","Popolion_Blue").Name="Onion"
    action("map_monster")
    finder({names.Onion})
    tick(3)
    local function real(rgb)
      for _,map in ipairs({mini,area}) do
        assert(map:GetChild("ofrd_pin_601_fill").color=="FF"..rgb)
        assert(ring(map,601) and ring(map,601).color=="FF49FFEC")
      end
    end
    real("BEEF02")
    click("pick_monster")
    local disk,n,b=files[target],visits,bases
    click("color_cell_25")
    real("B52238")
    input_color("#102030")
    real("102030")
    assert(visits==n and bases==b and files[target]==disk)
    failRename=true
    click("color_apply")
    failRename=false
    samples_absent()
    assert(files[target]==disk and logs[#logs]:find("Could not save settings"))
    real("BEEF02")
    click("pick_monster")
    click("color_default")
    real("FF6361")
    click("color_apply")
    assert(saved().color_monster=="FF6361" and saved().color_boss=="FF9A54")
    action("blink_monster")
    click("pick_monster")
    click("color_cell_25")
    local dim,bright=false,false
    for i=1,5 do
      tick()
      pair("FF6361","B52238",7)
      local tone=mini:GetChild("ofrd_pin_601_fill").color
      dim=dim or tone=="FF464F5A"
      bright=bright or tone=="FFB52238"
    end
    assert(dim and bright)
    finder({"test"})
    tick()
    pair("FF6361","B52238",7)
    assert(pin(mini,"test") and pin(area,"test"))
    panel:ShowWindow(0)
    tick()
    samples_absent()
    assert(pin(mini,"test") and saved().color_monster=="FF6361")
    finder({})
    click("tab_search")
    results(1,1,1)
    local seed={color_monster="F4z000",color_npc="ffad00",color_elite=3,Unknown="keep",FinderVersion=2}
    files[target]=json.encode(seed)
    init()
    finder({})
    click("tab_targets")
    click("pick_boss")
    click("color_cell_25")
    click("color_apply")
    local record=saved()
    assert(record.color_monster=="FF6361" and record.color_npc=="FFAD00" and record.color_elite=="FF9849")
    assert(record.Unknown=="keep" and record.color_boss=="B52238")
    click("pick_boss")
    slash({"reset"})
    samples_absent()
    assert(saved().color_boss=="FF9A54")
    files[target]="bad"
    init()
    finder({})
    click("tab_targets")
    click("pick_npc")
    click("color_cell_3")
    assert(panel:GetChild("color_apply").enabled==0)
    click("color_apply")
    click("color_cancel")
    assert(files[target]=="bad")
    print("PASS real pins, search, blink, test coexistence, save rollback, reset and read-only protection")
  end
  test_palette()
  print("PASS ObjectFinder settings, preview, opt-in chat and recovery", helpers and "client" or "mock")
end
