-- Drive the packaged callbacks, using network and game objects confined to this fixture.
local K,O,F="c_Klaipe","c_orsha","c_fedimian"
local function noop() end
local function yes() return true end
local function no() return false end
local function zero() return 0 end
local function one() return 1 end
local function identity(v) return v end
local function widget()
    local c={children={},order={},visible=0,x=0,y=0,w=10,h=10,actions={}}
    function c:GetChild(key) return self.children[key] end
    function c:GetChildCount() return #self.order end
    function c:GetChildByIndex(i) return self.order[i+1] end
    function c:CreateOrGetControl(kind,key)
        if not self.children[key] then
            self.children[key]=widget()
            self.children[key].kind=kind
            table.insert(self.order,self.children[key])
        end
        return self.children[key]
    end
    function c:ShowWindow(n) self.visible=n end
    function c:IsVisible() return self.visible end
    function c:SetPos(x,y) self.x,self.y=x,y end
    function c:SetOffset(x,y) self:SetPos(x,y) end
    function c:SetLayerLevel(n) self.level=n end
    function c:SetEnable(n) self.enabled=n end
    function c:SetSkinName(name) self.skin=name end
    function c:SetColorTone(tone) self.tone=tone end
    function c:SetTextTooltip(tip) self.tip=tip end
    function c:SetCheck(n) self.check=n end
    function c:EnableHitTest(n) self.hit=n end
    function c:GetUserIValue(key) return tonumber(self[key]) or 0 end
    function c:StopUpdateScript() self.update=nil end
    function c:Resize(w,h) self.w,self.h=w,h end
    function c:GetWidth() return self.w end
    function c:GetHeight() return self.h end
    function c:GetX() return self.x end
    function c:GetY() return self.y end
    function c:SetUserValue(key,v) self[key]=v end
    function c:GetUserValue(key) return rawget(self,key) or "None" end
    function c:SetText(text) self.text=text end
    function c:SetEventScriptArgString(ev,arg) self.actions[ev]=arg end
    function c:GetUserConfig() return 10 end
    function c:RunUpdateScript(name) self.update=name end
    return setmetatable(c,{__index=function(_,key)
        if key:match("^Set") or key:match("^Enable") or key=="AdjustFontSizeByWidth" or key=="Start" then return noop end
    end})
end
local function quest(id,map,state)
    return {ClassID=id,ClassName="Q"..id,Name="Quest "..id,state=state or "SUCCESS",
        SUCC_WARP="YES",EndMap=map,EndNPC="npc"..id,ProgNPC="None",StartNPC="None"}
