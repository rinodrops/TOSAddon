-- Only the simulated filesystem is available to the add-on.
return function(source)
  local original = "../addons/tpjoyext/stg_tpjoyext.lua"
  local target = "../addons/tpjoyext_rd/stg_tpjoyext_rd.lua"
  local legacy = [[
local stg = {};
  stg["RideOverRide"] = false;  -- legacy
  stg["AutoDisOma"] = true;
  stg["MsgBoxOK1"] = true;
  stg["MsgBoxOK2"] = true;
  stg["Unknown"] = true;
  stg["RideOverRide"] = true and do_something();
return stg;
]]
  local function run(old, current)
    local saves, legacyReads = 0, 0
    local function open(path, mode)
      assert(mode == "r" and (path == original or path == target))
      local data = current
      if path == original then
        legacyReads = legacyReads + 1
        data = old
      end
      if data == nil then
        return nil
      end
      return {
        lines = function()
          return data:gmatch("[^\r\n]+")
        end,
        close = function() end,
      }
    end
    local util = {
      PCL = function(fn, ...)
        return fn(...)
      end,
      SaveStg = function(name, path, flags, layout)
        assert(name == "TPJOYEXT_RD" and path == target and current == nil)
        saves = saves + 1
        current = ""
        for _, item in ipairs(layout) do
          if item.name ~= "_" then
            current = current .. ('stg["%s"] = %s;\n'):format(item.name, tostring(flags[item.name]))
          end
        end
      end,
    }
    local env = {
      GET_CHILD_RECURSIVELY = function()
        local function noop() end
        return { EnableHideUpdate = noop, SetUpdateScript = noop, Start = noop }
      end,
      io = { open = open },
      GetTpUtil = function()
        return util
      end,
      ipairs = ipairs,
    }
    env._G = env
    setfenv(assert(loadstring(source)), env)()
    local addon = { RegisterMsg = function() end }
    env.TPJOYEXT_RD_ON_INIT(addon, {})
    env.TPJOYEXT_RD_ON_INIT(addon, {})
    local flags = env.TPJOYEXT_RD.Stg
    assert(flags.Unknown == nil and not flags.MsgBoxOK2)
    return flags, saves, legacyReads
  end

  local flags, saves, reads = run(nil, nil)
  assert(saves == 1 and reads == 1 and flags.RideOverRide and not flags.MsgBoxOK1 and not flags.AutoDisOma)
  flags, saves, reads = run(legacy, nil)
  assert(saves == 1 and reads == 1 and not flags.RideOverRide and flags.MsgBoxOK1 and flags.AutoDisOma)
  flags, saves, reads = run(legacy, 'stg["RideOverRide"] = true;')
  assert(saves == 0 and reads == 0 and flags.RideOverRide and not flags.AutoDisOma)
  print("PASS new settings, legacy import, existing RD settings")
end
