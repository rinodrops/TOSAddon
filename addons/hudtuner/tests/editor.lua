local function noop() end
local control = {}
control.__index = control
function control:GetChild(name) return self.children[name] end
function control:GetChildByIndex(i) return self.order[i+1] end
function control:GetChildCount() return #self.order end
function control:GetTopParentFrame() return self.parent and self.parent:GetTopParentFrame() or self end
function control:GetName() return self.name end
function control:GetX() return self.x end
function control:GetY() return self.y end
function control:GetWidth() return self.w end
function control:GetHeight() return self.h end
function control:GetHorzGravity() return self.gravity end
function control:GetVertGravity() return 0 end
function control:Resize(w,h) self.w,self.h=w,h end
function control:SetOffset(x,y) if not self.clamped then self.x,self.y=x,y end end
function control:SetScale(x,y) assert(x==y); self.scale=x end
function control:GetLayerLevel() return self.layer end
function control:SetLayerLevel(n) self.layer=n end
function control:IsVisible() return self.visible end
function control:ShowWindow(v) self.visible=v end
function control:GetOriginalMargin() return self.margin end
function control:SetMargin(x,y) self.x,self.y=x,y end
function control:SetEventScript(event,fn) self.fn[event]=fn end
function control:SetEventScriptArgString(event,arg) self.arg[event]=arg end
function control:EnableHitTest(n) self.hit=n end
function control:SetText(s) self.text=s end
function control:SetUpdateScript(fn) self.tick=fn end
function control:Start(t) self.delay=t end
for id in ("SetTextAlign SetSkinName EnableScrollBar EnableHittestGroupBox EnableMove EnableDrawFrame "..
    "SetImage SetColorTone SetEnableStretch SetTextMaxWidth SetTextFixWidth SetTextTooltip "..
    "EnableResizeByText EnableHideProcess EnableHideUpdate"):gmatch("%S+") do control[id]=noop end
local function object(name,x,y,w,h)
    return setmetatable({name=name,x=x or 0,y=y or 0,w=w or 100,h=h or 30,layer=60,visible=1,
        children={},order={},fn={},arg={},scale=1},control)
