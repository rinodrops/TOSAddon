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
    w.events, w.args = {}, {}
    function w:SetEventScript(event, fn) self.events[event]=assert(_G[fn]) end
    function w:SetEventScriptArgString(event, arg) self.args[event]=arg end
    function w:RunUpdateScript(fn) self.update=assert(_G[fn]) end
    function w:SetColorTone(tone) self.color=tone end
    function w:EnableHitTest(hit) self.hit=hit end
    function w:SetTextMaxWidth(width) self.maxWidth=width end
    function w:EnableHideUpdate(v) self.hideUpdate=v end
    function w:SetUpdateScript(fn) self.tick=assert(_G[fn]) end
    function w:Start(dt) assert(not self.dt) self.dt=dt end
    function w:Stop() self.dt=nil end
    function w:SetText(text)
        self.raw, self.text = text, text
        if text:find(key,1,true) then self.text=example
        elseif text:find(broken,1,true) then self.text="Missing key in clientmessage.xml" end
        if self.maxWidth then
            local plain=self.text:gsub("{nl}","\n"):gsub("{[^}]*}","")
            local lines=0
            for part in (plain.."\n"):gmatch("([^\n]*)\n") do
                lines=lines+math.max(1,math.ceil(#part*7/self.maxWidth))
            end
            self.h=lines*18
        end
    end
    function w:GetText() return self.text end
    for _, method in ipairs({"SetImage","SetEnableStretch","SetScrollPos",
        "SetSkinName","SetTextFixWidth","SetTextTooltip","EnableMove","SetTextAlign","SetScrollBarSkinName",
        "EnableResizeByText","SetDuration","ShowFrame","Invalidate"}) do w[method]=noop end
    return w
end

local f = widget("eventmonitor")
f:CreateOrGetControl(nil,"background")
local box = f:CreateOrGetControl(nil,"viewport")
local body = box:CreateOrGetControl(nil,"message")
local timer = f:CreateOrGetControl(nil,"addontimer")
f:CreateOrGetControl(nil,"startup")
for _, id in ipairs({"startup_gear", "startup_back", "startup_hide"}) do
    f:CreateOrGetControl(nil,id)
end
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
local mx,my,ratio,pressed=0,0,1,0
function GET_MOUSE_POS() return mx*ratio,my*ratio end
mouse={IsLBtnPressed=function() return pressed end}
ui = {
    GetFrame=function(id) return frames[id] end, LBUTTONUP=1, LBUTTONDOWN=2, MOUSEON=3, MOUSEOFF=4,
    GetRatioWidth=function() return ratio end, GetRatioHeight=function() return ratio end,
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
local function click(id,event)
    event=event or ui.LBUTTONUP
    local c=assert(f[id],id)
    assert(c.visible==1 and c.enabled~=0,id)
    c.events[event](f,c,c.args[event])
end
local function hide()
    click("gear")
    assert(f.back.visible==1 and f.gear.visible==0 and f.tab.visible==0)
    click("close")
end
local function drag(id,dx,dy)
    pressed=1
    click(id,ui.LBUTTONDOWN)
    mx,my=mx+dx,my+dy
    assert(f.update()==1)
    pressed=0
    assert(f.update()==0)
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
click("tab")
assert(box.visible==0 and f.background.visible==0 and saved().view=="stored")
login()
assert(menuCalls==1 and box.visible==0)
tick(301)
assert(#sent==1)
click("tab")
assert(#sent==2)
notice(other,true)
notice(key,true,info)
notice(key,false,fan,true)
assert(NOTICE_ON_MSG==original and saved().records.c301.text==key)
_G[ACUTIL_sysmenuAddons.eventmonitor.functionString]()
assert(box.visible==1 and body.text==example and #sent==2)
print("PASS readiness, both callback orders, exact response, unrelated notices, dock and immediate expansion")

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
hide()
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
hide()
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

drag("move",151-f.x,410-f.y)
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
assert(box.scroll==1 and f.h<=sh and f.close.visible==0 and f.grip.visible==1)
click("tab")
assert(box.visible==0)
click("tab")
assert(box.scroll==1)
UI_CHAT("/event")
notice(key,true)
assert(box.scroll==0 and f.h<sh)
print("PASS drag, reset, size, scroll, resolution change and translated heading")

-- A fallback English label must not opt an unrelated language into polling.
language="German"
n=#sent
login()
assert(body.text~=example and f.refresh.enabled==0 and f.refresh.text:find("Refresh",1,true))
tick(500)
assert(#sent==n)
UI_CHAT("/event")
notice(key,true)
assert(body.text==example and saved().records.c301.lang=="German")
language="Japanese"
aid="201"
service="UNKNOWN"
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
click("tab")
corrupt=assert(io.open(path,"rb"))
assert(corrupt:read("*a")=="{bad data}")
corrupt:close()
print("PASS language switch, unverified service, command collision and corrupt settings")

-- Start every language/service pair with a fresh profile and no manual input.
do
    local labels={Japanese="更新",English="Refresh",kr="새로고침"}
    local samples={Japanese="[テスト]{nl}15/50",English="[Test]{nl}15/50",kr="[테스트]{nl}15/50"}
    local oldExample=example
    for i,nation in ipairs({"GLOBAL_JP","GLOBAL","GLOBAL_KOR"}) do
        for j,lang in ipairs({"Japanese","English","kr"}) do
            aid,service,language,example=tostring(600+i*10+j),nation,lang,samples[lang]
            local count=#sent
            login()
            assert(#sent==count+1 and sent[#sent]=="/event",nation.." "..lang)
            assert(f.refresh.enabled==0 and f.refresh.text:find(labels[lang],1,true))
            notice("GUILD_EVENT_SAMPLE_STATUS",true)
            notice(key,false)
            assert(body.text==example and saved().records.c301.lang==lang and f.refresh.enabled==1)
            login()
            tick(296)
            assert(#sent==count+1 and body.text==example)
            tick(1)
            assert(#sent==count+2 and sent[#sent]=="/event")
            notice(key,false)
            refresh()
            notice("EventNotExist",true,info)
            tick(86399)
            assert(#sent==count+3 and saved().idle.lang==lang)
            tick(1)
            assert(#sent==count+4 and sent[#sent]=="/event")
            notice(key,false)
            click("tab")
            tick(500)
            assert(#sent==count+4)
            click("tab")
            assert(#sent==count+5 and sent[#sent]=="/event")
            notice(key,false)
        end
    end
    print("PASS first login, refresh, active and idle intervals, relogin and docking in nine service/language pairs")

    local count=#sent
    lib.slashCommands["/event"]=noop
    tick(301)
    EVENTMONITOR_ACTION(f,nil,"refresh")
    assert(f.refresh.enabled==0 and #sent==count)
    assert(f.status.text:find("다른 애드온이 /event 사용 중",1,true))
    lib.slashCommands["/event"]=nil
    tick(1)
    assert(#sent==count+1 and sent[#sent]=="/event")
    notice("[Unrelated event]",true)
    tick(4)
    assert(saved().paused.c301 and body.text==example and not saved().idle)
    login()
    tick(86401)
    assert(#sent==count+1 and f.refresh.enabled==1)
    for _,msg in ipairs({"/이벤트"," /p   /이벤트  ","/event"}) do
        local before=#sent
        assert(UI_CHAT(msg)==123 and sent[#sent]==msg and #sent==before+1)
        notice(key,true)
        assert(not saved().paused.c301 and saved().records.c301.at==time)
        tick(1)
        assert(#sent==before+1)
    end
    local stamp=saved().records.c301.at
    for _,msg in ipairs({"/이벤트확인","/eventmonitor","/이벤트 extra","hello /이벤트"}) do
        UI_CHAT(msg)
        notice(key,true)
        assert(saved().records.c301.at==stamp and f.refresh.enabled==1)
    end
    refresh()
    UI_CHAT("/이벤트")
    assert(NOTICE_ON_MSG==original and sent[#sent]=="/이벤트")
    notice(key,true)
    assert(saved().records.c301.at==time)
    language="English"
    count=#sent
    tick(1)
    assert(body.text~=example and #sent==count)
    tick(3)
    assert(#sent==count+1 and sent[#sent]=="/event")
    notice(key,false)
    assert(saved().records.c301.lang=="English")
    language="en"
    login()
    assert(#sent==count+2 and sent[#sent]=="/event" and f.refresh.text:find("Refresh",1,true))
    notice(key,false)
    assert(saved().records.c301.lang=="en")
    example,language,service=oldExample,"Japanese","GLOBAL_JP"
    print("PASS late command conflict, failure pause, no alias retry, exact Korean manual input and live language change")
end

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
hide()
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
assert(f.visible==1 and f.startup.visible==1 and f.startup_gear.visible==1)
EVENTMONITOR_SIMPLE_SETTINGS()
assert(f.startup_back.visible==1 and f.startup_hide.visible==1 and f.startup_gear.visible==0)
EVENTMONITOR_SIMPLE_SETTINGS()
assert(f.startup_gear.visible==1 and f.startup_hide.visible==0)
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
print("PASS fallback row, display recovery, bounded diagnostic writes and unavailable log")

-- Start with a v0.1.1 profile at the right edge, with an unexpired record.
local function previous(size,view)
    local file=assert(io.open("../addons/eventmonitor/1_"..aid..".json","wb"))
    local width=({375,431,488})[size]
    file:write(require("json_imc").encode({
        version=1, x=sw-width, y=540, size=size, view=view, paused={},
        records={c302={text=key,lang="Japanese",at=time,key=broken,kind=fan}}
    }))
    file:close()
end
sw,sh,aid=1920,1080,"515"
n=#sent
for i,width in ipairs({375,431,488}) do
    previous(i,i==2 and "folded" or "open")
    login()
    assert(f.x+width==sw and f.y==540 and f.width==width and box.visible==1 and #sent==n)
end
previous(1,"closed")
login()
assert(f.visible==0 and #sent==n)
lib.slashCommands["/eventmonitor"]()
assert(f.x==1545 and f.y==540 and f.width==375 and f.tab.x+f.tab.width==375)
assert(f.grip.x==0 and not f.toggle and f.close.visible==0)
assert(f.tab.text:find("EM") and f.tab.text:find(">"))
local baseTone=f.bar1.color
click("grip",ui.MOUSEON)
assert(f.bar1.color~=baseTone and f.bar2.color==f.bar1.color)
click("grip",ui.MOUSEOFF)
assert(f.bar1.color==baseTone)
ratio=1.5
pressed=1
click("grip",ui.LBUTTONDOWN)
click("grip",ui.MOUSEOFF)
assert(f.bar1.color~=baseTone)
for _=1,3 do
    mx=mx-20
    assert(f.update()==1 and f.x+f.width==sw and f.y==540)
    assert(f.title.text:find(f.width.." px",1,true))
    assert(not saved().width)
end
assert(f.width==435)
pressed=0
click("grip")
assert(saved().width==435 and f.bar1.color==baseTone and f.update()==0)
assert(f.title.text:find("Event Monitor",1,true))
assert(saved().x==1485 and f.x==1485 and saved().side=="right")
click("gear")
assert(f.width==375 and f.x+f.width==sw and f.tab.visible==0 and f.grip.visible==0)
for _,id in ipairs({"small","standard","large","extra_small","tiny"}) do
    click(id)
    assert(f.back.visible==1 and f.close.visible==1 and f.x+f.width==sw)
    assert(f.tiny.x<f.extra_small.x and f.extra_small.x<f.small.x and f.large.x+f.large.width<=f.width)
end
click("back")
assert(f.width==435 and f.x==1485 and f.y==540 and body.raw:find("{s12}",1,true))
drag("grip",500,40)
assert(f.width==215 and f.x==sw-215 and f.y==540 and f.gear.x+f.gear.width<=f.width)
drag("grip",-27,0)
assert(f.width==242 and saved().width==242)
login()
assert(f.width==242 and f.x==sw-242 and saved().size==4 and #sent==n)
local oldHeight=f.h
UI_CHAT("/event")
notice("[Testイベント状況]"..string.rep("Sample ",30),true)
local narrowHeight=f.h
assert(narrowHeight>oldHeight)
drag("grip",-420,0)
assert(f.h<narrowHeight and f.x+f.width==sw and f.y==540 and #sent==n+1)
drag("grip",420,0)
assert(f.h==narrowHeight)
drag("move",-3000,-200)
assert(f.x==0 and f.tab.x==0 and f.grip.x+f.grip.width==242 and f.y==340)
assert(f.tab.text:find("<") and box.x>=f.tab.width)
drag("grip",70,0)
assert(f.width==312 and f.x==0 and saved().side=="left")
click("gear")
click("reset_width")
click("back")
assert(f.width==263 and not saved().width and f.x==0)
drag("move",250,0)
drag("grip",3000,0)
assert(f.x==250 and f.width==sw-250)
drag("grip",300-f.width,0)
assert(f.x==250 and f.width==300 and f.tab.x==0)
drag("move",2000,0)
assert(f.x+f.width==sw and saved().side=="right" and f.y==340)
ratio=1
print("PASS legacy profiles, hover, pointer scaling, one save on release, wrapping, sizes, limits and mirrored edges")

-- The tab is the entire frame while docked. Received manual notices stay central.
UI_CHAT("/event")
notice("EventNotExist",true,info)
n=#sent
local tabY=f.y+f.tab.y
click("tab")
assert(f.x==sw-26 and f.width==26 and f.h==46 and f.tab.y==0 and f.y==tabY)
assert(f.tab.visible==1 and f.tab.text:find("<") and f.tab.width==f.width and f.tab.h==f.h)
for _,child in ipairs(f.list) do
    if child.visible==1 and child.hit==1 then assert(child==f.tab,child.name) end
end
tick(86401)
bus.MOVE_ZONE()
map="lake"
login()
tick(300)
assert(#sent==n and saved().view=="stored" and f.width==26 and f.x==1894)
sw,sh=800,360
tick(1)
assert(f.x==774 and f.y+f.h<=sh and #sent==n)
sw,sh=1920,1080
tick(1)
assert(f.y==tabY and f.x==1894)
UI_CHAT("/event")
notice(key,true)
assert(#sent==n+1 and saved().records.c302.text==key and f.width==26 and not saved().idle)
tick(2)
click("tab")
assert(#sent==n+2 and f.x==sw-300 and f.y+f.tab.y==tabY and f.width==300)
assert(NOTICE_ON_MSG~=original)
click("tab")
assert(NOTICE_ON_MSG==original)
tick(1)
click("tab")
assert(#sent==n+2 and saved().view=="open")
click("tab")
notice(key,true)
tick(1)
assert(f.width==26 and saved().view=="stored" and #sent==n+2)
_G[ACUTIL_sysmenuAddons.eventmonitor.functionString]()
assert(#sent==n+3 and f.width==300)
notice(key,false)
click("tab")
tick(1)
lib.slashCommands["/eventmonitor"]()
assert(#sent==n+4)
tick(4)
assert(saved().paused.c302)
click("tab")
tick(500)
assert(#sent==n+4)
click("tab")
assert(#sent==n+5)
notice(key,false)
assert(not saved().paused.c302)
tick(1)
click("gear")
click("back")
hide()
EVENTMONITOR_OPEN()
assert(#sent==n+5 and f.width==300)
tick(298)
assert(#sent==n+5)
tick(1)
assert(#sent==n+6)
notice(key,false)
print("PASS 24-hour dock, map change, manual capture, late responses, repeated opens, retries and 300-second polling")

n=#sent
pressed=1
click("grip",ui.LBUTTONDOWN)
mx=mx-50
assert(f.update()==1 and f.width==350)
signal("START_LOADING")
pressed=0
assert(f.update()==0 and saved().width==300)
login()
assert(f.width==300 and f.visible==1)
for _,lang in ipairs({"kr","English","Japanese"}) do
    language=lang
    login()
    n=n+1
    assert(#sent==n and sent[n]=="/event" and body.text~=example)
    notice(key,false)
    click("gear")
    local labels={kr="완전히 숨기기",English="Hide completely",Japanese="完全に非表示"}
    assert(f.close.text:find(labels[lang],1,true) and f.close.enabled==1)
    for _,id in ipairs({"tiny","extra_small","small","standard","large"}) do
        click(id)
        click("back")
        assert(f.move.x+f.move.width<=f.refresh.x and f.refresh.x+f.refresh.width<=f.gear.x)
        assert(f.grip.x+f.grip.width<=box.x and box.x+box.width<=f.tab.x)
        assert(f.x+f.width==sw and f.y+f.h<=sh)
        click("gear")
    end
    click("back")
end
assert(#sent==n)
print("PASS drag interruption, three languages, five sizes and hit areas")

-- Only a registered way back should allow a persistent close.
local loadAc=package.preload.acutil
local slash,icon=lib.slashCommand,lib.addSysIcon
package.loaded.acutil=nil
package.preload.acutil=function() error("Missing AC-Util") end
ACUTIL_sysmenuAddons,lib.slashCommands={},{}
login()
click("gear")
assert(f.close.enabled==0 and f.reopen.text:find("AC-Util",1,true))
EVENTMONITOR_ACTION(f,nil,"close")
EVENTMONITOR_CLOSE()
assert(f.visible==1 and saved().view=="open" and f.back.visible==1)
click("back")
click("tab")
tick(301)
assert(saved().view=="stored" and #sent==n)
click("tab")
assert(#sent==n+1 and saved().view=="open")
notice(key,false)
login()
assert(f.visible==1 and saved().view=="open")
click("gear")

-- Loading a module alone does not guarantee either registration succeeded.
package.loaded.acutil=nil
package.preload.acutil=loadAc
lib.slashCommand,lib.addSysIcon=noop,noop
tick(5)
assert(f.close.enabled==0)
lib.slashCommand=slash
tick(5)
assert(f.close.enabled==1 and f.reopen.text:find("/eventmonitor",1,true))
click("close")
assert(f.visible==0 and saved().view=="closed")
lib.slashCommands["/eventmonitor"]()
click("gear")
lib.slashCommands["/eventmonitor"]=noop
EVENTMONITOR_CLOSE()
assert(f.visible==1 and saved().view=="open")
tick(0.5)
assert(f.close.enabled==0)
lib.slashCommand,lib.addSysIcon=nil,icon
tick(5)
assert(f.close.enabled==1 and f.reopen.text:find("Addons",1,true))
click("close")
_G[ACUTIL_sysmenuAddons.eventmonitor.functionString]()
assert(f.visible==1 and saved().view=="open" and #sent==n+1)

-- The XML fallback calls the close handler directly during delayed login.
frames.sysmenu=nil
local knownCid=cid
cid=nil
login()
EVENTMONITOR_SIMPLE_SETTINGS()
assert(f.startup_hide.visible==1 and f.startup_hide.enabled==0 and f.startup_back.visible==1)
EVENTMONITOR_CLOSE()
assert(f.visible==1 and saved().view=="open")
lib.slashCommand=slash
tick(5)
assert(f.startup_hide.enabled==1)
EVENTMONITOR_CLOSE()
assert(f.visible==0 and saved().view=="closed")
frames.sysmenu,cid=sysmenu,knownCid
lib.slashCommands["/eventmonitor"]()
assert(f.visible==1 and saved().view=="open" and #sent==n+1)
print("PASS final missing or delayed AC-Util, command only, menu only, stale handler and fallback row")
