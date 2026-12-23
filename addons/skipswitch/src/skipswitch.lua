-- SkipSwitch by rinodrops. Only user preferences are shared across sessions.
local settings_path = "../addons/skipswitch/settings.json"
local prefs = {npc = false, book = false, expanded = false, ui_scale = 115}
local scales, popup_name = {100, 115, 130}, "skipswitch_sizes"
local jp, show_sizes, placed_x, placed_y
local function px(n) return math.floor((n * prefs.ui_scale + 50) / 100) end
local function t(ja, en) return jp and ja or en end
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
    prefs.ui_scale = (saved.ui_scale == 115 or saved.ui_scale == 130) and saved.ui_scale or 100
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
    return not save_failed
end

local function fit(c, x, y, w, h)
    c:SetGravity(ui.LEFT, ui.TOP)
    c:Resize(px(x + w) - px(x), px(y + h) - px(y))
    c:SetMargin(px(x), px(y), 0, 0)
    c:SetOffset(px(x), px(y))
    return c
end

local function bounds()
    if FRAME_HUD_SCREEN_BOUNDS then
        local _, w, h = FRAME_HUD_SCREEN_BOUNDS()
        if w and h and w > 0 and h > 0 then return w, h end
    end
    return ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
end

local function position_sizes(frame, popup)
    local w, h = bounds()
    local x = frame:GetX() + frame:GetWidth() - popup:GetWidth()
    local y = frame:GetY() + frame:GetHeight() + 4
    if y + popup:GetHeight() > h then y = frame:GetY() - popup:GetHeight() - 4 end
    popup:SetPos(math.max(0, math.min(x, w - popup:GetWidth())), math.max(0, math.min(y, h - popup:GetHeight())))
end

-- Only the visible popup intercepts input outside the bar.
local function draw_sizes(frame)
    local p = ui.GetFrame(popup_name)
    if not show_sizes then
        if p then p:ShowWindow(0) end
        return
    end
    p = p or ui.CreateNewFrame("notice_on_pc", popup_name, 0, 0, 0, 0)
    AUTO_CAST(p)
    p:SetSkinName("None")
    p:SetTitleBarSkin("None")
    -- Above the HUD (92), below the character window (94).
    p:SetLayerLevel(93)
    p:SetGravity(ui.LEFT, ui.TOP)
    p:EnableMove(0)
    p:EnableHittestFrame(1)
    p:EnableHitTest(1)
    p:Resize(px(274), px(44))
    local function make(kind, key, x, y, w, h)
        local c = p:CreateOrGetControl(kind, key, px(x), px(y), px(w), px(h))
        AUTO_CAST(c)
        return fit(c, x, y, w, h)
    end
    local bg = make("groupbox", "bg", 0, 0, 274, 44)
    bg:EnableDrawFrame(1)
    bg:EnableScrollBar(0)
    bg:SetSkinName("blackbox_op_80")
    bg:EnableHitTest(0)
    local label = make("richtext", "caption", 10, 12, 77, 21)
    label:EnableHitTest(0)
    label:SetText("{ol}{s" .. px(14) .. "}" .. t("表示サイズ", "UI size"))
    local function fill(key, x, y, w, h, tone)
        local c = make("picture", key, x, y, w, h)
        c:SetEnableStretch(1)
        c:SetImage("fullwhite")
        c:SetColorTone(tone)
        c:EnableHitTest(0)
        fit(c, x, y, w, h)
    end
    fill("track", 84, 8, 180, 27, "FF727E87")
    local titles = jp and {"小", "標準", "大"} or {"Small", "Standard", "Large"}
    for i, scale in ipairs(scales) do
        local x, key, active = 84 + (i - 1) * 60, "size" .. scale, scale == prefs.ui_scale
        fill(key .. "Fill", x + 1, 9, i == 3 and 58 or 59, 25, active and "FFC6D6DF" or "FF232B32")
        local b = make("button", key, x, 8, 60, 27)
        b:SetSkinName("None")
        b:SetText("{s" .. px(jp and 14 or 12) .. "}{b}" .. (active and "{#15232C}" or "{#E3E9ED}") .. titles[i])
        b:SetEventScript(ui.LBUTTONUP, "SKIPSWITCH_SIZE")
        b:SetEventScriptArgNumber(ui.LBUTTONUP, scale)
    end
    position_sizes(frame, p)
    p:ShowWindow(1)
end

local function position_panel(frame)
    local w, h = bounds()
    if w <= 0 or h <= 0 then return end
    local x = math.max(0, math.min(prefs.x or frame:GetX(), w - frame:GetWidth()))
    local y = math.max(0, math.min(prefs.y or frame:GetY(), h - frame:GetHeight()))
    frame:SetPos(x, y)
    placed_x, placed_y = x, y