end
function control:CreateOrGetControl(kind,id,x,y,w,h)
    if self.children[id] then assert(self.children[id].kind==kind,id); return self.children[id] end
    local c=object(id,x,y,w,h)
    c.kind,c.parent=kind,self
    self.order[#self.order+1],self.children[id]=c,c
    return c
end
local function click(c,event)
    assert(c and c.visible==1 and c.hit~=0, c and c.name or "Missing control")
    event=event or ui.LBUTTONUP
    _G[assert(c.fn[event])](c.parent,c,c.arg[event],0)
end

return function(source,client,jp)
    local time,x,y,pressed,focus,width=1,0,0,false,nil,1920
    local frames,events,errors={},{},{}
    local owner=object("hudtuner")
    local timer=owner:CreateOrGetControl("timer","watch",0,0,1,1)
    frames.hudtuner=owner
    local addon={RegisterMsg=function(_,msg,fn) events[msg]=fn end}
    local count=0
    ui={LBUTTONDOWN=1,LBUTTONUP=2,RIGHT=3,CENTER_HORZ=4,CENTER_VERT=5,BOTTOM=6,
        IsFrameVisible=function(id) return frames[id] and frames[id].visible or 0 end,
        GetFrame=function(id) return frames[id] end,GetSceneWidth=function() return width end,
        GetSceneHeight=function() return 1080 end,GetFocusObject=function() return focus end,
        GetClientInitialWidth=function() return 1920 end,GetClientInitialHeight=function() return 1080 end,
        SysMsg=function(s) if s:find("Paused:") then errors[#errors+1]=s end end}
    if not jp then
        ui.GetFrameCount=function() return 1 end
        ui.GetFrameByIndex=function(n) assert(n==0);return frames.future_ui end
    end
    option={GetCurrentCountry=function() return jp and "Japanese" or "English" end}
    mouse={IsLBtnPressed=function() return pressed and 1 or 0 end}
    GET_MOUSE_POS=function() return x,y end
    imcTime={GetAppTime=function() return time end}
    GET_CHILD_RECURSIVELY=control.GetChild
    AUTO_CAST=noop
    acutil={slashCommands={}}
    ACUTIL_sysmenuAddons={}
    package.loaded.acutil=acutil
    SYSMENU_CHECK_HIDE_VAR_ICONS_HOOKED=function()
        count=count+1
        frames.sysmenu.children.hudMenuDock.children.acutiladdon=object("acutiladdon")
    end
    if client then assert(loadstring(client))()
    else
        function acutil.slashCommand(cmd,fn) acutil.slashCommands[cmd]=fn end
        function acutil.addSysIcon(id,icon,tooltip,fn)
            ACUTIL_sysmenuAddons[id]={functionString=fn}
            SYSMENU_CHECK_HIDE_VAR_ICONS_HOOKED()
        end
    end
    local get,rows=assert(loadstring(source.."\nreturn function() return g end,rows"))()
    local function tick(dt)
        time=time+(dt or .1)
        _G[timer.tick]()
        assert(not errors[1],errors[1])
    end
    local function msg(event) _G[events[event]]() end
    local function press(key)
        click(owner.children.panel.children[key])
        assert(not errors[1],errors[1])
    end
    HUDTUNER_ON_INIT(addon,owner)
    local g=get()
    local cmd=assert(acutil.slashCommands["/hudtune"])
    msg("GAME_START")
    frames.sysmenu=object("sysmenu")
    local dock=object("dock")
    frames.sysmenu.children.hudMenuDock=dock
    local icon,badge=object("button",70,1),object("badge",53,3)
    icon.margin,badge.margin={left=20,top=1},{left=53,top=3}
    dock.children.hudGroup_character,dock.children.hudNotice_character=icon,badge
    msg("GAME_START_3SEC");msg("GAME_START_3SEC")
    assert(count==1 and badge.x==103 and ACUTIL_sysmenuAddons.hudtuner.functionString=="HUDTUNER_OPEN")
    assert(timer.delay==.04 and owner.visible==0 and g.count==0)
    local cast=object("castingbar",140,300,400,65)
    frames.castingbar=cast
    frames.MSGBOX_test=object("MSGBOX_test")
    focus=frames.MSGBOX_test
    msg("CAST_BEGIN")
    tick()
    assert(g.count==1 and #rows(time)==0)
    local last=time
    cast.visible=0
    msg("CAST_END")
    tick()
    assert(#rows(last+300)==1 and #rows(last+300.001)==0)
    cmd({})
    assert(g.mode=="list" and owner.layer==92 and #rows(time)==1)
    press("row1")
    assert(g.mode=="edit" and owner.layer==110)
    press("larger"); press("right")
    assert(cast.visible==0 and cast.scale==1 and cast.x==140)
    press("cancel")
    assert(#rows(time)==1 and not g.ever.castingbar)
    press("row1"); press("right"); press("larger"); press("save")
    assert(g.ever.castingbar and #rows(time+1000)==1)
    cast.visible=1; tick()
    assert(cast.x==141 and cast.scale==1.05)
    tick();assert(cast.scale==1.05)
    press("row1");press("home");press("unit")
    assert(cast.x==140 and cast.scale==1)
    press("cancel");assert(cast.x==141 and cast.scale==1.05)
    press("row1");press("hide");press("save")
    assert(cast.x>1920 and not g.rows.castingbar.visible and cast.visible==1)
    cast.visible=0;tick()
    assert(cast.x==140 and cast.scale==1 and cast.visible==0)
    press("undo1")
    assert(not g.rows.castingbar.edit and cast.visible==0)
    press("recent");assert(#rows(time)==0)
    press("history_4");assert(#rows(time)==1)
    press("history_1");press("vis_1");press("time_4")
    assert(#rows(time+999)==1)
    print("PASS session history, 300-second boundary, pending preview, per-property and per-frame reset")

    local newer=object("future_ui",160,300,200,60)
    newer.layer=70
    newer.GetScale=function(self) return self.scale end
    newer.scale=.8
    frames.future_ui=newer
    if jp then focus=newer:CreateOrGetControl("picture","child",0,0,25,25) end
    cast.visible=1;tick()
    assert(g.rows.future_ui and g.count==2)
    press("pick")
    local shield=owner.children.shield
    assert(shield.hit==1 and shield.visible==1 and owner.order[2]==shield)
    x,y=187,320;tick()
    assert(g.hover.id=="future_ui")
    click(shield,1);click(shield)
    assert(g.selected.id=="future_ui" and #g.overlap==2)
    press("cycle");assert(g.selected.id=="castingbar")
    press("cycle");press("larger")
    assert(math.abs(newer.scale-.84)<.00001)
    pressed=true;click(shield,1)
    x,y=x+33,y+25; tick()
    pressed=false;click(shield)
    assert(newer.x==193 and newer.y==325)
    msg("ESCAPE_PRESSED")
    assert(newer.x==160 and newer.scale==.8 and not g.mode and owner.visible==0)
    cmd({});press("pick");click(shield,1);click(shield);press("down");press("save")
    assert(newer.y==301)
    cmd({"off"});assert(newer.y==300)
    cmd({"on"});assert(newer.y==301)
    frames.hud_editor=object("hud_editor")
    tick();assert(not g.mode and newer.y==300 and owner.visible==0)
    frames.hud_editor.visible=0;tick();assert(newer.y==301)
    msg("GAME_START");tick()
    assert(newer.y==301 and count==1)
    newer.y=399;tick();tick()
    assert(newer.y==399 and g.rows.future_ui.conflict)
    cmd({});press("changed");press("undo1")
    assert(newer.y==399 and not g.rows.future_ui.conflict)
    print("PASS capture, overlap, drag, escape, pause, game HUD ownership, map change and conflict")

    newer.visible=0
    cast.visible=0
    frames.fps=object("fps",1680,30,150,30)
    frames.fps.gravity=ui.RIGHT
    tick();press("pick")
    x,y=1700,45; click(shield,1);click(shield)
    press("right");press("save")
    assert(frames.fps.x==1681)
    width=2300;tick()
    assert(frames.fps.x==1681)
    cmd({});press("changed");press("row1");press("hide");press("save")
    assert(frames.fps.x+380>2300)
    press("undo1");assert(frames.fps.x==1680)
    frames.minimap=object("minimap",630,30,240,240)
    frames.minimap.layer=91
    focus=frames.minimap
    for _=1,27 do tick() end
    press("pick");x,y=680,60;click(shield,1);click(shield)
    assert(g.selected.id=="minimap" and g.panel.children.save.visible==0)
    press("cancel")
    frames.notice=object("notice",440,123,800,150)
    frames.notice.layer=300
    frames.unknown_popup=object("unknown_popup",440,123)
    frames.unknown_popup.layer=130
    focus=frames.unknown_popup
    tick()
    assert(g.rows.notice.visible and not g.rows.unknown_popup)
    frames.notice.visible=0;tick();press("recent")
    assert(#rows(time)==1 and rows(time)[1].id=="notice")
    press("row1");press("left");press("save")
    assert(frames.notice.x==440 and frames.notice.visible==0)
    frames.notice.visible=1; tick()
    assert(frames.notice.x==439)
    frames.notice=object("notice",440,123,800,150)
    frames.notice.layer=300;tick()
    assert(frames.notice.x==439)
    cmd({"off"});assert(frames.notice.x==440)
    cmd({"on"});assert(frames.notice.x==439)
    msg("BARRACK_GOSELECT")
    assert(frames.notice.x==440)
    assert(g.count==0 and not next(g.rows) and not next(g.ever))
    print("PASS mouse-transparent layer 300, protected popups, respawn and barracks")
    assert(not g.mode and owner.visible==0 and g.errors==0 and #errors==0)
    print("PASS editor session",jp and "Japanese" or "English",client and "AC-Util" or "standalone")
end
