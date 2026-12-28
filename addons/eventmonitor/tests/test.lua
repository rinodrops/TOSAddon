-- Simulate the client clock and input paths with real files in a temporary profile.
local time, app = 1800000000, 0
os.time = function() return time end
imcTime = {GetAppTime=function() return app end}
local server, aid, cid, map, language = 1, "200", "301", "town", "Japanese"
local service = "GLOBAL_JP"
function GetServerGroupID() return server end
config = {GetServiceNation=function() return service end}
option = {GetCurrentCountry=function() return language end}
session = {
    loginInfo={GetAID=function() return aid end},
    GetMySession=function() return {GetCID=function() return cid end} end,
    GetMapName=function() return map end
}

local fan, info = "NOTICE_Dm_fanfare", "NOTICE_Dm_information"
local key = "EVENT_2612_SANTA_STATUS{FREE}{LIMIT}{TICKET}"
local other = "EVENT_NEXT_STATUS{TOTAL}"
local broken = "EVENT_2612_SANTA_STATUS"
local example = "[Test]{nl}15/50{nl}0"
function ClMsg(arg) if arg == "EventNotExist" then return "No events are currently active." end end
dic = {getTranslatedStr=function(s)
    if s == "bad translation" then error("Translation error") end
    return s
end}

local function noop() end
local function widget(name)
    local w = {name=name, list={}, visible=1, text="", x=0, y=0, h=20}
    function w:CreateOrGetControl(_, id)
        if not self[id] then
            self[id] = widget(id)
            table.insert(self.list, self[id])
        end
        return self[id]
    end
    function w:GetName() return self.name end
    function w:GetChild(id) return self[id] end
    function w:GetChildByIndex(i) return self.list[i+1] end
    function w:GetChildCount() return #self.list end
    function w:SetOffset(x,y) self.x,self.y=x,y end
    w.SetPos = w.SetOffset
    function w:GetX() return self.x end
    function w:GetY() return self.y end
    function w:Resize(width,h) self.width,self.h=width,h end
    function w:GetHeight() return self.h end
    function w:GetWidth() return self.width end
    function w:SetEnable(v) self.enabled=v end
    function w:ShowWindow(v) self.visible=v end
    function w:EnableScrollBar(v) self.scroll=v end
    function w:SetEventScript(_, fn) self.click=assert(_G[fn]) end
    function w:SetEventScriptArgString(_, arg) self.arg=arg end
    function w:EnableHideUpdate(v) self.hideUpdate=v end
    function w:SetUpdateScript(fn) self.tick=assert(_G[fn]) end
    function w:Start(dt) assert(not self.dt) self.dt=dt end
    function w:Stop() self.dt=nil end
    function w:SetText(text)
        self.raw, self.text = text, text
        if text:find(key,1,true) then self.text=example
        elseif text:find(broken,1,true) then self.text="Missing key in clientmessage.xml" end
    end
    function w:GetText() return self.text end
    for _, method in ipairs({"SetImage","SetEnableStretch","SetColorTone","SetScrollPos","SetTextMaxWidth",
        "SetSkinName","SetTextFixWidth","EnableHitTest","SetTextTooltip","EnableMove","SetTextAlign","SetScrollBarSkinName",
        "EnableResizeByText","SetDuration","ShowFrame","Invalidate"}) do w[method]=noop end
    return w
end

local f = widget("eventmonitor")
f:CreateOrGetControl(nil,"background")
local box = f:CreateOrGetControl(nil,"viewport")
local body = box:CreateOrGetControl(nil,"message")
local timer = f:CreateOrGetControl(nil,"addontimer")
f:CreateOrGetControl(nil,"startup")
f:CreateOrGetControl(nil,"startup_close")
function f:EnableHideProcess(v) self.hideProcess=v end
local sysmenu = widget("sysmenu")
local dock = sysmenu:CreateOrGetControl(nil,"hudMenuDock")
local frames = {eventmonitor=f, sysmenu=sysmenu}
local sw, sh, sent, action = 1920, 1080, {}, nil
local function send(s)
    table.insert(sent,s)
    if action then action() end
    return 123
end
ui = {
    GetFrame=function(id) return frames[id] end, LBUTTONUP=1,
    GetClientInitialWidth=function() return sw end, GetClientInitialHeight=function() return sh end,
    SetTopMostFrame=function(target) assert(target==f) end, Chat=send
}
AUTO_CAST = noop
GET_CHILD = GET_CHILD or function(c, id) return assert(c:GetChild(id)) end
local menuCalls = 0
ACUTIL_sysmenuAddons = {}
local lib = {slashCommands={}}
function lib.slashCommand(key,fn) lib.slashCommands[key]=fn end
function lib.addSysIcon(id,_,name,fn)
    assert(id=="eventmonitor" and name=="Event Monitor")
    menuCalls=menuCalls+1
    ACUTIL_sysmenuAddons[id]={functionString=fn}
    dock:CreateOrGetControl(nil,"acutiladdon")
