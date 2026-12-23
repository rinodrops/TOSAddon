-- QuickTravel 0.2.3. Only explicit input creates a trip.
local root = "../addons/quicktravel/"
local towns = {"c_Klaipe", "c_orsha", "c_fedimian"}
local items = {
    c_Klaipe = {"EscapeStone_Klaipeda", "Scroll_Warp_Klaipe"},
    c_orsha = {"EscapeStone_Orsha", "Scroll_Warp_Orsha"},
    c_fedimian = {"EscapeStone_Fedimian", "Scroll_Warp_Fedimian"}
}
local wanted = {}
for _, pair in pairs(items) do
    for _, key in ipairs(pair) do wanted[key] = true end
end

local jp, bar, layout, prefs, owner, cache, location, previous
local trip, menu, notice, paused, boot, last_click, last_settings
local reports={}
local events, inventory_dirty, needs_draw = {}, true, true
local serial, exit_until = 0, 0
local pressed, hover, retry_at, failures = nil, nil, 0, 0
local function t(ja, en) return jp and ja or en end
local function now() return imcTime.GetAppTime() end
local function note(text, seconds)
    notice = text and {text=text, until_time=now()+(seconds or 4)}
    needs_draw = true
end
local function translated(name)
    return dictionary.ReplaceDicIDInCompStr(tostring(name or ""))
end
local function map_text(map)
    local cls = GetClass("Map", map)
    local name = cls and TryGetProp(cls, "Name", nil)
    if name and dic and dic.getTranslatedStr then name = dic.getTranslatedStr(name) end
    return name or map
end
local function town(map)
    for _, name in ipairs(towns) do if name == map then return true end end
    return false
end
local function snapshot()
    local me = session.GetMySession()
    local cid = me and tostring(me:GetCID())
    local map, ch = session.GetMapName(), tonumber(session.loginInfo.GetChannel())
    if not cid or not cid:match("^%d+$") or cid=="0" then return nil,"no_session" end
    if not map or map=="None" or not map:match("^[%w_%-]+$") then return nil,"no_map" end
    if not ch or ch<0 or ch%1~=0 then return nil,"no_channel",{map=map} end
    return {cid=cid, map=map, ch=ch}
end
local function nexus()
    return ADDONS and ADDONS.yomae and ADDONS.yomae._NEXUS_ADDONS
end
local function cc_info()
    local nx = nexus()
    local enabled = nx and nx.settings and nx.settings.instant_cc
    local api = _G["INSTANTCC_DO_CC"]
    if enabled and enabled.use == 1 and type(api) == "function" and api == _G["Instant_cc_do_cc"] then
        return "ON", nx
    end
    if not api and not _G["INSTANTCC_APPS_TRY_MOVE_BARRACK"] then
        if enabled and enabled.use == 0 then return "OFF", nx end
        if not nx and not _G["INSTANTCC_ON_INIT"] then return "--" end
    end
    return "?", nx
end
local function cc_reservation()
    local nx = nexus()
    return nx and nx.instant_cc and nx.instant_cc.do_cc
end
local function queued() return cc_reservation()~=nil end
local function layer_for(nx, cid)
    -- Require the live barrack layer and the matching Nexus roster entry to agree.
    local layer = tonumber(_G["current_layer"])
    if not layer or layer < 1 or layer % 1 ~= 0 then return nil,"no_layer" end
    if not nx or not nx.instant_cc or layer ~= tonumber(nx.instant_cc.layer) then
        return nil,"layer_mismatch"
    end
    local roster = nx.instant_cc_settings and nx.instant_cc_settings.characters
    for _, pc in pairs(roster or {}) do
        if tostring(pc.cid) == cid and tonumber(pc.layer) == layer then return layer end
    end
    return nil,"roster_mismatch"
end
local function native_layer(cid)
    -- The client account lists the current layer, even without a Nexus character cache.
    local layer = tonumber(_G.current_layer)
    if not layer or layer < 1 or layer % 1 ~= 0 then return nil,"no_layer" end
    local account = session.barrack.GetMyAccount()
    if not account then return nil,"no_account" end
    for i = 0, account:GetPCCount()-1 do
        local pc = account:GetPCByIndex(i)
        if pc and tostring(pc:GetCID()) == cid then return layer end
    end
    return nil,"roster_mismatch"
end

local function read(file)
    local f = io.open(root .. file, "r")
    if not f then return {} end
    local raw = f:read(131073)
    f:close()
    if raw and #raw <= 131072 then
        local ok, obj = pcall(function() return require("json_imc").decode(raw) end)
        if ok and type(obj) == "table" then return obj end
    end
    return {}
end

local function save(shared)
    local name = shared and "layout.json" or owner .. ".json"
    local ok = pcall(function()
        local buf = require("json_imc").encode(shared and layout or prefs)
        local f = assert(io.open(root .. name, "w"))
        local written = f:write(buf)
        assert(f:close() and written)
    end)
    if not ok then
        note(t("設定を保存できません　addons/quicktravel/", "Cannot save to addons/quicktravel/"), 7)
    end
end

-- A reload can display an interrupted trip, but can never authorize an action.
local function report(j,active)
    reports[j.cid]=active and {goal=j.target,at=os.time(),attempt=j.number} or {}
end
local function flush_reports()
    for cid,value in pairs(reports) do
        reports[cid]=nil
        local f=io.open(root.."last_"..cid..".json","w")
        if f then
            f:write(require("json_imc").encode(value))
            f:close()
        end
    end
end

local function read_layout()
    local l=read("layout.json")
    local size=tonumber(l.ui_scale)
    layout={x=tonumber(l.x) or 16,y=tonumber(l.y) or 378,lock=l.lock==true,
        ui_scale=(size==100 or size==130) and size or 115}
    if type(l.log)=="boolean" then layout.log=l.log end
end
local function config(cid)
    read_layout()
    local p = read(cid..".json")
    prefs = {home=town(p.home) and p.home or towns[1], pins={}, channels={}, log=p.log==true,
        star=p.star~=false, city=p.city~=false, guild=p.guild==true}
    if not (prefs.star or prefs.city or prefs.guild) then prefs.city=true end
    if type(p.channels)=="table" then
        for key, n in pairs(p.channels) do
            if type(n)=="number" and n>=1 and n<=99 and n%1==0 then prefs.channels[key]=n end
        end
    end
    if type(p.pins)=="table" then
        for key, v in pairs(p.pins) do
            if type(key)=="string" and key:match("^q%d+$") and type(v)=="table"
                and type(v.map)=="string" and type(v.npc)=="string" then
                prefs.pins[key]={map=v.map, npc=v.npc}
            end
        end
    end
    if prefs.pins[p.default] then prefs.default=p.default end
end

local function logging()
    if layout and layout.log~=nil then return layout.log end
    return prefs and prefs.log==true
end

