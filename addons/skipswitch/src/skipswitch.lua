-- SkipSwitch by rinodrops. Only user preferences are shared across sessions.
local settings_path = "../addons/skipswitch/settings.json"
local prefs = {npc = false, book = false, expanded = false}
local save_failed = false
local page, due
local inventory_hooked, requesting = false, false

local function read_settings()
    local file = io.open(settings_path, "r")
    if not file then return end
    local data = file:read(4097)
    file:close()
    -- The client decoder accepts trailing input. Expect a single flat object.
    if not data or #data > 4096 or not data:match("^%s*{[^{}]*}%s*$") or data:find(",%s*}") then return end
    return require("json_imc").decode(data)
end

local function load_settings()
    local ok, saved = pcall(read_settings)
    if not ok or type(saved) ~= "table" then return end
    prefs.npc = saved.npc == true
    prefs.book = saved.book == true
    prefs.expanded = saved.expanded == true
    if type(saved.x) == "number" and type(saved.y) == "number"
        and saved.x % 1 == 0 and saved.y % 1 == 0 then
        prefs.x, prefs.y = saved.x, saved.y
    end
end

local function write_settings()
    local data = require("json_imc").encode(prefs)
    local file, _, code = io.open(settings_path, "w")
    if not file and code == 2 and os and os.execute then
        -- A manual IPF-only install may lack the folder supplied by the ZIP.
        os.execute([[if not exist "..\addons\skipswitch" mkdir "..\addons\skipswitch"]])
        file = io.open(settings_path, "w")
    end
    if not file then return false end
    local written = file:write(data)
    local closed = file:close()
    return written and closed
end

local function save_settings()
    local ok, saved = pcall(write_settings)
    if not (ok and saved) and not save_failed then
        CHAT_SYSTEM("[SkipSwitch] Cannot save settings. Check the addons/skipswitch folder.")
    end
    save_failed = not (ok and saved)
end

local function position_panel(frame)
    if not prefs.x then return end
    local x = math.max(0, math.min(prefs.x, ui.GetClientInitialWidth() - frame:GetWidth()))
    local y = math.max(0, math.min(prefs.y, ui.GetClientInitialHeight() - frame:GetHeight()))
    frame:SetPos(x, y)
end

function SKIPSWITCH_ON_DRAG_END(frame)
    local x, y = frame:GetX(), frame:GetY()
    if prefs.x == x and prefs.y == y then return end
    prefs.x, prefs.y = x, y
    position_panel(frame)
    save_settings()
end

local function update_buttons(frame)
    local function label(name, enabled)
        local button = GET_CHILD(frame, name, "ui::CButton")
        local state = enabled and "{#8df5ab}ON" or "{#e2e4e8}OFF"
        button:SetText("{ol}{s13}" .. name .. " " .. state)
        button:ShowWindow(prefs.expanded and 1 or 0)
    end
    frame:Resize(prefs.expanded and 224 or 64, 26)
    position_panel(frame)
    local active = (prefs.npc and "{#8df5ab}N" or "") .. (prefs.book and "{#ffcf72}B" or "")
    GET_CHILD(frame, "SS", "ui::CButton"):SetText("{ol}{s13}SS" .. (active ~= "" and " " .. active or ""))
    label("NPC", prefs.npc)
    label("BOOK", prefs.book)
end

local function apply_change(frame)
    update_buttons(frame)
    save_settings()
end

function SKIPSWITCH_TOGGLE_PANEL(frame)
    prefs.expanded = not prefs.expanded
    apply_change(frame)
end

local function cancel()
    page, due = nil, nil
end

local function schedule()
    if prefs.npc and page and not page.sent then
        due = imcTime.GetAppTime() + 0.2
    else
        due = nil
    end
end

function SKIPSWITCH_TOGGLE_NPC(frame)
    prefs.npc = not prefs.npc
    schedule()
    apply_change(frame)
end

function SKIPSWITCH_TOGGLE_BOOK(frame)
    prefs.book = not prefs.book
    apply_change(frame)
end

-- NEXT and OK share a frame type. Keep the event that identified the page.
local dialog_types = {DIALOG_CHANGE_NEXT = 1, DIALOG_CHANGE_OK = 1, DIALOG_CHANGE_SELECT = 2}

function SKIPSWITCH_ON_DIALOG(frame, msg, key)
    if page and page.msg == "DIALOG_CHANGE_SELECT"
        and (msg == "DIALOG_ADD_SELECT" or msg == "DIALOG_ADD_SELECT_MULTIPLE") then
        -- Option rows can arrive separately from the greeting.
        return
    end
    if not dialog_types[msg] or type(key) ~= "string" or key == "" or key == "None" then
        cancel()
        return
    end

    frame:ShowWindow(1)
    local map = session.GetMapName()
    local target = session.GetTargetHandle()
    if not map or map == "" or map == "None" or target == nil then
        cancel()
        return
    end
    if page and page.msg == msg and page.key == key and page.map == map and page.target == target then
        return
    end
    page = {msg = msg, key = key, map = map, target = target, steps = 0}
    schedule()
end

local blockers = {
    "questreward", "inputstring", "editmsgbox", "shop",
    "warningmsgbox", "warningmsgbox_ex", "warningmsgbox_item", "directormode"
}

