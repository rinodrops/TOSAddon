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
function control:Stop() self.running=false end
function control:Start(t)
    assert(not self.running,"Duplicate timer start")
    self.delay,self.running=t,true
end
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
function control:GetOriginalWidth() return self.name=="minimap" and 240 or self.w end
function control:GetText() return self.name end
function control:SetTextByKey(key,v) self[key]=tostring(v) end
function control:GetTextByKey(key) return self[key] end
function control:SetSkinName(s) self.skin=s end
function control:GetSkinName() return self.skin end
function control:SetCheck(n) self.checked=n end
function control:IsChecked() return self.checked end
function control:SelectItem(n) self.item=n end
function control:GetSelItemIndex() return self.item end
for id in ("SetEnable SetAlpha SetGravity ClearItems AddItem SetFontName SetLevel"):gmatch("%S+") do control[id]=noop end

local function click(c,event)
    assert(c and c.visible==1 and c.hit~=0, c and c.name or "Missing control")
    event=event or ui.LBUTTONUP
    _G[assert(c.fn[event])](c.parent,c,c.arg[event],0)
end

return function(source,client,jp)
    local time,x,y,pressed,focus,width=1,0,0,false,nil,1920
    local frames,events,errors,messages={},{},{},{}
    MakeDirectory=function(path)
        assert(path=="../addons" or path=="../addons/tweakui")
        if not vim.uv.fs_stat(path) then assert(vim.uv.fs_mkdir(path,448)) end
        return true
    end
    session={GetMySession=function() return {GetCID=function() return "123" end} end}
    local owner=object("tweakui")
    local timer=owner:CreateOrGetControl("timer","watch",0,0,1,1)
    frames.tweakui=owner
    local addon={RegisterMsg=function(_,msg,fn) events[msg]=fn end}
    local count=0
    ui={LBUTTONDOWN=1,LBUTTONUP=2,RIGHT=3,CENTER_HORZ=4,CENTER_VERT=5,BOTTOM=6,
        IsFrameVisible=function(id) return frames[id] and frames[id].visible or 0 end,
        GetFrame=function(id) return frames[id] end,GetSceneWidth=function() return width end,
        GetSceneHeight=function() return 1080 end,GetFocusObject=function() return focus end,
        GetClientInitialWidth=function() return 1920 end,GetClientInitialHeight=function() return 1080 end,
        SysMsg=function(s)
            messages[#messages+1]=s
            if s:find("Paused:") then errors[#errors+1]=s end
        end}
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
    TWEAKUI_ON_INIT(addon,owner)
    local g=get()
    local cmd=assert(acutil.slashCommands["/tweakui"])
    assert(cmd==acutil.slashCommands["/hudtune"])
    local function moveHandle(c,dx,dy)
        local ox,oy=c.x,c.y
        local bx,by=x,y
        x,y,pressed=ox+24,oy+13,true
        click(g.panel.children.grip,1)
        x,y=x+dx,y+dy
        tick(1.1)
        assert(c.x==math.min(width-c.w,math.max(0,ox+dx)) and c.y==math.min(1080-c.h,math.max(0,oy+dy)))
        pressed=false
        click(g.panel.children.grip)
        x,y=bx,by
        assert(not g.grip and not g.drag)
    end
    msg("GAME_START")
    frames.sysmenu=object("sysmenu")
    local dock=object("dock")
    frames.sysmenu.children.hudMenuDock=dock
    local icon,badge=object("button",70,1),object("badge",53,3)
    icon.margin,badge.margin={left=20,top=1},{left=53,top=3}
    dock.children.hudGroup_character,dock.children.hudNotice_character=icon,badge
    msg("GAME_START_3SEC");msg("GAME_START_3SEC")
    assert(count==1 and badge.x==103 and ACUTIL_sysmenuAddons.tweakui.functionString=="TWEAKUI_OPEN")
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
    assert(not g.panel.children.list and g.panel.children.heading.text:find("Tweak UI"))
    local function checkBody(top)
        local p=g.panel
        local bg=p.children.body_bg
        assert(p.skin=="None" and p.order[1]==bg and p.hit==1)
        assert(bg.skin=="blackbox_op_80" and bg.hit==0 and bg.visible==1)
        assert(bg.x==0 and bg.y==top and bg.w==p.w and bg.y+bg.h==p.h)
        assert(p.children.grip.hit==1 and p.children.grip.visible==1)
    end
    checkBody(43)
    moveHandle(owner,-3000,3000)
    moveHandle(owner,68,-95)
    local listX,listY=owner.x,owner.y
    press("row1")
    assert(g.mode=="edit" and owner.layer==110)
    checkBody(58)
    moveHandle(g.panel,-92,-36)
    assert(owner.x==0 and owner.y==0 and cast.x==140 and not next(g.draft))
    press("larger"); press("right")
    assert(cast.visible==0 and cast.scale==1 and cast.x==140)
    press("cancel")
    assert(#rows(time)==1 and not g.ever.castingbar and owner.x==listX and owner.y==listY)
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
    checkBody(0)
    moveHandle(g.panel,-88,40)
    local pickerX,pickerY=g.panel.x,g.panel.y
    press("list")
    assert(owner.x==listX and owner.y==listY)
    press("pick")
    assert(g.panel.x==pickerX and g.panel.y==pickerY and owner.x==0 and owner.y==0)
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

    do
        local function scaleEdit()
            newer.x,newer.y,newer.scale=160,300,.8
            tick()
            if not g.mode then cmd({}) end
            TWEAKUI_ACTION(nil,nil,"select:future_ui")
            press("right");press("larger");press("save")
            assert(newer.x==161 and math.abs(newer.scale-.84)<.00001)
        end
        for _,case in ipairs({"pause","map","native","reset","both","readback","round"}) do
            scaleEdit()
            newer.scale=.9
            if case=="pause" then
                cmd({"off"});cmd({"on"})
            elseif case=="map" then
                msg("GAME_START");tick();cmd({})
            elseif case=="native" then
                frames.hud_editor.visible=1;tick();frames.hud_editor.visible=0;tick();cmd({})
            elseif case=="reset" then
                press("undo1")
            elseif case=="both" then
                newer.x=376;tick()
            elseif case=="readback" then
                newer.GetScale=function() return nil end
                tick()
                newer.GetScale=function(self) return self.scale end
            elseif case=="round" then
                newer.scale=.840001;tick()
                assert(not g.rows.future_ui.conflict)
                press("undo1")
            end
            assert(newer.scale==(case=="round" and .8 or .9),case)
            assert(newer.x==(case=="both" and 376 or 160),case)
            if case~="reset" and case~="round" then
                assert(g.rows.future_ui.conflict=="scale",case)
                press("changed");press("undo1")
                assert(newer.scale==.9 and not g.rows.future_ui.conflict)
            end
        end
        TWEAKUI_ACTION(nil,nil,"select:future_ui")
        press("right");newer.scale=.95;press("cancel")
        assert(newer.x==160 and newer.scale==.95 and not g.rows.future_ui.conflict)
        TWEAKUI_ACTION(nil,nil,"select:future_ui")
        press("larger");newer.scale=.99;press("save")
        assert(g.selected.conflict=="scale" and newer.scale==.99)
        press("reset")
        assert(not g.rows.future_ui.edit)
        newer.GetScaleX=function() return .85 end
        newer.GetScaleY=function() return .8 end
        tick()
        TWEAKUI_ACTION(nil,nil,"select:future_ui")
        assert(not g.selected.base)
        press("cancel")
        newer.GetScaleX,newer.GetScaleY=nil,nil
        assert(not g.rows.fps)
        print("PASS independent scale and position ownership, early reset, pause, map, native edit and lost readback")
    end
    newer.visible=0
    cast.visible=0
    frames.fps=object("fps",1680,30,150,30)
    frames.fps.gravity=ui.RIGHT
    tick();press("pick")
    x,y=1700,45; click(shield,1);click(shield)
    press("right");press("save")
    assert(frames.fps.x==1681)
    width=2300;tick()
    assert(frames.fps.x==1681 and not g.rows.fps.base)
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
    if nativeFixture then
        local native=assert(loadstring(nativeFixture))()
        local editor=frames.hud_editor
        editor:Resize(width,1080)
        for i,m in ipairs(native.modules) do
            local box=editor:CreateOrGetControl("groupbox","module_"..i,0,0,1,1)
            local caption=box:CreateOrGetControl("richtext","text_"..m.id,0,0,1,1)
            caption:SetTextByKey("value",m.id)
            editor.children[caption.name]=caption
        end
        for name in ([[
            picker panel coordX coordY positionTitle nudge1 nudge2 nudge3 nudge4 visibility required policyTitle
            selection showLootInTown avoidPartyBuffOverlap chatSize hudScale scale sizeTitle smaller larger undo redo
            hunt boss town peace combat guide error combatText text_always text_combat text_peace text_hidden
        ]]):gmatch("%S+") do editor:CreateOrGetControl("button",name,0,0,20,20) end
        ui.CloseFrame=function(id) if id=="hud_editor" then editor:ShowWindow(0) end end
        session={GetMySession=function() return {GetCID=function() return 123 end} end}
        GetMyPCObject=function() return {} end
        local combat=false
        IsBattleState=function() return combat and 1 or 0 end
        SETTINGS_FILE_ACCOUNT_DIR=function(dir)
            assert(dir=="..\\release\\addon_setting\\hud_editor")
            return "mock"
        end
        local reads=0
        SETTINGS_FILE_TRY_LOAD_JSON=function(path,limit)
            assert(path=="mock\\layout_123.json" and limit==65536)
            reads=reads+1
            if not native.persisted then return nil,"NOT_FOUND" end
            return native.persisted
        end
        local function selectFrame(id)
            assert(g.mode=="list")
            focus=frames[id]
            tick()
            TWEAKUI_ACTION(nil,nil,"select:"..id)
            assert(g.selected and g.selected.id==id,id)
            assert(g.panel.children.native.visible==1 and g.panel.children.save.visible==0,id)
        end
        local function start(id,i)
            selectFrame(id)
            press("native")
            assert(g.mode=="native" and native.selected==i and g.native,id)
            assert(owner.w==396 and owner.layer==106 and shield.visible==0)
            checkBody(40)
            assert(g.panel.children.old_position.visible==1 and g.panel.children.native.visible==0)
            assert(not g.rows[id].edit and not g.ever[id])
        end
        local function finish()
            tick()
            assert(g.mode=="result" and not g.native and shield.visible==0 and owner.layer==92)
            checkBody(40)
            assert(g.panel.children.new_position.visible==1)
            press("list")
            assert(owner.x==listX and owner.y==listY and g.filter.history=="changed")
        end
        frames.minimap.y=60
        frames.channel=object("channel",645,65,120,36)
        combat=true
        selectFrame("minimap");press("native")
        assert(not g.native and g.mode=="list" and not native.draft)
        combat=false
        local box=editor.children.module_4
        local caption=box.children.text_map
        box.children.text_map=nil
        selectFrame("minimap");press("native")
        assert(not native.draft and not g.native and g.mode=="edit")
        box.children.text_map=caption
        press("cancel")
        start("channel",4)
        assert(g.compare.module.frame=="minimap" and g.compare.before.x==630)
        assert(g.compare.before.policy==1 and g.compare.before.scale==100 and g.compare.before.preset=="hunt")
        moveHandle(owner,36,24)
        local compareX,compareY=owner.x,owner.y
        HUD_EDITOR_NUDGE(nil,nil,nil,2)
        HUD_EDITOR_SIZE(nil,nil,nil,1)
        editor.children.visibility:SelectItem(2)
        HUD_EDITOR_VISIBILITY(nil,editor.children.visibility)
        tick()
        assert(g.compare.before.x==630 and g.compare.before.scale==100 and g.compare.before.policy==1)
        HUD_EDITOR_PICK(nil,nil,nil,1)
        native.fail=true
        HUD_EDITOR_SAVE();tick()
        assert(g.mode=="native" and not g.compare.after and not native.persisted and reads==1)
        native.fail=false
        HUD_EDITOR_SAVE();tick()
        assert(reads==2 and g.compare.after.x==631 and g.compare.after.policy==3 and g.compare.after.scale==110)
        assert(native.saved.profiles.boss.map.scale==nil and native.saved.profiles.town.map.visibility==1)
        assert(g.panel.children.new_scale.text:find("110%%") and owner.x==compareX and owner.y==compareY)
        finish()
        start("minimap",4)
        HUD_EDITOR_NUDGE(nil,nil,nil,1)
        HUD_EDITOR_SIZE(nil,nil,nil,1)
        msg("ESCAPE_PRESSED")
        assert(g.mode=="native")
        HUD_EDITOR_CANCEL();tick()
        assert(g.compare.after.x==631 and g.compare.after.scale==110 and g.compare.after.policy==3)
        finish()
        start("minimap",4)
        HUD_EDITOR_NUDGE(nil,nil,nil,2)
        native.synced,native.cid,native.screenWidth,native.screenHeight=true,"123",width,1080
        quickslot={GetActiveSlotCnt=function() return native.slotCount end}
        combat=true
        HUD_EDITOR_POLL();tick()
        assert(not native.draft and g.compare.after.x==631 and not g.rows.minimap.edit)
        combat=false
        finish()
        start("minimap",4)
        HUD_EDITOR_PRESET(nil,nil,nil,2)
        HUD_EDITOR_SAVE();tick()
        assert(g.compare.before.preset=="hunt" and g.compare.after.preset=="boss" and g.compare.after.scale==100)
        finish()
        frames.chatframe=object("chatframe",2,837,500,230)
        start("chatframe",6)
        HUD_EDITOR_SIZE(nil,nil,nil,1)
        HUD_EDITOR_SAVE();tick()
        assert(g.compare.before.w==500 and g.compare.after.w==530 and g.compare.after.h==250)
        finish()
        for i,m in ipairs(native.modules) do
            if not frames[m.frame] then frames[m.frame]=object(m.frame,210,240,100,80) end
            start(m.frame,i)
            assert(g.compare.module.key==m.id and not not g.compare.module.fixed==not not m.required)
            assert(not not g.compare.module.scalable==not not m.scalable)
            HUD_EDITOR_CANCEL()
            finish()
        end
        start("minimap",4)
        local read=SETTINGS_FILE_TRY_LOAD_JSON
        SETTINGS_FILE_TRY_LOAD_JSON=function() return nil,"INVALID_JSON" end
        HUD_EDITOR_CANCEL();tick()
        assert(not g.compare.after.policy and g.compare.after.x)
        SETTINGS_FILE_TRY_LOAD_JSON=read
        finish()
        selectFrame("minimap")
        HUD_EDITOR_OPEN();HUD_EDITOR_PICK(nil,nil,nil,3)
        press("native");tick()
        assert(not g.mode and native.selected==3 and native.draft)
        HUD_EDITOR_CANCEL();tick()
        cmd({})
        start("minimap",4)
        HUD_EDITOR_CANCEL()
        msg("GAME_START");tick()
        assert(not g.compare and not g.mode)
        cmd({})
        HUD_EDITOR_OPEN,HUD_EDITOR_PICK=nil,nil
        print("PASS native picker, grouped selection, combat refusal and interruption, snapshots, failed save, save, cancel, presets and map change")
    end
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
    msg("GAME_START");tick()
    assert(frames.notice.x==439 and g.rows.notice.edit)
    cmd({});press("changed");press("undo1")
    msg("BARRACK_GOSELECT")
    assert(frames.notice.x==440)
    print("PASS mouse-transparent layer 300, protected popups, respawn and barracks")
    assert(not g.mode and owner.visible==0 and g.errors==0 and #errors==0)
    -- Reinitialization and GAME_START need not arrive together or in a fixed order.
    local cid="123"
    session={GetMySession=function()
        if cid then return {GetCID=function() return cid end} end
    end}
    local staleCalls=0
    local function replaceOwner()
        local function invalid()
            staleCalls=staleCalls+1
            error("Attempted to use a retired frame")
        end
        owner.ShowWindow,owner.IsVisible,owner.SetOffset,owner.GetChild=invalid,invalid,invalid,invalid
        timer.Stop,timer.Start=invalid,invalid
        owner=object("tweakui")
        owner.visible=0
        timer=owner:CreateOrGetControl("timer","watch",0,0,1,1)
        frames.tweakui=owner
    end
    local function assertList()
        assert(g.mode=="list" and frames.tweakui.visible==1,"List not visible in current frame")
        assert(g.panel==owner.children.panel and g.panel.visible==1 and owner.children.shield.visible==0)
        assert(owner.layer==92 and owner.w==526 and timer.running and staleCalls==0)
    end
    local function menu()
        _G[ACUTIL_sysmenuAddons.tweakui.functionString]()
        assertList()
    end
    focus=nil
    cast=object("castingbar",100,200,240,30)
    frames.castingbar=cast
    msg("GAME_START");tick();cmd({})
    TWEAKUI_ACTION(nil,nil,"select:castingbar")
    press("right");press("larger");press("save")
    moveHandle(owner,-26,31)
    local savedX,savedY=owner.x,owner.y
    assert(cast.x==101 and cast.scale==1.05)
    press("row1");press("right")
    assert(cast.x==102)
    replaceOwner()
    msg("GAME_START");msg("GAME_START_3SEC")
    menu()
    assert(owner.x==savedX and owner.y==savedY and g.filter.history=="changed")
    assert(not g.selected and not g.draft and cast.x==101 and cast.scale==1.05)
    press("pick")
    owner.visible=0
    acutil.slashCommands["/hudtune"]({})
    assertList()
    press("pick")
    replaceOwner()
    cmd({});assertList()
    assert(not g.armed and not g.grip and not g.drag)
    msg("GAME_START");msg("GAME_START_3SEC")
    assert(owner.visible==0)
    menu()
    assert(cast.x==101 and cast.scale==1.05)
    print("PASS current frame, invisible capture, repeated moves, list position and draft cleanup")

    replaceOwner()
    cast=object("castingbar",100,200,240,30)
    cast.visible=0
    frames.castingbar=cast
    TWEAKUI_ON_INIT(addon,owner);g=get()
    msg("GAME_START_3SEC");tick()
    assert(g.started and g.ever.castingbar and g.rows.castingbar.edit)
    assert(cast.visible==0 and cast.x==100 and cast.scale==1)
    menu()
    cast.visible=1;msg("CAST_BEGIN");tick()
    assert(cast.x==101 and cast.scale==1.05)
    press("close")
    frames.hud_editor.visible=1
    replaceOwner();msg("GAME_START");tick();cmd({})
    assert(frames.hud_editor.visible==1 and owner.visible==0 and cast.x==100)
    frames.hud_editor.visible=0;tick()
    assert(cast.x==101 and cast.scale==1.05)
    print("PASS same-character reinitialization, delayed reappearance and native HUD isolation")

    local sys=frames.sysmenu
    local other={functionString="OTHER_OPEN"}
    ACUTIL_sysmenuAddons={other=other}
    acutil.slashCommands={}
    frames.sysmenu=nil
    frames.tweakui=nil
    width=0
    msg("GAME_START");msg("GAME_START_3SEC")
    cmd({})
    assert(g.openUntil and not g.mode)
    replaceOwner()
    width=1920
    time=time+1;msg("FPS_UPDATE")
    assertList()
    press("close")
    frames.sysmenu=sys
    dock.children.acutiladdon=nil
    local previous=count
    for _=1,12 do tick(.5) end
    assert(count==previous+1 and ACUTIL_sysmenuAddons.other==other and badge.x==103)
    assert(acutil.slashCommands["/hudtune"]==cmd and acutil.slashCommands["/tweakui"]==cmd)
    menu()
    press("close")
    acutil.slashCommands["/tweakui"]({});assertList()
    cmd({"status"})
    local status=table.concat(messages,"\n")
    assert(status:find("frame current") and status:find("Addons OK") and status:find("ticks %d+"))
    press("close")
    msg("GAME_START_3SEC")
    ACUTIL_sysmenuAddons={other=other}
    tick(1.5)
    menu()
    press("close")
    width=0
    cmd({});msg("ESCAPE_PRESSED");width=1920;tick()
    assert(not g.mode and owner.visible==0)
    frames.sysmenu=nil
    msg("GAME_START")
    for _=1,15 do tick(.6) end
    assert(g.tries==0)
    frames.sysmenu=sys
    cmd({});assertList()
    press("close")
    print("PASS delayed frame, viewport, dock, commands, diagnostics and menu registration")

    cid=nil
    cast=object("castingbar",100,200,240,30)
    frames.castingbar=cast
    msg("GAME_START");tick();assert(cast.x==100)
    cid="123";tick(.6)
    assert(cast.x==101 and cast.scale==1.05)
    cid="456";msg("GAME_START");tick()
    assert(cast.x==100 and cast.scale==1 and not g.ever.castingbar and not g.rows.castingbar.edit)
    assert(not next(g.positions))
    menu()
    press("pick")
    msg("BARRACK_GOSELECT");msg("GAME_START_3SEC");tick()
    assert(owner.visible==0 and not g.started and not next(g.rows) and not g.mode)
    assert(g.errors==0 and staleCalls==0)
    print("PASS pending identity, character boundary and late events after logout")
    -- Use the same relative paths as the installed IPF inside the test runner's temporary tree.
    local function restart(id)
        if g.started then msg("BARRACK_GOSELECT") end
        cid=id
        replaceOwner()
        get,rows=assert(loadstring(source.."\nreturn function() return g end,rows"))()
        TWEAKUI_ON_INIT(addon,owner)
        g=get()
        cmd=assert(acutil.slashCommands["/tweakui"])
        msg("GAME_START")
        tick()
    end
    local function read(path)
        local file=assert(io.open(path,"rb"))
        local text=file:read("*a")
        assert(file:close())
        return text
    end
    local function write(path,text)
        local file=assert(io.open(path,"wb"))
        assert(file:write(text))
        assert(file:close())
    end
    local function selectRow(id)
        if not g.mode then cmd({}) end
        TWEAKUI_ACTION(nil,nil,"select:"..id)
        assert(g.selected and g.selected.id==id,id)
    end
    local path="../addons/tweakui/layout_123.txt"
    assert(read(path)=="TUI1 123 0\ncastingbar 0 105 0 101 0 200\nEND\n")
    restart("123")
    assert(cast.x==101 and cast.scale==1.05 and g.rows.castingbar.edit)
    selectRow("castingbar")
    press("right");press("hide")
    assert(cast.x>1920)
    local before=read(path)
    restart("123")
    assert(cast.x==101 and cast.scale==1.05 and read(path)==before)
    selectRow("castingbar");press("hide");press("save")
    assert(read(path..".bak")==before)
    restart("456")
    assert(cast.x==100 and cast.scale==1 and not g.rows.castingbar.edit)
    selectRow("castingbar");press("down");press("save")
    assert(cast.y==201)
    restart("123")
    assert(cast.x>1920 and cast.scale==1.05)
    cmd({"off"})
    assert(cast.x==100 and cast.y==200 and cast.scale==1)
    restart("123")
    assert(g.paused and cast.x==100 and cast.scale==1)
    cmd({"on"});assert(cast.x>1920)
    restart("456")
    assert(cast.x==100 and cast.y==201 and cast.scale==1)
    msg("BARRACK_GOSELECT")
    frames.castingbar=nil
    restart("123")
    cmd({});press("changed")
    assert(#rows(time)==1 and not rows(time)[1].box)
    press("row1");assert(g.mode=="list")
    press("undo1")
    assert(#rows(time)==0 and read(path)=="TUI1 123 0\nEND\n")
    frames.castingbar=cast
    restart("123")
    assert(cast.x==100 and cast.scale==1)
    print("PASS persistent changes, discarded previews, pause on restart, cross-character isolation and absent reset")

    newer.visible=1
    focus=newer;tick()
    selectRow("future_ui");press("down");press("save")
    assert(g.rows.future_ui.edit and not read(path):find("future_ui"))
    focus=nil
    selectRow("castingbar")
    press("larger");press("save")
    assert(not read(path):find("future_ui"))
    local isManaged=HUD_EDITOR_IS_MANAGED
    HUD_EDITOR_IS_MANAGED=function(id) return id=="castingbar" end
    restart("123")
    assert(cast.scale==1 and not g.rows.castingbar.applied)
    cmd({});press("changed");press("undo1")
    HUD_EDITOR_IS_MANAGED=isManaged
    tick()
    assert(cast.scale==1 and not g.rows.castingbar.edit)
    write(path,"TUI1 123 0\nminimap 1 100\nfuture_ui 1 100\ncastingbar 0 110 0 4500 0 2900\nEND\n")
    restart("123")
    assert(not g.rows.minimap.applied and not g.rows.future_ui.applied)
    assert(cast.x==width-264 and cast.y==1080-33 and cast.scale==1.1)
    cmd({});press("changed")
    for _,id in ipairs({"minimap","future_ui","castingbar"}) do
        TWEAKUI_ACTION(nil,nil,"undo:"..id)
    end
    assert(cast.x==100 and cast.y==200 and cast.scale==1)
    print("PASS session-only frame, retired name, native takeover, resolution clamping and reset")

    selectRow("castingbar")
    press("right");press("save")
    before=read(path)
    selectRow("castingbar")
    press("down")
    local rename=os.rename
    os.rename=function(old,new)
        if old==path..".tmp" then return nil,"Promotion failed" end
        return rename(old,new)
    end
    press("save")
    os.rename=rename
    assert(g.mode=="edit" and g.saveError and read(path)==before)
    press("cancel")
    assert(cast.x==101 and cast.y==200)
    local original=io.open
    io.open=function(file,mode)
        if mode=="wb" then return nil,"Write blocked",13 end
        return original(file,mode)
    end
    cmd({"off"})
    assert(g.paused and cast.x==100 and g.saveError and read(path)==before)
    io.open=original
    cmd({"off"})
    assert(not g.saveError and g.paused)
    restart("123")
    assert(g.paused and cast.x==100)
    cmd({"on"})
    assert(cast.x==101)
    selectRow("castingbar")
    press("right")
    cid="456";press("save")
    assert(g.saveError and read(path)==before)
    cid="123";press("cancel")
    write(path,"Changed by another process")
    cmd({"off"})
    assert(g.paused and read(path)=="Changed by another process")
    for _,bad in ipairs({"","TUI1 123 0\ncastingbar 0 105\n","TUI1 456 0\nEND\n",
        "TUI1 123 0\ncastingbar 0 500\nEND\n","TUI1 123 0\ncastingbar 1 100\ncastingbar 0 105\nEND\n",
        "TUI1 123 0\ntweakui 1 100\nEND\n","TUI1 123 0\ncastingbar 1 100 1 888888 1 0\nEND\n",
        string.rep("a",32769)}) do
        write(path,bad)
        restart("123")
        assert(g.paused and g.loadError and not g.rows.castingbar.edit)
        cmd({"on"});cmd({"status"})
        assert(g.paused and read(path)==bad and cast.x==100)
    end
    assert(os.remove(path))
    local backup=read(path..".bak")
    restart("123")
    assert(g.loadError and g.paused and read(path..".bak")==backup and not io.open(path,"rb"))
    assert(rename(path..".bak",path))
    restart("123")
    assert(not g.loadError)
    local large={"TUI1 123 0\n"}
    for i=1,128 do large[#large+1]="retired_"..i.." 1 100\n" end
    write(path,table.concat(large).."END\n")
    restart("123")
    selectRow("castingbar")
    press("right");press("save")
    assert(g.saveError and g.saveError:find("Layout limit reached") and not g.selected.edit)
    press("cancel")
    TWEAKUI_ACTION(nil,nil,"undo:retired_1")
    selectRow("castingbar")
    press("right");press("save")
    assert(not g.saveError and g.rows.castingbar.edit and cast.x==101)
    print("PASS failed write, rollback, character race, corrupt settings, orphan backup and recovery")
    print("PASS editor session",jp and "Japanese" or "English",client and "AC-Util" or "standalone")
end
