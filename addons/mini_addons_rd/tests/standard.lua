-- Confirm behavior that can be left to the current client without installing either Nexus.
return function(source)
    local cid, is_private = 1, false
    local values = {my = 255, other = 170, boss = 10}
    local native = {
        system_option_setting = {Settings = {pc_id = {}}},
        config = {
            GetServiceNation = function() return "GLOBAL_JPN" end,
            SetMyEffectTransparency = function(n) values.my = n end,
            SetOtherEffectTransparency = function(n) values.other = n end,
            SetBossMonsterEffectTransparency = function(n) values.boss = n end,
            GetMyEffectTransparency = function() return values.my end,
            GetOtherEffectTransparency = function() return values.other end,
            GetBossMonsterEffectTransparency = function() return values.boss end,
            GetXMLConfig = function() return 1 end,
            SetEvolutionStoneEffect = function() end
        },
        get_evolution_stone_effect_value = function() return 0 end,
        COLONY_PERF_ACTIVE = function() return false end,
        session = {
            GetMySession = function() return {GetCID = function() return cid end} end,
            loginInfo = {GetChannel = function() return 3 end},
            serverState = {GetZoneInst = function() return {mapID = 1, channel = 3} end}
        },
        GET_PRIVATE_CHANNEL_ACTIVE_STATE = function() return is_private end,
        GET_SUFFIX_PRIVATE_CHANNEL = function(map, ch) assert(map == 1 and ch == 4) return "*" end,
        GET_CHANNEL_STRING = function(zone, long, suffix)
            assert(zone.channel == 3 and long == false)
            return "CH4" .. (suffix or ""), "100"
        end,
        save_json = function() end,
        string = string, math = math, table = table, tonumber = tonumber,
        GET_CHILD_RECURSIVELY = function(frame, name) return frame[name] end,
        GET_CHILD = function(frame, name) return frame[name] end,
        tolua = {cast = function(c) return c end},
        COLONY_WAR_RESTART_BY_MYSTIC_UPDATE = function() end,
        ScpArgMsg = function(_, _, n) return tostring(n) end
    }
    setfenv(assert(loadstring(source, "@client_ui")), native)()
    local function value()
        return {
            SetLevel = function(c, n) c.level = n end,
            GetLevel = function(c) return c.level end,
            AdjustFontSizeByWidth = function() end,
            GetWidth = function() return 120 end,
            GetTextWidth = function() return 98 end,
            SetTextByKey = function(c, key, v) c[key] = v end,
            SetText = function(c, v) c.text = v end
        }
    end

    local options = {}
    for _, k in ipairs({"my", "other", "boss_monster"}) do
        options["effect_transparency_" .. k] = value()
        options["effect_transparency_" .. k .. "_value"] = value()
    end
    native.APPLY_EFFECT_TRANSPARENCY_OPTION(options)
    for _, t in ipairs({
        {"my", 23, native.CONFIG_MY_EFFECT_TRANSPARENCY},
        {"other", 112, native.CONFIG_OTHER_EFFECT_TRANSPARENCY},
        {"boss_monster", 201, native.CONFIG_BOSSMON_EFECT_TRANSPARENCY}
    }) do
        local slider = options["effect_transparency_" .. t[1] .. "_value"]
        slider:SetLevel(t[2])
        t[3](options, slider)
    end
    cid = 2
    native.APPLY_EFFECT_TRANSPARENCY_OPTION(options)
    assert(values.my == 255 and values.other == 170 and values.boss == 10)
    cid = 1
    native.APPLY_EFFECT_TRANSPARENCY_OPTION(options)
    assert(values.my == 23 and values.other == 112 and values.boss == 201)
    assert(options.effect_transparency_my.opValue == "9%")

    local channel = {curchannel = value(), traffic = value(), GetChild = function(f, k) return f[k] end}
    native.UPDATE_CURRENT_CHANNEL_TRAFFIC(channel)
    assert(channel.curchannel.value == "CH4" and channel.traffic.value == "100")
    is_private = true
    native.UPDATE_CURRENT_CHANNEL_TRAFFIC(channel)
    assert(channel.curchannel.value == "CH4*" and channel.traffic.value == "100")

    local restart = {COUNT = 30, restart6btn = value(),
        GetUserIValue = function(f, k) return f[k] end, SetUserValue = function(f, k, v) f[k] = v end}
    native.COLONY_WAR_RESTART_UPDATE(restart)
    assert(restart.COUNT == 29 and restart.restart6btn.text:find("30"))
    native.COLONY_WAR_RESTART_UPDATE(restart)
    assert(restart.COUNT == 28 and restart.restart6btn.text:find("29"))
    print("PASS stock UI: per-character effects, channel labels, colony timer")
end