local function current_dialog(dialog)
    if not dialog or dialog:IsVisible() ~= 1 or dialog:GetUserIValue("DialogType") ~= dialog_types[page.msg]
        or dialog:GetUserIValue("DialogNewOpen") ~= 0 or dialog:GetUserValue("DIALOGOKSCRIPT") ~= "None"
        or g_lastClassName ~= page.key or session.GetMapName() ~= page.map
        or session.GetTargetHandle() ~= page.target or ui.GetFirstMsgBox() ~= nil then
        return false
    end
    for _, name in ipairs(blockers) do
        local frame = ui.GetFrame(name)
        if frame and frame:IsVisible() == 1 then
            return false
        end
    end
    return true
end

local function advance()
    local now = imcTime.GetAppTime()
    local dialog = ui.GetFrame("dialog")
    if not current_dialog(dialog) or now > due + 1 then
        cancel()
        return
    end
    local menu = ui.GetFrame("dialogselect")
    local choosing = menu and menu:IsVisible() == 1
    if choosing and page.msg ~= "DIALOG_CHANGE_SELECT" then
        cancel()
        return
    end

    local text = GET_CHILD(dialog, "textlist", "ui::CFlowText")
    -- Reveal text on the first tick after the client sets up the flow control.
    -- This affects only the current text and never sends a dialogue action.
    if not page.revealed then
        local current = page
        current.revealed = true
        if type(text.PassAllText) == "function" then
            text:PassAllText()
        end
        if page ~= current or not due then
            return
        end
    end
    if page.msg == "DIALOG_CHANGE_OK" or choosing then
        page.sent, due = true, nil
        return
    end
    if now < due then
        return
    end
    local flowing = text:IsFlowed()
    if flowing == 1 and page.steps < 16 and (text:IsNextPage() == 0 or text:IsNextPage() == 1) then
        -- The standard skip handler reveals text before advancing a full page.
        page.steps = page.steps + 1
        page.revealed = false
        schedule()
    elseif flowing == 0 then
        -- Retire this event before calling out. NEXT can arrive synchronously.
        page.sent, due = true, nil
        if page.msg == "DIALOG_CHANGE_SELECT" then
            -- Open the client's choice list without selecting an entry.
            if menu and menu:IsVisible() == 0 then
                DIALOG_ON_DIRECT_SELECT_DLG_LIST(dialog)
            end
            return
        end
    else
        cancel()
        return
    end
    DIALOG_ON_SKIP(dialog, "DIALOG_SKIP", "", 0)
end

function SKIPSWITCH_TICK(frame)
    if due and prefs.npc then
        local ok, err = pcall(advance)
        if not ok then
            cancel()
            prefs.npc = false
            apply_change(frame)
            print("[SkipSwitch] Dialogue paused: " .. tostring(err))
        end
    end
    return 1
end

local function book_guid(inv_item)
    if inv_item and type(REQUEST_SUMMON_BOSS_TX) == "function" then
        local obj = GetIES(inv_item:GetObject())
        if obj and obj.Script == "SCR_SUMMON_MONSTER_FROM_CARDBOOK" then
            local guid = inv_item:GetIESID()
            if type(guid) == "string" and guid ~= "" and guid ~= "None" then
                return guid
            end
        end
    end
end

local function hook_inventory()
    local previous = BEFORE_APPLIED_NON_EQUIP_ITEM_OPEN
    if inventory_hooked or type(previous) ~= "function" then
        return
    end
    inventory_hooked = true
    BEFORE_APPLIED_NON_EQUIP_ITEM_OPEN = function(inv_item, ...)
        if not prefs.book then
            return previous(inv_item, ...)
        end
        local valid, guid = pcall(book_guid, inv_item)
        if not valid or not guid then
            return previous(inv_item, ...)
        end
        -- The client checks the lock, HP and cooldown. Never pass a handled
        -- request down the chain, even if the client reports an error.
        if not requesting then
            requesting = true
            local ok, err = pcall(REQUEST_SUMMON_BOSS_TX, guid)
            requesting = false
            if not ok then
                print("[SkipSwitch] Card book request failed: " .. tostring(err))
            end
        end
    end
end

function SKIPSWITCH_ON_START(frame)
    cancel()
    hook_inventory()
    update_buttons(frame)
    frame:ShowWindow(1)
end

function SKIPSWITCH_ON_INIT(addon, frame)
    load_settings()
    frame:SetEventScript(ui.LBUTTONUP, "SKIPSWITCH_ON_DRAG_END")
    addon:RegisterMsg("GAME_START", "SKIPSWITCH_ON_START")
    addon:RegisterMsg("GAME_START_3SEC", "SKIPSWITCH_ON_START")
    for _, msg in ipairs({
        "DIALOG_CHANGE_NEXT", "DIALOG_CHANGE_OK", "DIALOG_CHANGE_SELECT", "DIALOG_CLOSE",
        "DIALOG_ADD_SELECT", "DIALOG_ADD_SELECT_MULTIPLE", "DIALOG_NUMBER_RANGE",
        "DIALOG_TEXT_INPUT", "DIALOG_DIRECT_SELECT_DLG_LIST", "DIALOG_SKIP",
        "DIALOG_ESCAPE", "ESCAPE_PRESSED", "LEAVE_TRIGGER"
    }) do
        addon:RegisterMsg(msg, "SKIPSWITCH_ON_DIALOG")
    end
    local timer = GET_CHILD(frame, "addontimer", "ui::CAddOnTimer")
    timer:SetUpdateScript("SKIPSWITCH_TICK")
    timer:Start(0.05)
    SKIPSWITCH_ON_START(frame)
end
