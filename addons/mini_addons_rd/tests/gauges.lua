-- Exercise the real settings callbacks and drawing code with in-memory
-- frames. No client messages, equipment requests or inventory operations.
return function(t)
    local e, press, tick = t.env, t.press, t.tick
    local s, path = e.session, t.root .. "910.json"
    local map, on_map, linked = "Town", true, true
    local me, mate, nearby, npc
    local function hud(key, mine)
        local f = t.frameset(key)
        f:Resize(mine and 700 or 400, 200)
        local function part(name, y, h)
            local c = f:add(name)
            c.x, c.y, c.height, c.width = mine and 298 or 147, y, h, mine and 104 or 103
            return c
        end
        part("pcHpGauge", mine and 29 or 31, 11)
        part("pcSpGauge", mine and 39 or 43, 8)
        if mine then
            part("pcStaGauge", 47, 11)
            part("pcinfo_bg_L", 30, 60).image = "pcinfo3_bg_L"
            part("pcinfo_bg_R", 30, 60).image = "unique_pcinfo_gauge_relic_R"
        end
        part("name", 56, 21)
        return f
    end
    me, mate = hud("charbaseinfo1_my", true), hud("charbaseinfo1_22")
    nearby, npc = hud("charbaseinfo1_33"), hud("charbaseinfo1_44")
    local mine = {HP=4500, maxHP=10000, SP=601, maxSP=851, Stamina=43000, MaxStamina=55000}
    local party = {hp=4499, maxhp=10000, sp=400, maxsp=750}
    local remote, scans, gear, buff, pc_buff, queries
    remote, scans, queries = {HP=9200, maxHP=10000, SP=300, maxSP=520}, 0, 0
    local function member()
        return {GetInst=function() return party end, GetHandle=function() return 22 end,
            GetMapID=function() return on_map and 7 or 8 end, GetChannel=function() return 1 end,
            GetAID=function() return "52" end, GetBuffCount=function() return buff and 1 or 0 end,
            GetBuffIDByIndex=function() return buff end}
    end
    s.party.GetMyPartyObj = function()
        return {GetMapID=function() return 7 end, GetChannel=function() return 1 end}
    end
    s.party.GetPartyMemberList = function()
        return {Count=function() return linked and 1 or 0 end, Element=member}
    end
    s.GetMapName, s.GetMyHandle = function() return map end, function() return 11 end
    e.GetMyPCObject = function() return {} end
    e.HEADSUPDISPLAY_OPTION = {relic_equip=1}
    e.shared_item_relic = {get_rp=function() return 720,1000 end}
    e.GetIES = function(x) return x end
    e.TryGetProp = function(o,k,d) return o[k] or d end
    e.SelectObject = function()
        scans = scans+1
        return {11,33,44},3
    end
    e.GetHandle = function(x) return x end
    e.info = {
        GetStat=function(h) if h==11 then return mine elseif h==33 then return remote end end,
        IsPC=function(h) return h == 44 and 0 or 1 end,
        GetBuff=function(h,id) if h==11 and id==pc_buff then return {} end end
    }
    e.GetClassByType = function(_, id)
        if id==552 then return {ClassName="RevengeState_buff",ClassID=552} end
        if id==553 then return {ClassName="PerfectState_buff",ClassID=553} end
    end
    e.GetClass = function(_, name)
        if name=="RevengeState_buff" then return e.GetClassByType("Buff",552) end
    end
    local function equipped(option, n)
        local function item(_, index)
            return {GetIESID=function() return tostring(index+1) end,
                GetObject=function() return {RandomOption_1=option, RandomOption_2=option} end}
        end
        local ids = {Count=function() return n end, Get=function(_,i) return i+1 end}
        return {GetGuidList=function() return ids end, Count=ids.Count,
            GetEquipItemByIndex=item, GetItemByGuid=item}
    end
    s.GetEquipItemList = function() queries=queries+1 return gear end
    e.GET_SPECIAL_OPTION_VALUE = function() return 0 end
    e.ScpArgMsg = function(k) return k end
    gear = equipped(nil,1)
    local function saved() return vim.json.decode(t.disk[path]) end
    local function setup(scale, lang, enabled)
        t.login("910", lang or "English")
        local cfg={version=2,paused=false,zoom=336,ui_scale=scale or 115}
        for k in pairs(t.allowed) do cfg[k]=false end
        cfg.relic_gauge=enabled or false
        t.disk[path]=vim.json.encode(cfg)
        t.init()
        t.panel()
        press("gauge_details")
        t.layout(t.ui)
        assert(#t.errors==1,t.errors[2])
    end
    local function flip(k) press("switch_" .. k) end
    local function board(f) return f:GetChild("rd_gauges") end
    local function shown(f, key)
        local b = board(f)
        if not b or b.visible==0 then return false end
        local c = b:GetChild(key)
        if c and c.visible==1 then assert(c.hit==0) return c end
        return false
    end
    local function tone(f, color)
        local hp=shown(f,"hp")
        assert(hp and hp.tone==color,tostring(hp and hp.tone) .. " expected " .. color)
    end
    local normal, red, green = "FFFF8C14","FFFF0035","FF23C572"
    for _, lang in ipairs({"English","Japanese","kr"}) do
        for _, size in ipairs({100,115,130}) do
            setup(size,lang,true)
            local controls=t.ui.children.options.children
            for _, k in ipairs({"own_header","other_header","row_1","row_2","row_3","row_4","legend"}) do
                local c=controls[k]
                assert(c.visible==1 and c:GetTextWidth()<=c.width,k .. " " .. c.text)
            end
            assert(shown(me,"rp") and not shown(me,"hp") and not shown(me,"hp_value"))
            assert(shown(me,"rp").width==73 and not shown(mate,"hp"))
            press("back")
            t.layout(t.ui)
            assert(controls.gauge_details.visible==1 and controls.row_1.visible==0)
        end
    end
    setup()
    assert(me.children.pcStaGauge.visible==1 and not shown(me,"rp"))
    local keys={"self_tint","other_tint","self_marks","other_marks","self_values","other_values","relic_gauge"}
    flip("relic_gauge")
    flip("relic_gauge")
    assert(saved().gauge_layout and me.children.pcStaGauge.visible==0)
    local flags={}
    for mask=0,127 do
        for i,k in ipairs(keys) do
            local v=math.floor(mask/2^(i-1))%2==1
            if v~=(flags[i] or false) then flip(k) end
            flags[i]=v
        end
        local v=saved()
        for i,k in ipairs(keys) do assert(v[k]==flags[i],k) end
        for i,f in ipairs({me,mate,nearby}) do
            local j=i==1 and 1 or 2
            local fill=shown(f,"hp")
            assert((fill and fill.tone~="FFC14827" or false)==flags[j],"tint "..mask)
            assert((not not shown(f,"perfect_dot"))==flags[j+2],"dot "..mask)
            assert((not not shown(f,"revenge_dot"))==flags[j+2])
            assert((not not shown(f,"hp_value"))==flags[j+4],"numbers "..mask)
            assert((not not shown(f,"sp_value"))==flags[j+4])
            assert((not not shown(f,"sta"))==(i==1 and flags[7]))
            assert((not not shown(f,"rp"))==(i==1 and flags[7]))
            if flags[j] then tone(f,({normal,red,green})[i]) end
            if flags[j+4] and i==2 then
                local text=shown(f,"hp_value").text
                assert(text:find("4499/10000") and text:find(flags[j] and "FFFFFF" or "FF8C9F"))
            end
            local b=board(f)
            if b and b.visible==1 then
                local height=i==1 and flags[7] and (flags[5] and 50 or 25) or 18
                assert(b.y+b.height-5==f.children.pcHpGauge.y+height)
                assert(b.hit==0 and b.width==f.children.pcHpGauge.width)
            end
        end
        assert(not board(npc) and not me:GetChild("rd_relic"))
        assert(me.children.pcStaGauge.visible==0)
        assert(me.children.pcinfo_bg_R.image=="unique_pcinfo_gauge_relic_R")
        assert(me.children.pcinfo_bg_L.image==(flags[7] and "pcinfo3_bg_L" or "pcinfo_bg_L"))
    end
    assert(shown(me,"sta_value").text:find("43/55") and shown(me,"rp_value").text:find("720/1000"))
    assert(me.children.name.y==83)
    e.HEADSUPDISPLAY_OPTION.relic_equip=0
    tick()
    assert(not shown(me,"rp") and shown(me,"sta") and me.children.name.y==71)
    flip("self_values")
    assert(board(me).height+board(me).y-5==54)
    e.HEADSUPDISPLAY_OPTION.relic_equip=1
    tick()
    assert(shown(me,"rp") and board(me).height+board(me).y-5==54)
    local function event(key) e[t.events[key]](nil,key) end
    local pending
    t.ui.RunUpdateScript=function(_,fn) pending=fn end
    local before=scans
    for _,hp in ipairs({4499,4500,4501,8999,9000,9001,0,4499,9000,4500}) do
        mine.HP=hp
        event("TAKE_DAMAGE")
        event("TAKE_HEAL")
        assert(pending=="MINI_ADDONS_RD_GAUGE_DRAW")
        e[pending]()
        if hp==0 then assert(not shown(me,"hp"))
        else tone(me,hp>=9000 and green or hp<4500 and red or normal) end
        assert(shown(me,"revenge_core").tone==(hp>0 and hp<4500 and "FFFF4261" or "FF152226"))
        assert(scans==before)
    end
    party.hp=9000
    event("PARTY_INST_UPDATE")
    e[pending]()
    tone(mate,green)
    assert(scans==before)
    local n=queries
    mine.HP=9200
    gear=equipped("vakarine_bless",3)
    event("EQUIP_ITEM_LIST_GET")
    tick()
    assert(shown(me,"perfect_dot") and shown(me,"revenge_dot"))
    gear=equipped("vakarine_bless",4)
    event("EQUIP_ITEM_LIST_GET")
    tick()
    assert(not shown(me,"perfect_dot") and shown(me,"revenge_dot"))
    tone(me,normal)
    gear=equipped("aurellius_bless",4)
    event("EQUIP_ITEM_LIST_GET")
    tick()
    assert(queries==n+3 and not shown(me,"revenge_dot"))
    tone(me,green)
    mine.HP, pc_buff, buff=4100,552,552
    tick()
    assert(not shown(mate,"perfect_dot"))
    tone(me,red)
    tone(mate,normal)
    mine.HP=4500
    tick()
    tone(me,normal)
    pc_buff,buff=nil,nil
    tick()
    tone(mate,green)
    local compare=t.frameset("compare")
    compare:SetUserValue("VIEWAID","52")
    local handle=22
    s.otherPC={GetByStrAID=function()
        return {GetAID=function() return "52" end, GetHandleVal=function() return handle end,
            GetEquipList=function() return equipped("vakarine_bless",4) end}
    end}
    tick()
    tone(mate,normal)
    handle=33
    tick()
    tone(mate,green)
    compare.visible=0
    tick()
    assert(shown(nearby,"revenge_dot") and shown(nearby,"perfect_dot"))
    remote=nil
    local hp=nearby.children.pcHpGauge
    hp.GetCurPoint=function() return 42 end
    hp.GetMaxPoint=function() return 100 end
    tick()
    tone(nearby,red)
    assert(not shown(nearby,"hp_value") and not shown(nearby,"sp_value"))
    hp.GetMaxPoint=function() return 0 end
    tick()
    assert(board(nearby).visible==0)
    remote={HP=9000,maxHP=10000,SP=80,maxSP=141}
    nearby=hud("charbaseinfo1_33")
    tick()
    tone(nearby,green)
    linked=false
    tick()
    assert(board(mate).visible==0)
    linked,on_map=true,false
    tick()
    assert(board(mate).visible==0)
    on_map=true
    tick()
    assert(board(mate).visible==1)
    mate.children.pcHpGauge.visible=0
    tick()
    assert(board(mate).visible==0 and mate.children.pcHpGauge.visible==0)
    mate.children.pcHpGauge.visible=1
    local external=me:add("sptext","{s11}601/851")
    external.y, external.height=58,8
    flip("self_values")
    assert(not shown(me,"hp_value") and external.visible==1 and external.y==58)
    t.check_switch("self_values","ON","MiniGaugeText")
    external.visible=0
    me:add("effecttext")
    tick()
    assert(not shown(me,"hp_value") and not shown(me,"perfect_dot"))
    t.check_switch("self_values","ON","Vakarine Equip")
    me.children.effecttext.visible=0
    local shield=me:add("pcShieldGauge")
    shield.y,shield.height=12,16
    tick()
    assert(not shown(me,"perfect_dot") and shield.visible==1)
    shield.GetCurPoint=function() return 0 end
    shield.GetMaxPoint=function() return 100 end
    tick()
    assert(shown(me,"perfect_dot") and shown(me,"hp_value"))
    shield.visible=0
    local hptext=me:add("hptext","{s11}4500/10000")
    hptext.y,hptext.height=21,11
    external.visible=1
    tick()
    assert(not shown(me,"hp_value") and shown(me,"rp"))
    local marker=shown(me,"perfect_dot")
    assert(marker and board(me).y+marker.y+marker.height<=hptext.y)
    assert(hptext.y==21 and external.y==58 and me.children.name.y==78)
    hptext.visible, external.visible=0,0
    tick()
    assert(shown(me,"hp_value") and me.children.name.y==83)
    event("TAKE_DAMAGE")
    event("BARRACK_GOSELECT")
    e[pending]()
    assert(board(me).visible==0 and me.children.pcStaGauge.visible==1)
    event("GAME_START")
    t.panel()
    press("gauge_details")
    assert(shown(me,"hp_value") and shown(me,"rp") and shown(nearby,"hp"))
    t.fail(true)
    e.MINI_ADDONS_RD_ACTION(nil,nil,"other_tint")
    t.fail(false)
    assert(saved().other_tint and shown(nearby,"hp"))
    flip("other_tint")
    assert(not saved().other_tint and not shown(nearby,"hp"))
    flip("other_tint")
    press("back")
    t.pause()
    assert(board(me).visible==0 and board(nearby).visible==0 and me.children.name.y==56)
    assert(me.children.pcStaGauge.visible==1)
    press("resume")
    tick()
    assert(board(me).visible==1 and board(nearby).visible==1)
    map="GuildColony_Test"
    tick()
    assert(board(me).visible==0 and board(mate).visible==0)
    map="Town"
    tick()
    event("BARRACK_GOSELECT")
    assert(board(me).visible==0 and board(mate).visible==0)
    assert(#t.errors==1,t.errors[2])
    print("PASS character gauges: 128 combinations, three locales and sizes, HP boundaries, party and field PCs")
    print("PASS equipment, buffs, normalized HP, skin restoration, guild labels, external numbers and cleanup")
end
