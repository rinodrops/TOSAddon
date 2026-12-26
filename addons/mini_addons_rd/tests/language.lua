-- Display language is an RD preference. Switching it must not apply other
-- actions, change the client locale or affect another account.
return function(t)
    local e, ui = t.env, t.ui
    local settings = ui.children.settings.children
    local path = t.root .. "832.json"
    local origin = "../addons/mini_addons/832_1.json"
    local source = vim.json.encode({ui_language="ko", quest_hide=1})
    local names = {ja="日本語", en="English", ko="한국어"}
    local automatic = {Japanese="ja", kr="ko", English="en", Thai="en"}
    local labels = {
        ja={"表示言語", "自動", "表示", "共通設定"},
        en={"Language", "Auto", "View", "General settings"},
        ko={"표시 언어", "자동", "표시", "공통 설정"}
    }
    local function plain(c) return (c.text:gsub("{[^}]*}", "")) end
    local function check(code, actual, error)
        local words = labels[actual]
        assert(plain(settings.language) == words[1])
        if not error then assert(plain(ui.children.headline) == words[4]) end
        local edge
        for _, key in ipairs({"auto", "ja", "en", "ko"}) do
            local b = settings["lang_" .. key]
            assert(b.visible == 1 and b.args[1] == "lang_" .. key)
            assert(plain(b) == (names[key] or words[2]) and b:GetTextWidth() <= b.width)
            assert((settings["lang_" .. key .. "_fill"].tone == "FFC6D6DF") == (key == code))
            assert(not edge or edge == b.x)
            edge = b.x + b.width
        end
        t.layout(ui)
    end
    local function gear()
        t.panel()
        t.press("gear")
    end
    local function cfg(size)
        local v = {version=2, ui_scale=size, paused=false, zoom=356, channel_scale=130, party_ids="1,41",
            x=1911, y=1030, solodun_week="20261221", cast_991=1}
        for k in pairs(t.allowed) do v[k] = false end
        return v
    end
    t.disk[origin] = source
    for _, country in ipairs({"Japanese", "kr", "English", "Thai"}) do
        local auto = automatic[country]
        t.login("832",country)
        for _, size in ipairs({100,115,130}) do
            t.disk[path] = vim.json.encode(cfg(size))
            t.init()
            t.panel()
            local before = t.disk[path]
            e.MINI_ADDONS_RD_ACTION(nil,nil,"lang_ko")
            assert(t.disk[path] == before)
            t.press("gear")
            check("auto", auto)
            e.MINI_ADDONS_RD_ACTION(nil,nil,"lang_invalid")
            assert(t.disk[path] == before)
            for _, code in ipairs({"ko","en","ja","auto"}) do
                local actual = code == "auto" and auto or code
                t.press("lang_" .. code)
                check(code, actual)
                assert(e.option.GetCurrentCountry() == country)
                assert(ui.x + ui.width <= 1920 and ui.y + ui.height <= 1080)
                local v = vim.json.decode(t.disk[path])
                assert(v.ui_language == code and v.ui_scale == size and v.channel_scale == 130 and not v.paused)
                assert(v.x == 1911 and v.y == 1030 and v.cast_991 == 1 and v.solodun_week == "20261221")
                assert(v.party_ids == "1,41" and not v.bet_enabled and not v.rp_charge and not v.coin_use)
                assert(not v.weekly_boss_reward and not v.solodun_reward and not v.status_upgrade)
                t.press("back")
                assert(plain(ui.children.options.children.caption_page_1) == labels[actual][3])
                for i = 1,6 do
                    t.press("page_" .. i)
                    t.layout(ui)
                    local shop = ui.children.options.children.shop_size
                    if i == 3 then
                        assert(shop.visible == 1 and shop:GetTextWidth() <= shop.width, shop.text)
                        local expected = {ja="商店アイコンの大きさ", en="Shop icon size", ko="상점 아이콘 크기"}
                        assert(plain(shop) == expected[actual])
                    elseif shop then assert(shop.visible == 0) end
                    for name,c in pairs(ui.children.options.children) do
                        if c.visible == 1 and name:match("^name_") then
                            assert(c:GetTextWidth() <= c.width, name .. ": " .. c.text)
                        end
                    end
                end
                t.init()
                gear()
                check(code,actual)
            end
        end
    end
    t.login("832","Japanese")
    local v = cfg(115)
    v.ui_language, v.paused = "und", true
    t.disk[path] = vim.json.encode(v)
    t.init()
    gear()
    check("auto","ja")
    local before = t.disk[path]
    t.fail(true)
    t.press("lang_en")
    t.fail(false)
    assert(t.disk[path] == before)
    check("auto","ja",true)
    t.press("lang_en")
    check("en","en")
    t.press("import")
    t.press("apply")
    v = vim.json.decode(t.disk[path])
    assert(t.disk[origin] == source and v.paused and v.quest_hide and v.ui_language == "en")
    t.press("gear")
    before = t.disk[path]
    t.login("833","kr")
    e.MINI_ADDONS_RD_ACTION(nil,nil,"lang_ja")
    assert(t.disk[path] == before and not t.disk[t.root .. "833.json"])
    e.MINI_ADDONS_RD_START()
    gear()
    check("auto","ko")
    e.MINI_ADDONS_RD_CLEAR_SEEN()
    e.MINI_ADDONS_RD_ACTION(nil,nil,"lang_en")
    assert(not t.disk[t.root .. "833.json"])
    t.login("832","kr")
    e.MINI_ADDONS_RD_START()
    gear()
    check("en","en")
    t.press("lang_auto")
    check("auto","ko")
    t.disk[path] = "{"
    t.init()
    gear()
    assert(settings.lang_en.enabled == 0)
    e.MINI_ADDONS_RD_ACTION(nil,nil,"lang_en")
    assert(t.disk[path] == "{" and plain(settings.language) == labels.ko[1])
    assert(#t.errors == 1, t.errors[2])
    print("PASS RD language selection, fallback, account isolation, import, failed save and tab widths")
end