end
local function fixture(mode,english)
    local w={map=K,ch=0,cid="123456789012345",clock=1,fight=0,dist=400,actions={},bag={},items={},docs={},
        quests={quest(1,O),quest(2,"field"),quest(3,F,"COMPLETE")},slots={},closed=false}
    local q=w.quests
    q[3].QuestName1="Q1"
    local g={settings={instant_cc={use=mode or 0},indun_list_viewer={use=1}},instant_cc={layer=2},
        instant_cc_settings={characters={{cid=w.cid,layer=2}}}}
    w.nx=g
    local function action(name) table.insert(w.actions,name) end
    local f={quicktravel=widget(),expireditem_alert=widget(),gameexitpopup=widget(),barrack_gamestart=widget()}
    local a,exit=f.expireditem_alert,f.gameexitpopup
    w.f=f
    local props={Type="Field",Keyword="None"}
    local function class(name,key)
        if name=="Map" then return props end
        if name=="QuestProgressCheck" then return q[tonumber(tostring(key):match("%d+"))] end
    end
    local function pc(id) return {GetCID=function() return id end,GetApc=yes} end
    local list={{ClassID=502,TabIndex=2,StartMap="meeting",GuildLv=3},{TabIndex=1,GuildLv=10}}
    local env={
        io={open=function(file,mode)
            if mode=="a" then
                w.writes=(w.writes or 0)+1
                if w.fail_log then return nil end
            end
            if w.unwritable then return nil end
            if mode=="r" and not w.docs[file] then return nil end
            return {close=yes,read=function() return w.docs[file] end,write=function(_,value)
                w.docs[file]=(mode=="a" and w.docs[file] or "")..value
                return true
            end}
        end},
        require=function() return codec or {encode=vim.json.encode,decode=vim.json.decode} end,
        ADDONS=mode and {yomae={_NEXUS_ADDONS=g}} or {},current_layer=2,g=g,
        imcTime={GetAppTime=function()return w.clock end},option={GetCurrentCountry=function()return english and "English" or "Japanese" end},
        ui={CheckHoldedUI=function()return w.held end,IsImageExist=function(key)return key~=w.missing end,GetClientInitialWidth=function()return w.width or 1920 end,
            GetClientInitialHeight=function()return w.height or 1080 end,GetRatioWidth=one,GetRatioHeight=one,
            MOUSEON=1,MOUSEOFF=4,LBUTTONDOWN=5,LBUTTONUP=2,RBUTTONDOWN=3,GetFrame=function(k)return f[k]end,
            CreateNewFrame=function(_,k) f[k]=widget() return f[k] end,SysMsg=function(text)w.error=text end,
            MsgBox=function(_,yes) w.prompt=yes action("channel") end},
        mouse={GetX=function()return w.mx or 0 end,GetY=function()return w.my or 0 end,
            IsLBtnPressed=function()return w.down and 1 or 0 end},AUTO_CAST=noop,GET_CHILD=function(p,k)return p:CreateOrGetControl("",k)end,
        dictionary={ReplaceDicIDInCompStr=identity},ScpArgMsg=identity,ClMsg=identity,
        GetClass=class,GetClassByType=class,GetClassByNameFromList=class,
        GetClassList=function(name)
            if name=="GuildEvent" then return list,#list end
            if name=="Map" then return "Map" end
            return q,#q
        end,
        GetClassByIndexFromList=function(rows,i)return rows[i+1] end,
        GetMyPCObject=yes,GetSessionObject=yes,GetIES=identity,GetLayer=zero,world={GetLayer=zero},
        TryGetProp=function(c,k,d)if c and c[k]~=nil then return c[k] end return d end,
        SCR_QUEST_CHECK_C=function(_,key)return class("QuestProgressCheck",key).state end,
        SCR_MAIN_QUEST_WARP_CHECK=function()return "NO" end,GET_QUESTINFO_PC_FID=zero,
        GET_QUEST_LOCATION=function(row)return row.EndMap end,GetExProp=zero,IsInstrumentState=no,
        ENABLE_WARP_CHECK=function()return not w.ban_items end,IsBuffApplied=no,
        geMapTable={GetMapProp=function(map)
            return {GetClassName=function()return map end,GetNPCPropByDialog=function()
                return {GenList={Count=one,Element=function()return {x=1,y=2,z=3} end}}
            end}
        end},
        session={GetMySession=function()return pc(w.cid)end,GetMapName=function()return w.map end,
            GetMyHandle=one,loginInfo={GetChannel=function()return w.ch end},
            IsMissionMap=function()return w.map=="raid"end,
            GetSessionObject=function()return nil end,IsSoloChallengeMap=no,IsAutoChallengeMap=no,
            IsWarpDisabledRaidMap=function()return w.restricted==true end,colonywar={GetIsColonyWarMap=no},
            GetInvItemList=function()return {GetGuidList=function()return {
                Count=function()return #w.items end,Get=function(_,i)return w.items[i+1]end} end}end,
            GetInvItemByGuid=function(key)return w.bag[key]end,
            barrack={GetMyAccount=function()return {GetBarrackPCCount=one,GetPCCount=one,GetPCByIndex=function()return pc(w.cid)end}end},
            serverState={GetMap=function()return {pcCount=1}end,GetZoneInst=function(i)return {pcCount=w.closed and -1 or 4,channel=i}end}},
        control={IsRestSit=function()return w.sitting==true end,CustomCommand=function(_,id)action("guild"..id)end},
        item={GetCoolDown=function()return w.cooldown or 0 end,UseByGUID=function(id)action(id)end},
        GET_CHILD_RECURSIVELY=function(p,k)return p:CreateOrGetControl("",k)end,
        Indun_list_viewer_EXPIREDITEM_ALERT_OPEN=function(_,kind) a.TimerType=kind a:ShowWindow(1) end,
        info={GetBuff=function()return nil end,GetStat=function()return {HP=100}end,GetDestPosDistance=function()return w.dist end},
        movie={QuestWarp=function(_,cmd)action("quest"..cmd:match("%d+"))end},packet={ClientDirect=noop},
        RUN_CLIENT_SCP=no,IsBattleState=function()return w.fight end,
        IS_ARCHEOLOGY_DUNGEON_BUFF_APPLIED=zero,IS_BOUNTY_BATTLE_BUFF_APPLIED=zero,IS_JUMP_MAP_BUFF_APPLIED=zero,
        GetMyGuildObject=function()return {Level=w.guild or 4}end,
        StringSplit=function(s)return {s} end,QUICKSLOT_RETURN_ALL_SKILL=noop,
        GAME_TO_BARRACK=function()action("leave")end,
        RunGameExitTimer=function(kind)
            action(kind)
            if w.early then w.fire("GAMEEXIT_TIMER_START","InBattle",4) end
        end,
        GET_SCHEDULED_TO_EXPIRED_ITEM_LIST=function()return w.alert and {1} or {}end,
        IS_NEED_TO_ALERT_TOKEN_EXPIRATION=no,Indun_list_viewer_CHECK_ALERT=no,
        addon={BroadMsg=function(_,kind)a.TimerType=kind a:ShowWindow(1)end},
        BARRACK_START_FRAME_OPEN=function()f.barrack_gamestart:ShowWindow(1) end,
        BARRACK_TO_GAME=function()action("play")end,
        barrack={SelectBarrackLayer=function(layer)action("floor"..layer)end,GetBarrackPCInfoByCID=pc,
            SelectCharacterByCID=function(id)assert(id==w.cid)action("select")end,
            GetGameStartAccount=function()return pc(w.wrong and "11" or w.cid)end}
    }
    env._G=env
    setmetatable(env,{__index=_G})
    local function run(code) return setfenv(assert(loadstring(code)),env)() end
    env.SCR_QUEST_CHECK_Q=env.SCR_QUEST_CHECK_C
    env.GET_QUEST_NPC_STATE=function(_,state)if state=="SUCCESS" then return "End" end end
    env.QUESTION_QUEST_WARP=function(_,_,_,id)action("quest"..id)end
    env.INV_ICON_USE=function(inv)action(inv:GetIESID())end
    env.MOVE_GUILD_EVENT_RUN=function(id)action("guild"..id)end
    env.SELECT_ZONE_MOVE_CHANNEL=function()action("channel")end
    env.RUN_GAMEEXIT_TIMER=function(kind)env.RunGameExitTimer(kind) exit.EXIT_TYPE=kind end
    env.APPS_TRY_LEAVE=function(kind)
        if w.alert then env.addon.BroadMsg("",kind) else env.RUN_GAMEEXIT_TIMER(kind) end
    end
    env.APPS_TRY_MOVE_BARRACK=function()env.APPS_TRY_LEAVE("Barrack")end
    env.GAMEEXIT_TIMER_CANCEL=function()exit.EXIT_TYPE="" exit:ShowWindow(0)end
    env.EXPIREDITEM_ALERT_CANCEL_BTN=function()a:ShowWindow(0)end
    env.EXPIREDITEM_ALERT_OK_BTN=function()env.RUN_GAMEEXIT_TIMER(a.TimerType) a:ShowWindow(0)end
    env.ON_GAMEEXIT_TIMER_END=function()if exit.EXIT_TYPE=="Barrack" then env.GAME_TO_BARRACK()end end
    if native then run(native) end
    if mode==1 then
        if nexus then
            env.norisan={HOOKS={BARRACK_START_FRAME_OPEN=true}}
            env.Instant_cc_save_char_data=noop
            run(nexus)
            g.FUNCS={BARRACK_START_FRAME_OPEN=env.BARRACK_START_FRAME_OPEN}
            env.BARRACK_START_FRAME_OPEN=env.Instant_cc_BARRACK_START_FRAME_OPEN
        else
            env.instant_cc_on_init=function() g.instant_cc.do_cc=nil end
            env.Instant_cc_do_cc=function(cid,layer)
                g.instant_cc.do_cc={cid=cid,layer=layer}
                env.APPS_TRY_LEAVE("Barrack")
            end
        end
        env.INSTANTCC_DO_CC=env.Instant_cc_do_cc
    end
    w.env=env
    local reg={RegisterMsg=function(_,event,fn)w.slots[event]=fn end}
    function w.load()
        w.state=run(source..[[
return function() return trip, cache, prefs, menu, notice, previous end
]])
        env.QUICKTRAVEL_ON_INIT(reg,f.quicktravel)
    end
    local function ok()
        local _,_,_,_,msg=w.state()
        if msg and msg.text:find("%d+$") and (msg.text:find("line") or msg.text:find("行 ")) then
            error(msg.text)
        end
    end
    function w.fire(msg,...)
        env[assert(w.slots[msg],msg)](f.quicktravel,msg,...)
        ok()
    end
    function w.tick(n)
        w.clock=w.clock+(n or 0.1)
        env.QUICKTRAVEL_TICK()
        ok()
    end
    function w.enter(map,ch)
        w.fire("MOVE_ZONE")
        w.map,w.ch=map,ch or 0
        w.fire("GAME_START")
        w.fire("ZONE_ENTER_COMPLETE")
        w.tick()
        w.fire("GAME_START_3SEC")
        w.tick()
    end
    function w.click(act,rapid)
        w.clock=w.clock+(rapid and 0.01 or 0.2)
        env.QUICKTRAVEL_CLICK(nil,nil,act)
        ok()
    end
    function w.check(expected)
        local actual=table.concat(w.actions,",")
        local _,_,_,_,n=w.state()
        assert(actual==expected,actual.." expected "..expected.." "..(n and n.text or ""))
    end
    function w.add(key)
        local obj={Name=key,ClassName=key}
        table.insert(w.items,key)
        w.bag[key]={count=3,type=1,GetObject=function()return obj end,GetIESID=function()return key end}
        w.fire("INV_ITEM_ADD")
        w.tick()
    end
    function w.wait(n)
        exit:ShowWindow(1)
        w.fire("GAMEEXIT_TIMER_UPDATE","InBattle",n)
    end
    function w.finish()
        w.fire("GAMEEXIT_TIMER_END")
        env.ON_GAMEEXIT_TIMER_END(exit)
        exit:ShowWindow(0)
    end
    function w.open()
        w.fire("MOVE_ZONE")
        env.BARRACK_START_FRAME_OPEN(f.barrack_gamestart)
        for i=1,5 do env.QUICKTRAVEL_SELECT() end
    end
    w.load()
    w.enter(K)
    return w
end

local count=0
local function test(name,fn)
    local ok,why=pcall(fn)
    assert(ok,name.." / "..tostring(why))
    count=count+1
end
local function raid(mode)
    local w=fixture(mode)
    w.restricted=true
    w.enter("raid")
    return w
end
local function pin(w)
    w.click("settings")
    w.click("pins")
    w.click("pin:q2")
    w.click("main:q2")
    w.click("close")
end
local function orsha(w)
    w.click("settings")
    w.click("homes")
    w.click("main:"..O)
    w.click("close")
end
local stone,scroll="EscapeStone_Klaipeda","Scroll_Warp_Klaipe"
local back="Barrack,leave,floor2,select,play"
test("hover, drag, resize and layout",function()
    local w=fixture(nil,true)
    w.env.QUICKTRAVEL_HOVER(nil,nil,"city")
    w.tick()
    assert(w.f.quicktravel_menu:GetChild("go1Name").text:find("c_Klaipe"))
    w.f.quicktravel:SetPos(9999,9999)
    w.env.QUICKTRAVEL_DRAG()
    w.tick()
    assert(w.f.quicktravel.x+ w.f.quicktravel.w<=1920)
    w.tick(1)
    w.check("")
end)
test("pin, save and travel during a scan",function()
    local w=fixture()
    pin(w)
    for i=4,3706 do w.quests[i]=quest(i,F,"COMPLETE") end
    w.load()
    w.tick()
    local _,c,p=w.state()
    assert(not c.complete and p.default=="q2" and c.rows.q2)
    w.click("star")
    w.click("star",true)
    w.click("star")
    w.check("quest2")
    w.dist=1
    w.enter("field")
    assert(not w.state())
    w.click("star")
    w.check("quest2")
end)
test("same map needs point arrival",function()
    local w=fixture()
    pin(w)
    w.enter("field")
    w.click("star")
    w.check("quest2")
    w.dist=15
    w.tick()
    assert(not w.state())
end)
test("quest target changed",function()
    local w=fixture()
    pin(w)
    w.quests[2].EndNPC="changed"
    w.click("star")
    w.check("")
    w.click("settings")
    w.click("pins")
    w.click("review:q2")
    w.click("close")
    w.click("star")
    w.check("quest2")
end)
test("incremental updates match full scan",function()
    local w=fixture()
    w.quests[1].state,w.quests[3].state="COMPLETE","SUCCESS"
    w.fire("QUEST_UPDATE_","",1)
    w.tick()
    local _,c=w.state()
    assert(c.rows.q3 and not c.rows.q1 and c.rows.q2 and not next(c.cities[O]))
    w.fire("QUEST_DELETED")
    w.tick(1)
    assert(c.rows.q3 and not c.rows.q1 and c.rows.q2)
    w.quests[2].state="COMPLETE"
    w.fire("QUEST_ABANDON_CONFIRM","",2)
    w.tick(1)
    assert(not c.rows.q2)
end)
test("free quest before scroll in combat",function()
    local w=fixture()
    w.fight=1
    orsha(w)
    w.add("Scroll_Warp_Orsha")
    w.click("city")
    w.check("quest1")
    w.enter(O)
    w.click("city")
    w.check("quest1")
end)
test("stone first, no repeated use",function()
    local w=fixture()
    w.enter("field")
    w.add(scroll)
    w.add(stone)
    w.click("city")
    w.click("city")
    w.check(stone)
end)
for _,choice in ipairs({"spend","cancel","barrack","changed","locked","cooldown","timeout"}) do
    test("scroll "..choice,function()
        local w=fixture()
        w.enter("raid")
        w.fight=1
        w.add(scroll)
        w.click("city")
        w.check("")
        assert(w.state().phase=="scroll")
        if choice=="changed" then w.bag[scroll].count=2 end
        if choice=="locked" then w.bag[scroll].isLockState=true end
        if choice=="cooldown" then w.cooldown=2 end
        if choice=="timeout" then w.tick(37) end
        w.click(choice=="cancel" and "cancel" or choice=="barrack" and "barrack" or "spend")
        w.click("spend")
        w.check(choice=="spend" and scroll or choice=="barrack" and "Barrack" or "")
    end)
end
test("Dark Uriel and repeated hits",function()
    local w=raid(0)
    w.fight=1
    w.click("settings")
    w.click("toggle:log")
    w.click("close")
    w.clock=15.937
    w.tick(3.532)
    w.clock=20.888
    w.click("city",true)
    w.fire("GAMEEXIT_TIMER_START","InBattle",6)
    for _,n in ipairs({3,10,8,10}) do
        w.wait(n)
        local _,_,_,_,note=w.state()
        assert(note.text:find(n.."秒"))
    end
    w.clock=25.939
    w.finish()
    w.fire("GAMEEXIT_TIMER_END")
    w.clock=25.988
    w.open()
    w.check(back)
    w.enter(K)
    w.check(back)
    assert(not w.state())
    local log=w.docs["../addons/quicktravel/travel.log"]
    assert(log:find("exit_end [^\n]+type=Barrack battle=1") and not log:find(w.cid),log)
end)
test("Zmei diagnostic and ordinary exit are never trips",function()
    local w=fixture()
    w.fight=1
    w.env.RUN_GAMEEXIT_TIMER("")
    w.fire("GAMEEXIT_TIMER_START","InBattle",3)
    w.finish()
    w.tick(4.919)
    w.fight=0
    w.env.APPS_TRY_MOVE_BARRACK()
    w.finish()
    w.open()
    w.check(",Barrack,leave")
end)
test("immediate end, one onward trip",function()
    local w=fixture()
    orsha(w)
    w.enter("raid")
    w.restricted=true
    w.click("city")
    w.finish()
    w.open()
    w.restricted=false
    w.enter(K)
    w.check(back..",quest1")
    assert(w.state() and w.state().phase=="direct")
    w.enter(O)
    assert(not w.state())
    w.check(back..",quest1")
end)
test("recovery in unknown map",function()
    local w=raid()
    w.click("city")
    w.finish()
    w.open()
    w.enter("unexpected")
    w.check(back)
    assert(not w.state())
end)
test("timer canceled with late end",function()
    local w=raid(0)
    local original=w.env.RUN_GAMEEXIT_TIMER
    w.fight=1
    w.click("city")
    w.wait(7)
    w.env.GAMEEXIT_TIMER_CANCEL(w.f.gameexitpopup)
    w.fire("GAMEEXIT_TIMER_UPDATE","InBattle",2)
    w.finish()
    assert(w.env.RUN_GAMEEXIT_TIMER==original and not w.state())
    w.fight=0
    w.tick()
    w.env.APPS_TRY_MOVE_BARRACK()
    w.finish()
    w.open()
    w.check("Barrack,Barrack,leave")
end)
test("timer before exit type and missing seconds",function()
    local w=raid()
    w.early=true
    w.click("city")
    local _,_,_,_,n=w.state()
    assert(n.text:find("4秒"))
    w.fire("GAMEEXIT_TIMER_UPDATE","WeeklyBoss")
    _,_,_,_,n=w.state()
    assert(n.text=="退場待ち")
    w.finish()
    w.open()
    w.check(back)
end)
test("warning cancel or accept",function()
    for _,ok in ipairs({true,false}) do
        local w=raid()
        w.alert=true
        w.click("city")
        w.check("")
        if ok then w.env.EXPIREDITEM_ALERT_OK_BTN(w.f.expireditem_alert)
        else w.env.EXPIREDITEM_ALERT_CANCEL_BTN(w.f.expireditem_alert) end
        w.finish()
        w.open()
        w.check(ok and back or "")
    end
end)
test("changed selection",function()
    local w=raid()
    w.wrong=true
    w.click("city")
    w.finish()
    w.open()
    w.check("Barrack,leave,floor2,select")
end)
test("new timer invalidates earlier request",function()
    local w=raid()
    w.click("city")
    w.env.RUN_GAMEEXIT_TIMER("Barrack")
    w.finish()
    w.open()
    w.check("Barrack,Barrack,leave")
end)
test("Instant CC owns selection",function()
    local w=raid(1)
    w.click("city")
    w.finish()
    w.open()
    w.check("Barrack,leave")
    assert(w.state().phase=="return")
    w.nx.instant_cc.do_cc=nil
    w.enter(K)
    assert(not w.state())
end)
test("Instant CC pending after cancel",function()
    local w=raid(1)
    w.click("city")
    w.env.GAMEEXIT_TIMER_CANCEL(w.f.gameexitpopup)
    w.click("city")
    w.check("Barrack")
    assert(w.nx.instant_cc.do_cc and not w.state())
end)
test("different character and reload",function()
    local w=raid()
    w.click("city")
    w.finish()
    w.open()
    w.cid="2222222"
    w.enter(K)
    w.load()
    w.tick()
    w.check(back)
    assert(not w.state())
end)
test("channel on final arrival only",function()
    for _,case in ipairs({"ok","closed","battle","same","off"}) do
        local w=fixture()
        if case~="off" then
            w.click("settings")
            w.click("homes")
            w.click("up:"..K)
            w.click("close")
        end
        w.enter("field")
        w.add(stone)
        w.click("city")
        w.check(stone)
        w.closed=case=="closed"
        w.fight=case=="battle" and 1 or 0
        w.enter(K,case=="same" and 0 or 1)
        w.check(case=="ok" and stone..",channel" or stone)
    end
end)
test("guild confirmation and explicit channel",function()
    local w=fixture()
    w.click("settings")
    w.click("toggle:guild")
    w.click("close")
    w.click("guild")
    w.click("go:g502")
    w.check("")
    w.click("meeting")
    w.check("guild502")
    w.enter("meeting",2)
    w.check("guild502")
    w.click("channel")
    w.check("guild502,channel")
end)
test("UI reinit, missing storage, and clean log",function()
    local w=fixture()
    w.unwritable=true
    w.click("settings")
    w.click("toggle:log")
    w.click("close")
    w.env.QUICKTRAVEL_ON_INIT({RegisterMsg=noop},w.f.quicktravel)
    w.tick()
    w.click("city")
    w.tick()
    w.check("")
end)
test("ordinary field does not initiate a pointless exit",function()
    local w=fixture()
    w.enter("field")
    w.click("city")
    w.check("")
    assert(not w.state())
    w.click("settings")
    w.click("diag")
    w.click("via:"..K)
    w.check("Barrack")
end)
test("unrelated barrack command during warning",function()
    local w=raid()
    w.alert=true
    w.click("city")
    w.env.RUN_GAMEEXIT_TIMER("Barrack")
    w.finish()
    w.open()
    w.check("Barrack,leave")
    assert(not w.state())
end)
test("unannounced quest completion prevents stale warp",function()
    local w=fixture()
    orsha(w)
    w.quests[1].state="COMPLETE"
    w.click("city")
    w.check("")
    local _,cache=w.state()
    assert(not cache.rows.q1)
    w.quests[1].state="SUCCESS"
    w.fire("GET_NEW_QUEST","",1)
    w.tick()
    assert(cache.rows.q1)
end)
test("no channel at intermediate town",function()
    local w=fixture()
    orsha(w)
    w.click("settings")
    w.click("homes")
    w.click("up:"..O)
    w.click("close")
    w.enter("raid")
    w.restricted=true
    w.click("city")
    w.finish()
    w.open()
    w.restricted=false
    w.enter(K,1)
    w.tick()
    w.check(back..",quest1")
    w.enter(O,1)
    w.check(back..",quest1,channel")
end)
test("incomplete travel data never spends or exits",function()
    local w=fixture()
    w.add(scroll)
    for i=4,70 do w.quests[i]=quest(i,F,"COMPLETE") end
    w.load()
    w.tick()
    w.enter("raid")
    w.load()
    w.tick()
    local _,c=w.state()
    assert(not c.complete)
    w.fight=1
    w.click("city")
    assert(not w.state())
    w.check("")
    w.enter("raid")
    w.held=true
    w.click("city")
    w.check("")
end)
test("live request lost on reload",function()
    local w=raid()
    local timer=w.env.RUN_GAMEEXIT_TIMER
    w.click("city")
    w.wait(5)
    w.tick()
    w.load()
    w.tick()
    assert(w.env.RUN_GAMEEXIT_TIMER==timer and not w.state())
    w.finish()
    w.open()
    w.enter("unexpected")
    w.check("Barrack,leave")
end)
test("controller changed before second stage",function()
    local w=raid(0)
    w.click("city")
    w.finish()
    w.open()
    w.nx.settings.instant_cc.use=1
    w.enter(K)
    assert(not w.state())
    w.check(back)
end)
test("different map selected during an active request",function()
    local w=fixture()
    w.enter("raid")
    w.add(scroll)
    w.fight=1
    w.click("city")
    w.enter("unexpected")
    w.click("spend")
    w.check("")
end)
test("quest completion while scanning",function()
    local w=fixture()
    for i=4,180 do w.quests[i]=quest(i,F,"COMPLETE") end
    w.load()
    w.tick()
    w.quests[1].state="COMPLETE"
    w.fire("QUEST_UPDATE","",1)
    for _=1,12 do w.tick() end
    local _,c=w.state()
    assert(c.complete and not c.rows.q1 and c.rows.q2)
end)
test("thumb controls and default persist for one character only",function()
    local w=fixture()
    pin(w)
    w.click("settings")
    w.click("toggle:lock")
    w.click("pins")
    w.click("up:q2")
    w.click("close")
    w.cid="987654"
    w.enter(K)
    w.click("star")
    local _,_,p,m=w.state()
    assert(not p.default and not p.channels.q2 and m.kind=="star")
    w.cid="123456789012345"
    w.enter(K)
    _,_,p=w.state()
    assert(p.default=="q2" and p.channels.q2==1)
    w.check("")
end)
test("an expired exit cannot arm a later selection",function()
    local w=raid()
    w.click("city")
    w.wait(6)
    w.tick(36)
    w.finish()
    w.open()
    w.check("Barrack,leave")
end)
local path="../addons/quicktravel/"
local log_path=path.."travel.log"
local function log_on(w)
    w.click("settings")
    w.click("toggle:log")
    w.click("close")
end
local function press(w,ctrl)
    local env=w.env
    w.clock=w.clock+0.2
    env.QUICKTRAVEL_PRESS(nil,ctrl,assert(ctrl.actions[env.ui.LBUTTONDOWN]))
    env.QUICKTRAVEL_CLICK(nil,ctrl,assert(ctrl.actions[env.ui.LBUTTONUP]))
end

test("global logging overrides legacy flags across characters and preserves preferences",function()
    local w=fixture()
    local ids={w.cid,"234567890123456","345678901234567"}
    local old='{"log":true,"home":"c_orsha","channels":{"c_orsha":2},"pins":{"q2":{"map":"field","npc":"npc2"}}}'
    w.docs[path..ids[1]..".json"]='{"log":false}'
    w.docs[path..ids[2]..".json"]=old
    w.docs[log_path]="old\n"
    w.load()
    w.tick()
    w.click("city")
    w.tick()
    assert(w.docs[log_path]=="old\n")
    log_on(w)
    for _,id in ipairs(ids) do
        w.cid=id
        w.enter(K)
        local _,_,p=w.state()
        if id==ids[2] then assert(p.home==O and p.channels[O]==2 and p.pins.q2) end
        local before=w.docs[log_path]
        w.held=true
        w.click("city")
        assert(w.docs[log_path]==before)
        w.tick()
        assert(#w.docs[log_path]>#before and not w.docs[log_path]:find(id))
    end
    assert(w.docs[log_path]:find("^old\n"))
    local _,n=w.docs[log_path]:gsub("event=click","")
    assert(n==3)
    log_on(w)
    local before=w.docs[log_path]
    w.cid=ids[2]
    w.enter(K)
    w.click("city")
    w.tick()
    assert(w.docs[log_path]==before and w.docs[path..ids[2]..".json"]==old)
    w.check("")
end)

test("legacy logging works until an explicit shared setting is saved",function()
    local w=fixture()
    w.docs[path..w.cid..".json"]='{"log":true}'
    w.load()
    w.tick()
    w.click("settings")
    w.click("size:up")
    w.click("close")
    w.load()
    w.tick()
    w.click("city")
    w.tick()
    assert(w.docs[log_path]:find("event=done"))
end)

test("rapid, active, paused and stale clicks stay separate from the live trip",function()
    local w=raid(1)
    log_on(w)
    w.click("city")
    local id=w.state().number
    assert(w.docs[log_path]:find("event=timer_requested"))
    w.click("city",true)
    w.click("city")
    assert(w.state().number==id)
    w.finish()
    w.open()
    w.nx.instant_cc.do_cc=nil
    w.enter(K)
    w.click("go:c_orsha")
    w.fire("MOVE_ZONE")
    w.click("city")
    w.tick()
    local log=w.docs[log_path]
    local seen,count={},0
    for value in log:gmatch("id=([%d%-]+) [^\n]-event=click ") do
        assert(not seen[value])
        seen[value]=true
        count=count+1
    end
    assert(count==5 and seen[id] and log:find("reason=debounce") and log:find("reason=active_trip"))
    assert(log:find("reason=loading") and log:find("reason=stale_row"))
    assert(log:match("id=([%d%-]+) [^\n]-event=done ")==id)
    assert(not log:find(w.cid) and not log:find("event=error"))
    w.check("Barrack,leave")
end)

test("manual travel and hovering do not start a journal",function()
    local w=fixture()
    log_on(w)
    w.env.QUICKTRAVEL_HOVER(nil,nil,"city")
    w.tick()
    w.enter("raid")
    w.env.APPS_TRY_MOVE_BARRACK()
    w.finish()
    w.open()
    w.enter(K)
    assert(not w.docs[log_path])
end)

test("raid eligibility, controller and roster failures explain blocked travel",function()
    local w=raid(1)
    log_on(w)
    w.env.current_layer=nil
    w.click("city")
    w.env.current_layer=1
    w.click("city")
    w.env.current_layer=2
    w.nx.instant_cc_settings.characters={}
    w.click("city")
    w.nx.instant_cc.do_cc={cid=w.cid,layer=2}
    w.click("city")
    w.nx.instant_cc.do_cc=nil
    w.env.INSTANTCC_DO_CC=noop
    w.click("city")
    w.tick()
    local log=w.docs[log_path]
    for _,reason in ipairs({"map_kind=warp_disabled","selector=no_layer","selector=layer_mismatch",
        "selector=roster_mismatch","reason=cc_pending","selector=unknown_cc"}) do
        assert(log:find(reason,1,true),reason)
    end
    w.check("")
end)

test("changed CC reservation is not consumed",function()
    local w=raid(1)
    log_on(w)
    w.click("city")
    w.nx.instant_cc.do_cc.cid="99999999999"
    w.tick()
    assert(not w.state() and w.docs[log_path]:find("reason=character_mismatch"))
    assert(not w.docs[log_path]:find("99999999999"))
    w.check("Barrack")
end)

test("zone events and reload preserve a correlation ID without replay",function()
    local w=fixture()
    log_on(w)
    orsha(w)
    w.click("city")
    local id=w.state().number
    assert(not w.docs[log_path])
    w.fire("MOVE_ZONE")
    assert(w.docs[log_path]:find("event=map_leaving"))
    w.load()
    assert(w.docs[log_path]:find("event=unload"))
    w.tick()
    w.tick()
    assert(w.docs[log_path]:match("id=([%d%-]+) [^\n]-event=reloaded ")==id)
    w.check("quest1")
    assert(not w.state())
end)

test("transient storage failures retry only the journal and permanent errors stop",function()
    for _,permanent in ipairs({true,false}) do
        local w=fixture()
        log_on(w)
        orsha(w)
        w.fail_log=true
        w.click("city")
        w.tick()
        w.tick()
        assert(w.writes==1)
        w.fail_log=permanent
        for i=1,6 do w.tick(1.1) end
        w.check("quest1")
        if permanent then
            assert(w.writes==3 and w.error and not w.docs[log_path])
        else
            assert(w.writes==2 and w.docs[log_path]:find("event=request"))
        end
    end
end)

test("scroll prompts and channel changes share their initiating click",function()
    local w=fixture()
    w.enter("field")
    w.add(scroll)
    log_on(w)
    w.click("settings")
    w.click("homes")
    w.click("up:"..K)
    w.click("up:"..K)
    w.click("close")
    w.click("city")
    w.click("cancel")
    w.click("city")
    w.click("spend")
    w.enter(K)
    w.enter(K,1)
    local log=w.docs[log_path]
    assert(log:find("event=declined") and log:find("action=spend") and log:find("wanted=2"))
    assert(log:find("event=channel_done") and not log:find(scroll) and not log:find(w.cid))
    w.check(scroll..",channel")
end)

if nexus then
    test("installed Instant CC alert, barrack and onward route",function()
        local w=raid(1)
        orsha(w)
        log_on(w)
        w.alert=true
        w.click("city")
        w.check("")
        assert(w.state().warning)
        w.env.Indun_list_viewer_EXPIREDITEM_ALERT_OK_BTN(w.f.expireditem_alert)
        w.wait(3)
        w.finish()
        w.open()
        local frame=w.f.barrack_gamestart
        assert(frame.update=="Instant_cc_start")
        w.env[frame.update]()
        assert(frame.update=="Instant_cc_to_game")
        w.env[frame.update](frame)
        w.nx.instant_cc.do_cc=nil
        w.alert,w.restricted=false,false
        w.enter(K)
        w.enter(O)
        w.check(back..",quest1")
        local log=w.docs[log_path]
        assert(log:find("event=warning_confirm") and log:find("event=barrack_open"))
        assert(log:find("event=returned") and log:find("event=done") and not log:find(w.cid))
    end)
end

local function fits(f,w,h)
    assert(f.x>=0 and f.y>=0 and f.x+f.w<=w and f.y+f.h<=h)
    for name,c in pairs(f.children) do
        if c.visible==1 then
            assert(c.x>=0 and c.y>=0 and c.x+c.w<=f.w and c.y+c.h<=f.h,name)
        end
    end
end
test("shared title zoom, HUD bounds, layers, drag lock and icon fallback",function()
    for _,english in ipairs({false,true}) do
        local w=fixture(nil,english)
        local b=w.f.quicktravel
        assert(b.w==87 and b.h==37 and b.level==92)
        assert(b:GetChild("star").text:find("guild_community_favorite_clicked"))
        assert(b:GetChild("city").text:find("minimap_personal_house"))
        w.env.QUICKTRAVEL_SETTINGS()
        w.tick()
        local m=w.f.quicktravel_menu
        assert(m.level==93)
        local plus,minus=m:GetChild("larger"),m:GetChild("smaller")
        assert(m:GetChild("shade").skin=="blackbox_op_80")
        for _,name in ipairs({"star","city","guild","lock","log"}) do
            local row=m:GetChild(name)
            assert(row.kind=="button" and row.skin=="None" and row.hit==1)
        end
        assert(minus.visible==1 and plus.visible==1)
        assert(plus.text:find("btn_worldmap_zoomin") and minus.text:find("btn_worldmap_zoomout"))
        assert(minus.x+minus.w<plus.x and plus.x+plus.w<m:GetChild("close").x)
        press(w,minus)
        assert(b.h==32 and minus.enabled==0 and select(4,w.state()).kind=="settings")
        assert(minus.visible==0 and plus.visible==1 and plus.x+plus.w<m:GetChild("close").x)
        press(w,plus)
        assert(minus.visible==1 and plus.visible==1)
        press(w,plus)
        assert(b.h==42 and plus.enabled==0 and m.visible==1)
        assert(plus.visible==0 and minus.visible==1 and minus.x+minus.w<plus.x)
        press(w,m:GetChild("guild"))
        assert(b.w==138 and b:GetChild("guild").text:find("sysmenu_guild"))
        w.width,w.height=1024,600
        for _,action in ipairs({"size:down","size:down","size:up","size:up"}) do
            w.click(action)
            for _,x in ipairs({0,9999}) do
                for _,y in ipairs({0,9999}) do
                    b:SetPos(x,y)
                    w.env.QUICKTRAVEL_DRAG()
                    w.fire("CHANGE_CLIENT_SIZE")
                    w.tick()
                    fits(m,w.width,w.height)
                    fits(b,w.width,w.height)
                    assert(m.y+m.h==b.y or m.y==b.y+b.h)
                end
            end
        end
        w.click("toggle:lock")
        local before=w.docs[path.."layout.json"]
        b:SetPos(0,0)
        w.env.QUICKTRAVEL_DRAG()
        assert(w.docs[path.."layout.json"]==before)
        w.missing="minimap_personal_house"
        w.load()
        w.tick()
        assert(b.h==42 and b.w==138 and b.x>0 and b.y>0)
        assert(not b:GetChild("city").text:find("{img",1,true))
        w.check("")
    end
end)

test("diagonal crossing, delayed switch, entire row and grace period",function()
    local w=fixture()
    local e,b=w.env,w.f.quicktravel
    local city=b:GetChild("city")
    w.mx,w.my=b.x+city.x+3,b.y+3
    e.QUICKTRAVEL_HOVER(b,city,"city")
    w.tick()
    local m=w.f.quicktravel_menu
    local hit=m:GetChild("go2")
    local route=m:GetChild("go2Route")
    assert(hit.hit==1 and hit.h>=35 and hit.h<=36 and route.hit==0)
    assert(hit.x+hit.w>=route.x+route.w and m.y==b.y+b.h)
    assert(hit.kind=="button" and hit.skin=="None" and m:GetChild("shade").skin=="blackbox_op_80")
    e.QUICKTRAVEL_ROW_HOVER(m,hit,hit.actions[e.ui.MOUSEON])
    assert(hit.skin=="context_select")
    e.QUICKTRAVEL_ROW_HOVER(m,hit,hit.actions[e.ui.MOUSEOFF])
    assert(hit.skin=="None")
    local star=b:GetChild("star")
    w.mx=b.x+star.x+3
    e.QUICKTRAVEL_HOVER(b,star,"star")
    w.tick(0.08)
    w.my=m.y+3
    w.tick(0.1)
    assert(select(4,w.state()).kind=="city")
    w.my=b.y+3
    e.QUICKTRAVEL_HOVER(b,star,"star")
    w.tick(0.16)
    assert(select(4,w.state()).kind=="star")
    w.mx,w.my=0,0
    w.tick()
    w.tick(0.38)
    assert(m.visible==1)
    w.tick(0.08)
    assert(m.visible==0)
    w.check("")
end)

test("release on a different row never changes the destination",function()
    for _,right in ipairs({false,true}) do
        local w=fixture()
        log_on(w)
        local e=w.env
        e.QUICKTRAVEL_HOVER(nil,nil,"city")
        w.tick()
        local m=w.f.quicktravel_menu
        local hit=m:GetChild("go2")
        w.mx,w.my=m.x+hit.x+5,m.y+hit.y+1
        w.down=true
        e.QUICKTRAVEL_PRESS(m,hit,"go:c_orsha")
        e.QUICKTRAVEL_HOVER(nil,nil,"star")
        w.fire("CHANGE_RESOLUTION")
        w.tick(0.6)
        assert(select(4,w.state()).kind=="city")
        w.down=false
        e.QUICKTRAVEL_CLICK(m,m:GetChild("go1"),"go:c_Klaipe")
        w.tick()
        w.check("")
        assert(w.docs[log_path]:find("reason=press_changed"))
        w.mx,w.my=m.x+hit.x+(right and hit.w-1 or math.floor(hit.w/2)),m.y+hit.y+3
        press(w,hit)
        w.check("quest1")
    end
end)

test("multiline favorites and paged lists stay reachable after resize",function()
    local w=fixture(nil,true)
    w.quests[2].Name=string.rep("Long quest ",20)
    for i=4,34 do table.insert(w.quests,quest(i,"field")) end
    w.load()
    for i=1,6 do w.tick() end
    pin(w)
    w.width,w.height=800,600
    w.click("settings")
    w.click("size:up")
    w.click("pins")
    local m=w.f.quicktravel_menu
    fits(m,w.width,w.height)
    assert(m:GetChild("next").visible==1)
    press(w,m:GetChild("next"))
    assert(select(4,w.state()).page==2)
    fits(m,w.width,w.height)
    w.click("close")
    w.env.QUICKTRAVEL_HOVER(nil,nil,"star")
    w.tick()
    assert(m:GetChild("go1Quest").text:find("Long quest") and m:GetChild("go1").tip:find("Long quest"))
    w.width,w.height=640,480
    w.fire("CHANGE_RESOLUTION")
    w.tick()
    fits(m,w.width,w.height)
    w.check("")
end)

test("diagnostic travel is logged even with a missing channel or map change",function()
    local w=fixture()
    log_on(w)
    w.enter("raid")
    w.click("settings")
    w.click("diag")
    w.ch=-1
    w.click("via:"..K)
    w.ch=1
    w.click("via:"..K)
    w.ch=0
    w.click("via:"..K)
    local log=w.docs[log_path]
    assert(log:find("reason=no_channel") and log:find("reason=location_changed"))
    assert(log:find("source=diagnostic") and log:find("event=forced_exit"))
    w.check("Barrack")
end)

test("resizing keeps the title tools together without changing the default destination",function()
    local w=fixture()
    w.f.quicktravel:SetPos(260,0)
    w.env.QUICKTRAVEL_DRAG()
    w.env.QUICKTRAVEL_SETTINGS()
    w.tick()
    local m=w.f.quicktravel_menu
    local x=m.x+m.w
    for _,op in ipairs({"smaller","larger","larger","smaller"}) do
        press(w,m:GetChild(op))
        assert(m.x+m.w==x and m.visible==1)
    end
    assert(select(3,w.state()).home==K)
    w.check("")
end)

test("a prompt cannot be replaced by a hover or unrelated bar click",function()
    local w=fixture()
    w.enter("field")
    w.add(scroll)
    log_on(w)
    w.click("city")
    local id=w.state().number
    w.env.QUICKTRAVEL_HOVER(nil,nil,"star")
    w.click("city")
    w.tick()
    assert(w.state().number==id and select(4,w.state()).kind=="scroll")
    assert(w.docs[log_path]:find("reason=active_trip"))
    w.click("cancel")
    w.check("")
end)

local function raid_town(mode,map)
    local w=fixture(mode)
    log_on(w)
    w.add(stone)
    -- Keep the incremental index open while inventory and the current map are ready.
    for i=4,480 do w.quests[i]=quest(i,F,"COMPLETE") end
    w.map=map or "Raid_LightUriel"
    w.load()
    w.tick()
    assert(not select(2,w.state()).complete)
    return w
end

test("town from Light Uriel with permissive warp flags and an incomplete index",function()
    for _,from_list in ipairs({true,false}) do
        local w=raid_town(1)
        w.env.IsRaidMap=one
        w.env.QUICKTRAVEL_HOVER(nil,nil,"city")
        w.tick()
        local preview=w.f.quicktravel_menu:GetChild("go1Route").text
        if from_list then press(w,w.f.quicktravel_menu:GetChild("go1")) else w.click("city") end
        w.check("Barrack")
        assert(preview:find("バラック") and w.state().phase=="exit")
        for i=1,4 do w.click("city") end
        w.tick()
        w.check("Barrack")
        local log=w.docs[log_path]
        assert(log:find("quest_allowed=true items_allowed=true indexed=false"))
        assert(log:find("raid=raid_map") and log:find("choice=barrack") and not log:find("route=stone"))
        local _,count=log:gsub("reason=active_trip","")
        assert(count==4 and select(5,w.state()).text:find("バラック"))
        w.finish()
        w.open()
        w.nx.instant_cc.do_cc=nil
        w.enter(K)
        w.check("Barrack,leave")
        assert(not w.state() and w.docs[log_path]:find("event=done"))
    end
end)

local function set_content(w,kind)
    w.env.session.mgame={GetCurrentMGameName=function()return "current_content" end}
    w.env.GetClassByStrProp=function(list,property,key)
        assert(list=="Indun" and property=="MGame" and key=="current_content")
        return {DungeonType=kind}
    end
end

test("live raid type takes priority over a cached town quest only before return",function()
    local w=fixture()
    orsha(w)
    log_on(w)
    w.enter("instance")
    set_content(w,"Raid")
    w.click("city")
    w.check("Barrack")
    w.wait(5)
    w.click("city")
    assert(select(5,w.state()).text:find("5秒"))
    w.finish()
    w.open()
    w.enter(K)
    w.check(back..",quest1")
    w.enter(O)
    w.check(back..",quest1")
    assert(not w.state() and w.docs[log_path]:find("raid=raid_content"))
end)

test("raid fields with Instant CC disabled use one built-in selection",function()
    local w=raid_town(0,"instance")
    w.env.IsRaidField=one
    w.click("city")
    w.finish()
    w.open()
    w.enter(K)
    w.check(back)
    assert(not w.state() and w.docs[log_path]:find("raid=raid_field"))
end)

test("confirmed raid does not try a stone if the selector cannot be verified",function()
    local w=raid_town(1)
    w.env.IsRaidMap=one
    w.env.current_layer=3
    w.click("city")
    w.tick()
    w.check("")
    assert(not w.state() and w.docs[log_path]:find("selector=layer_mismatch"))
end)

test("an ambiguous raid name needs explicit consent and a fresh provider check",function()
    for _,choice in ipairs({"cancel","close","change","timeout","queued","accept"}) do
        local w=raid_town(1,"Raid_Example")
        w.env.QUICKTRAVEL_HOVER(nil,nil,"city")
        w.tick()
        local m=w.f.quicktravel_menu
        assert(m:GetChild("go1Route").text:find("要確認"))
        press(w,m:GetChild("go1"))
        assert(w.state().phase=="confirm_exit" and m:GetChild("barrack").visible==1)
        w.click("city")
        w.check("")
        if choice=="change" then w.env.current_layer=3 end
        if choice=="timeout" then w.tick(36) end
        if choice=="queued" then w.nx.instant_cc.do_cc={cid="999",layer=2} end
        if choice=="cancel" or choice=="close" then w.click(choice)
        else press(w,m:GetChild("barrack")) end
        w.tick()
        w.check(choice=="accept" and "Barrack" or "")
        assert((choice=="accept")==(w.state()~=nil))
        assert(w.docs[log_path]:find("raid=name_hint"))
    end
end)

test("a name hint with conflicting content never starts an automatic exit",function()
    local w=raid_town(1)
    set_content(w,"Other")
    w.env.IsRaidMap=one
    w.click("city")
    w.check("")
    assert(w.state().phase=="confirm_exit")
    w.click("cancel")
    w.check("")
end)

test("combat scroll in a confirmed raid requires one explicit choice",function()
    for _,choice in ipairs({"spend","cancel","barrack","locked"}) do
        local w=raid_town(1)
        w.fight=1
        w.env.IsRaidMap=one
        w.add(scroll)
        w.click("city")
        assert(w.state().phase=="scroll")
        w.check("")
        if choice=="locked" then w.bag[scroll].isLockState=true end
        w.click(choice=="locked" and "spend" or choice)
        w.click("spend")
        w.check(choice=="spend" and scroll or choice=="barrack" and "Barrack" or "")
    end
end)

test("an interrupted item request is not followed by an exit",function()
    local w=fixture()
    w.enter("field")
    w.add(stone)
    w.click("city")
    local deadline=w.state().deadline
    w.env.IsRaidMap=one
    w.click("city")
    assert(w.state().deadline==deadline and select(5,w.state()).text:find("帰還石"))
    w.tick(36)
    assert(not w.state())
    w.check(stone)
end)

test("pinned quests and ordinary maps keep their direct routes",function()
    local w=fixture()
    pin(w)
    w.enter("Raid_Example")
    set_content(w,"Raid")
    w.click("star")
    w.check("quest2")
    local field=fixture()
    field.enter("field")
    set_content(field,"Normal")
    field.add(stone)
    field.click("city")
    field.check(stone)
end)

test("reopening the settings restores only available zoom controls",function()
    for _,size in ipairs({100,115,130}) do
        local w=fixture(nil,true)
        w.docs[path.."layout.json"]='{"ui_scale":'..size..'}'
        w.load()
        w.tick()
        for i=1,2 do
            w.click("settings")
            local m=w.f.quicktravel_menu
            local minus,plus,close=m:GetChild("smaller"),m:GetChild("larger"),m:GetChild("close")
            assert(minus.visible==(size==100 and 0 or 1) and plus.visible==(size==130 and 0 or 1))
            assert(minus.x==math.floor(290*size/100+0.5) and plus.x==math.floor(321*size/100+0.5))
            assert(close.x==math.floor(353*size/100+0.5))
            w.click("close")
        end
        w.check("")
    end
end)

local function old_map(signal)
    local w=fixture()
    log_on(w)
    w.enter("f_pilgrimroad_36_2",1)
    w.add(stone)
    w.click("city")
    w.tick(0.066)
    w.fire("MOVE_ZONE")
    w.fire(signal)
    w.tick(0.149)
    return w
end

test("stone travel ignores the original field 215 ms after input",function()
    for _,signal in ipairs({"GAME_START_3SEC","ZONE_ENTER_COMPLETE"}) do
        local w=old_map(signal)
        assert(w.state(),w.docs[log_path])
        w.tick(0.7)
        w.fire("GAME_START")
        w.map=K
        w.tick()
        assert(w.state())
        w.fire("ZONE_ENTER_COMPLETE")
        w.tick()
        w.fire("GAME_START_3SEC")
        w.tick()
        w.check(stone)
        local log=w.docs[log_path]
        assert(not w.state() and log:find("event=map_wait") and log:find("event=done map=c_Klaipe"))
        assert(not log:find("event=map_ready map=f_pilgrimroad_36_2") and not log:find("unexpected_return"))
    end
end)

-- The first zone snapshot can precede Nexus initialization by several seconds.
local function cc_return(goal,channel)
    local w=fixture(1)
    log_on(w)
    if goal==O then orsha(w) end
    if channel then
        w.click("settings")
        w.click("homes")
        w.click("up:"..goal)
        w.click("close")
    end
    w.enter("Raid_LightUriel")
    set_content(w,"Raid")
    w.click("city")
    w.tick(0.058)
    w.finish()
    w.clock=w.clock+2.111
    w.open()
    assert(w.state().phase=="return")
    if nexus then
        local f=w.f.barrack_gamestart
        w.env[f.update]()
        w.env[f.update](f)
    end
    w.clock=w.clock+6.135
    for i=1,2 do w.env.QUICKTRAVEL_ON_INIT({RegisterMsg=noop},w.f.quicktravel) end
    w.clock=w.clock+0.402
    w.fire("GAME_START")
    w.map,w.ch=K,1
    w.fire("ZONE_ENTER_COMPLETE")
    w.tick(0.526)
    return w
end

local function clear_cc(w)
    w.fire("GAME_START_3SEC")
    w.env.instant_cc_on_init()
    w.tick()
end

local delegated=nexus and back or "Barrack,leave"
test("Light Uriel arrival waits for the same Instant CC reservation to clear",function()
    local w=cc_return(K)
    local pending=w.nx.instant_cc.do_cc
    assert(w.state() and pending,w.docs[log_path])
    w.check(delegated)
    w.tick(2.4)
    assert(w.state() and pending==w.nx.instant_cc.do_cc)
    clear_cc(w)
    w.check(delegated)
    local log=w.docs[log_path]
    assert(not w.state() and log:find("event=cc_wait") and log:find("event=cc_cleared"))
    assert(log:find("event=done map=c_Klaipe ch=2") and not log:find("return_mismatch"))
    assert(not log:find(w.cid) and not log:find("event=cc_pending"))
end)

test("late CC cleanup permits one onward request and only the final channel change",function()
    local w=cc_return(O,true)
    local deadline=w.state().deadline
    for i=1,3 do
        w.fire("ZONE_ENTER_COMPLETE")
        w.fire("GAME_START_3SEC")
        w.click("city")
        w.tick()
    end
    w.check(delegated)
    assert(w.state().deadline==deadline)
    clear_cc(w)
    w.fire("GAME_START_3SEC")
    w.tick()
    w.check(delegated..",quest1")
    w.enter(O,1)
    w.check(delegated..",quest1,channel")
    w.enter(O,0)
    w.fire("ZONE_ENTER_COMPLETE")
    w.tick()
    w.check(delegated..",quest1,channel")
    local log=w.docs[log_path]
    local _,waits=log:gsub("event=cc_wait ","")
    assert(waits==1 and log:find("event=channel_done") and not w.state())
end)

test("late CC cleanup permits a channel change at the return town",function()
    local w=cc_return(K,true)
    w.tick(3.1)
    w.check(delegated)
    clear_cc(w)
    w.tick()
    w.check(delegated..",channel")
    w.enter(K,0)
    assert(not w.state() and w.docs[log_path]:find("event=channel_done"))
end)

test("a CC reservation that never clears cannot trigger a late request",function()
    local w=cc_return(O)
    local pending=w.nx.instant_cc.do_cc
    w.tick(9.9)
    w.check(delegated)
    assert(w.state())
    w.tick(0.2)
    assert(not w.state() and w.nx.instant_cc.do_cc==pending)
    assert(w.docs[log_path]:find("event=cc_wait_timeout") and w.docs[log_path]:find("event=cc_pending"))
    clear_cc(w)
    w.check(delegated)
end)

for _,change in ipairs({"replacement","other_cid","other_layer","live_layer","controller",
        "character","map","channel","movement","reload"}) do
    test("CC wait stops on "..change,function()
        local w=cc_return(O)
        local nx=w.nx
        assert(w.state() and w.state().cc_wait)
        if change=="replacement" then nx.instant_cc.do_cc={cid=w.cid,layer=2}
        elseif change=="other_cid" then nx.instant_cc.do_cc.cid="2222222"
        elseif change=="other_layer" then nx.instant_cc.do_cc.layer=3
        elseif change=="live_layer" then w.env.current_layer=1
        elseif change=="controller" then nx.settings.instant_cc.use=0
        elseif change=="character" then w.cid="2222222"
        elseif change=="map" then w.map="unexpected"
        elseif change=="channel" then w.ch=3
        elseif change=="movement" then w.fire("MOVE_ZONE")
        elseif change=="reload" then w.load() end
        local pending=nx.instant_cc.do_cc
        w.tick()
        assert(nx.instant_cc.do_cc==pending)
        if change~="live_layer" then assert(not w.state()) end
        clear_cc(w)
        assert(not w.state() and not w.docs[log_path]:find("event=error"))
        w.check(delegated)
    end)
end

test("old zone can be replaced without a second ready message",function()
    local w=old_map("ZONE_ENTER_COMPLETE")
    local deadline=w.state().deadline
    w.fire("ZONE_ENTER_COMPLETE")
    w.tick()
    w.fire("GAME_START_3SEC")
    w.tick()
    assert(w.state().deadline==deadline)
    w.map=K
    w.tick()
    local log=w.docs[log_path]
    local _,waits=log:gsub("event=map_wait ","")
    assert(waits==1 and log:find("event=done") and not w.state())
    w.check(stone)
end)

test("a stale field cannot renew the original timeout or produce a second request",function()
    local w=old_map("GAME_START_3SEC")
    w.tick(34)
    w.click("city")
    w.tick(1)
    assert(not w.state() and w.docs[log_path]:find("event=timeout"))
    w.enter(K)
    assert(not w.docs[log_path]:find("event=done"))
    w.check(stone)
end)

test("a real wrong map or changed character still stops direct travel",function()
    for _,change in ipairs({"unexpected","character"}) do
        local w=old_map("ZONE_ENTER_COMPLETE")
        if change=="character" then w.cid="2222222" else w.map="unexpected" end
        w.tick()
        assert(not w.state())
        w.enter(K)
        assert(not w.docs[log_path]:find("event=done"))
        w.check(stone)
    end
end)

test("a late ready signal in the old raid does not end barrack tracking",function()
    local w=raid(1)
    log_on(w)
    w.click("city")
    w.finish()
    w.open()
    w.fire("GAME_START_3SEC")
    w.tick()
    assert(w.state() and not w.state().loaded)
    w.map=K
    w.fire("GAME_START")
    w.fire("ZONE_ENTER_COMPLETE")
    w.tick()
    assert(w.state().cc_wait)
    clear_cc(w)
    w.check("Barrack,leave")
    local log=w.docs[log_path]
    assert(log:find("event=map_wait") and log:find("event=cc_cleared") and log:find("event=done"))
end)

print("PASS QuickTravel "..count.." cases • "..(native and "client Lua" or "mock")..(nexus and " + Instant CC" or ""))
