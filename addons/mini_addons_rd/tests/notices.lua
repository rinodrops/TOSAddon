-- Render actual chat rows with the optional client fixture. No chat is sent.
return function(t)
    local e, ui, s, g = t.env, t.env.ui, t.env.session, t.nexus
    local press = t.press
    local function noop() end
    local function zero() return 0 end
    if e.TEST_HELPERS then e.TEST_HELPERS() end
    local clock = 3000
    e.os.time = function() return clock end
    e.imcTime = {GetAppTime = e.os.time}
    local code1, code2 = "@dicID_^*$ETC_20220830_069434$*^", "@dicID_^*$ETC_20220830_069435$*^"
    local code3 = "@dicID_^*$ETC_20221117_069848$*^"
    local translations = {[code1] = "Perfect on", [code2] = "Perfect off", [code3] = "Baubas"}
    e.dictionary.ReplaceDicIDInCompStr = function(key) return translations[key] or key end
    local log, rows, n = {}, {}, 0
    local frame = t.frameset("chatframe")
    local box = frame:add("chatgbox_TOTAL")
    frame.props.TEXTCHAT_FONTSTYLE_SYSTEM = "{#FFFFFF}"
    frame.props.TEXTCHAT_FONTSTYLE_NORMAL = "{#FAFAFA}"
    frame.props.CTRLSET_OFFSETX = 30
    function box:GetTopParentFrame() return frame end
    box.GetCurLine, box.GetVisibleLineCount, box.GetLineCount = zero, zero, zero
    function box:CreateOrGetControlSet(_, name, _, _, x, y)
        local row = self:add(name)
        row:SetOffset(x, y)
        row.EnableAutoResize = noop
        row:add("bg").SetAlpha = noop
        row:add("text"):Resize(120, 21)
        row:add("time")
        return row
    end
    ui.RBUTTONDOWN, ui.LBUTTONDBLCLICK, ui.LBUTTONDOWN = 71, 72, 73
    e.config.GetXMLConfig = zero
    e.GET_CHAT_FONT_SIZE = function() return 14 end
    e.CHAT_TEXT_LINKCHAR_FONTSET = function(_, msg) return msg end
    s.chat.GetRoomConfigColorType = zero
    s.ui = {
        GetMsgInfoSize = function() return #rows end,
        GetChatMsgInfo = function(_, i) return rows[i+1] end,
        GetChatMsg = function() return {AddSystemMsg = function(_, msg, _, kind, color)
            assert(kind == "System")
            log[#log+1] = {msg, color}
        end} end
    }
    if not e.TEST_HELPERS then
        e.CHAT_SYSTEM = function(msg, color) s.ui.GetChatMsg():AddSystemMsg(msg, true, "System", color) end
        e.RESIZE_CHAT_CTRL = function(_, row) row:Resize(456, 21) return nil, "done" end
        e.DRAW_CHAT_MSG = function(_, start)
            local ypos = 0
            for i = 1, #rows do
                local row = box.children["cluster_" .. i]
                if i > start then
                    row = row or box:CreateOrGetControlSet("", "cluster_" .. i, nil, nil, 20, ypos)
                    row.y = ypos
                    local _, value = e.RESIZE_CHAT_CTRL(box, row)
                    assert(value == "done")
                end
                ypos = row.y + row.height
            end
            return 1
        end
    end
    local observed, coins = 0, 0
    local system, draw, resize = e.CHAT_SYSTEM, e.DRAW_CHAT_MSG, e.RESIZE_CHAT_CTRL
    if g then
        g.aoh_settings = {}
        e.Archeology_helper_match = function() observed = observed + 1 end
        e.Indun_panel_save_settings = function() coins = coins + 1 end
        e.CHAT_SYSTEM = function(msg, color)
            e.Indun_panel_CHAT_SYSTEM(nil, {msg, color})
            return system(msg, color)
        end
        e.DRAW_CHAT_MSG = function(group, ...)
            e.Archeology_helper_DRAW_CHAT_MSG(nil, {group})
            return draw(group, ...)
        end
    end
    local installed, drawing = e.CHAT_SYSTEM, e.DRAW_CHAT_MSG
    local function add(text, kind)
        n = n + 1
        local key = tostring(n)
        rows[n] = {
            GetMsg = function() return text end, GetMsgType = function() return kind or "System" end,
            GetMsgInfoID = function() return key end, GetCommanderName = function() return "Sender" end,
            GetRoomID = function() return "0" end, GetToName = function() return "" end,
            GetColor = function() return "FF6347" end, GetTimeStr = function() return "13:45" end
        }
        assert(e.DRAW_CHAT_MSG(box.name, n-1, frame) == 1)
        return assert(box.children["cluster_" .. key])
    end
    press("page_6")
    press("switch_chat_system")
    t.check_switch("chat_system", "ON")
    local market = "!@#$StartBlackMarketBetween$*$Start$*$12$*$End$*$16#@!"
    assert(e.CHAT_SYSTEM == installed and e.DRAW_CHAT_MSG == drawing)
    e.CHAT_SYSTEM("EVENT_TOS_WHOLE_GET_SUCCESS_MSG$*$DAILY$*$15$*$", "FF6347")
    assert(#log == 1 and log[1][2] == "FF6347")
    if g then assert(coins == 1 and g.indun_panel_settings.etc.toscoin == 15) end
    assert(add(code1, "Normal").visible == 1)
    assert(add(code2).visible == 0)
    assert(add("Perfect on").height == 0)
    local alert = add(market)
    assert(alert.visible == 0 and alert.height == 0)
    assert(add(market, "Normal").visible == 1)
    assert(add("Failed: " .. market).visible == 1)
    assert(add("Rewards: Perfect on").visible == 1)
    assert(add("!@#$StartBlackMarketBetweenExtra$*$X$*$1#@!").visible == 1)
    assert(add("No translation").visible == 1)
    assert(add("Loot received").y == 6 * 21)
    assert(e.DRAW_CHAT_MSG(box.name, 0, frame) == 1 and alert.height == 0)
    -- Archeology Helper coalesces the two adjacent, identical market strings.
    if g then assert(observed == n - 1 and g.ah_seen_box[box.name].size == n) end
    press("switch_chat_system")
    assert(resize == e.RESIZE_CHAT_CTRL and alert.visible == 1 and alert.height == 21)
    for i = 1, n do assert(box.children["cluster_" .. i].y == 21 * (i - 1)) end

    local function notice(raw, msg)
        msg = msg or "NOTICE_Dm_Global_Shout"
        e[t.events[msg]](nil, msg, raw)
    end
    local function boss(kind, name, zone)
        return "!@#${name}" .. kind .. "FieldBoss{map}$*$name$*$|$#" .. name .. "#$|$*$map$*$|$#" .. zone .. "#$|#@!"
    end
    local up = boss("Appear", "Boss", "Area")
    local down = boss("Disappear", "Boss", "Area")
    local special = "!@#$AppearFieldBoss_ep14_2_d_castle_3{name}$*$name$*$|$#" .. code3 .. "#$|#@!"
    local gone = "!@#${name}DisappearFieldBoss$*$name$*$" .. code3 .. "#@!"
    log = {}
    notice(up)
    notice(special)
    assert(#log == 0)
    press("switch_event_shout")
    for _, raw in ipairs({"", "Unknown", market, "!@#${name}AppearFieldBoss{map}#@!",
            up .. down, "prefix " .. up, boss("Appear", "{a fake}", "Area")}) do notice(raw) end
    notice(nil)
    assert(#log == 0)
    notice(up)
    notice(up)
    notice(boss("Appear", "Boss", "Elsewhere"))
    notice(up)
    notice(down)
    notice(down)
    assert(#log == 3 and log[1][1]:find("Area") and log[2][1]:find("Elsewhere") and log[3][1]:find("消滅"))
    notice(up)
    assert(#log == 4 and log[4][1]:find("出現"))
    press("switch_event_shout")
    press("switch_baubas_call")
    notice(up)
    notice(special, "NOTICE_Dm_BossAppear")
    notice(special)
    notice(gone, "NOTICE_Dm_BossKill")
    assert(#log == 6 and log[5][1]:find("Castle") and log[6][1]:find("Baubas"))
    press("switch_event_shout")
    notice(special)
    notice(boss("Appear", "Baubas", "Castle"))
    notice(gone)
    notice(boss("Disappear", code3, "Castle"))
    assert(#log == 8)
    clock = clock + 10
    notice(gone)
    assert(#log == 9)
    press("switch_chat_system")
    press("switch_group_chat")
    local hidden = add(code1)
    local ch = t.frames.mini_addons_rd_channels
    assert(hidden.visible == 0 and ch.visible == 1)
    t.pause()
    notice(up)
    assert(#log == 9 and hidden.visible == 1 and ch.visible == 0 and e.RESIZE_CHAT_CTRL == resize)
    press("resume")
    assert(ch.visible == 1)
    local hidden2 = add(code2)
    e[t.events.BARRACK_GOSELECT]()
    notice(up)
    e[t.events.ZONE_TRAFFICS]()
    assert(#log == 9 and hidden2.visible == 1 and ch.visible == 0 and e.RESIZE_CHAT_CTRL == resize)
    assert(t.frames.chat.children.edit_to_bg.children.title_to.events[1] == "")
    e[t.events.GAME_START]()
    assert(ch.visible == 1)
    notice(up)
    assert(#log == 10)
    print("PASS chat filtering, observer order, local boss notices, deduplication and cleanup")
end