end

function SKIPSWITCH_ON_DRAG_END(frame)
    local x, y = frame:GetX(), frame:GetY()
    if placed_x == x and placed_y == y then return end
    prefs.x, prefs.y = x, y
    position_panel(frame)
    if show_sizes then draw_sizes(frame) end
    save_settings()
end

local function update_buttons(frame)
    local visible = prefs.expanded and 1 or 0
    local function label(name, enabled, x, w, hint)
        local button = GET_CHILD(frame, name, "ui::CButton")
        fit(button, x, 0, w, 26)
        button:SetTextTooltip(hint)
        button:ShowWindow(visible)
        local title = GET_CHILD(frame, name .. "Label", "ui::CRichText")
        fit(title, x, 0, w - 74, 26):SetText("{ol}{s" .. px(14) .. "}" .. name)
        title:ShowWindow(visible)
        -- The full button owns the click. The checkboxes are native artwork only.
        for _, scale in ipairs(scales) do
            local c = GET_CHILD(frame, name .. scale, "ui::CCheckBox")
            if scale == prefs.ui_scale then
                fit(c, x + w - 74, 1, 74, 23)
                c:SetCheck(enabled and 1 or 0)
                c:SetText("{ol}{s" .. px(13) .. "}" .. (enabled and "{#99EDB4}ON" or "{#D6DDE1}OFF"))
                c:EnableHitTest(0)
                c:ShowWindow(visible)
            else
                c:ShowWindow(0)
            end
        end
    end
    frame:Resize(px(prefs.expanded and 320 or 64), px(26))
    position_panel(frame)
    fit(GET_CHILD(frame, "grip", "ui::CRichText"), 0, 0, 12, 26):SetText("{ol}{s" .. px(12) .. "}{#9adffd}||")
    local active = (prefs.npc and "{#8df5ab}N" or "") .. (prefs.book and "{#ffcf72}B" or "")
    local tab = fit(GET_CHILD(frame, "SS", "ui::CButton"), 12, 0, 52, 26)
    tab:SetText("{ol}{s" .. px(13) .. "}SS" .. (active ~= "" and " " .. active or ""))
    tab:SetTextTooltip(t("左クリックで開閉、右クリックで表示サイズ。N は NPC、B は BOOK。左端をドラッグして移動。",
        "Click to expand or collapse. Right-click for UI size. N = NPC, B = BOOK. Drag the left edge to move."))
    tab:SetEventScript(ui.RBUTTONUP, "SKIPSWITCH_SETTINGS")
    label("NPC", prefs.npc, 64, 110, t("会話を高速表示し、次の選択肢まで自動で送ります。", "Advance dialogue up to the next choice."))
    label("BOOK", prefs.book, 174, 118, t("カードブック使用時の確認を省略します。", "Skip the card book prompt."))
    local gear = fit(GET_CHILD(frame, "settings", "ui::CButton"), 292, 0, 28, 26)
    gear:SetText("{img option_icon " .. px(18) .. " " .. px(18) .. "}")
    gear:SetTextTooltip(t("SkipSwitch の共通設定", "SkipSwitch settings"))
    gear:ShowWindow(visible)
    draw_sizes(frame)
end

function SKIPSWITCH_SETTINGS(frame)
    show_sizes = not show_sizes
    draw_sizes(frame)
end

function SKIPSWITCH_SIZE(popup, ctrl, arg, scale)
    if not show_sizes or (scale ~= 100 and scale ~= 115 and scale ~= 130) or prefs.ui_scale == scale then return end
    local old = prefs.ui_scale
    prefs.ui_scale = scale
    if not save_settings() then prefs.ui_scale = old end
    update_buttons(ui.GetFrame("skipswitch"))
end

function SKIPSWITCH_RESIZE(frame)
    position_panel(frame)
    if show_sizes then draw_sizes(frame) end
end

local function apply_change(frame)
    update_buttons(frame)
    save_settings()
end

function SKIPSWITCH_TOGGLE_PANEL(frame)
    show_sizes = false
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
    jp = option and option.GetCurrentCountry and option.GetCurrentCountry() == "Japanese"
    load_settings()
    frame:SetEventScript(ui.LBUTTONUP, "SKIPSWITCH_ON_DRAG_END")
    addon:RegisterMsg("GAME_START", "SKIPSWITCH_ON_START")
    addon:RegisterMsg("GAME_START_3SEC", "SKIPSWITCH_ON_START")
    addon:RegisterMsg("CHANGE_RESOLUTION", "SKIPSWITCH_RESIZE")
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
