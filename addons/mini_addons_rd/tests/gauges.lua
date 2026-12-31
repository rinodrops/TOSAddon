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
        part("pcHpGauge", mine and 29 or 31, mine and 11 or 12)
        part("pcSpGauge", mine and 39 or 43, mine and 8 or 13)
        local cap_l=part("pcinfo_bg_L",30,mine and 60 or 30)
        local cap_r=part("pcinfo_bg_R",30,mine and 60 or 30)
        cap_l.x,cap_r.x,cap_l.width,cap_r.width=f.width/2-74,f.width/2+48,25,25
        if mine then
            part("pcStaGauge", 47, 11)
            cap_l.image = "pcinfo3_bg_L"
            cap_r.image = "unique_pcinfo_gauge_relic_R"
        end
        part("name", 56, 21)
        return f
    end
    me, mate = hud("charbaseinfo1_my", true), hud("charbaseinfo1_22")
    nearby, npc = hud("charbaseinfo1_33"), hud("charbaseinfo1_44")
    mate:add("pcinfo_bg_L").image = "weekboss_default_hud_pcinfo_L"
    nearby:add("pcinfo_bg_L").image = "unique_pcinfo_gauge_relic_L"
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
    -- Check the painted edges, not just the enclosing group. On the DX11 HUD
    -- the native HP fill starts 4 px below the control for self and 6 for peers.
    local function check_fill(f, key, y, width, height)
        local b, hp = board(f), f.children.pcHpGauge
        for _, suffix in ipairs({"_light", "", "_base"}) do
            local c = shown(f, key .. suffix)
            if width == 0 then
                assert(not c, key .. suffix)
            else
                local dy = suffix == "_light" and 0 or suffix == "_base" and height-1 or 1
                assert(c and b.x+c.x == hp.x and c.width == width, key .. suffix .. " width or left edge")
                assert(b.y+c.y == hp.y+y+dy and c.height == (suffix == "" and height-2 or 1),
                    key .. suffix .. " height or top edge")
            end
        end
    end
    local normal, red, green = "FFFF8C14","FFFF0035","FF23C572"
    local function overlay(f, key)
        local c = f:GetChild("rd_hp_" .. key)
        if c and c.visible == 1 then
            assert(c.hit == 0 and c.horizontal == "left" and c.x >= 0 and c.x+c.width <= f.width)
            assert(c.y >= 0 and c:GetTextWidth() <= c.width)
            return c
        end
    end
    local function expect(f, percent, state, side)
        local value, name = overlay(f, "percent"), overlay(f, "state")
        if percent then
            assert(value and value.text:gsub("{[^}]*}", "") == percent .. "%", tostring(value and value.text))
            assert(value.y + value.height <= f.children.pcHpGauge.y + 4)
            local marker = shown(f, "revenge_rim")
            if not side then assert(value.x == f.children.pcHpGauge.x - 9) end
            if marker then
                local x = board(f).x + marker.x
                assert(value.x + value.width < x - 2 or value.x > x + marker.width + 2)
            end
        else
            assert(not value)
        end
        if state then
            assert(name and name.text:gsub("{[^}]*}", "") == state, tostring(name and name.text))
            assert(name.x == value.x and name.y + name.height <= value.y)
        else
            assert(not name)
        end
    end
    -- Use a native-style slider stub only on this page. Its level is zero-based.
    local panel=t.ui.children.options
    local slider=panel:add("percent_slider")
    local old_run,old_mouse=t.ui.RunUpdateScript,e.mouse
    local held,poll=0,nil
    e.mouse={IsLBtnPressed=function() return held end}
    t.ui.RunUpdateScript=function(_,name)
        if name=="MINI_ADDONS_RD_PERCENT_TICK" then poll=assert(e[name]) end
    end
    function slider:SetMinSlideLevel(n) assert(n==0) end
    function slider:SetMaxSlideLevel(n) assert(n==23) end
    function slider:SetLevel(n) assert(n>=0 and n<=23 and n%1==0) self.level=n end
    function slider:GetLevel() return self.level end
    for _, lang in ipairs({"English","Japanese","kr"}) do
        for _, size in ipairs({100,115,130}) do
            setup(size,lang,true)
            local controls=t.ui.children.options.children
            for _, k in ipairs({"own_header","other_header","row_1","row_2","row_3","row_4","row_5","legend",
                "label_title","limit_title","gauge_label_off","gauge_label_shared","gauge_label_en",
                "gauge_label_ja","gauge_label_ko","revenge_limit_34","revenge_limit_44",
                "percent_title","percent_value","percent_minus","percent_plus"}) do
                local c=controls[k]
                assert(c.visible==1 and c:GetTextWidth()<=c.width,k .. " " .. c.text)
            end
            assert(shown(me,"rp") and not shown(me,"hp") and not shown(me,"hp_value"))
            assert(poll and slider.visible==1 and slider.level==0 and slider.hit==1 and slider.skin=="slidebar")
            assert(controls.percent_minus.enabled==0 and controls.percent_value.text:find("13"))
            assert(shown(me,"rp").width==73 and not shown(mate,"hp"))
            expect(me)
            expect(mate)
            flip("other_percent")
            expect(mate,44)
            expect(nearby,92)
            press("gauge_label_shared")
            expect(mate,44,({English="Revenge",Japanese="復讐",kr="복수"})[lang])
            expect(nearby,92,({English="Perfect",Japanese="パーフェクト",kr="퍼펙트"})[lang])
            assert(saved().revenge_limit==44 and controls.legend.text:find("44%",1,true))
            press("back")
            t.layout(t.ui)
            assert(poll()==0 and slider.visible==0)
            assert(controls.gauge_details.visible==1 and controls.row_1.visible==0)
        end
    end
    do
        setup()
        flip("self_percent")
        flip("other_percent")
        flip("self_marks")
        flip("other_marks")
        press("gauge_label_en")
        press("revenge_limit_34")
        local writes,open=0,e.io.open
        e.io.open=function(file,mode)
            if file==path..".tmp" and mode=="wb" then writes=writes+1 end
            return open(file,mode)
        end
        local function sized(f,size)
            local c=assert(overlay(f,"percent"))
            assert(c.text:find("{s"..size.."}",1,true),c.text)
            assert(c.height>=size and c.y+c.height<=f.height and c.width>=c:GetTextWidth())
            return c
        end
        local function side(f,size)
            local c=sized(f,size)
            assert(c.x+c.width < f.children.pcHpGauge.x, f.name.." at size "..size.." x="..c.x)
            return c.x
        end
        local before=t.disk[path]
        local initial_scans=scans
        held=1
        for size=14,36 do
            slider:SetLevel(size-13)
            assert(poll()==1)
            assert(panel.children.percent_value.text:find(tostring(size)))
            for _,f in ipairs({me,mate,nearby}) do
                side(f,size)
                if size>=19 then assert(not overlay(f,"state")) end
            end
        end
        assert(writes==0 and t.disk[path]==before and scans==initial_scans)
        tick()
        assert(slider.level==23 and writes==0)
        held=0
        assert(poll()==1 and poll()==1 and writes==1 and saved().percent_size==36)
        assert(panel.children.percent_plus.enabled==0)
        local left=side(me,36)
        for _,hp in ipairs({0,1,3400,4400,9000,10000}) do
            mine.HP=hp
            tick()
            assert(side(me,36)==left and not overlay(me,"state"))
            assert(overlay(me,"percent").text:find((hp==1 and 1 or hp/100).."%",1,true))
        end
        local shield=me:add("pcShieldGauge")
        shield.x,shield.y,shield.width,shield.height=298,4,104,15
        tick()
        assert(side(me,36)==left and shield.visible==1)
        press("revenge_limit_44")
        assert(side(me,36)==left)
        local other_shield=nearby:add("pcShieldGauge")
        other_shield.x,other_shield.y,other_shield.width,other_shield.height=148,7,104,15
        tick()
        local other_left=side(nearby,36)
        assert(other_left+sized(nearby,36).width < nearby.children.pcinfo_bg_L.x)
        -- A crowded left margin must not hide the percentage or cover the shield.
        local bar=nearby.children.pcHpGauge
        bar.x,other_shield.x=20,20
        tick()
        assert(sized(nearby,36).x > other_shield.x+other_shield.width)
        bar.x,other_shield.x=147,148
        nearby:RemoveChild("pcShieldGauge")
        tick()
        assert(side(nearby,36)==other_left)
        writes=0
        press("percent_minus")
        assert(slider.level==22 and saved().percent_size==35 and writes==1)
        side(me,35)
        press("percent_plus")
        assert(saved().percent_size==36 and writes==2)
        -- A failed drag must restore both the slider and the original text.
        held=1
        slider:SetLevel(19)
        poll()
        side(me,32)
        t.fail(true)
        held=0
        poll()
        t.fail(false)
        assert(slider.level==23 and saved().percent_size==36)
        side(me,36)
        tick()
        held=1
        slider:SetLevel(19)
        poll()
        press("back")
        held=0
        assert(poll()==0 and saved().percent_size==36)
        side(me,36)
        shield.visible=0
        t.init()
        t.panel()
        press("gauge_details")
        assert(slider.level==23)
        side(me,36)
        press("back")
        t.pause()
        expect(me)
        expect(nearby)
        press("resume")
        tick()
        side(me,36)
        side(nearby,36)
        press("gauge_details")
        flip("self_percent")
        expect(me)
        side(nearby,36)
        flip("self_percent")
        slider:SetLevel(0)
        poll()
        expect(me,100,"Perfect")
        assert(saved().percent_size==13 and panel.children.percent_minus.enabled==0)
        -- The buttons remain usable when native slider creation fails.
        press("back")
        local set_min=slider.SetMinSlideLevel
        slider.SetMinSlideLevel=nil
        press("gauge_details")
        assert(slider.visible==0 and poll()==0)
        press("percent_plus")
        sized(me,14)
        assert(saved().percent_size==14)
        press("percent_minus")
        expect(me,100,"Perfect")
        slider.SetMinSlideLevel=set_min
        press("back")
        local invalid=saved()
        invalid.percent_size=37
        t.disk[path]=vim.json.encode(invalid)
        t.init()
        t.panel()
        press("gauge_details")
        assert(slider.level==0 and saved().self_percent)
        expect(me,100,"Perfect")
        held=1
        slider:SetLevel(19)
        poll()
        side(me,32)
        e[t.events.BARRACK_GOSELECT](nil,"BARRACK_GOSELECT")
        held=0
        assert(poll()==0 and saved().percent_size~=32)
        expect(me)
        expect(nearby)
        mine.HP=4500
        me:RemoveChild("pcShieldGauge")
        e.io.open=open
        t.ui.RunUpdateScript,e.mouse=old_run,old_mouse
        print("PASS HP font size slider, preview, buttons, persistence, recovery and cleanup")
    end
    setup()
    assert(me.children.pcStaGauge.visible==1 and not shown(me,"rp"))
    -- Percent-only mode leaves both the native stack and the nameplate alone.
    flip("self_percent")
    expect(me,45)
    expect(mate)
    assert(saved().gauge_label=="off" and me.children.pcStaGauge.visible==1 and me.children.name.y==56)
    press("gauge_label_en")
    flip("self_marks")
    local controls=t.ui.children.options.children
    local start_scans, start_queries=scans, queries
    for _, hp in ipairs({2800,4000,10000}) do
        mine.HP=hp
        tick()
        local original=shown(me,"revenge_dot")
        for _, limit in ipairs({44,34,44}) do
            press("revenge_limit_" .. limit)
            local pct=hp/100
            local active=pct<=limit
            assert(saved().revenge_limit==limit and controls.legend.text:find(limit .. "%",1,true))
            assert(shown(me,"revenge_dot")==original and original.x+3==limit)
            assert(shown(me,"perfect_dot").x+3==91)
            for _, part in ipairs({"edge","rim","dot","dot_y","core","halo","shine"}) do
                local c=shown(me,"revenge_" .. part)
                if part=="halo" or part=="shine" then assert((not not c)==active) else assert(c) end
                if c then assert(c.x+c.width/2==limit) end
            end
            expect(me,pct,active and "Revenge" or hp==10000 and "Perfect" or nil)
        end
    end
    assert(scans==start_scans and queries==start_queries)
    press("gauge_label_ja")
    expect(me,100,"パーフェクト")
    press("gauge_label_ko")
    expect(me,100,"퍼펙트")
    press("gauge_label_off")
    expect(me,100)
    press("gauge_label_shared")
    press("revenge_limit_34")
    t.init()
    t.panel()
    press("gauge_details")
    expect(me,100,"Perfect")
    assert(shown(me,"revenge_dot").x+3==34 and saved().gauge_label=="shared")
    local snapshot=t.disk[path]
    e.MINI_ADDONS_RD_ACTION(nil,nil,"revenge_limit_45")
    e.MINI_ADDONS_RD_ACTION(nil,nil,"gauge_label_unknown")
    t.fail(true)
    e.MINI_ADDONS_RD_ACTION(nil,nil,"revenge_limit_44")
    t.fail(false)
    assert(t.disk[path]==snapshot and shown(me,"revenge_dot").x+3==34)
    local invalid=saved()
    invalid.revenge_limit,invalid.gauge_label=45,"unknown"
    t.disk[path]=vim.json.encode(invalid)
    t.init()
    t.panel()
    press("gauge_details")
    expect(me,100)
    assert(shown(me,"revenge_dot").x+3==44)
    flip("self_percent")
    expect(me)
    mine.HP=4500
    setup()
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
                local tall=i==1 and flags[7] and flags[5]
                local height=i==1 and flags[7] and (tall and 50 or 25) or 18
                local inset=tall and 0 or i==1 and 2 or 4
                assert(b.y+b.height-5==f.children.pcHpGauge.y+inset+height)
                assert(b.hit==0 and b.width==f.children.pcHpGauge.width)
                if fill and not tall then
                    check_fill(f,"hp",i==1 and 4 or 6,i==3 and 93 or 45,6)
                end
                if flags[j+2] then
                    local rim=shown(f,"perfect_rim")
                    assert(shown(f,"perfect_dot").x+3==91 and shown(f,"revenge_dot").x+3==44)
                    local label=shown(f,"hp_value")
                    assert(rim.y+rim.height <= (label and label.y or f.children.pcHpGauge.y+inset+2-b.y))
                end
            end
        end
        assert(not board(npc) and not me:GetChild("rd_relic"))
        assert(me.children.pcStaGauge.visible==0)
        assert(me.children.pcinfo_bg_R.image=="unique_pcinfo_gauge_relic_R")
        assert(me.children.pcinfo_bg_L.image==(flags[7] and "pcinfo3_bg_L" or "pcinfo_bg_L"))
    end
    assert(shown(me,"sta_value").text:find("43/55") and shown(me,"rp_value").text:find("720/1000"))
    flip("self_percent")
    flip("other_percent")
    press("gauge_label_en")
    expect(mate,44,"Revenge")
    expect(nearby,92,"Perfect")
    expect(npc)
    for _, limit in ipairs({34,44}) do
        press("revenge_limit_" .. limit)
        for _, hp in ipairs({0,1,3399,3400,3401,3499,3500,3501,4399,4400,4401,4499,4500,4501,8999,9000,9001,9999,10000}) do
            mine.HP=hp
            tick()
            local pct=hp>0 and math.max(1,math.floor(hp/100)) or 0
            local name=hp>0 and pct<=limit and "Revenge" or pct>=90 and "Perfect" or nil
            expect(me,pct,name)
            assert(overlay(me,"percent").text:find(name=="Revenge" and "FF8C9F" or name=="Perfect" and "70FF94" or "FFFFFF"))
            if hp>0 then tone(me,name=="Revenge" and red or name=="Perfect" and green or normal) end
        end
    end
    mine.HP=4500
    tick()
    assert(me.children.name.y==83)
    check_fill(me,"hp",1,45,11)
    check_fill(me,"rp",37,73,11)
    e.HEADSUPDISPLAY_OPTION.relic_equip=0
    tick()
    assert(not shown(me,"rp") and shown(me,"sta") and me.children.name.y==71)
    check_fill(me,"sta",25,79,11)
    flip("self_values")
    assert(board(me).height+board(me).y-5==56)
    check_fill(me,"sp",12,71,6)
    check_fill(me,"sta",19,79,6)
    e.HEADSUPDISPLAY_OPTION.relic_equip=1
    tick()
    assert(shown(me,"rp") and board(me).height+board(me).y-5==56 and me.children.name.y==60)
    check_fill(me,"sp",11,71,4)
    check_fill(me,"sta",16,79,4)
    check_fill(me,"rp",21,73,4)
    local stack=shown(me,"stack")
    assert(stack.x==0 and stack.width==101 and board(me).y+stack.y+stack.height==56)
    -- The last HP pixel sits two clear rows above SP, including on decorated HUDs.
    for _, hp in ipairs({10000, 5500, 1, 0, 10000}) do
        mine.HP, party.hp, remote.HP=hp,hp,hp
        tick()
        local width=hp==10000 and 101 or hp==5500 and 56 or hp==1 and 1 or 0
        check_fill(me,"hp",4,width,6)
        for _, f in ipairs({mate,nearby}) do
            check_fill(f,"hp",6,width,6)
            assert(not shown(f,"sp") and f.children.pcSpGauge.y==43)
            assert(board(f).y+shown(f,"hp_value").y+7==40)
        end
        local spark=shown(me,"spark")
        if hp==1 then assert(spark and spark.x==0) else assert(not spark) end
    end
    assert(mate.children.pcinfo_bg_L.image=="weekboss_default_hud_pcinfo_L")
    assert(nearby.children.pcinfo_bg_L.image=="unique_pcinfo_gauge_relic_L")
    mine.HP, party.hp, remote.HP=4500,4499,9200
    tick()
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
    expect(me,92)
    tone(me,normal)
    gear=equipped("aurellius_bless",4)
    event("EQUIP_ITEM_LIST_GET")
    tick()
    assert(queries==n+3 and not shown(me,"revenge_dot"))
    expect(me,92,"Perfect")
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
    expect(nearby,42,"Revenge")
    assert(not shown(nearby,"hp_value") and not shown(nearby,"sp_value"))
    hp.GetMaxPoint=function() return 0 end
    tick()
    assert(board(nearby).visible==0)
    expect(nearby)
    remote={HP=9000,maxHP=10000,SP=80,maxSP=141}
    nearby=hud("charbaseinfo1_33")
    tick()
    tone(nearby,green)
    expect(nearby,90,"Perfect")
    linked=false
    tick()
    assert(board(mate).visible==0)
    expect(mate)
    linked,on_map=true,false
    tick()
    assert(board(mate).visible==0)
    on_map=true
    tick()
    assert(board(mate).visible==1)
    mate.children.pcHpGauge.visible=0
    tick()
    assert(board(mate).visible==0 and mate.children.pcHpGauge.visible==0)
    expect(mate)
    mate.children.pcHpGauge.visible=1
    local external=me:add("sptext","{s11}601/851")
    external.y, external.height=58,8
    flip("self_values")
    assert(not shown(me,"hp_value") and external.visible==1 and external.y==58)
    t.check_switch("self_values","ON","MiniGaugeText")
    external.visible=0
    me:add("effecttext")
    tick()
    expect(me)
    t.check_switch("self_percent","ON","Vakarine Equip")
    assert(not shown(me,"hp_value") and not shown(me,"perfect_dot"))
    t.check_switch("self_values","ON","Vakarine Equip")
    me.children.effecttext.visible=0
    local function add_shield(f,y)
        local c=f:add("pcShieldGauge")
        c.x,c.y,c.width,c.height=(f.width-104)/2,y,104,15
        return c
    end
    local function beside(f,percent,state,side)
        local shield=f.children.pcShieldGauge
        local bar=f.children.pcHpGauge
        expect(f,percent,state,side)
        local value=overlay(f,"percent")
        if side=="left" then
            assert(value.x+value.width < math.min(shield.x,bar.x))
        else
            assert(value.x > math.max(shield.x+shield.width,bar.x+bar.width))
        end
        for _,c in ipairs({value,overlay(f,"state")}) do
            assert(c.x+c.width < shield.x or c.x > shield.x+shield.width or
                c.y+c.height <= shield.y or c.y >= shield.y+shield.height)
        end
        return value.x
    end
    local shield=add_shield(me,4)
    gear=nil
    event("EQUIP_ITEM_LIST_GET")
    mine.HP=10000
    tick()
    local origin=beside(me,100,"Perfect","left")
    local row=overlay(me,"percent").y
    for _,pct in ipairs({1,44,60,100}) do
        mine.HP=pct*100
        tick()
        local state=pct<=44 and "Revenge" or pct==100 and "Perfect" or nil
        assert(beside(me,pct,state,"left")==origin and overlay(me,"percent").y==row)
        assert(shield.x==298 and shield.y==4 and shield.width==104 and shield.height==15)
        assert(shown(me,"hp_value"))
    end
    press("gauge_label_ja")
    beside(me,100,nil,"left")
    tick()
    t.check_switch("self_percent","ON","shield")
    shield.visible=0
    tick()
    expect(me,100,"パーフェクト")
    shield.visible=1
    press("gauge_label_en")
    local other_shield=add_shield(nearby,7)
    local left_cap=nearby:add("pcinfo_bg_L")
    left_cap.x,left_cap.y,left_cap.width=126,30,25
    tick()
    beside(nearby,90,"Perfect","left")
    local other_value=overlay(nearby,"percent")
    assert(other_value.x+other_value.width < left_cap.x)
    -- A reused player frame must not inherit the previous shield offset.
    local previous=nearby
    nearby=hud("charbaseinfo1_33")
    tick()
    expect(nearby,90,"Perfect")
    nearby,t.frames.charbaseinfo1_33=previous,previous
    tick()
    beside(nearby,90,"Perfect","left")
    other_shield.visible=0
    tick()
    expect(nearby,90,"Perfect")
    assert(overlay(me,"percent").x==origin)
    -- Only the label row is obstructed here.
    shield.y,shield.height=2,9
    tick()
    expect(me,100)
    assert(overlay(me,"percent").y>=shield.y+shield.height)
    -- Sharing the same vertical range alone does not require a move.
    shield.x,shield.y,shield.height=420,4,15
    tick()
    expect(me,100,"Perfect")
    shield.x=298
    shield.y,shield.height=18,10
    tick()
    beside(me,100,"Perfect","left")
    shield.y,shield.height=12,16
    tick()
    beside(me,100,"Perfect","left")
    assert(not shown(me,"perfect_dot") and shield.visible==1)
    -- A narrow left margin sends the percentage to the other side.
    local bar=me.children.pcHpGauge
    bar.x,shield.x=16,16
    tick()
    beside(me,100,"Perfect","right")
    -- Neither side is wide enough, but the strip above the shield is free.
    me.width,shield.y,shield.height=136,18,10
    tick()
    expect(me,100)
    assert(overlay(me,"percent").y+14 < shield.y)
    me.width,bar.x,shield.x,shield.y,shield.height=700,298,298,4,15
    tick()
    assert(beside(me,100,"Perfect","left")==origin)
    flip("self_percent")
    expect(me)
    flip("self_percent")
    beside(me,100,"Perfect","left")
    shield.GetCurPoint=function() return 0 end
    shield.GetMaxPoint=function() return 0 end
    tick()
    assert(shown(me,"perfect_dot") and shown(me,"hp_value"))
    expect(me,100,"Perfect")
    assert(overlay(me,"percent").y==row)
    shield.GetMaxPoint=function() return 100 end
    tick()
    expect(me,100,"Perfect")
    local rp_owner=me:add("pcRelicGauge")
    tick()
    expect(me,100,"Perfect")
    assert(not shown(me,"rp") and rp_owner.visible==1 and shown(me,"sta"))
    rp_owner.visible=0
    mine.HP=4500
    shield.visible=0
    local hptext=me:add("hptext","{s11}4500/10000")
    hptext.y,hptext.height=21,11
    external.visible=1
    tick()
    assert(not shown(me,"hp_value") and shown(me,"rp"))
    check_fill(me,"hp",4,45,6)
    check_fill(me,"rp",21,73,4)
    local marker=shown(me,"perfect_rim")
    expect(me,45)
    assert(overlay(me,"percent").y+14<=hptext.y)
    assert(marker and board(me).y+marker.y+marker.height<=hptext.y)
    assert(hptext.y==21 and external.y==58 and me.children.name.y==78)
    shield.visible=1
    shield.GetCurPoint=function() return 50 end
    shield.GetMaxPoint=function() return 100 end
    tick()
    beside(me,45,nil,"left")
    assert(overlay(me,"percent").y+14<=hptext.y and not shown(me,"hp_value"))
    hptext.visible, external.visible=0,0
    tick()
    assert(shown(me,"hp_value") and me.children.name.y==83)
    beside(me,45,nil,"left")
    other_shield.visible=1
    tick()
    beside(nearby,90,"Perfect","left")
    event("TAKE_DAMAGE")
    event("BARRACK_GOSELECT")
    e[pending]()
    assert(board(me).visible==0 and me.children.pcStaGauge.visible==1)
    expect(me)
    expect(nearby)
    shield.visible,other_shield.visible=0,0
    event("GAME_START")
    t.panel()
    press("gauge_details")
    assert(shown(me,"hp_value") and shown(me,"rp") and shown(nearby,"hp"))
    expect(me,45)
    expect(nearby,90,"Perfect")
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
    expect(me)
    expect(nearby)
    assert(me.children.pcStaGauge.visible==1)
    press("resume")
    tick()
    assert(board(me).visible==1 and board(nearby).visible==1)
    expect(me,45)
    expect(nearby,90,"Perfect")
    map="GuildColony_Test"
    tick()
    expect(me)
    expect(mate)
    assert(board(me).visible==0 and board(mate).visible==0)
    map="Town"
    tick()
    event("BARRACK_GOSELECT")
    assert(board(me).visible==0 and board(mate).visible==0)
    assert(#t.errors==1,t.errors[2])
    print("PASS character gauge alignment, compact rows, decorated HUDs, empty and full fills")
    print("PASS HP percentages, optional state labels, moving Revenge marker, persistence and collisions")
    print("PASS shielded self and other HP percentages, side placement, tight margins and restoration")
    print("PASS character gauges: 128 combinations, three locales and sizes, HP boundaries, party and field PCs")
    print("PASS equipment, buffs, normalized HP, skin restoration, guild labels, external numbers and cleanup")
end
