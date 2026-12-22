-- Use the standard option editor when available, with synthetic scrolls
-- and a class list whose order and available rows can change between opens.
return function(t)
    local e, path = t.env, t.root .. "907.json"
    local main = t.frameset("high_hairenchant")
    local f = t.frameset("hairenchant_option")
    local function panel() return t.frames.mini_addons_rd_hair end
    local function noop() end
    local function ensure() assert(#t.errors == 1, t.errors[2]) end
    local classes, ids, gear, scroll, running, blocked, restricted
    local lists, edits = {}, {}
    local function add(name)
        local c = f:add(name)
        c.GetTopParentFrame = function() return f end
        return c
    end
    for _, k in ipairs({"setupSlot","setupItemName","mainBg","repeatRule","skillRankNote","goalAdd","limitRule",
        "attemptLabel","repeatUp","repeatDown","attemptUnit","setupFooter","setupCost","setupStatus","repeatStart"}) do add(k) end
    local count, back, all, any, rank = add("repeatCnt"), add("repeatBack"), add("modeAll"), add("modeAny"), add("rank_up")
    back:Resize(104,36)
    back:SetOffset(208,544)
    f:Resize(514,600)
    f:SetLayerLevel(100)
    f:SetUserValue("SKILL_GOAL", "Skills")
    f:SetUserValue("RULE_ALL", "All")
    f:SetUserValue("RULE_ANY", "Any")
    main.GetMargin = function() return {left=1120,top=66,right=0,bottom=0} end
    all.Select = function() all:SetCheck(1) any:SetCheck(0) end
    any.Select = function() all:SetCheck(0) any:SetCheck(1) end
    for _, c in ipairs({all,any,rank}) do c.IsChecked = function(self) return self.checked end end
    for i = 1, 3 do
        local list, edit = add("goalOption" .. i), add("goalMinimum" .. i)
        lists[i], edits[i] = list, edit
        add("goalUnit" .. i):SetText("or above")
        add("goalRemove" .. i):SetOffset(456,264)
        add("goal" .. i .. "Up")
        add("goal" .. i .. "Down")
        function list:ClearItems() self.items = {} end
        function list:AddItem(key, _, value) self.items[#self.items+1] = {key=key, value=value} end
        function list:GetSelItemIndex() return self.index end
        function list:GetSelItemKey() return self.items[self.index+1].key end
        function list:GetSelItemValue() return self.items[self.index+1].value end
        function list:SelectItem(index) self.index = index end
        function list:SelectItemByKey(key)
            for pos, item in ipairs(self.items) do
                if key == item.key and not (blocked == i and item.value == 13) then
                    self.index = pos - 1
                    e.ENCHANT_DROPLIST_SELECT(f, list)
                    return
                end
            end
        end
    end
    local api = {}
    e.shared_enchant_special_option = api
    api.get_value_range = function(name, grade, current, i)
        if name == "HIDDEN" or name == "ALLSKILL" and current ~= "A" then return {0,0} end
        if restricted and i == 2 then return {0,0} end
        if grade == "low" and name == "ALLSKILL" then return {0,0} end
        return {5, grade == "low" and 9 or 100}
    end
    e.GetClassList = function(kind) if kind == "enchant_special_option" then return classes, #classes end end
    e.GetClassByIndexFromList = function(list, i) return list[i+1] end
    e.GetClassByType = function(kind, k) if kind == "enchant_special_option" then return ids[k] end end
    e.session.GetInvItemByGuid = function(k)
        local obj = k == "gear-907" and gear or k == "paper-907" and scroll
        if obj then return {GetObject=function() return obj end} end
    end
    e.config.GetServiceNation = function() return "JPN" end
    e.HAIRENCHANT_SET_ENABLED = function(frame, name, on) frame:GetChild(name):SetEnable(on and 1 or 0) end
    e.HAIRENCHANT_CTRL = function(frame, name) return frame:GetChild(name) end
    e.HIGH_HAIRENCHANT_IS_REPEATING = function() return running end
    e.HAIRENCHANT_SCROLL_STOCK = function() return 300 end
    e.HAIRENCHANT_REQUEST, e.HIGH_HAIRENCHANT_START_REPEAT = t.forbid, t.forbid
    e.SET_SLOT_ITEM_IMAGE = noop
    e.GET_COMMAED_STRING, e.ScpArgMsg, e.ClMsg = tostring, tostring, tostring
    local read
    if e.TEST_HAIR_PRESETS then
        read = e.TEST_HAIR_PRESETS()
    else
        api.get_enchant_item_grade = function(item) return item.StringArg == "enchantchip_high" and "high" or "low" end
        api.get_item_rank = function(item) return item.EnchantItemRank == 3 and "A" or "D" end
        e.HAIRENCHANT_OPTION_OPEN_FRAME = function()
            if main:GetUserIValue("ResetRepeatSettings") == 0 then return end
            f:SetUserValue("RepeatConfigReady", 1)
            f:SetUserValue("RepeatConfigRank", api.get_item_rank(gear))
            main:SetUserValue("ResetRepeatSettings", 0)
            for i, list in ipairs(lists) do
                list:ClearItems()
                list:AddItem(0,"",-1)
                for j, cls in ipairs(classes) do
                    if cls.ClassName ~= "HIDDEN" then list:AddItem(j,cls.ClassName,cls.ClassID) end
                end
                list:SelectItem(0)
                edits[i]:SetText("")
                f:SetUserValue("RepeatGoalVisible" .. i, i == 1 and 1 or 0)
            end
            all:Select()
            rank:SetCheck(0)
            count:SetText("")
        end
        e.HAIRENCHANT_ADD_GOAL = function()
            for i = 1, 3 do
                local k = "RepeatGoalVisible" .. i
                if f:GetUserIValue(k) == 0 then f:SetUserValue(k,1) return end
            end
        end
        e.HAIRENCHANT_REMOVE_GOAL = function(_, _, _, i)
            f:SetUserValue("RepeatGoalVisible" .. i,0)
            lists[i]:SelectItem(0)
            edits[i]:SetText("")
        end
        e.ENCHANT_DROPLIST_SELECT = noop
        e.HAIRENCHANT_OPTION_MODE_CHANGED = function() f:GetChild("repeatStart"):SetEnable(count:GetText() == "" and 0 or 1) end
    end
    local open = e.HAIRENCHANT_OPTION_OPEN_FRAME
    local function reopen()
        main:SetUserValue("ResetRepeatSettings", 1)
        e.HAIRENCHANT_OPTION_OPEN_FRAME(f)
        t.tick()
        ensure()
    end
    local function reset(locale, size, restore)
        t.login("907", locale or "Japanese")
        blocked, restricted, running = nil, false, false
        ids = {[11]={ClassName="ATK", ClassID=11}, [12]={ClassName="DEF", ClassID=12},
            [13]={ClassName="ALLSKILL", ClassID=13}, [14]={ClassName="HIDDEN", ClassID=14}}
        classes = {ids[14],ids[11],ids[12],ids[13]}
        gear, scroll = {EnchantItemRank=0, Name="Hat"}, {StringArg="enchantchip_high"}
        main:SetUserValue("itemIES", "gear-907")
        main:SetUserValue("Enchant", "paper-907")
        main:SetUserValue("EnchantPending", 0)
        main:SetUserValue("EnchantScrollCount", 300)
        main:ShowWindow(1)
        f:ShowWindow(1)
        if not restore then
            local cfg = {version=2, paused=false, zoom=336, ui_scale=size or 115}
            for k in pairs(t.allowed) do cfg[k] = false end
            t.disk[path], t.disk[path .. ".bak"] = vim.json.encode(cfg), nil
        end
        t.init()
        reopen()
        t.panel()
        t.press("page_5")
        if not restore then
            t.check_switch("hair_enchant","OFF",true)
            assert(not f:GetChild("rd_hair"))
            t.press("switch_hair_enchant")
        end
        ensure()
        t.check_switch("hair_enchant","ON",true)
        t.layout(t.ui)
        local b = assert(f:GetChild("rd_hair"))
        assert(b.x + b.width < back.x and math.abs(b.y + b.height/2 - back.y - back.height/2) <= 1)
    end
    local function press(k, row)
        local parent = k == "rd_hair" and f or row and panel():GetChild("row" .. row) or panel()
        local b = assert(parent:GetChild(k), k)
        assert(b.visible == 1 and b:IsEnable() == 1, k)
        e[b.events[1]](parent,b,b.args[1])
        ensure()
        if panel() and panel().visible == 1 then t.layout(panel()) end
    end
    local function save(name)
        panel():GetChild("preset_name"):SetText(name)
        press("save")
    end
    local function set(i, id, min)
        if f:GetUserIValue("RepeatGoalVisible" .. i) ~= 1 then e.HAIRENCHANT_ADD_GOAL(f) end
        for j, cls in ipairs(classes) do
            if cls.ClassID == id then lists[i]:SelectItemByKey(j) end
        end
        edits[i]:SetText(tostring(min))
    end
    local function state()
        local res = {any:IsChecked(), rank:IsChecked(), count:GetText(), f:GetChild("repeatStart"):IsEnable()}
        for i = 1, 3 do
            res[#res+1] = lists[i]:GetSelItemValue()
            res[#res+1] = edits[i]:GetText()
            res[#res+1] = f:GetUserIValue("RepeatGoalVisible" .. i)
        end
        return table.concat(res, "/")
    end
    local function goals()
        set(1,11,8)
        set(2,11,19)
        set(3,13,6)
        any:Select()
        rank:SetCheck(1)
        count:SetText("251")
        e.HAIRENCHANT_OPTION_MODE_CHANGED(f)
    end
    for _, locale in ipairs({"Japanese","English","kr"}) do
        for _, size in ipairs({100,115,130}) do
            reset(locale, size)
            goals()
            press("rd_hair")
            local before = state()
            if locale == "Japanese" and size == 115 then
                panel():GetChild("preset_name"):SetText("Draft 1")
                t.press("gear")
                for _, lang in ipairs({{"ko","프리셋","새로 저장"}, {"auto","プリセット","新規保存"}}) do
                    t.press("lang_" .. lang[1])
                    t.tick()
                    assert(f:GetChild("rd_hair").text:find(lang[2], 1, true))
                    assert(panel():GetChild("save").text:find(lang[3], 1, true))
                    assert(panel():GetChild("preset_name"):GetText() == "Draft 1" and state() == before)
                end
                t.press("back")
            end
            save("[A] 魔法|20%")
            local raw = vim.json.decode(t.disk[path]).hair_presets
            assert(raw and not raw:find("251") and not raw:find("907") and state() == before)
            press("close")
            classes = {ids[12],ids[13],ids[14],ids[11]}
            reopen()
            set(1,12,10)
            count:SetText("12")
            press("rd_hair")
            press("apply", 1)
            assert(state() == "1/1//0/11/8/1/11/19/1/13/6/1", state() .. " " .. panel().children.info.text)
            if read then
                local got, mode, n, up, reason, skill = read(f, main)
                assert(#got == 3 and got[2].minimum == 19 and got[3].name == "ALLSKILL")
                assert(mode == "OR" and n == 0 and up and reason == "REPEAT_COUNT_INVALID" and skill == "A")
            end
            t.press("switch_hair_enchant")
            assert(not f:GetChild("rd_hair") and panel().visible == 0 and e.HAIRENCHANT_OPTION_OPEN_FRAME == open)
        end
    end
    print("PASS hair presets, 3 languages, 3 sizes, reordered lists, duplicate options and cleared count")
    reset()
    goals()
    press("rd_hair")
    save("[A] 魔法|20%")
    local initial = t.disk[path]
    save("   ")
    save("{img bad}")
    save("[A] 魔法|20%")
    assert(t.disk[path] == initial)
    reset("English", 130, true)
    press("rd_hair")
    assert(panel().children.row1.children.name.text:find("[A] 魔法|20%", 1, true))
    set(1,12,8)
    count:SetText("7")
    e.HAIRENCHANT_OPTION_MODE_CHANGED(f)
    local before = state()
    -- A missing candidate after the first two rows were selected must
    -- restore the original drop lists without changing input or visibility.
    blocked = 3
    press("apply",1)
    assert(state() == before and panel().children.info.text:find("row 3"))
    -- If an edit field clips a value after selection, restore the entire
    -- form including the old attempt count, flags and button state.
    blocked = nil
    local set_text = edits[2].SetText
    edits[2].SetText = function(self, value) set_text(self, value == "19" and "18" or value) end
    press("apply",1)
    assert(state() == before, state() .. " vs " .. before)
    edits[2].SetText = set_text
    blocked, restricted = nil, true
    press("apply",1)
    assert(state() == before and panel().children.info.text:find("row 2"))
    restricted = false
    scroll.StringArg = "enchantchip_low"
    t.tick()
    assert(panel().visible == 0)
    reopen()
    set(1,12,7)
    count:SetText("3")
    e.HAIRENCHANT_OPTION_MODE_CHANGED(f)
    before = state()
    press("rd_hair")
    press("apply",1)
    assert(state() == before and panel().children.info.text:find("range in row 2"))
    scroll.StringArg = "enchantchip_high"
    reopen()
    rank:SetCheck(1)
    press("rd_hair")
    save("Rank")
    goals()
    press("apply",2)
    assert(state() == "0/1//0/-1//1/-1//0/-1//0", state())
    set(1,11,5)
    set(2,12,8)
    set(3,11,29)
    e.HAIRENCHANT_REMOVE_GOAL(f,nil,"",2)
    rank:SetCheck(0)
    save("Gap")
    goals()
    press("apply",3)
    assert(state() == "0/0//0/11/5/1/-1//0/11/29/1", state())
    if read then
        local got, mode, _, up = read(f,main)
        assert(#got == 2 and mode == "AND" and not up and got[2].minimum == 29)
    end
    save("Fourth")
    save("Fifth")
    assert(panel().children.page.text:find("2 / 2"))
    press("prev")
    local saved = t.disk[path]
    press("delete",1)
    press("cancel",1)
    assert(t.disk[path] == saved)
    t.fail(true)
    press("delete",2)
    press("confirm",2)
    press("overwrite",1)
    press("confirm",1)
    save("Failed")
    t.fail(false)
    assert(t.disk[path] == saved and panel().children.info.text:find("Save failed"))
    press("overwrite",1)
    press("confirm",1)
    goals()
    press("apply",1)
    assert(state() == "0/0//0/11/5/1/-1//0/11/29/1", state())
    press("next")
    press("delete",1)
    press("confirm",1)
    assert(panel().children.page.text:find("1 / 1"))
    local final = t.disk[path]
    assert(not final:find("Fifth") and not final:find("Failed"))
    reset("Japanese", 115, true)
    goals()
    press("rd_hair")
    press("apply",1)
    assert(state() == "0/0//0/11/5/1/-1//0/11/29/1")
    press("delete",1)
    local stale = panel().children.row1.children.confirm
    running = true
    e[stale.events[1]](nil, stale, stale.args[1])
    t.tick()
    assert(t.disk[path] == final and panel().visible == 0 and not f:GetChild("rd_hair"))
    running = false
    for _, mode in ipairs({"gear","scroll","rank","pending","main","hidden","reopened","pause","barracks"}) do
        t.disk[path] = final
        reset(nil,nil,true)
        goals()
        press("rd_hair")
        local current = state()
        if mode == "gear" then main:SetUserValue("itemIES","moved")
        elseif mode == "scroll" then main:SetUserValue("Enchant","None")
        elseif mode == "rank" then gear.EnchantItemRank = 3
        elseif mode == "pending" then main:SetUserValue("EnchantPending",1)
        elseif mode == "main" then main:ShowWindow(0)
        elseif mode == "hidden" then f:ShowWindow(0)
        elseif mode == "reopened" then e.HAIRENCHANT_OPTION_OPEN_FRAME(f)
        elseif mode == "pause" then t.pause()
        else e.MINI_ADDONS_RD_CLEAR_SEEN() end
        t.tick()
        assert(panel().visible == 0 and state() == current, mode)
        ensure()
    end
    print("PASS hair preset persistence, rollback, rank-only and sparse goals, paging, save failure and interruption")
end