-- Only an explicit travel action or a recent interruption can own a journal entry.
local function trace(event,detail,attempt)
    local j=attempt or trip
    if not j or not logging() then return end
    local s=j.snapshot or location or {}
    local elapsed=math.max(0,math.floor(1000*(now()-(j.start or now()))+0.5))
    local target=tostring(j.target or "-"):match("^[%w_%-]+$") or "-"
    local row=string.format("%d id=%s ms=%d event=%s map=%s ch=%d goal=%s target=%s route=%s requests=%d phase=%s %s\n",
        os.time(),j.number or "-",elapsed,event,s.map or "-",(s.ch or -1)+1,j.key or "-",target,
        j.route or "-",j.count or 0,j.phase or "input",detail or "")
    events[#events+1]=row
end
local function append_log()
    local f=io.open(root.."travel.log","a")
    if not f then return false end
    local ok,written=pcall(f.write,f,table.concat(events))
    return f:close() and ok and written
end
local function flush(force)
    -- A broken journal must never abort a client callback or retry a travel request.
    if next(reports) then pcall(flush_reports) end
    if #events==0 or (not force and now()<retry_at and #events<128) then return end
    local ok,written=pcall(append_log)
    if ok and written then
        events,failures,retry_at={},0,0
    else
        failures=failures+1
        retry_at=now()+1
        if failures>=3 or #events>=128 then
            events,failures,retry_at={},0,0
            local message=t("移動ログを保存できません","Cannot save travel log")
            note(message,6)
            if ui.SysMsg then pcall(ui.SysMsg,message) end
        end
    end
end

local function quest_key(id) return "q"..id end
local function quest_id(key) return tonumber(key:match("^q(%d+)$")) end
local function own_quests(pc)
    return pc and GetSessionObject(pc,"ssn_klapeda") and GET_QUESTINFO_PC_FID()==0 and g_questCheckFunc==nil
end
local function target(q, pc)
    if not q or q.ClassName=="None" then return end
    local state=SCR_QUEST_CHECK_Q(pc,q.ClassName)
    if state~="POSSIBLE" and state~="PROGRESS" and state~="SUCCESS" then return end
    local stage=GET_QUEST_NPC_STATE(q,state,pc)
    if not stage then return end
    local dest, npc=q[stage.."Map"], q[stage.."NPC"]
    if not dest or dest=="None" or not npc or npc=="None" then return end
    local prop=geMapTable.GetMapProp(dest)
    local spawn=prop and prop:GetNPCPropByDialog(npc)
    local points=spawn and spawn.GenList
    if not points or points:Count()==0 then return end
    local point=points:Element(0)
    local map=prop:GetClassName()
    if not map or map=="None" then return end
    return {id=q.ClassID, key=quest_key(q.ClassID), map=map, npc=npc,
        label=translated(q.Name), x=point and point.x, y=point and point.y, z=point and point.z}
end
local function same(a,b)
    return a and b and a.map==b.map and a.npc==b.npc
end
local function remember(key, row)
    local old=cache.rows[key]
    if old and items[old.map] then cache.cities[old.map][key]=nil end
    cache.rows[key]=row
    if row and items[row.map] then cache.cities[row.map][key]=true end
    if (old and items[old.map] or row and items[row.map]) and not same(row,old) then
        cache.save_routes=cache.complete
    end
    if old or row then needs_draw=true end
end
local function refresh_key(key, pc)
    local q=GetClassByType("QuestProgressCheck",quest_id(key))
    local ok,row=pcall(target,q,pc)
    if not ok then row=nil end
    remember(key,row)
    cache.pending[key]=nil
    if not ok then trace("quest_read_failed", "key="..key) end
    return row,ok
end
local function reset_cache()
    cache={rows={}, cities={}, pending={}, nexts={}, index=0, complete=false, bag={}}
    for _, map in ipairs(towns) do cache.cities[map]={} end
    for key in pairs(prefs.pins) do cache.pending[key]=true end
    local known=read("town_routes_"..owner..".json")
    for key in pairs(known) do
        if type(key)=="string" and quest_id(key) then cache.pending[key]=true end
    end
    inventory_dirty=true
end
local function changed(msg, arg, n)
    if not cache then return end
    local q
    if msg=="SESSIONOBJ_QUEST_ADD" then
        local so=session.GetSessionObject(tonumber(n) or 0)
        local obj=so and GetIES(so:GetIESObject())
        local name=obj and TryGetProp(obj,"QuestName","None")
        if name and name~="None" then q=GetClass("QuestProgressCheck",name) end
    elseif msg=="QUEST_UPDATE" or msg=="QUEST_UPDATE_" or msg=="GET_NEW_QUEST" or msg=="QUEST_ABANDON_CONFIRM" then
        q=GetClassByType("QuestProgressCheck",tonumber(n) or 0)
    elseif arg and arg~="" then
        q=GetClass("QuestProgressCheck",arg)
    end
    if q then
        cache.pending[quest_key(q.ClassID)]=true
        for key in pairs(cache.nexts[q.ClassName] or {}) do cache.pending[key]=true end
    end
    if not q or not cache.complete or msg=="QUEST_DELETED" then
        cache.reconcile=now()+0.35
    end
end
local function scan(pc)
    if not own_quests(pc) then return end
    local c=cache
    local budget=48
    while budget>0 and next(c.pending) do
        refresh_key(next(c.pending),pc)
        budget=budget-1
    end
    if c.reconcile and now()>=c.reconcile and c.complete then
        c.complete,c.index,c.reconcile=false,0,nil
    end
    if c.complete then return end
    local list,count=GetClassList("QuestProgressCheck")
    if not list or not count or count<1 then return end
    while c.index<count and budget>0 do
        local q=GetClassByIndexFromList(list,c.index)
        c.index,budget=c.index+1,budget-1
        if q and q.ClassName~="None" then
            local key=quest_key(q.ClassID)
            if not c.indexed then
                for i=1,4 do
                    local name=TryGetProp(q,"QuestName"..i,"None")
                    if name and name~="None" and name~="" then
                        c.nexts[name]=c.nexts[name] or {}
                        c.nexts[name][key]=true
                    end
                end
            end
            -- Resolve against the live state, never merge an older snapshot.
            refresh_key(key,pc)
        end
    end
    if c.index>=count then
        c.complete,c.indexed,needs_draw=true,true,true
        c.save_routes=true
    end
end

local function save_routes()
    local routes={}
    for _, keys in pairs(cache.cities) do
        for key in pairs(keys) do routes[key]=true end
    end
    local bytes=require("json_imc").encode(routes)
    if cache.last_routes~=bytes then
        local f=io.open(root.."town_routes_"..owner..".json","w")
        if f then f:write(bytes) f:close() end
        cache.last_routes=bytes
    end
    cache.save_routes=false
end

local function inventory()
    local bag=session.GetInvItemList()
    local ids=bag and bag:GetGuidList()
    if not ids then return end
    local index={}
    for i=0,ids:Count()-1 do
        local guid=ids:Get(i)
        local inv=session.GetInvItemByGuid(guid)
        local raw=inv and inv:GetObject()
        local obj=raw and GetIES(raw)
        local name=obj and obj.ClassName
        if wanted[name] then
            index[name]=index[name] or {}
            table.insert(index[name],guid)
        end
    end
    cache.bag, inventory_dirty, needs_draw=index,false,true
end
local function stack(key,pc)
    local row
    for _,id in ipairs(cache.bag[key] or {}) do
        local inv=session.GetInvItemByGuid(id)
        local raw=inv and inv:GetObject()
        local obj=raw and GetIES(raw)
        if obj and obj.ClassName==key and inv.count>0 and inv.isLockState~=true and inv.isLockState~=1
            and (not IS_LIFETIME_OVER or IS_LIFETIME_OVER(obj)~=1)
            and (tonumber(TryGetProp(obj,"ItemLifeTimeOver",0)) or 0)<=0
            and (not IsPVPServer or IsPVPServer(pc)~=1 or TryGetProp(obj,"PVPMap")=="YES")
            and item.GetCoolDown(inv.type)==0 then
            row=row or {id=id, name=translated(obj.Name), count=0, class=key}
            row.count=row.count+inv.count
        end
    end
    return row
end

local function visible(name)
    local f=ui.GetFrame(name)
    return f and f:IsVisible()==1
end
local function battle()
    local pc=GetMyPCObject()
    if pc then return tonumber(IsBattleState(pc)) end
end
local function busy()
    if queued() then return "cc_pending" end
    if ui.CheckHoldedUI()==true then return "ui_held" end
    if BEING_TRADING_STATE and BEING_TRADING_STATE()==true then return "trading" end
    if visible("expireditem_alert") then return "warning_open" end
    if visible("gameexitpopup") or now()<exit_until then return "exit_pending" end
end
local function warp_flags(s,pc)
    local map=GetClass("Map",s.map)
    if not map or session.colonywar.GetIsColonyWarMap() or session.IsAutoChallengeMap()
        or session.IsSoloChallengeMap() or session.IsWarpDisabledRaidMap() or IsInstrumentState(pc)=="YES" then
        return false,false
    end
    local keywords=TryGetProp(map,"Keyword","None")
    if keywords:find("WeeklyBossMap",1,true) or keywords:find("MythicMap",1,true) then return false,false end
    local quest=map.Type~="MISSION" and world.GetLayer()==0 and GetLayer(pc)==0
        and s.map~="d_prison_62_1_event" and not control.IsRestSit() and GetExProp(pc,"SVIRTI_BUFF_CAST_C")<=0
    local bag=ENABLE_WARP_CHECK(pc)==true
    for _, name in ipairs({"WEEKLY_BOSS_RAID_BUFF","Event_Penalty","PVP_MINE_BUFF1","PVP_MINE_BUFF2"}) do
        if IsBuffApplied(pc,name)=="YES" then bag=false end
    end
    return quest,bag
end
local function provider(cid)
    if queued() then return nil,nil,"cc_pending" end
    if type(RUN_GAMEEXIT_TIMER)~="function" or type(BARRACK_START_FRAME_OPEN)~="function" then
        return nil,nil,"missing_exit_api"
    end
    local mode,nx=cc_info()
    if mode=="ON" then return mode,layer_for(nx,cid) end
    if mode=="?" then return mode,nil,"unknown_cc" end
    if type(APPS_TRY_MOVE_BARRACK)~="function" or type(BARRACK_TO_GAME)~="function" then
        return mode,nil,"missing_native_api"
    end
    return mode,native_layer(cid)
end

-- A general warp check can pass in a raid even when a town stone has no effect.
-- A map name alone can only offer a choice, never authorize an exit.
local function town_raid(map)
    if town(map) then return end
    local hint=map:lower():match("^raid_") and "name_hint"
    local mg=session.mgame
    local game=mg and mg.GetCurrentMGameName and mg.GetCurrentMGameName()
    if game and game~="" and game~="None" and GetClassByStrProp then
        local content=GetClassByStrProp("Indun","MGame",game)
        local kind=content and TryGetProp(content,"DungeonType","None")
        if kind=="Raid" then return "raid_content" end
        if kind and kind~="" and kind~="None" then return hint end
    end
    if IsRaidMap and IsRaidMap()==1 then return "raid_map" end
    if IsRaidField and IsRaidField()==1 then return "raid_field" end
    return hint
end

-- A normal field usually resumes in place. Do not log out just because a
-- quest failed to resolve. The explicit diagnostic path can test new content.
local function exit_candidate(map)
    if town(map) then return false end
    local world_info=session.world
    if session.IsWarpDisabledRaidMap() then return "warp_disabled" end
    if session.IsMissionMap and session.IsMissionMap() then return "mission" end
    if world_info and world_info.IsDungeon and world_info.IsDungeon() then return "dungeon" end
    if world_info and world_info.IsIntegrateIndunServer and world_info.IsIntegrateIndunServer() then return "indun" end
    if IsRaidField and IsRaidField()==1 then return "raid_field" end
    if IsRaidMap and IsRaidMap()==1 then return "raid_map" end
    if session.IsAutoChallengeMap() or session.IsSoloChallengeMap() then return "challenge" end
end
local function guild_list()
    local out = {}
    local list, count = GetClassList("GuildEvent")
    if not list then return out end
    for i = 0, count - 1 do
        local cls = GetClassByIndexFromList(list, i)
        if cls and TryGetProp(cls, "GuildLv", 0) > 0 and TryGetProp(cls, "TabIndex", -1) == 2 then
            local target = TryGetProp(cls, "StartMap", "None")
            if target ~= "None" and GetClass("Map", target) then
                table.insert(out, {id=cls.ClassID, map=target, level=cls.GuildLv, boss=cls.BossName})
            end
        end
    end
    return out
end
local function guild_allowed(job)
    local guild = GetMyGuildObject()
    if not guild then return false end
    for _, row in ipairs(guild_list()) do
        if row.id == job.event and row.map == job.target then
            return TryGetProp(guild, "Level", 0) >= row.level
        end
    end
    return false
end


local function channel_open(index)
    if battle()~=0 or busy() then return false end
    local zone=session.serverState.GetMap()
    if not zone or zone.pcCount==-1 or (zone.NeedToCheckUpdate and zone:NeedToCheckUpdate()) then return end
    if zone.GetZoneInstCount and index>=zone:GetZoneInstCount() then return false end
    local inst=session.serverState.GetZoneInst(index)
    if not inst or inst.pcCount==-1 or tonumber(inst.channel)~=index then return false end
    if inst.mapID and tonumber(inst.mapID)~=tonumber(session.GetMapID()) then return end
    local pc=GetMyPCObject()
    return not session.colonywar.GetIsColonyWarMap() and IS_ARCHEOLOGY_DUNGEON_BUFF_APPLIED(pc)~=1
        and IS_BOUNTY_BATTLE_BUFF_APPLIED(pc)~=1 and IS_JUMP_MAP_BUFF_APPLIED(pc)~=1
        and type(SELECT_ZONE_MOVE_CHANNEL)=="function"
end

local function at_goal(s,j)
    if s.map~=j.target then return false end
    if not j.point then return true end
    local p=j.point
    if not (p.x and p.y and p.z) then return false end
    local distance=info.GetDestPosDistance(p.x,p.y,p.z,session.GetMyHandle())
    return distance and distance>=0 and distance<=35
end
local function current(j)
    local s=snapshot()
    if s and j.cid==s.cid and j.from==s.map and j.ch==s.ch and not paused then return s end
end
local function route(j,s,preview)
    local pc=GetMyPCObject()
    if not pc or s.cid~=owner then return "loading" end
    if j.point then
        if not own_quests(pc) then return "loading" end
        local row=preview and cache.rows[j.key] or refresh_key(j.key,pc)
        if not same(j.point,row) then return "changed" end
        j.point=row
    end
    if at_goal(s,j) then return "arrived" end
    local reason=busy()
    if reason then
        if not preview then trace("blocked","reason="..reason) end
        return "busy"
    end
    if j.event then
        if guild_allowed(j) and type(MOVE_GUILD_EVENT_RUN)=="function" then return "meeting" end
        return "blocked"
    end
    local q_ok,item_ok=warp_flags(s,pc)
    local fight=battle()
    local raid=not j.point and not j.returned and not j.force and town(j.key) and town_raid(s.map)
    if not preview then
        trace("availability","quest_allowed="..tostring(q_ok).." items_allowed="..tostring(item_ok)
            .." indexed="..tostring(cache.complete).." onward="..tostring(j.returned==true)
            .." cc="..cc_info().." battle="..tostring(fight).." inventory_pending="..tostring(inventory_dirty)
            .." raid="..(raid or "none"))
    end
    if j.force then
        local mode,layer,why=provider(s.cid)
        if not preview then trace("forced_exit","selector="..(why or "ready")) end
        if layer then return "barrack",mode,layer end
        return "unavailable"
    end
    if q_ok and not raid then
        if not own_quests(pc) then return "loading" end
        if j.point then return "quest",j.point.id end
        local keys={}
        for key in pairs(cache.cities[j.target]) do keys[#keys+1]=key end
        table.sort(keys)
        for _,key in ipairs(keys) do
            local row=preview and cache.rows[key] or refresh_key(key,pc)
            if row and row.map==j.target then return "quest",row.id end
        end
    end
    local pair=items[j.target]
    local scroll
    if item_ok and pair and not j.point and (not raid or fight==1) then
        if inventory_dirty then return "loading" end
        local stone=not raid and stack(pair[1],pc)
        if stone then return "stone",stone end
        scroll=stack(pair[2],pc)
    end
    -- Wait for the index only where a quest can be a candidate.
    if q_ok and not raid and not j.point and (not cache.complete or next(cache.pending) or cache.reconcile) then
        return "loading"
    end
    local mode,layer,why
    local can_exit=raid or (not j.returned and exit_candidate(s.map))
    if can_exit then mode,layer,why=provider(s.cid) end
    if not preview then
        trace("fallback","can_exit="..tostring(not not can_exit).." map_kind="..(can_exit or "none")
            .." selector="..(why or (layer and "ready" or "skipped")).." scroll="..tostring(scroll~=nil))
    end
    if scroll and (fight==1 or not layer) then return "scroll",scroll,layer end
    if layer and raid=="name_hint" then return "confirm_exit",mode,layer end
    if layer then return "barrack",mode,layer end
    if can_exit then return "unavailable" end
    return "blocked"
end

local function description(route)
    local words={
        quest=t("クエスト","Quest"), stone=t("帰還石","Stone"), scroll=t("呪文書・要確認","Scroll • confirm"),
        barrack=t("バラック経由","Barrack"), meeting=t("集合場所","Meeting map"),
        confirm_exit=t("退場・要確認","Exit • confirm"), channel=t("ch変更","Channel change"),
        arrived=t("到着済み","Already there"), busy=t("操作中","Busy"), blocked=t("利用不可","Unavailable"),
        loading=t("候補を確認中","Checking routes"), changed=t("ピンを再確認","Review pin"),
        unavailable=t("所属階・CC を確認","Check layer / CC")
    }
    return words[route] or t("未確認","Unknown")
end
local function close()
    menu,hover,pressed=nil,nil,nil
    local f=ui.GetFrame("quicktravel_menu")
    if f then f:ShowWindow(0) end
end
local function restore(j)
    for key,h in pairs(j.hooks or {}) do
        if _G[key]==h.wrapper then _G[key]=h.original end
    end
    j.hooks=nil
end
local function finish(reason,text,seconds)
    if trip then
        trace(reason)
        if trip.count>0 then report(trip,false) end
        restore(trip)
        if trip.mode=="ON" and queued() then
            trace("cc_pending")
            text=t("Instant CC に予約が残っています。再操作に注意","Instant CC selection pending. Check before retrying.")
        end
    end
    trip=nil
    close()
    note(text,seconds)
end
local function stop(reason)
    finish(reason,t("移動を中止しました","Travel stopped"))
end
local function guarded(fn,...)
    local ok,result=pcall(fn,...)
    if ok then return result end
    local line=tostring(result):match(":(%d+):") or "unknown"
    pcall(trace,"error","line="..line)
    if trip then restore(trip) trip=nil end
    menu=nil
    pcall(close)
    note(t("処理を中止しました　行 ","Stopped at line ")..line)
    return nil
end
local function mark_request(j,kind)
    j.loaded,j.map_wait=false,nil
    j.route,j.count,j.deadline=kind,j.count+1,now()+35
    report(j,true)
    trace("request","battle="..tostring(battle()))
end

-- The active request is memory-only. A warning can delay the native timer.
local function valid_cc(j)
    local reason
    if j~=trip or now()>j.deadline then reason="expired"
    elseif cc_info()~=j.mode then reason="cc_changed"
    elseif j.mode~="ON" then
        if queued() then reason="cc_pending" end
    else
        local r=cc_reservation()
        if type(r)~="table" then reason="reservation_missing"
        elseif tostring(r.cid)~=j.cid then reason="character_mismatch"
        elseif tonumber(r.layer)~=j.layer then reason="layer_mismatch" end
    end
    if reason then trace("cc_invalid","reason="..reason) end
    return not reason
end
local function select_character()
    local j=trip
    if not j or j.phase~="select" then return 0 end
    if not valid_cc(j) or j.mode=="ON" then stop("selector_changed") return 0 end
    local frame=ui.GetFrame("barrack_gamestart")
    if not frame or frame:IsVisible()~=1 then stop("barrack_closed") return 0 end
    if not j.layer_sent then
        j.layer_sent=true
        trace("layer")
        barrack.SelectBarrackLayer(j.layer)
        return 1
    end
    local pc=barrack.GetBarrackPCInfoByCID(j.cid)
    if not pc then return 1 end
    if pc.GetCID and tostring(pc:GetCID())~=j.cid then stop("roster_mismatch") return 0 end
    if not j.selected then
        j.selected=true
        trace("select")
        barrack.SelectCharacterByCID(j.cid)
        return 1
    end
    local selected=barrack.GetGameStartAccount()
    if not selected then return 1 end
    if tostring(selected:GetCID())~=j.cid then stop("wrong_selection") return 0 end
    if not selected:GetApc() then return 1 end
    restore(j)
    j.phase,j.deadline="return",now()+150
    trace("game_start_request")
    flush(true)
    BARRACK_TO_GAME()
    return 0
end
function QUICKTRAVEL_SELECT()
    return guarded(select_character) or 0
end
local function opened(j)
    if j.phase=="select" or j.phase=="return" then return end
    if not valid_cc(j) or j.phase~="leaving" then stop("unverified_barrack") return end
    trace("barrack_open")
    if j.mode=="ON" then
        -- Only this exact selection is allowed to outlive zone entry.
        j.reservation=cc_reservation()
        restore(j)
        j.phase,j.deadline="return",now()+150
    else
        local f=ui.GetFrame("barrack_gamestart")
        if not f then stop("barrack_missing") return end
        j.phase,j.deadline="select",now()+35
        f:RunUpdateScript("QUICKTRAVEL_SELECT",0.2)
    end
    flush(true)
end
local function exit_event(j,msg,reason,value)
    if not j or j.phase~="exit" or not j.timer then return end
    if j.in_timer then
        j.early[#j.early+1]={msg,reason,value}
        return
    end
    local frame=ui.GetFrame("gameexitpopup")
    if not frame or frame:GetUserValue("EXIT_TYPE")~="Barrack" or not valid_cc(j) then
        stop("exit_mismatch")
        return
    end
    local fight=tostring(battle())
    if msg=="GAMEEXIT_TIMER_END" then
        trace("exit_end","type=Barrack battle="..fight)
        j.phase,j.deadline="leaving",now()+35
        flush(true)
        note(t("バラックへ移動中","Leaving for barrack"))
        return
    end
    local seconds=tonumber(value)
    local kind=({InBattle=true,InColonyWar=true,WeeklyBoss=true,None=true})[reason] and reason or "unknown"
    trace("exit_wait","type=Barrack reason="..kind.." seconds="..tostring(seconds).." battle="..fight)
    if seconds and seconds>=0 then
        note(t("バラック移動まで あと","Barrack in ")..math.ceil(seconds)..t("秒"," s"),35)
    else
        note(t("退場待ち","Waiting for departure"),35)
    end
end

local function observe(j,key,before,after)
    local original=_G[key]
    if type(original)~="function" then return end
    local function wrapper(...)
        if j==trip and before then guarded(before,j,...) end
        local result=original(...)
        if j==trip and after then guarded(after,j,...) end
        return result
    end
    j.hooks[key]={original=original,wrapper=wrapper}
    _G[key]=wrapper
end
local function begin_timer(j,kind)
    if j.timer or j.phase~="exit" or kind~="Barrack" or not valid_cc(j)
        or not (j.dispatch or (j.confirming and j.warning and visible("expireditem_alert") and current(j))) then
        stop("another_exit")
        return
    end
    j.timer,j.in_timer,j.early,j.deadline=true,true,{},now()+35
    trace("timer_requested")
end
local function timer_sent(j)
    j.in_timer=false
    for _,row in ipairs(j.early) do
        if trip==j then exit_event(j,row[1],row[2],row[3]) end
    end
    j.early=nil
end
local function cancel_exit()
    stop("exit_canceled")
    flush(true)
end
local function confirm_warning(j)
    j.confirming=j.warning and current(j)~=nil
    trace("warning_confirm","valid="..tostring(j.confirming==true))
end
local function end_warning(j)
    j.confirming=false
end
local function depart(j,mode,layer)
    local actual,floor,why=provider(j.cid)
    if actual~=mode or not layer or floor~=layer or not current(j) or busy() then
        trace("provider_recheck","reason="..(why or busy() or "state_changed"))
        stop("provider_changed")
        return
    end
    j.phase,j.mode,j.layer,j.hooks="exit",mode,layer,{}
    observe(j,"RUN_GAMEEXIT_TIMER",begin_timer,timer_sent)
    observe(j,"GAMEEXIT_TIMER_CANCEL",cancel_exit)
    observe(j,"EXPIREDITEM_ALERT_CANCEL_BTN",cancel_exit)
    observe(j,"EXPIREDITEM_ALERT_OK_BTN",confirm_warning,end_warning)
    observe(j,"Indun_list_viewer_EXPIREDITEM_ALERT_OK_BTN",confirm_warning,end_warning)
    observe(j,"BARRACK_START_FRAME_OPEN",nil,opened)
    mark_request(j,"barrack")
    trace("provider","cc="..mode.." layer="..layer)
    note(t("バラックへの退場待ち","Waiting for barrack departure"),35)
    j.dispatch=true
    if mode=="ON" then
        INSTANTCC_DO_CC(j.cid,j.layer)
    else
        APPS_TRY_MOVE_BARRACK()
    end
    j.dispatch=false
    if j==trip and not j.timer then
        j.warning=visible("expireditem_alert")
        if j.warning then trace("warning_open") else stop("exit_not_started") end
    end
    flush(true)
end

local function move_channel(j)
    local s=current(j)
    if not s or not at_goal(s,j) or s.ch==j.index or not channel_open(j.index)
        or (j.event and not guild_allowed(j)) then
        finish("channel_skipped",t("到着・ch変更見送り","Arrived • channel unchanged"))
        return
    end
    close()
    j.phase="channel"
    mark_request(j,"channel")
    note(t("ch変更を確認中","Checking channel change"))
    SELECT_ZONE_MOVE_CHANNEL(j.index,j.index)
end
local function arrived(j,s)
    trace("arrived","same=true")
    local ch=j.event and 1 or prefs.channels[j.key]
    trace("arrival_channel","wanted="..tostring(ch or "none").." battle="..tostring(battle()))
    if not ch or s.ch==ch-1 or battle()~=0 then
        finish("done",t("到着　","Arrived  ")..map_text(s.map).."  "..(s.ch+1).."ch")
        return
    end
    j.from,j.ch,j.phase,j.index,j.deadline=s.map,s.ch,"traffic",ch-1,now()+3
    if app and app.RequestChannelTraffics then app.RequestChannelTraffics() end
    note(t("到着・chを確認中","Arrived • checking channels"))
end
local function advance_channel(j)
    local available=channel_open(j.index)
    if available==nil and now()<j.deadline then return end
    if not available or not current(j) then
        finish("channel_skipped",t("到着・ch変更見送り","Arrived • channel unchanged"))
    elseif j.event then
        j.phase,j.deadline="offer",now()+15
        menu={kind="offer"}
        needs_draw=true
        note(nil)
    else
        move_channel(j)
    end
end

local function send_item(j,row,kind)
    local current_row=stack(row.class,GetMyPCObject())
    local inv=session.GetInvItemByGuid(row.id)
    if not current_row or current_row.id~=row.id or current_row.count~=row.count or not inv
        or not current(j) or busy() then
        stop("inventory_changed")
        return
    end
    close()
    j.phase="direct"
    mark_request(j,kind)
    note(t("移動要求済み","Travel requested"))
    INV_ICON_USE(inv)
end
local function dispatch(j,s)
    local kind,arg,extra=route(j,s,false)
    trace("decision","choice="..kind.." battle="..tostring(battle()))
    if kind=="arrived" then
        arrived(j,s)
    elseif kind=="barrack" then
        depart(j,arg,extra)
    elseif kind=="quest" then
        j.phase="direct"
        mark_request(j,kind)
        note(t("移動要求済み","Travel requested"))
        QUESTION_QUEST_WARP(bar,nil,"",arg)
    elseif kind=="stone" then
        send_item(j,arg,kind)
    elseif kind=="scroll" or kind=="meeting" or kind=="confirm_exit" then
        j.phase,j.deadline=kind,now()+35
        if kind=="scroll" then j.item,j.alternative=arg,extra end
        if kind=="confirm_exit" then j.exit_mode,j.exit_layer=arg,extra end
        trace("prompt","kind="..kind)
        menu={kind=kind}
        needs_draw=true
        note(nil)
    elseif kind=="loading" and j.returned then
        j.phase="resolve"
        note(t("復帰・候補を確認中","Returned • checking routes"))
    else
        finish(kind,queued() and t("Instant CC の予約を確認してください","Check pending Instant CC selection")
            or description(kind))
    end
end
local function confirm(action)
    local j=trip
    if not j or not menu or menu.kind~=j.phase then return end
    local s=current(j)
    if not s or now()>j.deadline or busy() or at_goal(s,j) and j.phase~="offer" then
        stop("prompt_changed")
        return
    end
    if j.phase=="offer" and action=="channel" then move_channel(j) return end
    if j.phase=="confirm_exit" and action=="barrack" then
        if j.returned or not town_raid(s.map) then stop("raid_changed") return end
        close()
        depart(j,j.exit_mode,j.exit_layer)
    elseif j.phase=="meeting" and action=="meeting" and guild_allowed(j) then
        close()
        j.phase="direct"
        mark_request(j,"meeting")
        note(t("集合場所に移動中","Traveling to meeting map"))
        MOVE_GUILD_EVENT_RUN(j.event)
    elseif j.phase=="scroll" and action=="barrack" and j.alternative and not j.returned then
        close()
        j.force=true
        dispatch(j,s)
    elseif j.phase=="scroll" and action=="spend" then
        local kind,row=route(j,s,false)
        if kind~="scroll" or row.class~=j.item.class or row.id~=j.item.id or row.count~=j.item.count then
            finish("scroll_changed",t("条件が変わりました。再確認してください","Conditions changed. Check again."))
            return
        end
        send_item(j,row,"scroll")
    else
        stop("invalid_choice")
    end
end
local function make_job(key,s,entry)
    local point=prefs.pins[key]
    if not (point or town(key) or entry) then return end
    return {key=key,target=entry and entry.map or point and point.map or key,
        point=point,event=entry and entry.id,cid=s.cid,from=s.map,ch=s.ch,
        expected=previous,start=now(),count=0}
end
local function start(key,source,ignored)
    local s,missing,partial=snapshot()
    serial=serial+1
    local entry=source=="list" and menu and menu.entries and menu.entries[key]
    local id=string.format("%d-%d-%d",os.time(),math.floor(now()*1000),serial)
    local valid=items[key] or key:match("^[qg]%d+$")
    local j={key=valid and key or "-",number=id,start=now(),snapshot=s or partial or {}}
    if not ignored then
        if trip then ignored="active_trip"
        elseif paused or boot or not owner then ignored="loading"
        elseif not s then ignored=missing
        elseif s.cid~=owner then ignored="character_changed"
        elseif not location or location.map~=s.map or location.ch~=s.ch then ignored="location_changed"
        elseif source=="list" and not entry then ignored="stale_row"
        elseif source=="diagnostic" and not (menu and menu.kind=="diag" and items[key]) then ignored="stale_test" end
    end
    local job=not ignored and make_job(key,s,type(entry)=="table" and entry or nil)
    local pin=prefs and prefs.pins[key]
    j.target=job and job.target or items[key] and key or pin and pin.map
    trace("click","source="..source.." cc="..cc_info().." battle="..tostring(s and not paused and battle() or "-"),j)
    if not job then
        trace("ignored","reason="..(ignored or "invalid_target"),j)
        if ignored=="active_trip" and trip.route and not paused and not menu then
            -- Preserve the official countdown and the current request deadline.
            if trip.phase~="exit" or not notice then
                note(description(trip.route)..t("の応答待ち"," • Awaiting response"))
            end
        end
        return
    end
    trip,job.number,job.force=job,id,source=="diagnostic"
    close()
    dispatch(job,s)
end

local function resume(j,s)
    local mode,nx=cc_info()
    local wait=j.cc_wait
    local selection=cc_reservation()
    local pending=selection~=nil
    if j.cid~=s.cid or mode~=j.mode or s.map==j.from
        or (wait and (s.map~=wait.map or s.ch~=wait.ch))
        or (pending and (mode~="ON" or selection~=j.reservation or not valid_cc(j))) then
        trace("return_check","cc="..mode.." pending="..tostring(pending)
            .." same_map="..tostring(s.map==j.from).." same_character="..tostring(j.cid==s.cid))
        stop("return_mismatch")
        return
    end
    if s.map~=j.expected and not at_goal(s,j) then
        finish("unknown_return",map_text(s.map).." → "..map_text(j.target)..t("　再度選択してください"," • select again"),8)
        return
    end
    -- ZONE_ENTER_COMPLETE can precede Instant CC's GAME_START_3SEC cleanup.
    -- Observe the reservation without clearing it or issuing another request.
    if pending then
        if not wait then
            j.cc_wait={map=s.map,ch=s.ch}
            j.deadline=math.min(j.deadline,now()+10)
            trace("cc_wait","same_selection=true")
            note(t("復帰・Instant CC の完了待ち","Returned • Waiting for Instant CC"),10)
        end
        return
    end
    if wait then
        if layer_for(nx,j.cid)~=j.layer then stop("return_layer_changed") return end
        trace("cc_cleared")
    end
    j.cc_wait,j.reservation=nil,nil
    trace("returned","same=true expected="..(j.expected or "-"))
    j.from,j.ch,j.returned,j.force=s.map,s.ch,true,false
    j.deadline=now()+15
    dispatch(j,s)
end

-- Reuse the client's HUD skin. The popup is separate so dragging only moves the bar.
local function frame(name,interactive)
    local f=ui.GetFrame(name) or ui.CreateNewFrame("notice_on_pc",name,0,0,0,0)
    AUTO_CAST(f)
    f:SetSkinName("None")
    f:SetTitleBarSkin("None")
    f:SetGravity(ui.LEFT,ui.TOP)
    f:SetLayerLevel(93)
    f:EnableMove(0)
    f:EnableHitTest(interactive and 1 or 0)
    f:EnableHittestFrame(interactive and 1 or 0)
    for i=0,f:GetChildCount()-1 do f:GetChildByIndex(i):ShowWindow(0) end
    return f
end
local function place(c,x,y,w,h)
    c:SetGravity(ui.LEFT,ui.TOP)
    c:Resize(w,h)
    c:SetMargin(x,y,0,0)
    c:SetOffset(x,y)
end
local function px(n) return math.floor(n*layout.ui_scale/100+0.5) end
local function control_at(f,kind,key,x,y,w,h)
    w,h=px(x+w)-px(x),px(y+h)-px(y)
    x,y=px(x),px(y)
    local c=f:CreateOrGetControl(kind,key,x,y,w,h)
    AUTO_CAST(c)
    place(c,x,y,w,h)
    c:ShowWindow(1)
    return c
end
local function background(f)
    local bg=control_at(f,"groupbox","shade",0,0,20,20)
    bg:EnableDrawFrame(1)
    bg:EnableScrollBar(0)
    bg:EnableHitTest(0)
    bg:SetSkinName("blackbox_op_80")
    return bg
end
local function label(f,key,x,y,w,text,color,size)
    local c=control_at(f,"richtext",key,x,y,w,18)
    c:EnableHitTest(0)
    c:SetText("{ol}{s"..px(size or 13).."}{#"..(color or "FFFFFF").."}"..text)
    c:AdjustFontSizeByWidth(px(w))
end
local function bind(c,action)
    c:SetEventScript(ui.LBUTTONUP,"QUICKTRAVEL_CLICK")
    c:SetEventScriptArgString(ui.LBUTTONUP,action)
    c:SetEventScript(ui.LBUTTONDOWN,"QUICKTRAVEL_PRESS")
    c:SetEventScriptArgString(ui.LBUTTONDOWN,action)
    return c
end
local function button(f,key,x,y,w,text,action,color)
    local b=control_at(f,"button",key,x,y,w,24)
    b:SetSkinName("test_gray_button")
    b:SetText("{ol}{s"..px(12).."}{#"..(color or "FFFFFF").."}"..text)
    return bind(b,action)
end
local function icon(f,key,x,y,w,image,fallback,action,tip)
    local b=control_at(f,"button",key,x,y,w,w)
    b:SetSkinName("None")
    local exists=ui.IsImageExist and ui.IsImageExist(image)
    local n=px(w-6)
    if not exists or exists==0 then
        b:SetText("{ol}{s"..px(15).."}"..fallback)
    else
        b:SetText("{img "..image.." "..n.." "..n.."}")
    end
    b:SetTextTooltip(tip)
    return bind(b,action)
end
function QUICKTRAVEL_ROW_HOVER(_,c,state)
    c:SetSkinName(state=="on" and "context_select" or "None")
end
local function row_at(f,key,x,y,w,h,action)
    local c=control_at(f,"button",key,x,y,w,h)
    c:SetSkinName("None")
    c:EnableTextColorTone(false)
    c:SetText("")
    c:EnableHitTest(1)
    c:SetEventScript(ui.MOUSEON,"QUICKTRAVEL_ROW_HOVER")
    c:SetEventScriptArgString(ui.MOUSEON,"on")
    c:SetEventScript(ui.MOUSEOFF,"QUICKTRAVEL_ROW_HOVER")
    c:SetEventScriptArgString(ui.MOUSEOFF,"off")
    return bind(c,action)
end
local function bounds()
    local w,h=ui.GetClientInitialWidth(),ui.GetClientInitialHeight()
    if FRAME_HUD_SCREEN_BOUNDS then
        local _,width,height=FRAME_HUD_SCREEN_BOUNDS()
        if width and width>0 and height and height>0 then w,h=width,height end
    end
    return w,h
end
local function clamp(x,limit) return math.max(0,math.min(math.floor(x),limit)) end
local function anchor(f,bg,w,h,status)
    w,h=px(w),px(h)
    local width,height=bounds()
    local above,below=bar:GetY(),bar:GetY()+bar:GetHeight()
    local x=clamp(bar:GetX(),width-w)
    local y=below
    if not status and menu and menu.zoom_right then
        x=clamp(menu.zoom_right-w,width-w)
    end
    if status then
        local panel=menu and ui.GetFrame("quicktravel_menu")
        if panel and panel:IsVisible()==1 then
            if panel:GetY()>=below then below=panel:GetY()+panel:GetHeight()
            else above=panel:GetY() end
        end
        y=above>=h and above-h or below
    elseif below+h>height and above>height-below then
        y=above-h
    end
    f:Resize(w,h)
    place(bg,0,0,w,h)
    f:SetPos(x,clamp(y,height-h))
    f:ShowWindow(1)
end
local function draw_bar()
    local x=16
    local grip=control_at(bar,"richtext","grip",0,0,x,32)
    grip:EnableHitTest(0)
    grip:SetText("{ol}{s"..px(12).."}{#9adffd}||")
    for _,spec in ipairs({
        {"star","guild_community_favorite_clicked","★",t("お気に入り","Favorites")},
        {"city","minimap_personal_house",t("街","T"),t("街","Town")},
        {"guild","sysmenu_guild",t("戦","B"),t("封鎖戦","Blockade")}}) do
        local key=spec[1]
        if prefs[key] then
            local tip=spec[4]..t("　右クリックで設定"," • Right-click for settings")
            local b=icon(bar,key,x,1,30,spec[2],spec[3],key,tip)
            b:SetEventScript(ui.RBUTTONDOWN,"QUICKTRAVEL_SETTINGS")
            b:SetEventScript(ui.MOUSEON,"QUICKTRAVEL_HOVER")
            b:SetEventScriptArgString(ui.MOUSEON,key)
            x=x+30
        elseif bar:GetChild(key) then bar:GetChild(key):ShowWindow(0) end
    end
    bar:Resize(px(x),px(32))
    bar:SetLayerLevel(92)
    bar:EnableMove(layout.lock and 0 or 1)
    local w,h=bounds()
    if w>=bar:GetWidth() and h>=bar:GetHeight() and mouse.IsLBtnPressed()~=1 then
        bar:SetPos(clamp(layout.x,w-bar:GetWidth()),clamp(layout.y,h-bar:GetHeight()))
    end
    bar:ShowWindow(1)
end
local function list_keys(include_all)
    local keys={}
    for key in pairs(prefs.pins) do keys[#keys+1]=key end
    if include_all then
        for key in pairs(cache.rows) do
            if not prefs.pins[key] then keys[#keys+1]=key end
        end
    end
    table.sort(keys,function(a,b)
        if (prefs.pins[a]~=nil)~=(prefs.pins[b]~=nil) then return prefs.pins[a]~=nil end
        local left,right=cache.rows[a] or prefs.pins[a],cache.rows[b] or prefs.pins[b]
        if left.map~=right.map then return left.map<right.map end
        return a<b
    end)
    return keys
end
local function row_text(key)
    local row=cache.rows[key]
    local pin=prefs.pins[key]
    if not row then
        local q=GetClassByType("QuestProgressCheck",quest_id(key))
        return map_text(pin.map).." / "..(q and translated(q.Name) or "?")
    end
    return map_text(row.map).." / "..row.label
end
local function meeting_label(entry)
    local bosses={boss_dragoon_ex=t("ドラグーン","Dragoon"),boss_Veliora_GBlock=t("アラクネ姉妹","Arachne"),
        Guild_npc_baubas2=t("バウバス","Baubas")}
    local boss=bosses[entry.boss]
    return (boss and boss.." / " or "")..map_text(entry.map)
end
local function show(kind,hover)
    close()
    menu={kind=kind,page=1,hover=hover}
    needs_draw=true
end
local function draw_menu()
    local f=frame("quicktravel_menu",true)
    local bg=background(f)
    local kind=menu.kind
    local y,w=33,389
    local function btn(key,x,width,text,action,color)
        return button(f,key,x,y,width,text,action or key,color)
    end
    local function line(text,color)
        label(f,"line"..y,10,y+4,w-20,text,color)
        y=y+24
    end
    local function option(key,text,on)
        row_at(f,key,6,y,w-12,27,"toggle:"..key)
        label(f,key.."Label",13,y+5,w-105,text)
        local track=control_at(f,"checkbox",key.."Switch",w-82,y+4,39,19)
        track:SetSkinName("skillability_trait_switch")
        track:EnableHitTest(0)
        track:SetCheck(on and 1 or 0)
        label(f,key.."Value",w-39,y+5,33,on and "ON" or "OFF",on and "ABFFBB" or "CFD4DA")
        y=y+27
    end
    local function paginate(rows,step)
        local _,height=bounds()
        local room=math.max(bar:GetY(),height-bar:GetY()-bar:GetHeight())*100/layout.ui_scale
        local size=math.max(1,math.min(9,math.floor((room-y-58)/step)))
        local pages=math.max(1,math.ceil(#rows/size))
        menu.page=math.min(pages,math.max(1,menu.page or 1))
        if pages>1 then
            btn("prev",9,35,"<")
            label(f,"page",55,y+4,100,menu.page.." / "..pages)
            btn("next",w-44,35,">")
            y=y+26
        end
        return (menu.page-1)*size+1,math.min(menu.page*size,#rows)
    end
    local headings={star=t("お気に入り","Favorites"),city=t("街","Town"),guild=t("封鎖戦・集合場所","Blockade meeting maps"),
        scroll=t("呪文書の使用確認","Use a scroll?"),offer=t("集合場所に到着","At meeting map"),
        confirm_exit=t("バラック経由の確認","Confirm barrack return"),
        meeting=t("集合場所へ移動","Travel to meeting map"),settings=t("設定","Settings"),
        pins=t("クエストのピン留め","Pin quests"),homes=t("街の設定","Town settings"),diag=t("診断","Diagnostics")}
    local settings=kind=="settings"
    label(f,"header",10,7,w-(settings and 119 or 53),"QuickTravel  0.2.3    "..headings[kind],"FFE09C")
    if settings then
        local size=layout.ui_scale
        local current=size==100 and t("小","Small") or size==130 and t("大","Large") or t("標準","Standard")
        local tip=t("　現在のサイズ　"," • Current size  ")..current
        local minus=icon(f,"smaller",w-99,1,28,"btn_worldmap_zoomout","−","size:down",t("縮小","Zoom out")..tip)
        local plus=icon(f,"larger",w-68,1,28,"btn_worldmap_zoomin","+","size:up",t("拡大","Zoom in")..tip)
        minus:SetEnable(size>100 and 1 or 0)
        plus:SetEnable(size<130 and 1 or 0)
        minus:ShowWindow(size>100 and 1 or 0)
        plus:ShowWindow(size<130 and 1 or 0)
    end
    button(f,"close",w-36,3,29,"×","close")
    if kind=="scroll" then
        local row=trip.item
        line(map_text(trip.target).."    "..row.name.." × 1")
        line(t("所持数  ","In stock  ")..row.count,"FFE4A3")
        btn("spend",8,95,t("1枚使う","Use one"),nil,"FFE4A3")
        if trip.alternative then btn("barrack",105,179,t("消費せずバラック経由","Barrack • no scroll")) end
        btn("cancel",288,92,t("中止","Cancel"))
        y=y+26
    elseif kind=="confirm_exit" then
        line(t("レイドかどうか確認できません。","Raid status could not be verified."),"FFE4A3")
        line(map_text(trip.target)..t("へ、バラック経由で移動しますか？"," • Leave via the barrack?"))
        btn("barrack",10,178,t("退場して移動","Leave and travel"))
        btn("cancel",193,185,t("中止","Cancel"))
        y=y+26
    elseif kind=="offer" or kind=="meeting" then
        line(kind=="offer" and map_text(trip.target) or ScpArgMsg("{StartMap}DoYouWantMove","StartMap",map_text(trip.target)))
        btn("yes",10,178,kind=="offer" and t("1chへ","Go to channel 1") or t("移動","Travel"),
            kind=="offer" and "channel" or "meeting")
        btn("cancel",193,185,t("中止","Cancel"))
        y=y+26
    elseif kind=="settings" then
        btn("pins",8,185,t("お気に入りを編集","Edit favorites"))
        btn("homes",196,185,t("街・到着後のch","Towns and channels"))
        y=y+31
        line(t("表示するアイコン","Visible icons"),"ABCFEF")
        option("star",t("お気に入り","Favorites"),prefs.star)
        option("city",t("街","Town"),prefs.city)
        option("guild",t("封鎖戦","Blockade"),prefs.guild)
        line(t("全キャラクター共通","All characters"),"ABCFEF")
        option("lock",t("位置固定","Lock bar"),layout.lock)
        option("log",t("全キャラの移動ログ","Travel log for all characters"),logging())
        y=y+10
        line(t("バラック復帰  ","Barrack return  ")..(cc_info()=="ON" and "Instant CC"
            or cc_info()=="?" and t("不明","Unknown") or t("内蔵","Built-in")))
        btn("diag",8,w-16,t("帰還テスト（実際に退場）","Test return (leaves the map)"),nil,"FFE4A3")
        y=y+27
    elseif kind=="diag" then
        line(t("選んだ街までバラック経由で移動します。","Return via the barrack to the selected town."),"FFE09C")
        line(t("実際に退場します。","This exits the current map."))
        for i,key in ipairs(towns) do
            btn("via"..i,10,w-20,map_text(key),"via:"..key)
            y=y+26
        end
        btn("settings",9,96,t("戻る","Back"))
        y=y+25
    elseif kind=="pins" or kind=="homes" then
        local pins=kind=="pins"
        local rows=pins and list_keys(true) or towns
        line(pins and t("＋ ピン留め　− 解除　更新 変更先を承認","Pin (+), remove (-), or accept a new target (Update)")
            or t("既定の街と到着後のチャンネル","Default town and arrival channel"),"C4DAEA")
        line(t("ch − は変更なし。右クリックで逆順","ch − keeps the channel. Right-click to go back."),"C4DAEA")
        local a,b=paginate(rows,27)
        if #rows==0 then line(cache.complete and t("候補なし","No destinations") or description("loading")) end
        for i=a,b do
            local slot=i-a+1
            local key=rows[i]
            local pin=prefs.pins[key]
            local row=cache.rows[key]
            local changed=pins and pin and row and not same(pin,row)
            local chosen=key==(pins and prefs.default or prefs.home)
            if pins then
                btn("pin"..slot,6,28,pin and "-" or "+","pin:"..key)
            end
            local left=pins and 39 or 10
            label(f,"target"..slot,left,y+4,262-left,pins and row_text(key) or map_text(key),
                pins and not row and "B9B9B9" or changed and "FFD398" or "FFFFFF")
            if not pins or (pin and row) then
                if changed then
                    btn("review"..slot,267,113,t("更新","Update"),"review:"..key,"FFDE9A")
                else
                    btn("default"..slot,266,53,chosen and t("既定","Main") or t("選択","Set"),"main:"..key,chosen and "FFDD85" or "FFFFFF")
                    local ch=btn("ch"..slot,322,59,"ch "..(prefs.channels[key] or "-"),"up:"..key)
                    ch:SetEventScript(ui.RBUTTONDOWN,"QUICKTRAVEL_CLICK")
                    ch:SetEventScriptArgString(ui.RBUTTONDOWN,"down:"..key)
                end
            end
            y=y+27
        end
        btn("settings",9,96,t("戻る","Back"))
        y=y+25
    else
        local s=snapshot()
        local guild=kind=="guild"
        local rows=guild and guild_list() or kind=="star" and list_keys(false) or towns
        menu.entries={}
        local step=kind=="star" and 40 or 31
        local a,b=paginate(rows,step)
        if #rows==0 then line(t("設定からお気に入りを登録できます","Add favorites in settings")) end
        for i=a,b do
            local entry=guild and rows[i] or nil
            local key=entry and "g"..entry.id or rows[i]
            menu.entries[key]=entry or true
            local job=s and make_job(key,s,entry)
            local method=job and route(job,s,true) or "loading"
            local name=entry and meeting_label(entry) or items[key] and map_text(key) or row_text(key)
            local star=key==prefs.default or key==prefs.home
            local slot="go"..(i-a+1)
            local hit=row_at(f,slot,5,y,w-10,step,"go:"..key)
            hit:SetTextTooltip(name.."  "..description(method))
            local mid=y+math.floor((step-17)/2)
            if star then label(f,slot.."Star",11,mid,18,"★","FFDF97") end
            local title,subtitle=name:match("^(.-) / (.+)$")
            if kind~="star" then title,subtitle=nil,nil end
            label(f,slot.."Name",31,subtitle and y+2 or mid,225,title or name,star and "FFDF97" or "FFFFFF",14)
            if subtitle then label(f,slot.."Quest",31,y+21,225,subtitle,"C4DAEA",12) end
            local unavailable=method=="loading" or method=="changed" or method=="blocked" or method=="unavailable" or method=="busy"
            label(f,slot.."Route",264,mid,w-274,description(method),unavailable and "F6C695" or "A7DEF6",12)
            y=y+step
        end
        btn("settings",9,96,t("設定","Settings"))
        y=y+25
    end
    anchor(f,bg,w,y+6,false)
end

local function edit(op,key)
    if op=="size" and menu.kind=="settings" and (key=="up" or key=="down") then
        local panel=ui.GetFrame("quicktravel_menu")
        -- Keep the zoom controls under the pointer when the panel width changes.
        menu.zoom_right=panel:GetX()+panel:GetWidth()
        layout.ui_scale=math.max(100,math.min(130,layout.ui_scale+(key=="up" and 15 or -15)))
        save(true)
        needs_draw=true
        return
    elseif op=="toggle" and menu.kind=="settings" then
        if key=="lock" or key=="log" then
            if key=="lock" then layout.lock=not layout.lock else layout.log=not logging() end
            save(true)
            needs_draw=true
            return
        end
        if key~="star" and key~="city" and key~="guild" then return end
        prefs[key]=not prefs[key]
        if not (prefs.city or prefs.star or prefs.guild) then prefs[key]=true end
    elseif items[key] or quest_id(key) then
        local pinned=prefs.pins[key]
        if op=="pin" and pinned then
            prefs.pins[key],prefs.channels[key]=nil,nil
            if prefs.default==key then prefs.default=nil end
        elseif op=="pin" or op=="review" then
            local pc=GetMyPCObject()
            if not own_quests(pc) then return end
            local shown=cache.rows[key]
            local row=refresh_key(key,pc)
            if not same(row,shown) then note(description("changed")) return end
            prefs.pins[key]={map=row.map,npc=row.npc}
        elseif (items[key] or same(pinned,cache.rows[key])) and op=="main" then
            if items[key] then prefs.home=key else prefs.default=key end
        elseif (items[key] or pinned) and (op=="up" or op=="down") then
            local n=((prefs.channels[key] or 0)+(op=="up" and 1 or -1))%100
            prefs.channels[key]=n~=0 and n or nil
        else return end
    else return end
    save(false)
    needs_draw=true
end
local function click(action,ignored)
    if not action then return end
    local op,key=action:match("^(%a+):([%w_]+)$")
    if op=="go" or op=="via" then
        start(key,op=="go" and "list" or "diagnostic",ignored)
        return
    end
    if action=="city" or action=="star" then
        local dest=prefs and (action=="city" and prefs.home or prefs.default)
        if dest or action=="city" then
            start(dest or "-",action,ignored)
            return
        end
    end
    if ignored then
        if trip and (action=="spend" or action=="meeting" or action=="channel" or action=="barrack"
            or action=="cancel" or action=="close") then trace("ignored","action="..action.." reason="..ignored) end
        return
    end
    if action=="cancel" or action=="close" then
        if trip and menu then stop("declined") else close() end
        return
    end
    if paused or boot or not owner then return end
    if trip then
        if action=="spend" or action=="meeting" or action=="channel" or action=="barrack" then
            trace("confirm","action="..action)
            confirm(action)
        end
        return
    end
    local s=snapshot()
    if not s or s.cid~=owner or not location or s.map~=location.map then return end
    if action=="star" or action=="guild" then
        show(action)
    elseif action=="settings" or action=="pins" or action=="homes" or action=="diag" then
        show(action)
    elseif not menu then return
    elseif action=="prev" or action=="next" then
        menu.page=menu.page+(action=="next" and 1 or -1)
        needs_draw=true
    elseif op and (menu.kind=="settings" or menu.kind=="pins" or menu.kind=="homes") then edit(op,key) end
end

local function draw()
    if not bar or not prefs or paused or boot then return end
    if needs_draw and mouse.IsLBtnPressed()~=1 then
        needs_draw=false
        draw_bar()
        if menu then draw_menu() end
        if notice then
            local f=frame("quicktravel_status",false)
            local bg=background(f)
            label(f,"message",8,5,320,notice.text,"FFE8AD")
            anchor(f,bg,336,26,true)
        else
            local f=ui.GetFrame("quicktravel_status")
            if f then f:ShowWindow(0) end
        end
    end
end
local function inside(f)
    if not f or f:IsVisible()~=1 then return false end
    local x,y=mouse.GetX()/ui.GetRatioWidth(),mouse.GetY()/ui.GetRatioHeight()
    return x>=f:GetX()-3 and y>=f:GetY()-3 and x<=f:GetX()+f:GetWidth()+3 and y<=f:GetY()+f:GetHeight()+3
end
local function over_icon(key)
    local c=bar:GetChild(key)
    if not c or c:IsVisible()~=1 or bar:IsVisible()~=1 then return false end
    local x=mouse.GetX()/ui.GetRatioWidth()-bar:GetX()
    local y=mouse.GetY()/ui.GetRatioHeight()-bar:GetY()
    return x>=c:GetX() and x<c:GetX()+c:GetWidth() and y>=c:GetY() and y<c:GetY()+c:GetHeight()
end
function QUICKTRAVEL_HOVER(parent,ctrl,key)
    if trip or paused or boot or not prefs or mouse.IsLBtnPressed()==1 then return end
    if not menu then guarded(show,key,true)
    elseif not menu.hover or menu.kind==key then hover=nil
    elseif not hover or hover.key~=key then hover={key=key,at=now()} end
end
function QUICKTRAVEL_SETTINGS()
    if last_settings and now()-last_settings<0.15 then return end
    last_settings=now()
    if trip and not menu then
        if trip.phase=="direct" or trip.phase=="channel" then
            finish("tracking_stopped",t("追跡を終了。ゲームの確認画面は別途操作してください","Tracking stopped. Check any game prompt separately."))
        else
            note(t("移動中・キャンセルはゲームの画面で行ってください","Travel pending. Cancel in the game dialog."))
        end
        return
    end
    if not trip and not paused and not boot and prefs then
        if menu and not menu.hover then close() else guarded(show,"settings") end
    end
end
function QUICKTRAVEL_PRESS(_,ctrl,action)
    hover=nil
    pressed={action=action,menu=menu}
end
function QUICKTRAVEL_CLICK(parent,ctrl,action)
    local ignored
    if ctrl and action and not action:match("^down:") and
        (not pressed or pressed.action~=action or pressed.menu~=menu) then
        ignored="press_changed"
    elseif last_click and now()-last_click<0.15 then
        ignored="debounce"
    else
        last_click=now()
    end
    pressed=nil
    guarded(click,action,ignored)
    guarded(draw)
end
function QUICKTRAVEL_DRAG()
    if not layout or layout.lock or paused or boot then return end
    local w,h=bounds()
    if w<bar:GetWidth() or h<bar:GetHeight() then return end
    local x,y=clamp(bar:GetX(),w-bar:GetWidth()),clamp(bar:GetY(),h-bar:GetHeight())
    if layout.x==x and layout.y==y then return end
    if menu then menu.zoom_right=nil end
    layout.x,layout.y=x,y
    needs_draw=true
    guarded(save,true)
end

local function check_trip(s)
    local j=trip
    if not j then return end
    if s.cid~=j.cid then stop("character_changed") return end
    if j.phase=="traffic" then advance_channel(j) return end
    if now()>j.deadline then
        finish("timeout",t("時間切れ・移動結果を確認してください","Timed out. Check your location."))
        return
    end
    if j.phase=="return" then
        if j.loaded then resume(j,s) end
    elseif j.phase=="exit" then
        if not valid_cc(j) then stop("provider_changed") return end
        if j.warning and not j.timer and not visible("expireditem_alert") then stop("alert_closed") return end
        if j.timer and not j.in_timer and ui.GetFrame("gameexitpopup"):GetUserValue("EXIT_TYPE")~="Barrack" then
            stop("exit_cleared")
        end
    elseif j.phase=="direct" then
        if at_goal(s,j) then arrived(j,s)
        elseif s.map~=j.from and s.map~=j.target then stop("unexpected_map")
        elseif j.loaded and s.map==j.from and s.map~=j.target then stop("unexpected_return") end
    elseif j.phase=="channel" then
        if s.map~=j.target then stop("channel_map_changed")
        elseif s.ch==j.index then finish("channel_done",t("到着　","Arrived  ")..(s.ch+1).."ch")
        elseif s.ch~=j.ch then stop("wrong_channel") end
    elseif j.phase=="resolve" then
        if not current(j) then stop("map_changed")
        elseif cache.complete and not next(cache.pending) and not inventory_dirty and own_quests(GetMyPCObject()) then
            dispatch(j,s)
        end
    elseif j.phase~="leaving" and j.phase~="select" and not current(j) then stop("map_changed") end
end
local function still_leaving(j,s)
    if not j or j.loaded or s.cid~=j.cid or s.map~=j.from then return false end
    if j.phase~="return" and (j.phase~="direct" or j.target==j.from) then return false end
    -- A late ready message from the old zone must not consume the next entry.
    if not j.map_wait then
        j.map_wait=true
        trace("map_wait","reason=previous_zone")
    end
    return true
end
local function enter(s)
    if owner~=s.cid then
        if trip then stop("different_character") end
        previous,owner=nil,s.cid
        config(owner)
        reset_cache()
        local last=read("last_"..owner..".json")
        if type(last.goal)=="string" and type(last.at)=="number" and not trip then
            reports[owner]={}
            local age=os.time()-last.at
            if age>=0 and age<=150 and GetClass("Map",last.goal) then
                local id=tostring(last.attempt or ""):match("^%d+%-%d+%-%d+$")
                trace("reloaded","action=reselect",{number=id,target=last.goal,snapshot=s,phase="interrupted"})
                note(map_text(s.map).." → "..map_text(last.goal)..t("　再確認してください"," • check destination"),8)
            end
        end
    elseif location and s.map~=location.map then
        previous=location.map
    end
    location,boot,paused,needs_draw=s,nil,false,true
    inventory_dirty=true
    if trip then
        trip.loaded=true
        trace("map_ready","same=true")
        if trip.phase~="direct" and trip.phase~="return" and trip.phase~="channel" then stop("unexpected_entry") end
    end
end
local function tick()
    if notice and now()>notice.until_time then note(nil) end
    if trip and now()>trip.deadline and trip.phase~="traffic" then
        finish(trip.cc_wait and "cc_wait_timeout" or "timeout",
            t("時間切れ・移動結果を確認してください","Timed out. Check your location."))
    end
    if paused then return end
    local s=snapshot()
    local pc=s and GetMyPCObject()
    if not s or not pc then return end
    if boot or not owner or s.cid~=owner or not location or s.map~=location.map or s.ch~=location.ch then
        if boot=="loading" or still_leaving(trip,s) then return end
        if not GetSessionObject(pc,"ssn_klapeda") then return end
        enter(s)
    end
    if inventory_dirty then inventory() end
    scan(pc)
    if cache.save_routes then save_routes() end
    check_trip(s)
    if menu and menu.hover and mouse.IsLBtnPressed()~=1 then
        if hover then
            if not over_icon(hover.key) then hover=nil
            elseif now()-hover.at>=0.15 then show(hover.key,true) end
        end
        if inside(bar) or inside(ui.GetFrame("quicktravel_menu")) then menu.outside=nil
        elseif not menu.outside then menu.outside=now()
        elseif now()-menu.outside>=0.4 then close() end
    end
    if bar:IsVisible()~=1 then needs_draw=true end
    draw()
end
local function event(msg,arg,n)
    if msg=="GAMEEXIT_TIMER_START" or msg=="GAMEEXIT_TIMER_UPDATE" or msg=="GAMEEXIT_TIMER_END" then
        exit_until=msg=="GAMEEXIT_TIMER_END" and 0 or now()+math.max(2,(tonumber(n) or 10)+2)
        exit_event(trip,msg,arg,n)
    elseif msg=="MOVE_ZONE" or msg=="GAME_START" then
        if trip then
            trace(msg=="MOVE_ZONE" and "map_leaving" or "map_start")
            local phase=trip.phase
            if (trip.cc_wait and msg=="MOVE_ZONE") or
                (phase~="leaving" and phase~="select" and phase~="return" and phase~="channel" and phase~="direct") then
                stop("unrelated_move")
            end
        end
        close()
        note(nil)
        paused,boot,exit_until=msg=="MOVE_ZONE","loading",0
        local status=ui.GetFrame("quicktravel_status")
        if status then status:ShowWindow(0) end
    elseif msg=="GAME_START_3SEC" or msg=="ZONE_ENTER_COMPLETE" then
        if paused or boot or not owner then paused,boot=false,"ready" end
        needs_draw=true
    elseif msg:find("^INV_") then inventory_dirty=true
    elseif msg=="CHANGE_RESOLUTION" or msg=="CHANGE_CLIENT_SIZE" or msg=="LAYER_CHANGE" then
        if menu then menu.zoom_right=nil end
        needs_draw=true
    else changed(msg,arg,n) end
end
function QUICKTRAVEL_EVENT(_,msg,arg,n)
    guarded(event,msg,arg,n)
    if msg=="MOVE_ZONE" or msg=="GAME_START" or msg=="GAMEEXIT_TIMER_END" then flush(true) end
end
function QUICKTRAVEL_TICK()
    guarded(tick)
    guarded(flush)
    return 1
end
if type(QUICKTRAVEL_UNLOAD)=="function" then pcall(QUICKTRAVEL_UNLOAD) end
function QUICKTRAVEL_UNLOAD()
    if trip then
        trace("unload")
        restore(trip)
    end
    flush(true)
    if #events>0 and ui.SysMsg then
        pcall(ui.SysMsg,t("移動ログの末尾を保存できません","Could not save the last travel log entries"))
    end
    trip=nil
    paused=true
    close()
end
function QUICKTRAVEL_ON_INIT(addon,f)
    bar=f
    jp=option.GetCurrentCountry()=="Japanese"
    if not layout then read_layout() end
    if trip then trace("reinit") end
    flush(true)
    for _,msg in ipairs({"GAME_START","GAME_START_3SEC","ZONE_ENTER_COMPLETE","MOVE_ZONE","CHANGE_RESOLUTION","CHANGE_CLIENT_SIZE",
        "LAYER_CHANGE","QUEST_UPDATE","QUEST_UPDATE_","QUEST_DELETED","GET_NEW_QUEST","QUEST_ABANDON_CONFIRM",
        "SESSIONOBJ_QUEST_ADD","INV_ITEM_LIST_GET","INV_ITEM_ADD","INV_ITEM_REMOVE","INV_ITEM_CHANGE_COUNT",
        "GAMEEXIT_TIMER_START","GAMEEXIT_TIMER_UPDATE","GAMEEXIT_TIMER_END"}) do
        addon:RegisterMsg(msg,"QUICKTRAVEL_EVENT")
    end
    f:SetEventScript(ui.RBUTTONDOWN,"QUICKTRAVEL_SETTINGS")
    f:SetEventScript(ui.LBUTTONUP,"QUICKTRAVEL_DRAG")
    local timer=GET_CHILD(f,"refresh","ui::CAddOnTimer")
    timer:EnableHideUpdate(1)
    timer:SetUpdateScript("QUICKTRAVEL_TICK")
    timer:Start(0.08)
    needs_draw=true
end
