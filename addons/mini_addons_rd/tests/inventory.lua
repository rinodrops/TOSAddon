-- Synthetic fixed bags. With a client snapshot, run the extracted client
-- filter and the actual Inventory Plus postprocessors in both load orders.
return function(t)
    local e, g, press = t.env, t.nexus, t.press
    local function noop() end
    local function identity(x) return x end
    local path = t.root .. "880.json"
    local v07 = {version = 2, zoom = 336, ui_scale = 115, paused = false, party_ids = "13,68"}
    for key in pairs(t.allowed) do v07[key] = false end
    v07.inventory_mod, v07.icor_status_search = nil, nil
    t.disk[path] = vim.json.encode(v07)
    t.login("880", "Japanese")
    t.init()
    t.panel()
    press("page_5")
    t.check_switch("inventory_mod", "OFF")
    t.check_switch("icor_status_search", "OFF")
    local f = t.frameset("inventory")
    local tab = f:add("inventype_Tab")
    function tab:GetSelectItemIndex() return self.index or 0 end
    tab.SelectTab = t.forbid
    f.Invalidate = noop
    local slots, over, entries, classes = {}, {}, {}, {}
    local lookups, passes = 0, 0
    local function alpha(self, n) self.alpha = n end
    local function index(self, n)
        for _, c in pairs(self.children) do
            if n == 0 then return c end
            n = n - 1
        end
    end
    local function ui_methods(c)
        c.GetChildByIndex, c.SetAlpha = index, alpha
        function c:RemoveChild(name) self.children[name] = nil end
        c.GetUserIValue = function(self, key) return tonumber(self.props[key]) or 0 end
        local create = c.CreateOrGetControl
        function c:CreateOrGetControl(...)
            local sub = create(self, ...)
            if not sub.SetAlpha then ui_methods(sub) end
            return sub
        end
    end
    local function add(id, cls, options, overflow)
        local list = overflow and over or slots
        local n = #list + 1
        local guid = (overflow and "o" or "g") .. n
        cls = cls or classes[id]
        cls.Icon = cls.Icon or "image" .. id
        cls.Name = cls.Name or ("item" .. id)
        cls.ClassName = cls.ClassName or "key" .. id
        cls.ClassID = id
        classes[id] = cls
        local obj = setmetatable(options or {}, {__index = cls})
        local slot = t.widget(guid)
        ui_methods(slot)
        slot:Resize(60, 60)
        local info = {type = id, ext = n, count = 1, image = cls.Icon,
            GetIESID = function() return guid end, GetImageName = function(self) return self.image end}
        slot.icon = {GetInfo = function() return info end, Set = function(_, image, kind, key, ext, ies, count)
            assert(kind == "Item" and key == id and ies == guid and ext == n and count == info.count)
            info.image = image
        end}
        entries[guid] = {type = id, GetObject = function() return obj end, GetIESID = info.GetIESID}
        slot.props.INV_SLOT_ALPHA, slot.alpha = 100, 100
        list[n] = slot
        return slot
    end
    local icor = add(1, {GroupName = "Icor", ClassName = "Icor_EP16", MarketTrade = "NO",
        kind = "Growth", sub = "Icor"}, {RandomOption_5 = "STR"})
    local other = add(1, nil, {RandomOption_1 = "DEX"}, true)
    local card = add(2, {kind = "Card", MarketCategory = "Card_Normal", TooltipImage = "art"})
    local gem = add(3, {kind = "Gem", MarketCategory = "Gem_GemSkill", GroupName = "Gem", SkillName = "Blast"})
    local recipe = add(4, {kind = "Craft", sub = "Recipe", ItemType = "Recipe"})
    local ancient = add(5, {ClassName = "Ancient_Card_Wolf"})
    local first = add(6, {Name = "Potion", MaxStack = 1, ItemType = "Consume"})
    local dup = add(6)
    local high = add(7, {ClassName = "Gem_560", MarketCategory = "Gem_High_Color"})
    local belt = add(8, {ItemType = "Equip", kind = "Equip", ClassName = "EP15_belt"})
    local latest = add(9, {GroupName = "Icor", ClassName = "Icor_EP18"})
    local future = add(10, {GroupName = "Icor", ClassName = "Icor_EP19"})
    local special = add(11, {ItemType = "Equip", kind = "Equip", ClassName = "EP16_high_shoulder"})
    local summon = add(12, {kind = "Card", MarketCategory = "Card_Summon", TooltipImage = "art"})
    local prefix = add(13, {LegendPrefix = "legend"})
    local earring = add(14, {GroupName = "Earring", EarringSpecialOption_1 = "Wizard"})
    local old = add(15, {GroupName = "Gem_High_Color", ClassName = "Gem_480"})
    local unknown = add(16, {GroupName = "Gem_High_Color", ClassName = "Gem_580"})
    local missing = add(17, {GroupName = "Icor"}, {RandomOption_2 = "None"})
    local badge = icor:add("invSlotState")
    badge:SetOffset(2, 17)
    badge:Resize(31, 15)
    local count = icor:add("invSlotCount")
    local bar = icor:add("lifetimegauge"):add("gauge")
    local foreign = icor:add("invSlotForeign")
    foreign:SetAlpha(71)
    local function slotset(list)
        return {GetSlotCount = function() return #list end, GetSlotByIndex = function(_, i)
            lookups = lookups + 1
            return list[i + 1]
        end}
    end
    e.INV_TAB_COUNT = 1
    e.INV_FIXED_SLOTSET_OF_TAB = function(frame, n)
        assert(frame == f and (n == 0 or n == 1))
        return slotset(n == 0 and slots or over)
    end
    e._invFixedIndexOf, e._invFixedOverSlotOf = {}, {o1 = 0}
    local function reindex()
        e._invFixedIndexOf = {}
        for i, slot in ipairs(slots) do
            if slot.icon then e._invFixedIndexOf[slot.icon:GetInfo():GetIESID()] = i end
        end
    end
    reindex()
    e._INV_FIXED_FRAME, e.INV_FIXED_BUILD = identity, noop
    e._INV_FIXED_SLOT_OF_INDEX = function(_, i) return slots[i] end
    e._INV_UPDATE_SEARCH_TABS = function(_, jump) assert(not jump) passes = passes + 1 end
    e.INV_FIXED_SLOT_BY_GUID = function(_, guid) return guid == "o1" and other or slots[e._invFixedIndexOf[guid]] end
    e.session.GetInvItemByGuid = function(guid) return entries[guid] end
    e.session.GetInvItemCountByType = function() return 2 end
    e.session.GetInvItemSortedList = t.forbid
    e.GetClassByType = function(_, id) return classes[id] end
    e.GetClass = function(kind)
        return ({Recipe = {TargetItem = "output"}, Item = {Icon = "crafted"}, Skill = {Icon = "blast"},
            Monster = {Icon = "wolf"}, LegendSetItem = {Name = "Azure"}, Job = {Name = "Wizard"}})[kind]
    end
    e.shared_item_earring = {get_max_special_option_count = function() return 2 end}
    e.TryGetProp = function(obj, key, def) return obj[key] or def end
    e.GetIES, e.GET_ITEM_ICON_IMAGE = identity, function(cls) return cls.Icon end
    e.ClMsg = function(key) return ({STR = "力", DEX = "敏捷"})[key] end
    e.dictionary = {ReplaceDicIDInCompStr = identity}
    e.DESTROY_CHILD_BYNAME = function(slot, key) slot.children[key] = nil end
    e.INV_GET_ITEM_TAG = e.INV_GET_ITEM_TAG or function(obj) return obj.kind, obj.sub end
    local function reset(_, _, guid)
        local slot = e.INV_FIXED_SLOT_BY_GUID(f, guid)
        local a = f.props.SEARCH_CAP == "" and 100 or 35
        slot.alpha, slot.props.INV_SLOT_ALPHA = a, a
        if slot == icor then count.alpha, bar.alpha = a, a end
    end
    e.INV_REFRESH_SLOT_FILTER_ALPHA = e.INV_REFRESH_SLOT_FILTER_ALPHA or reset
    local stock = e.INV_FIXED_APPLY_FILTER or function()
        for guid in pairs(entries) do reset(f, 0, guid) end
        passes = passes + 1
    end
    if g then
        e.ADDONS = {yomae = {_NEXUS_ADDONS = g}}
        e.imcTime = {GetAppTimeMS = function() return 0 end}
        e.Inventory_plus_perf, e.Inventory_plus_invtree_notify = noop, noop
        e.Inventory_plus_gem_match = function() return false end
        e.SET_ITEM_TOOLTIP_TYPE, e.Indun_panel_entry_t = noop, identity
        g.FUNCS = {INV_FIXED_APPLY_FILTER = stock}
        g.settings.inventory_plus = {use = 0}
        g.invtree = {shown = false}
        g.inv_plus_settings = {slot_mod = 0, icor_search = 0, tree = 1, merge = 1, merge_items = {6}}
        e.INV_FIXED_APPLY_FILTER = e.Inventory_plus_INV_FIXED_APPLY_FILTER
    else
        e.INV_FIXED_APPLY_FILTER = stock
    end
    local filter = e.INV_FIXED_APPLY_FILTER
    local function tick(n)
        for i = 1, n or 1 do t.tick() end
        assert(#t.errors == 1, t.errors[2])
        assert(not (g and g.inv_post_err_n))
    end
    local function search(words, kind, detail)
        f.props.SEARCH_CAP = words:lower()
        f.props.INV_QUICK_FILTER, f.props.INV_FILTER_DETAIL = kind or "All", detail or "All"
        local before = passes
        e.INV_FIXED_APPLY_FILTER(f, false)
        tick()
        assert(passes == before + 1)
    end
    local function child(slot, key) return slot:GetChild(key) end
    local function image(slot) return slot.icon:GetInfo():GetImageName() end
    local function notify(msg) e[assert(t.events[msg])](nil, msg) end
    search("")
    press("switch_inventory_mod")
    tick()
    assert(child(icor, "rd_trade").hit == 0 and child(icor, "rd_edge_1"))
    assert(child(icor, "rd_trade"):GetY() >= badge:GetY() + badge:GetHeight())
    assert(image(card) == "art" and image(gem) == "icon_blast")
    assert(image(summon) == "image12" and child(gem, "rd_item_pic").image == "image3")
    assert(child(ancient, "rd_item_pic").image == "wolf")
    assert(child(recipe, "rd_item_pic").image == "crafted" and child(recipe, "rd_item_pic").hit == 0)
    assert(child(high, "rd_edge_1").tone ~= child(old, "rd_edge_1").tone)
    assert(child(belt, "rd_edge_4").hit == 0)
    for _, slot in ipairs({latest, special, future, unknown}) do assert(not child(slot, "rd_edge_1")) end
    search("力   敏捷")
    assert(icor.alpha == 35 and child(icor, "rd_trade").alpha == 35)
    press("switch_icor_status_search")
    tick()
    assert(icor.alpha == 100 and other.alpha == 100 and missing.alpha == 35)
    assert(count.alpha == 100 and bar.alpha == 100 and foreign.alpha == 71)
    assert(child(icor, "rd_trade").alpha == 100)
    search("力　敏捷")
    assert(icor.alpha == 100 and other.alpha == 100)
    search("力")
    assert(icor.alpha == 100 and other.alpha == 35)
    search("力")
    assert(icor.alpha == 100)
    search("力 敏捷", "Growth", "Gem")
    assert(icor.alpha == 35 and other.alpha == 35)
    search("力 敏捷", "Growth", "Icor")
    assert(icor.alpha == 100 and other.alpha == 100)
    search("力 敏捷", "Equip")
    assert(icor.alpha == 35 and other.alpha == 35)
    search("[ % .*")
    assert(icor.alpha == 35 and first.alpha == 35)
    search("POT AZU WIz")
    assert(first.alpha == 100 and prefix.alpha == 100 and earring.alpha == 100)
    search("力")
    press("switch_icor_status_search")
    assert(icor.alpha == 35 and count.alpha == 35 and bar.alpha == 35 and child(icor, "rd_trade"))
    press("switch_icor_status_search")
    assert(icor.alpha == 100)
    press("switch_inventory_mod")
    assert(icor.alpha == 100 and not child(icor, "rd_trade") and image(card) == "image2")
    assert(not child(belt, "rd_edge_4") and not child(recipe, "rd_item_pic"))
    press("switch_inventory_mod")
    search("")
    local before = lookups
    tick(3)
    assert(lookups - before <= 36)
    -- Moving or losing a GUID must not restore its art onto the next item.
    local function exchange()
        gem.icon, recipe.icon = recipe.icon, gem.icon
        gem.icon:GetInfo().image = "image" .. gem.icon:GetInfo().type
        recipe.icon:GetInfo().image = "image" .. recipe.icon:GetInfo().type
        reindex()
    end
    e.ui.GetLiftIcon = function() return gem.icon end
    exchange()
    tick()
    assert(image(recipe) == "image3")
    e.ui.GetLiftIcon = nil
    tick(2)
    assert(child(gem, "rd_item_pic").image == "crafted" and image(recipe) == "icon_blast")
    exchange()
    notify("INV_REARRANGE_RESULT")
    tick()
    assert(child(recipe, "rd_item_pic").image == "crafted" and image(gem) == "icon_blast")
    local held = recipe.icon
    recipe.icon = nil
    notify("INV_ITEM_REMOVE")
    tick()
    assert(not child(recipe, "rd_item_pic"))
    recipe.icon = held
    notify("INV_ITEM_ADD")
    notify("UPDATE_LOCK_STATE")
    tick()
    assert(child(recipe, "rd_item_pic"))
    card.icon:GetInfo().image = "external"
    press("switch_inventory_mod")
    assert(image(card) == "external")
    card.icon:GetInfo().image = "image2"
    press("switch_inventory_mod")
    f:ShowWindow(0)
    tick()
    t.check_switch("inventory_mod", "ON", "所持品")
    before = lookups
    notify("INV_ITEM_LIST_GET")
    tick(3)
    assert(lookups == before)
    f:ShowWindow(1)
    local fixed = e.INV_FIXED_SLOTSET_OF_TAB
    e.INV_FIXED_SLOTSET_OF_TAB = noop
    tick()
    assert(image(card) == "image2")
    e.INV_FIXED_SLOTSET_OF_TAB = fixed
    tick()
    assert(image(card) == "art")
    tab.index = 1
    tick()
    tab.index = 0
    tick()
    if g then
        local opts = g.inv_plus_settings
        g.settings.inventory_plus.use, g.inv_plus_started = 1, true
        local function post()
            e.Inventory_plus_inv_post(f, "toggle")
            tick()
        end
        for _, m in ipairs({0, 1}) do
            for _, q in ipairs({0, 1}) do
                opts.slot_mod, opts.icor_search, g.inv_deco_revert = m, q, true
                post()
                search("力 敏捷")
                for _, pair in ipairs({{icor, "trade"}, {recipe, "recipe_pic"},
                    {gem, "skill_pic"}, {ancient, "ancient_pic"}}) do
                    local slot, suffix = pair[1], pair[2]
                    assert((child(slot, "nx_" .. suffix) ~= nil) == (m == 1))
                    assert((child(slot, slot == icor and "rd_trade" or "rd_item_pic") ~= nil) == (m == 0))
                end
                assert(image(card) == "art" and image(gem) == "icon_blast")
                assert(child(icor, "rd_edge_1") and child(high, "rd_edge_1"))
                assert(icor.alpha == 100 and other.alpha == 100)
                t.check_switch("inventory_mod", "ON", m == 1 and "等級枠のみ" or nil)
                t.check_switch("icor_status_search", "ON", q == 1 and "Inventory Plus" or nil)
                search("Pot x")
                assert(dup.alpha == 10 and child(first, "nx_dup_cnt") and first.alpha == 100)
                search("力", "Growth", "Gem")
                assert(icor.alpha == 35 and other.alpha == 35)
                search("")
            end
        end
        opts.icor_search = 0
        post()
        search("Pot x")
        assert(dup.alpha == 10)
        opts.merge_items, g.inv_plus_merge_map = {}, nil
        post()
        assert(dup.alpha == 100 and not child(first, "nx_dup_cnt"))
        opts.merge_items, g.inv_plus_merge_map = {6}, nil
        post()
        assert(dup.alpha == 10 and child(first, "nx_dup_cnt"))
        press("switch_inventory_mod")
        search("WIZ none")
        assert(earring.alpha == 100)
        opts.icor_search = 1
        post()
        assert(earring.alpha == 35)
        opts.icor_search = 0
        post()
        assert(earring.alpha == 100)
        press("switch_inventory_mod")
        search("力")
        opts.icor_search = 1
        post()
        assert(icor.alpha == 100)
        g.invtree.shown = true
        tick()
        t.check_switch("inventory_mod", "ON", "分類表示")
        t.check_switch("icor_status_search", "ON", "分類表示")
        assert(not child(high, "rd_edge_1") and child(icor, "nx_trade"))
        g.invtree.shown = false
        local body = f:add("inventoryGbox"):add("nx_tree_body")
        tick()
        assert(not child(high, "rd_edge_1"))
        body:ShowWindow(0)
        post()
        assert(child(high, "rd_edge_1"))
        local get = e.Inventory_plus_opt
        e.Inventory_plus_opt = function(k)
            if k == "icor_search" then error("Unavailable setting") end
            return get(k)
        end
        tick()
        t.check_switch("icor_status_search", "ON", "設定が確認")
        assert(child(high, "rd_edge_1"))
        e.Inventory_plus_opt = nil
        tick()
        assert(child(high, "rd_edge_1") and not child(icor, "rd_trade"))
        t.check_switch("inventory_mod", "ON", "等級枠のみ")
        e.Inventory_plus_opt = get
        tick()
        g.inv_plus_started, g.inv_deco_revert = nil, true
        post()
        assert(child(icor, "rd_trade") and not child(icor, "nx_trade") and icor.alpha == 100)
    end
    search("力")
    t.pause()
    assert(icor.alpha == 35 and image(card) == "image2" and not child(icor, "rd_trade"))
    press("resume")
    tick()
    assert(image(card) == "art" and icor.alpha == 100)
    local saved = vim.json.decode(t.disk[path])
    assert(saved.inventory_mod and saved.icor_status_search and saved.party_ids == "13,68")
    assert(e.INV_FIXED_APPLY_FILTER == filter and e.session.GetInvItemSortedList == t.forbid)
    notify("BARRACK_GOSELECT")
    tick()
    assert(not child(recipe, "rd_item_pic") and icor.alpha == 35)
    t.init()
    tick()
    assert(child(recipe, "rd_item_pic") and icor.alpha == 100)
    print("PASS fixed bag, overflow, grade borders, OR search, slot reuse and restoration" ..
        (g and ", four Inventory Plus combinations and category view" or ""))
end