end
package.preload.acutil = function() return lib end
local centers = 0
function NOTICE_ON_MSG(_, _, _, duration)
    assert(duration==4)
    centers=centers+1
    return "stock"
end
function UI_CHAT(s) return ui.Chat(s) end
-- Client integration point for local smoke tests.
local original = NOTICE_ON_MSG
local bus = {}
function bus:RegisterMsg(msg,fn) self[msg]=assert(_G[fn]) end
local function tick(seconds)
    time,app=time+seconds,app+seconds
    assert(timer.dt==0.5 and timer.hideUpdate==1)
    assert(timer.tick(f,timer)==1)
end
local function login()
    EVENTMONITOR_ON_INIT(bus,f)
    bus.GAME_START(f,"GAME_START")
    tick(2)
    bus.GAME_START_3SEC(f,"GAME_START_3SEC")
    tick(1)
end
local function click(id)
    local c=assert(f[id],id)
    assert(c.visible==1 and c.enabled~=0,id)
    c.click(f,c,c.arg)
end
local function notice(arg, central, msg, stockFirst)
    local before=centers
    msg=msg or fan
    if not stockFirst then bus[msg](f,msg,arg,4) end
    local result=NOTICE_ON_MSG(nil,msg,arg,4)
    if stockFirst then bus[msg](f,msg,arg,4) end
    assert(centers==before+(central and 1 or 0) and (not central or result=="stock"),arg)
end
local function saved()
    local file=assert(io.open("../addons/eventmonitor/"..server.."_"..aid..".json","rb"))
    local raw=file:read("*a")
    file:close()
    return require("json_imc").decode(raw)
end
local function refresh()
    tick(1)
    local n=#sent
    click("refresh")
    EVENTMONITOR_ACTION(f,nil,"refresh")
    assert(#sent==n+1 and sent[#sent]=="/event")
end

server=0
login()
assert(#sent==0)
server=1
tick(1)
assert(menuCalls==1 and lib.slashCommands["/eventmonitor"]==EVENTMONITOR_OPEN)
assert(#sent==1 and sent[1]=="/event" and f.visible==1 and NOTICE_ON_MSG~=original)
notice("GUILD_EVENT_LUCK_STATUS",true)
notice("EVENT_SAMPLE_STATUS_EXTRA",true)
notice("Unrelated",true)
notice(key,false)
assert(NOTICE_ON_MSG==original and body.text==example and body.raw:find(key,1,true))
assert(saved().records.c301.at==time and f.status.y>=box.y+box.h)
notice(key,true)
click("toggle")
assert(box.visible==0 and f.background.visible==0 and saved().view=="folded")
login()
assert(menuCalls==1 and box.visible==0)
tick(296)
assert(#sent==1)
tick(1)
assert(#sent==2)
notice(other,true)
notice(key,true,info)
notice(key,false,fan,true)
assert(NOTICE_ON_MSG==original and saved().records.c301.text==key)
_G[ACUTIL_sysmenuAddons.eventmonitor.functionString]()
assert(box.visible==1 and body.text==example and #sent==2)
print("PASS readiness, both callback orders, exact response, unrelated notices, collapse and 300 seconds")

refresh()
notice(other,true)
tick(4)
assert(body.raw:find(other,1,true))
refresh()
bus[fan](f,fan,other)
tick(1)
assert(NOTICE_ON_MSG==original and saved().records.c301.at==time-1)
refresh()
notice("GuildEventNotExist",true)
notice("EventNotExist",true,"NOTICE_SCREEN")
local inactive=saved().idle
assert(inactive.at==time and body.text:find("No events",1,true) and next(saved().records)==nil)
local n=#sent
cid="302"
login()
tick(86396)
assert(#sent==n)
tick(1)
assert(#sent==n+1)
notice(key,false)
assert(not saved().idle and saved().records.c302 and not saved().records.c301)
cid="301"
login()
assert(#sent==n+2 and body.text~=example)
notice("EventNotExist",true,info)
assert(UI_CHAT("/event")==123)
notice(key,true)
assert(not saved().idle and saved().records.c301)
print("PASS changed event, cached stock callback, explicit inactivity, 24 hours, team and character scopes")

refresh()
local stale=saved().records.c301.at
notice("bad translation",true)
notice("Unknown notification",true)
tick(4)
assert(saved().paused.c301 and saved().records.c301.at==stale and not saved().idle and body.text==example)
n=#sent
login()
tick(90000)
assert(#sent==n and NOTICE_ON_MSG==original)
refresh()
notice(broken,true)
assert(body.text==example and saved().paused.c301)
refresh()
action=nil
assert(UI_CHAT("manual input")==123)
notice(key,true)
assert(not saved().paused.c301)
refresh()
UI_CHAT("/event")
assert(NOTICE_ON_MSG==original)
notice(key,true)
click("close")
n=#sent
login()
tick(500)
assert(#sent==n and f.visible==0 and saved().view=="closed")
UI_CHAT("/event")
notice(other,true)
assert(f.visible==0 and saved().records.c301.text==other)
lib.slashCommands["/eventmonitor"]()
tick(1)
assert(f.visible==1 and body.raw:find(other,1,true) and #sent==n+1)
refresh()
click("close")
assert(NOTICE_ON_MSG==original)
notice(other,true)
EVENTMONITOR_OPEN()
print("PASS failure pause, stale data, retries, manual priority, hidden persistence and reopen")

refresh()
local laterHook=NOTICE_ON_MSG
local later=function(...) return laterHook(...) end
NOTICE_ON_MSG=later
tick(4)
assert(NOTICE_ON_MSG==later and saved().paused.c301)
notice(other,true)
NOTICE_ON_MSG=original
action=function() error("Mock send error") end
refresh()
assert(saved().paused.c301 and NOTICE_ON_MSG==original)
action=function() notice(other,false,fan,true) end
refresh()
assert(not saved().paused.c301 and NOTICE_ON_MSG==original)
action=nil
refresh()
n=#sent
bus.START_LOADING()
tick(15)
assert(NOTICE_ON_MSG==original and #sent==n and f.visible==0)
map="forest"
login()
assert(#sent==n)
tick(282)
assert(#sent==n+1)
notice(other,false)
print("PASS later hook, send failure, synchronous reply and map transfer without duplicate sends")

f:SetPos(151,410)
f.click(f)
click("gear")
click("large")
click("back")
login()
assert(saved().size==3 and f.x==151 and f.y==410)
sw,sh=640,480
tick(1)
assert(f.y+f.h<=sh and f.x+f.width<=sw)
click("gear")
click("reset")
click("small")
click("standard")
click("back")
assert(f.x==24 and saved().size==2 and not saved().y)
UI_CHAT("/event")
notice("[Sampleイベント状況]"..string.rep("{nl}123",60),true)
assert(box.scroll==1 and f.h<=sh and f.close.visible==1)
click("toggle")
assert(box.visible==0)
click("toggle")
assert(box.scroll==1)
UI_CHAT("/event")
notice(key,true)
assert(box.scroll==0 and f.h<sh)
print("PASS drag, reset, size, scroll, resolution change and translated heading")

language="en"
login()
n=#sent
assert(body.text~=example and f.refresh.enabled==0)
tick(500)
assert(#sent==n)
UI_CHAT("/event")
notice(key,true)
assert(body.text==example and saved().records.c301.lang=="en")
language="Japanese"
aid="201"
service="GLOBAL"
login()
assert(f.refresh.enabled==0 and body.text~=example and #sent==n+1)
service="GLOBAL_JP"
lib.slashCommands["/event"]=noop
login()
assert(#sent==n+1)
lib.slashCommands["/event"]=nil
local path="../addons/eventmonitor/1_201.json"
local corrupt=assert(io.open(path,"wb"))
corrupt:write("{bad data}")
corrupt:close()
login()
tick(800)
assert(#sent==n+1)
click("toggle")
corrupt=assert(io.open(path,"rb"))
assert(corrupt:read("*a")=="{bad data}")
corrupt:close()
print("PASS language switch, unverified service, command collision and corrupt settings")

local diagPath = "../addons/eventmonitor/startup.log"
local function diagnosis()
    local file = assert(io.open(diagPath,"rb"))
    local report = file:read("*a")
    file:close()
    assert(#report < 256 and not report:find("EVENT_") and not report:find("sensitive",1,true))
    assert(not report:find("987654321",1,true))
    return report
end
local function absent(name)
    local file=io.open("../addons/eventmonitor/"..name..".json","rb")
    assert(not file,name)
end
local function signal(msg)
    bus[msg](f,msg)
end
local function fps(dt)
    time,app=time+dt,app+dt
    signal("FPS_UPDATE")
end

-- Neither GetFrame nor a hidden timer needs to work during initialization.
frames.eventmonitor=nil
aid,cid,server="987654321","9876543210",1
ACUTIL_sysmenuAddons,lib.slashCommands={},{}
local activations=menuCalls
n=#sent
EVENTMONITOR_ON_INIT(bus,f)
assert(f.hideProcess==1 and menuCalls==activations+1 and lib.slashCommands["/eventmonitor"])
signal("ZONE_ENTER_COMPLETE")
assert(f.visible==1 and box.visible==1 and #sent==n)
signal("GAME_START")
signal("GAME_START_3SEC")
local hook=NOTICE_ON_MSG
signal("GAME_START_3SEC")
signal("ZONE_ENTER_COMPLETE")
assert(menuCalls==activations+1 and #sent==n+1 and hook==NOTICE_ON_MSG and hook~=original)
notice(key,false)
assert(diagnosis():find("display=open",1,true))
click("close")
assert(f.visible==0)
cid=nil
EVENTMONITOR_ON_INIT(bus,f)
signal("GAME_START_3SEC")
assert(f.visible==0 and diagnosis():find("waiting=character",1,true))
lib.slashCommands["/eventmonitor"]()
assert(f.visible==1 and f.startup.visible==1 and box.visible==0)
EVENTMONITOR_CLOSE()
cid="9876543210"
fps(310)
assert(f.visible==0 and #sent==n+1 and saved().view=="closed")
EVENTMONITOR_OPEN()
assert(#sent==n+2 and f.visible==1)
notice(key,false)
print("PASS direct entry with no frame lookup or timer, repeated callbacks and closed profile during delayed login")

-- The Addons dock is allowed to appear later than the slash command.
frames.sysmenu=nil
server=0
aid="9876543211"
ACUTIL_sysmenuAddons,lib.slashCommands={},{}
n=#sent
EVENTMONITOR_ON_INIT(bus,f)
signal("GAME_START_3SEC")
assert(lib.slashCommands["/eventmonitor"] and not ACUTIL_sysmenuAddons.eventmonitor)
assert(diagnosis():find("waiting=server",1,true) and f.visible==0)
lib.slashCommands["/eventmonitor"]()
assert(f.visible==1 and f.startup.visible==1 and box.visible==0)
frames.sysmenu=sysmenu
fps(5)
assert(ACUTIL_sysmenuAddons.eventmonitor and #sent==n)
absent("0_"..aid)
absent("1_"..aid)
server=1
local requested=aid
aid=nil
fps(1)
assert(#sent==n and diagnosis():find("waiting=team",1,true))
aid,cid=requested,nil
fps(1)
assert(f.startup.visible==1 and box.visible==0 and #sent==n)
assert(diagnosis():find("waiting=character",1,true))
cid,map="302",""
fps(1)
assert(diagnosis():find("waiting=map",1,true) and #sent==n)
local country=option.GetCurrentCountry
map,option.GetCurrentCountry="forest",nil
fps(1)
assert(diagnosis():find("waiting=language",1,true) and #sent==n)
absent("1_"..aid)
option.GetCurrentCountry=country
fps(1)
assert(#sent==n+1 and body.text~=example and f.startup.visible==0)
notice(key,false)
assert(saved().records.c302 and not saved().records.c301)
print("PASS late dock, manual open without identity, safe team, character, map and language recovery")

-- The heartbeat works independently of timer initialization and stops on departure.
n=#sent
local start=timer.Start
timer.Start=function() error("sensitive timer failure") end
EVENTMONITOR_ON_INIT(bus,f)
signal("ZONE_ENTER_COMPLETE")
assert(f.visible==1 and diagnosis():find("last_error=timer",1,true))
fps(299)
assert(#sent==n)
fps(1)
assert(#sent==n+1 and diagnosis():find("timer=fallback",1,true))
signal("MOVE_ZONE")
fps(400)
assert(#sent==n+1 and NOTICE_ON_MSG==original and f.visible==0)
signal("ZONE_ENTER_COMPLETE")
fps(4)
assert(#sent==n+2)
signal("BARRACK_GOSELECT")
fps(400)
assert(f.visible==0 and #sent==n+2 and NOTICE_ON_MSG==original)
timer.Start=start
print("PASS timer failure, fallback polling, map departure and barracks")

-- A failed rich text widget must not cause outgoing requests or expose old progress.
aid="9876543212"
n=#sent
local setText=body.SetText
body.SetText=function() error("sensitive details " .. key) end
login()
assert(f.visible==1 and f.startup.visible==1 and f.startup_close.visible==1)
assert(#sent==n and box.visible==0 and diagnosis():find("last_error=display",1,true))
absent("1_"..aid)
body.SetText=setText
tick(5)
assert(f.startup.visible==0 and box.visible==1 and #sent==n+1)
notice(key,false)
assert(diagnosis():find("display=open",1,true))

local openFile=io.open
local writes=0
io.open=function(file,mode)
    if file==diagPath and mode=="wb" then
        writes=writes+1
        error("No diagnostic storage")
    end
    return openFile(file,mode)
end
login()
assert(f.visible==1 and writes>0 and body.text==example)
local count=writes
for _=1,20 do tick(0.5) end
assert(writes==count and #sent==n+1)
io.open=openFile
print("PASS final fallback row, display recovery, bounded diagnostic writes and unavailable log")
