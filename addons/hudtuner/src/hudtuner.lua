-- HUD Tuner by rinodrops. Trial overrides live only in this Lua session.
local ID, VERSION = "hudtuner", "v0.1.0"
local g, acutil, frame
local floor, min, max = math.floor, math.min, math.max
local function round(x) return floor(x + 0.5) end
local function clamp(x, lo, hi) return max(lo, min(x, hi)) end
local function now() return imcTime.GetAppTime() end
local function tr(jp, en) return g.jp and jp or en end
local function say(text) ui.SysMsg("[HUD Tuner] " .. text) end
local function copy(t)
    local result = {}
    for k, v in pairs(t or {}) do result[k] = v end
    return result
end

local function names(text)
    local set = {}
    for id in text:gmatch("%S+") do set[id] = true end
    return set
end

-- Automatically extracted frame identifiers from the Japanese client, build 418936.
-- These are discovery hints only. Never populate the history from this table.
local hints = [[
ability_point_buy ability_point_extractor abilitylist abilityshop accountprop_inventory accountwarehouse
achieve achieveinfoset activation_emphasize active_pharmacy_recipe adventure_book adventure_book_quest
adventure_book_reward aether_gem_reinforce aether_transfer ancient_card_gacha ancient_card_list
ancient_frame_drag ancient_gacha_item_drag ancient_mon_list ancient_solo_dungeon_info appraisal appraisal_pc
appraiser_forgery archeology_decompose archeology_dungeon_enter archeology_exhibition archeology_identify
archeology_mission archeology_orb archeology_portal_tracker archeology_reward_vault ark_composition
ark_lvup_scroll ark_lvup_scroll_result ark_relocation ark_to_scroll arkdecompose arrow_craft attendance
auction auction_popup authchange balloon balloon_gauge bandicam barrack_move_popup beauty_coupon beauty_hair
beautyshop beautyshop_simplelist bgmplayer bgmplayer_reduction blackmarket blessed_goddess_cube bookitemread
boruta_reward boss_card_upgrade bossintro bosslist bossresult bountyhunt bountyhunt_milestone briquetting
briquetting_hair_acc briquetting_result buff buff_overflow buff_raid buff_separatedlist buff_visibility
buffseller_balloon buffseller_my buffseller_register buffseller_target bugreport bugreportbox camp_register
camp_ui cardbattle cardbattle_result cardbattle_rullet cartmenu castingbar casualgamble cellselect
changeName changeName_item changejob changejobbutton channel char_colony_hud character_change
character_change_register character_change_register_select charbaseinfo charbaseinfo1 charbaseinfo1_my
chaseinfo chat_emoticon chat_grouplist chat_grouplist_option chat_memberlist chat_option chatdrag chatframe
chatmacro chatpopup chatpopup_main cheatlist cheek_pull coin_get_gauge collection collection_allstatus_view
collection_magic colony_alarm colony_battle_info colony_payment colony_point_info colony_result
colony_reward_board colony_tax_board colony_tax_distribute colony_tax_payment colony_warp_list colorspray
comboinput common_acc_upgrade common_equip_upgrade common_skill_enchant commongamble companionbaseinfo
companionhire companionlist companionshop compare composition_vibora contentrating contents_alert
contents_alert_reward contents_apps contents_guild contents_multiple contents_skills contentslist
costume_exchangeshop_popupmsg craftqueue createchat credit ctrltargetui cupole_addon cupole_emotion
cupole_external_addon cupole_filter cupole_gacha cupole_item cupole_pickup cupole_rankup_scene
cupole_ratio_open cupole_reinforce cupole_skill_tooltip cupole_upgrade custom_coin_shop customdrag
customkey_emphasize damage_meter dark_market debugmenu decompose_manager defenceui demonlair_status_ui
demonlair_user_select_ui dialog dialogballoon dialogillust dialogselect directormode dragrecipe
dragrecipe_dialog dress_room dress_room_register ductility_item durnotify earring_raid_board
earth_tower_floor earthtowerpopup earthtowershop earthtowershop_sub editmsgbox enchantarmor enchantarmoropen
engrave_slot_extension equip_cardslot_info equip_cardslot_info_goddess equip_cardslot_tooltip
equipbosscard_v2 escapeinput event_2610_winter event_2610_winter_hud event_flex_box
event_flex_box_reward_list event_new_season_server_coin_check event_picture event_progress_check
event_reward_notify event_santa_gamble event_stamp_tour event_stamp_tour_christmas event_stamp_tour_summer
event_tp_shop_icon eventgamble eventmsg eventtimer exchange exchangeagreebox exchangeantique
exchangeweapontype expireditem_alert expireditem_remove extract_luciferi_property extract_vibora fieldevent
fieldloot fieldloot_detail filefind fish_rubbing_paper fishing fishing_bag_upgrade fishing_item_bag
fishing_rank flaggame flaggame_score floatinglocationmap fluting_keyboard font_list foodtable_register
foodtable_ui fps fragmentation fragmentation_earring friend friend_invite_mission friendinvite fullblack
fulldark fulldark_checkbtn fulldark_itemblacksmith fulldark_legendcardslot_open fullscreen_navigation_menu
gacha_cube gacha_cube_legend gameexitpopup garacursor gauge_boss_pattern gauge_charge_circle
gauge_charge_straight gauge_timing_circle gauge_timing_straight gaugetext gear_score_ranking
giltine_card_upgrade globalitem goddess_equip_manager goddess_make_result goddess_memories_ui
goddess_roulette goddess_roulette_coin goddesscardcopy goddesscardmove goddesscardslot goddesssealtrade
godprotection grimoire guardgauge guide_quest guild guildEventSelect guild_activity_ui
guild_anniversial_boss guild_applicant_list guild_distribute_contribution guild_dress_room
guild_dress_room_dignity_total guild_dress_room_pose_select guild_join guild_mileage_change guild_rank_info
guild_resume_list guild_vehicle guildbattle_league guildbattle_ranking guildbattle_score guildcomm_chcfg
guildcomm_newch guildcreate guildemblem_change guildeventpopup guildgrowth guildinfo guildinfo_detail
guildinfo_newthread guildinven_send guildmembercall guildmembergo guildpvp_result guildware_itemgive
guildwarehouse hair_gacha_free_start hair_gacha_fullscreen hair_gacha_popup hair_gacha_skip_btn
hair_gacha_start hairenchant hairenchant_option hat_pull headsupdisplay helplist helpmsgbox helpside
hem_pull hiddenability_decompose hiddenability_make high_hairenchant history homunclus homuncluslast
hotkey_emphasize housing_craft housing_editmode housing_editmode_background_change housing_editmode_control
housing_editmode_page housing_editmode_page_change housing_editmode_remove housing_lab housing_lab_extend
housing_preview housing_promote_board housing_promote_post housing_promote_write housing_shop
housing_shop_payment hud_editor icoradd_multiple icorrelease_multiple icorrelease_random_multiple indun
indun_badplayer_report indun_char_status indun_editmsgbox indun_reward indun_reward_hud indunenter
indunenter_select_step induninfo induninfo_autosweep induninfo_class_selector induninfo_pvpreward
indunmapinfo induntheend ineedparty info_msg_box ingamealert ingameeventbanner inputstring
instrument_keyboard inte_warp inte_warp_detail intro inventory inventory_old inventoryoption item_cabinet
item_equip_helper item_point_exchange_confirm item_point_extractor item_result itembaseinfo itembuff
itembuffgemroasting itembuffopen itembuffrepair itemcraft itemcraft_alchemist itemcraft_fletching
itemdecompose itemdivision itemdungeon itemguage itemmsgqueue itemoptionadd itemoptionextract
itemoptionlegendextract itemoptionrelease itemoptionrelease_random itemoptionrelocate itemrandomfree
itemrandomreset itemrevertrandom itemrullet itemsandra_4line_revert_random itemsandra_6line_revert_random
itemsandraoneline_revert_random itemsandrarevertrandom itemtranscend itemtranscend_break
itemtranscend_remove itemtranscendresult itemunrevertrandom job_select_guide jobchangenotice jobcommand
journal journal_rank journalrank joystickquickslot joystickrestquickslot joysticktutorial keyboardtutorial
keyconfig keypad keypress legend_craft legend_misc_exchange legendcardupgrade legenddecompose legendprefix
legendprefix_result legendprefix_tooltip leticia_cube leticia_more leticia_probability likeit_oh
likeit_throw listselect_ui loadimage localareaname logoutinfo managegem manufac_renew map map_aos
map_explore_notify map_recon mapareatext mapfog mapmake mapname market market_cabinet market_cabinet_popup
market_cabinet_popup_etc market_cabinet_soldlist market_sell mcy_kill_notice mcy_killer mcy_killmsg
mcy_scoreboard memberrecommend memberrecommend_popup mg_catapult mgame_timer mgamelist mgamescore mic
minepvpmyscoreboard minepvpscoreboard minigame minigameevent minigameover minimap minimap_outsidebutton
minimap_region_info minimap_region_info_detail minimapname minimized_casualgamble_button
minimized_certificate_shop_button minimized_character_change_button minimized_demonlair_status_ui_button
minimized_event_new_season_server_coin_check_button minimized_event_progress_check_button
minimized_folding_board minimized_folding_button minimized_folding_party minimized_friend
minimized_fullscreen_navigation_menu_button minimized_godprotection_button minimized_guide_mission_button
minimized_guidequest_button minimized_guild_colony_info minimized_guild_housing minimized_housing_craft
minimized_housing_promote_board minimized_leticia_button minimized_market_button minimized_party_board
minimized_personal_housing minimized_pilgrim_mode minimized_popoboost_2023 minimized_pvpmine_shop_button
minimized_total_board_button minimized_total_shop_button minimized_tp_button minimized_tutorialnote_button
minimized_winter_event minimizedalarm minimizedeventbanner mixer modenotice mon_guild_hud moninfobyskill
monster monsterbaseinfo monstercardpreset monstercardslot monsterquickslot monsterskilluse
monsterskilluse_normalmon monweakinfo mousetutorial multiple_class_change multiple_class_selector
mythic_dungeon_hud mythic_dungeon_info nearpartyinfo nearpartylist necronomicon necronomicon_hud notice
notice_gm notice_on_pc notice_raid_pattern notice_raid_pc notice_screen notice_tutorial noticeitem
object_interaction_cool_time oblation oblation_sell open_select_vibora openingameshopbtn operator_ui
operatormode operatortools packagelist paramcontrol parchmentread party party_recommend
party_recommend_popup party_search party_search_board partyapps partycompetitionlist partycompetitionwaitui
partylist pcbang_point_timer pcbang_popup_preview pcbang_popup_purchase pcbang_popup_reward pcbang_shop
pcinvite pcmacro pctitle personal_shop_register personal_shop_target pet_info pet_list petcommand petlist
pharmacy_ui pickitem pilgrim_clear pilgrim_select pilgrim_selected_tribulation_board
pilgrim_tribulation_induninfo pilgrim_tribulation_rank_select pip_left pip_right piphelp plantwater playtime
poisonpot poisonpot_hud popoboost portal_buyer portal_seller portal_shop_register postbox postbox_itemget
previewpicture propertyCompare propertyshop pump_collection pump_recipe pushalarm puzzlecraft
pvp_mine_misc_boost pvp_mine_result pvpmsg quest quest_filter quest_relic_reward questdetail questend
questepisodereward questinfo questinfoset questinfoset_2 questitemuse questprogress questreward queststart
questwarp quickactionboard quickactionboard_board quickslotnexpbar quit quitmask quitsingle raid_buff_state
raid_record raid_reward raid_reward_small raid_timer raidassemble raidassemble_ready raidassemble_sel rank
rankreset rankrollback ranksystem_ui rareoption re_messagebox recordscrollread recycleshop_popupmsg
reinforce_131014 reinforce_by_mix reinforce_by_mix_certificate reinforce_pop reinforce_scroll
relic_exp_refine relic_gem_manager relicgem_lvup_scroll relicmanager repair repair140731 repairitem
reputation_point_extract reputation_quest_info reputation_shop reputation_trade_coin reroll_item
reroll_item_option rerunticket resonance_point restart restart_contents restquickslot result_effect_ui
revertrandomagreebox rewardbidpopup rewardlist ringcommand rt_test sagegofriend sageportal
saved_reinforce_scroll saved_reinforce_scroll_result sayballoon_new screenshot_rect select_detail_class
select_mgame_buff_party select_mgame_buff_solo selectcolor sequentialnotice sequentialpickitem
sequentialpickitem2 serverwaitqueue setitemalarm shop shop_ledger_resize shopcommon silver_gacha
simple_ranking simpleingameshop skill_enchant skill_preset skill_spine_intro skillability
skillgem_composition skillgem_convert_scroll skillitemmaker skillqueue skillstat skilltree
slogutis_card_upgrade social socialballoon socialtarget socket_ticket solo_d_timer solodungeonrankingpage
solodungeonscoreboard special_create_ticket spray sprayliker squad_manager statistics_item_detail
statuecaption status status_dummypc status_token steamtpinventory suddenquest summoncontrol switchgender
sysmenu sysmenu_custom sysmenu_joystick sysmsg systemoption t_pvp_score targetbuff targetinfo
targetinfotoboss targetspace targetspray teaminfo temp_tool tempest_core_manager tempitemuse test_controlset
textdrag thema_recycle themarecycle_popupmsg time timeaction token toshero_info toshero_info_attribute
toshero_info_buff toshero_info_buffshop toshero_info_combine toshero_info_end toshero_info_lottery
toshero_info_monster toshero_info_reinforce toshero_info_score toshero_info_stage tournament_compare
tournament_gift tournament_nextmatch tournament_win tpitem tpitem_cart tpitem_exchange tpitem_package
tpitem_popupmsg tpitem_purchasepopup tpitem_selected tpitem_vertigo_process tradeselectitem
tradeselectitem_2 tradeselectitem_3 tradeselectitem_4 tradeselectitem_multiple transcend_scroll
transcend_scroll_result transferseal tsv_showrefstring tutorial_text tutorialnote uniquedecompose
unlock_acc_belonging unlock_belonging_scroll unlock_belt_belonging unlock_earring_belonging
unlock_shoulder_belonging unlock_transmutationspreader_belonging unlock_vasilisa_belonging upgrade_goddess
upgrade_vibora user_damage_meter vibora_weapon_trade video_player videocamera warehouse warningmsgbox
warningmsgbox_ex warningmsgbox_item weaponswap weaponswap_tempimage weeklyboss_patterninfo weeklyboss_result
weeklyboss_reward weeklyboss_reward_class_select wholikeme wiki wikiadd wikipage worldmap
worldmap2_archeology worldmap2_colonymap worldmap2_mainmap worldmap2_minimap worldmap2_submap worldpvp
worldpvp_msg worldpvp_observer worldpvp_observer_chat worldpvp_ranking worldpvp_ready worldpvp_result
worldpvp_result_detail worldpvp_score
]]
local quick = [[castingbar notice ctrltargetui fps joystickquickslot joystickrestquickslot
restquickslot buff_separatedlist durnotify fieldloot localareaname targetinfo targetbuff
minimized_tp_button minimized_winter_event mini_addons_rd_shops mini_addons_rd
cloverfinder_rd skipswitch vakarineswitch quicktravel tpjoyext_rd]]
local blocked = names([[
hudtuner hud_editor sysmenu chat chatframe chatpopup_main apps menu systemmenu
login barrack character_select loading loadingscreen opening quit exit gameexit
dialog dialogselect dialogselect_etc restart restart_contents death resurrection
trade trade_request market_buy buywithcoll confirm popup fade screenfade blackscreen
map worldmap minimap_region_info_detail startgame inputstring inputnum keyconfig
systemoption messagebox notice_on_pc balloon_gauge skilltooltip itemtooltip
]])
local linked = names([[
headsupdisplay sysmenu minimap channel time mapareatext minimapname minimap_outsidebutton
minimap_region_info buff targetinfo targetbuff quickslotnexpbar partyinfo summonsinfo
ancient_summonsinfo questinfoset_2 chaseinfo achieveinfoset durnotify cupole_external_addon
fieldloot minimized_tp_button openingameshopbtn minimized_winter_event minimized_popoboost_2023
minimized_godprotection_button minimizedalarm minimized_guild_colony_info
]])
-- These high-layer frames ignore mouse input. Interactive popups stay protected.
local transparent = names("notice monsterskilluse monsterskilluse_normalmon sequentialpickitem sequentialpickitem2")
-- Fixed-size HUDs with a unit base scale in the trial client. Other frames must report their scale.
local unit = names([[
castingbar notice ctrltargetui fps joystickquickslot joystickrestquickslot restquickslot
buff_separatedlist charbaseinfo minimized_guild_housing mini_addons_rd_shops
]])
local labels = {
    castingbar={"詠唱バー","Casting bar"}, notice={"画面通知","Notifications"},
    ctrltargetui={"ターゲット固定","Target lock"}, fps={"FPS","FPS"},
    joystickquickslot={"パッドのスロット","Gamepad slots"},
    joystickrestquickslot={"パッドの休息スロット","Gamepad rest slots"},
    restquickslot={"休息スロット","Rest slots"}, quickslotnexpbar={"クイックスロット","Quickslots"},
    buff_separatedlist={"分離バフ","Separate buffs"}, charbaseinfo={"経験値バー","XP bar"},
    partyinfo={"パーティー","Party"}, questinfoset_2={"クエスト","Quests"},
    buff={"バフ","Buffs"}, targetinfo={"ターゲット","Target"}, minimap={"ミニマップ","Minimap"},
    headsupdisplay={"HP・SP","HP / SP"}, fieldloot={"獲得リスト","Loot tracker"},
    inventory={"インベントリ","Inventory"}, status={"キャラクター情報","Character info"},
    localareaname={"地域名","Area name"}, mini_addons_rd_shops={"Mini RD 商店","Mini RD shops"}
}
local function title(id)
    local label = labels[id]
    return label and tr(label[1], label[2]) or id
end

local function permitted(id)
    if type(id) ~= "string" or #id > 80 or not id:match("^[%a_][%w_]*$") then return false end
    local k = id:lower()
    if blocked[k] or k:match("%d%d%d%d%d+$") then return false end
    for _, token in ipairs({"msgbox","messagebox","dialog","balloon","tooltip","loading",
        "confirm","hudtuner","inputstring","cutscene","cinematic","tutorial","systemmenu"}) do
        if k:find(token, 1, true) then return false end
    end
    return true
end

local function viewport()
    local w, h = ui.GetSceneWidth(), ui.GetSceneHeight()
    local iw, ih = ui.GetClientInitialWidth(), ui.GetClientInitialHeight()
    if w < 1 or h < 1 or iw < 1 or ih < 1 then return end
    local ratio = max(0.5, min(w/iw, h/ih))
    return round(w/ratio), round(h/ratio), ratio, iw, ih
end

local function cursor()
    local x, y = GET_MOUSE_POS()
    return floor(x/g.ratio), floor(y/g.ratio)
end

local function origin(f)
    local x, y = f:GetHorzGravity(), f:GetVertGravity()
    local dw, dh = g.w - g.iw, g.h - g.ih
    return x == ui.RIGHT and dw or x == ui.CENTER_HORZ and round(dw/2) or 0,
        y == ui.BOTTOM and dh or y == ui.CENTER_VERT and round(dh/2) or 0
end

local function managed(id)
    if linked[id] then return true end
    if HUD_EDITOR_IS_MANAGED then
        local ok, v = pcall(HUD_EDITOR_IS_MANAGED, id, false)
        return ok and (v == true or v == 1)
    end
    return false
end

local function scaleOf(f, id)
    if not f.SetScale then return end
    local ok, x, y = pcall(function()
        if f.GetScaleX and f.GetScaleY then return f:GetScaleX(), f:GetScaleY() end
        if f.GetScale then return f:GetScale() end
    end)
    if ok and type(x) == "number" and x > 0 and x < 5 and (not y or y == x) then return x end
    if unit[id] then return 1 end
end

-- Save screen-edge distances, independent of the frame's own gravity.
local function place(edit, x, y, w, h)
    edit.right, edit.bottom = x+w/2 > g.w/2, y+h/2 > g.h/2
    edit.x = round(edit.right and g.w-x-w or x)
    edit.y = round(edit.bottom and g.h-y-h or y)
end

local function bounds(r, edit)
    local b = r.box
    local factor = (edit.scale or 100)/100
    local w, h = max(1, round(b.w*factor)), max(1, round(b.h*factor))
    local x, y = b.x, b.y
    if edit.x then
        x = edit.right and g.w-edit.x-w or edit.x
        y = edit.bottom and g.h-edit.y-h or edit.y
    end
    if edit.x or edit.scale then
        x, y = clamp(x, min(0,g.w-w), max(0,g.w-w)), clamp(y, min(0,g.h-h), max(0,g.h-h))
    end
    return x, y, w, h
end

local function current(r)
    if g.selected == r then return g.draft end
    return r.edit or {}
end

-- Release only properties we still own. Never reopen a transient or naturally closed window.
local function restore(r, f)
    local a = r.applied
    if not a then return end
    if a.frame == f then
        if a.x and f:GetX() == a.x and f:GetY() == a.y then f:SetOffset(a.ox, a.oy) end
        if a.scale then f:SetScale(a.base, a.base) end
    end
    r.applied = nil
end

local function apply(r, f, e)
    local a = r.applied
    if not a then
        a = {frame=f, ox=f:GetX(), oy=f:GetY(), base=r.base}
        r.applied = a
    end
    if e.scale ~= a.scale then
        if not a.base then error("The original scale is unknown") end
        local value = a.base*(e.scale or 100)/100
        f:SetScale(value, value)
        a.scale = e.scale
    end
    local x, y = bounds(r, e)
    local dx, dy = origin(f)
    x, y = x-dx, y-dy
    -- Park the live frame off screen. Native show/hide events still determine its lifetime.
    if e.hide then x, y = g.w + 64 - dx, g.h + 64 - dy end
    if not e.hide and not e.x and not e.scale then x, y = a.ox, a.oy end
    if x ~= f:GetX() or y ~= f:GetY() then
        f:SetOffset(x,y)
        a.x, a.y = f:GetX(), f:GetY()
        if math.abs(a.x-x)>1 or math.abs(a.y-y)>1 then
            restore(r,f)
            r.conflict = true
        end
    end
end

local function forget_oldest()
    local oldest
    for _, r in pairs(g.rows) do
        if not r.edit and not r.visible and r ~= g.selected and not r.applied
            and (not oldest or r.last < oldest.last) then oldest = r end
    end
    if oldest then g.rows[oldest.id] = nil; g.count = g.count - 1 end
end

local function observe(id, time)
    local r = g.rows[id]
    local visible = ui.IsFrameVisible(id)
    if visible ~= 1 and visible ~= 0 then
        if r then r.visible = nil end
        return
    end
    local f = (visible == 1 or r and r.applied) and ui.GetFrame(id) or nil
    if visible == 0 or not f or f:IsVisible()==0 then
        if r then
            restore(r,f)
            r.visible, r.live = false, false
        end
        return
    end
    AUTO_CAST(f)
    local width, height = f:GetWidth(), f:GetHeight()
    local dx, dy = origin(f)
    local x, y = f:GetX()+dx, f:GetY()+dy
    local layer = f:GetLayerLevel()
    local a = r and r.applied
    if a and a.frame ~= f then r.applied, a = nil, nil end
    if a and a.x and (a.x ~= f:GetX() or a.y ~= f:GetY()) then
        -- Another owner moved this frame. Do not fight it on every tick.
        restore(r,f)
        r.conflict, a = true, nil
    end
    if (layer > 100 and not transparent[id]) or width < 2 or height < 2 or (width >= g.w and height >= g.h) then
        if r then restore(r,f); r.visible, r.live = nil, false end
        return
    end
    if not a and (x+width<=0 or y+height<=0 or x>=g.w or y>=g.h) then
        if r then r.visible, r.live = false, false end
        return
    end
    if not r then
        if g.count >= 256 then forget_oldest() end
        if g.count >= 256 then return end
        r = {id=id}
        g.rows[id], g.count = r, g.count+1
    end
    if not a then
        r.box = {x=x, y=y, w=width, h=height}
        r.base = scaleOf(f,id)
    end
    r.layer, r.live = layer, true
    local e = current(r)
    if not g.paused and not g.native and next(e) and not r.conflict and not managed(id) then
        if e.scale and not r.base then r.conflict = true; restore(r,f)
        else apply(r,f,e) end
    else
        restore(r,f)
    end
    r.visible = not (r.applied and e.hide)
    if r.visible then r.last = time end
    r.last = r.last or time
end

local function check(id, time)
    local ok, err = pcall(observe, id, time)
    if not ok then
        local r = g.rows[id]
        if r then
            r.visible, r.conflict = nil, true
            pcall(function() restore(r,ui.GetFrame(id)) end)
        end
        g.errors, g.lastError = g.errors + 1, tostring(err)
    end
end

local function release()
    for id,r in pairs(g.rows) do
        if r.applied then pcall(function() restore(r,ui.GetFrame(id)) end) end
    end
end

local function learn(f,time)
    if not f then return end
    AUTO_CAST(f)
    local id = f:GetName()
    if g.known[id] then
        if not g.rows[id] or not g.rows[id].visible then check(id,time) end
    elseif #g.pool < 1152 and permitted(id) then
        g.pool[#g.pool+1], g.known[id] = id, true
        check(id,time)
    end
end

local function discover(time)
    local c = ui.GetFocusObject()
    if c then learn(c:GetTopParentFrame(), time) end
    if ui.GetFocusFrame then learn(ui.GetFocusFrame(), time) end
    if ui.GetPickedFrame then learn(ui.GetPickedFrame(), time) end
end

local function indexed(time)
    local n = min(4096, ui.GetFrameCount())
    for _=1,min(n,8) do
        g.index = (g.index+1)%n
        learn(ui.GetFrameByIndex(g.index),time)
    end
end

local function scan(time)
    pcall(discover,time)
    if g.enumerate and not pcall(indexed,time) then g.enumerate = false end
    for _,id in ipairs(g.quick) do check(id,time) end
    for _=1,min(40,#g.pool) do
        g.cursor = g.cursor % #g.pool + 1
        check(g.pool[g.cursor],time)
    end
    for id,r in pairs(g.rows) do
        if (r.edit or r.applied or r == g.selected) and not g.fast[id] then check(id,time) end
    end
end

local function refresh(time)
    for id in pairs(g.rows) do check(id,time) end
end

local windows = {300,60,900,0}
local function rows(time)
    local list, filter = {},g.filter
    for id,r in pairs(g.rows) do
        local history = r.edit and "changed" or g.ever[id] and "reset" or "new"
        local vis = r.visible == nil and "unknown" or r.visible and "shown" or "gone"
        if (filter.vis == "any" or filter.vis == vis)
            and (filter.history == "any" or filter.history == history)
            and (filter.seconds == 0 or time-r.last <= filter.seconds) then
            list[#list+1] = r
        end
    end
    table.sort(list, function(a,b)
        if a.last == b.last then return a.id < b.id end
        return a.last > b.last
    end)
    return list
end

local function candidates(x,y)
    local list = {}
    for _,r in pairs(g.rows) do
        if r.visible then
            local bx,by,bw,bh = bounds(r, r.applied and current(r) or {})
            if x>=bx and y>=by and x<bx+bw and y<by+bh then list[#list+1]=r end
        end
    end
    table.sort(list,function(a,b)
        if a.layer ~= b.layer then return a.layer > b.layer end
        local aw,bw = a.box.w*a.box.h,b.box.w*b.box.h
        if aw ~= bw then return aw < bw end
        return a.id < b.id
    end)
    return list
end

local gold, teal, muted, white = "FFE29A","93E9DB","C0D0DF","FFFFFF"
local function font(text, color, size)
    return "{ol}{b}{s"..(size or 15).."}{#"..(color or white).."}"..text
end
local function ctl(parent, kind, name, x,y,w,h)
    local c = parent:CreateOrGetControl(kind,name,x,y,w,h)
    AUTO_CAST(c)
    c:Resize(w,h)
    c:SetOffset(x,y)
    c:ShowWindow(1)
    return c
end
local function paint(parent,name,x,y,w,h,tone)
    local c = ctl(parent,"picture",name,x,y,w,h)
    c:EnableHitTest(0)
    c:SetEnableStretch(1)
    c:SetImage("fullwhite")
    c:SetColorTone(tone)
    return c
end
local function hideChildren(parent)
    for i=0,parent:GetChildCount()-1 do
        local c = parent:GetChildByIndex(i)
        if c:GetName() ~= "watch" then c:ShowWindow(0) end
    end
end
local function label(id,x,y,w,text,color,size,align)
    local c = ctl(g.panel,"richtext",id,x,y,w,25)
    c:EnableHitTest(0)
    c:EnableResizeByText(0)
    c:SetTextFixWidth(1)
    c:SetTextMaxWidth(w)
    c:SetTextAlign(align or "left","center")
    c:SetText(font(text,color,size))
    return c
end
local function bind(c,event,key)
    c:SetEventScript(event,"HUDTUNER_ACTION")
    c:SetEventScriptArgString(event,key)
end
local function button(id,x,y,w,text,key,active,flat)
    local c = ctl(g.panel,"button",id,x,y,w,27)
    c:SetSkinName(flat and "None" or "test_gray_button")
    c:SetText(font(text,active and gold or white,14))
    bind(c,ui.LBUTTONUP,key or id)
    if active then paint(g.panel,"line_"..id,x+6,y+26,w-12,2,"FFE6C575") end
    return c
end
local function rule(name,y,w)
    paint(g.panel,name,14,y,w-28,1,"955F7A88")
end
local function short(text,n)
    if #text<=n or text:find("[^%w_ ]") then return text end
    return text:sub(1,n-2)..".."
end

local function outline(r)
    local ids = {"north","south","west","east"}
    if not r then
        for _,id in ipairs(ids) do
            local c=frame:GetChild(id)
            if c then c:ShowWindow(0) end
        end
        return
    end
    local x,y,w,h = bounds(r, current(r))
    local tone = g.selected and (r.visible and "FFFFD977" or "FFF1997C") or "FF72E9E1"
    paint(frame,ids[1],x,y,w,2,tone)
    paint(frame,ids[2],x,y+h-2,w,2,tone)
    paint(frame,ids[3],x,y,2,h,tone)
    paint(frame,ids[4],x+w-2,y,2,h,tone)
end

local function age(r,time)
    if r.visible then return tr("表示中","Visible") end
    if r.visible == nil then return tr("不明","Unknown") end
    if r.edit and r.edit.hide then return tr("隠した","Hidden") end
    local seconds = max(0,floor(time-r.last))
    if seconds<60 then return seconds..tr("秒前","s ago") end
    return floor(seconds/60)..tr("分前","m ago")
end
local function changes(r)
    local e=r.edit
    if not e then return g.ever[r.id] and tr("復元済み","Reset") or tr("未編集","New") end
    return (e.hide and "V  " or "")..(e.x and "P  " or "")..(e.scale and "S "..e.scale.."%" or "")
end

local function segment(name,y,desc,choices,values,selected)
    label("text_"..name,15,y,104,desc,muted,14)
    local w=floor(390/#choices)
    for i,text in ipairs(choices) do
        local key=name.."_"..i
        button(key,118+w*(i-1),y,w,text,key,selected==values[i],true)
    end
end
local states,history={"any","shown","gone"},{"any","changed","new","reset"}
local function recent()
    return {vis="gone",history="new",seconds=300}
end
local function isRecent(f)
    return f.vis=="gone" and f.history=="new" and f.seconds==300
end

local function drawList(time)
    local f = g.filter
    label("heading",16,8,222,"HUD Tuner  "..VERSION,white,17)
    button("pause",274,8,102,g.paused and tr("再開","Resume") or tr("一時停止","Pause"),nil,g.paused,true)
    button("close",478,8,32,"X")
    button("pick",14,42,242,tr("画面から選ぶ","Pick on screen"),nil,false,false)
    button("list",264,42,246,tr("一覧から選ぶ","Select from list"),nil,true,true)
    button("recent",14,80,288,tr("最近消えた未編集の UI","Recently hidden, never edited"),nil,isRecent(f),true)
    button("changed",308,80,202,tr("変更あり","All changes"),nil,
        f.history=="changed" and f.vis=="any" and f.seconds==0,true)
    segment("vis",118,tr("現在","Currently"),{tr("すべて","All"),tr("表示中","Visible"),tr("非表示","Absent")},states,f.vis)
    segment("history",149,tr("編集状態","Edits"),{tr("すべて","All"),tr("変更あり","Changed"),tr("未編集","New"),tr("復元済み","Reset")},history,f.history)
    segment("time",180,tr("最終表示","Last seen"),{tr("5分以内","5 min"),tr("1分以内","1 min"),tr("15分以内","15 min"),tr("指定なし","Any")},windows,f.seconds)
    rule("split",215,526)
    local list=rows(time)
    local pages=max(1,math.ceil(#list/6))
    g.page=clamp(g.page,1,pages)
    label("total",18,219,218,tr("対象  ","Frames  ")..#list,gold,14)
    label("when",237,219,88,tr("最終表示","Last seen"),muted,13)
    label("edits",337,219,130,tr("変更内容","Changes"),muted,13)
    if #list==0 then
        label("empty",12,298,502,tr("該当する UI はありません","No matching frames"),white,16,"center")
        label("guide",12,330,502,tr("条件を変えるか「画面から選ぶ」を使ってください","Change the filters or pick a frame on screen."),muted,14,"center")
    end
    for i=1,6 do
        local r=list[(g.page-1)*6+i]
        if r then
            local y=245+(i-1)*30
            local row=button("row"..i,14,y,424,"","select:"..r.id,false,true)
            row:SetTextTooltip(r.id)
            label("id"..i,18,y,212,short(title(r.id),23),white,14)
            label("age"..i,237,y,94,age(r,time),r.visible and teal or muted,14)
            label("changes"..i,337,y,106,changes(r),r.edit and gold or muted,13)
            if r.edit then button("undo"..i,445,y,66,tr("復元","Reset"),"undo:"..r.id)
            else label("arrow"..i,466,y,30,"›",muted,18,"center") end
        end
    end
    rule("endline",431,526)
    if g.page>1 then button("prev",15,441,44,"<") end
    label("pages",61,441,78,g.page.." / "..pages,white,14,"center")
    if g.page<pages then button("next",140,441,44,">") end
    label("scope",191,441,319,g.paused and tr("停止中","Paused") or tr("試用版 · ログイン中のみ","Trial · this session only"),gold,14,"right")
    label("legend",16,468,494,tr("V 表示　P 位置　S 倍率","V Visibility    P Position    S Scale"),muted,13)
    g.listDue=time+1
end

local function drawPicker()
    button("list",10,9,84,tr("一覧","List"))
    label("hover",104,6,348,g.hover and short(title(g.hover.id),32) or tr("編集する UI をクリック","Click a frame"),teal,16)
    label("tip",104,30,360,tr("重なる場合は選択後に切替  ·  Esc 取消","Cycle overlaps after selection  ·  Esc cancels"),muted,13)
    button("flip",456,15,78,g.flip and tr("上へ","Top") or tr("下へ","Bottom"))
end
local function canEdit(r)
    return not g.paused and not r.conflict and not managed(r.id)
end
local function drawEdit()
    local r,e=g.selected,g.draft
    local x,y,w,h=bounds(r,e)
    local allow=canEdit(r)
    label("target",15,9,287,short(title(r.id),28),white,17)
    button("flip",304,8,72,tr("左右","Side"))
    label("identifier",15,35,359,short(r.id,40),muted,13)
    if #g.overlap>1 then
        button("cycle",15,65,150,tr("重なり  ","Overlap  ")..g.choice.." / "..#g.overlap.."  ›")
    else
        button("pick",15,65,150,tr("選び直す","Pick again"))
    end
    label("presence",169,65,204,age(r,now()),teal,14,"right")
    rule("split",100,391)
    label("visibility",17,112,98,tr("表示","Visibility"),muted)
    label("pos",17,151,98,tr("位置","Position"),muted)
    label("size",17,226,98,tr("倍率","Scale"),muted)
    if allow then
        button("hide",110,111,176,e.hide and tr("隠す","Hidden") or tr("ゲームに従う","Follow game"),nil,e.hide)
        if e.hide then button("show",302,111,74,tr("戻す","Reset")) end
        button("left",110,149,36,"<")
        label("x",149,150,96,"X  "..x,white,15,"center")
        button("right",248,149,36,">")
        button("up",110,184,36,"−")
        label("y",149,184,96,"Y  "..y,white,15,"center")
        button("down",248,184,36,"+")
        if e.x then button("home",302,166,74,tr("戻す","Reset")) end
        if r.base then
            local scale=e.scale or 100
            if scale>80 then button("smaller",110,225,36,"−") end
            label("percent",149,225,96,scale.."%",white,15,"center")
            if scale<120 then button("larger",248,225,36,"+") end
            if e.scale then button("unit",302,225,74,tr("戻す","Reset")) end
        else
            label("unscaled",110,225,261,tr("元の倍率を取得できません","Original scale unavailable"),muted,13)
        end
        label("hint",14,264,361,tr("枠内をドラッグ  ·  非表示時は次回反映","Drag the outline. Absent frames update on return."),gold,13,"center")
        button("save",271,309,104,tr("保存","Apply"))
    else
        local text = g.paused and tr("一時停止中です","Overrides paused")
            or r.conflict and tr("他の処理が位置を変更しました","Frame changed or rejected the edit")
            or tr("標準 HUD 編集で管理されています","Managed by the native HUD editor")
        label("locked",104,153,274,text,gold,13)
    end
    rule("endline",297,391)
    if r.edit or next(e) then button("reset",14,309,125,tr("元に戻す","Reset frame")) end
    button("cancel",148,309,112,tr("キャンセル","Cancel"))
end

local function draw()
    if not g.mode then frame:ShowWindow(0); return end
    local list = g.mode=="list"
    local w,h = list and 526 or g.w,list and 496 or g.h
    frame:SetLayerLevel(list and 92 or 110)
    frame:EnableMove(list and 1 or 0)
    frame:Resize(w,h)
    if list then
        if g.previous ~= "list" then frame:SetOffset(clamp(g.px or round((g.w-w)/2),0,g.w-w),
            clamp(g.py or round((g.h-h)/2),0,g.h-h)) end
    else
        frame:SetOffset(0,0)
    end
    g.previous=g.mode
    -- Keep the capture surface behind the panel even when the list was opened first.
    if not frame:GetChild("shield") then ctl(frame,"picture","shield",0,0,1,1) end
    hideChildren(frame)
    -- The shield owns both halves of the click. Never forward an event to a selected frame.
    if not list then
        local shield=paint(frame,"shield",0,0,w,h,"1808131E")
        shield:EnableHitTest(1)
        bind(shield,ui.LBUTTONDOWN,"press")
        bind(shield,ui.LBUTTONUP,"release")
        outline(g.selected or g.hover)
    end
    local x,y,pw,ph=0,0,w,h
    if g.mode=="pick" then
        pw,ph=544,62
        x,y=round((w-pw)/2),g.flip and h-ph-24 or 24
    elseif g.mode=="edit" then
        pw,ph=391,350
        x,y=g.flip and 18 or w-pw-18,round((h-ph)/2)
    end
    local panel=ctl(frame,"groupbox","panel",x,y,pw,ph)
    panel:SetSkinName("blackbox_op_80")
    panel:EnableScrollBar(0)
    panel:EnableHitTest(1)
    panel:EnableHittestGroupBox(true)
    panel:EnableDrawFrame(1)
    g.panel=panel
    hideChildren(panel)
    if list then drawList(now())
    elseif g.mode=="pick" then drawPicker()
    else drawEdit() end
    frame:ShowWindow(1)
end

local function discard()
    local r=g.selected
    g.selected,g.draft,g.drag,g.armed,g.hover=nil,nil,nil,nil,nil
    g.overlap,g.choice={},1
    if r then check(r.id,now()) end
end

local function show(mode)
    if g.mode=="list" then g.px,g.py=frame:GetX(),frame:GetY() end
    discard()
    g.mode=mode
    if mode then
        local t=now()
        if mode=="pick" then
            -- A new panel may have opened since the last incremental scan.
            for id in pairs(g.known) do check(id,t) end
        else refresh(t) end
        g.flip=false
    end
    draw()
end

local function reset(r)
    r.edit,r.conflict=nil,nil
    if r.applied then restore(r,ui.GetFrame(r.id)) end
    check(r.id,now())
end

local function selectRow(list,i)
    local r=list[i]
    if not r then return end
    if g.mode=="list" then g.px,g.py=frame:GetX(),frame:GetY() end
    discard()
    g.mode,g.overlap,g.choice,g.selected,g.draft="edit",list,i,r,copy(r.edit)
    local x,_,w = bounds(r,g.draft)
    g.flip = x+w/2 > g.w/2
    draw()
end

local function pause(value)
    g.paused=value
    local active=g.mode
    discard()
    if value then release() end
    refresh(now())
    g.mode = active and "list" or nil
    draw()
end

local function drag()
    local r=g.selected
    if not r or not g.drag or not canEdit(r) then return end
    local mx,my=cursor()
    local x,y,w,h=bounds(r,g.draft)
    local nx=clamp(mx-g.drag.dx,min(0,g.w-w),max(0,g.w-w))
    local ny=clamp(my-g.drag.dy,min(0,g.h-h),max(0,g.h-h))
    if x==nx and y==ny then return end
    place(g.draft,nx,ny,w,h)
    check(r.id,now())
    outline(r)
    label("x",149,150,96,"X  "..nx,white,15,"center")
    label("y",149,184,96,"Y  "..ny,white,15,"center")
end

local function action(key)
    if not g.mode or g.native then return end
    local time=now()
    local r,e=g.selected,g.draft
    if key=="close" then return show(nil)
    elseif key=="list" or key=="cancel" then return show("list")
    elseif key=="pick" then
        if g.paused then return say("Resume overrides before picking a frame.") end
        return show("pick")
    elseif key=="flip" then g.flip=not g.flip; return draw()
    elseif key=="pause" then return pause(not g.paused)
    elseif key=="press" then
        local x,y=cursor()
        if g.mode=="pick" then
            refresh(time)
            g.armed=candidates(x,y)
        elseif r and canEdit(r) then
            local bx,by,w,h=bounds(r,e)
            if x>=bx and y>=by and x<bx+w and y<by+h then g.drag={dx=x-bx,dy=y-by} end
        end
        return
    elseif key=="release" then
        if g.drag then drag(); g.drag=nil; draw()
        elseif g.mode=="pick" and g.armed then
            local options=g.armed
            g.armed=nil
            if #options>0 then selectRow(options,1)
            else say("No frame found here. Try the list or hover over the frame before opening HUD Tuner.") end
        end
        return
    end
    if g.mode=="list" then
        local op,id=key:match("^(%a+):([%w_]+)$")
        if op then
            local target=g.rows[id]
            if not target then return end
            if op=="select" then
                check(id,time)
                return selectRow({target},1)
            end
            if op=="undo" then reset(target) end
        elseif key=="prev" then g.page=g.page-1
        elseif key=="next" then g.page=g.page+1
        else
            g.page=1
            local kind,index=key:match("^(%a+)_(%d)$")
            index=tonumber(index)
            if key=="recent" then g.filter=recent()
            elseif key=="changed" then g.filter={vis="any",history="changed",seconds=0}
            elseif kind=="vis" then g.filter.vis=states[index]
            elseif kind=="history" then g.filter.history=history[index]
            elseif kind=="time" then g.filter.seconds=windows[index] end
        end
        refresh(time)
        return draw()
    end
    if not r then return end
    if key=="cycle" then return selectRow(g.overlap,g.choice%#g.overlap+1) end
    if key=="reset" then
        g.selected=nil
        reset(r)
        return show("list")
    end
    if not canEdit(r) then return end
    if key=="save" then
        if next(e) then r.edit,g.ever[r.id]=copy(e),true
        else reset(r) end
        g.selected=nil
        if r.edit then
            g.filter={vis="any",history="changed",seconds=0}
            g.page=1
        end
        return show("list")
    elseif key=="hide" then e.hide=not e.hide or nil
    elseif key=="show" then e.hide=nil
    elseif key=="home" then e.x,e.y,e.right,e.bottom=nil,nil,nil,nil
    elseif key=="unit" then e.scale=nil
    elseif (key=="larger" or key=="smaller") and r.base then
        local v=clamp((e.scale or 100)+(key=="larger" and 5 or -5),80,120)
        e.scale=v~=100 and v or nil
    elseif key=="left" or key=="right" or key=="up" or key=="down" then
        local x,y,w,h=bounds(r,e)
        local dx=key=="left" and -1 or key=="right" and 1 or 0
        local dy=key=="up" and -1 or key=="down" and 1 or 0
        place(e,x+dx,y+dy,w,h)
    else return end
    check(r.id,time)
    draw()
end

local function register()
    if not acutil then return end
    local sys=ui.GetFrame("sysmenu")
    local bar=sys and sys:GetChild("hudMenuDock")
    if not bar then return end
    local item=ACUTIL_sysmenuAddons and ACUTIL_sysmenuAddons[ID]
    if not item or item.functionString~="HUDTUNER_OPEN" or not bar:GetChild("acutiladdon") then
        acutil.addSysIcon(ID,"option_icon","HUD Tuner","HUDTUNER_OPEN")
    end
    if not bar:GetChild("acutiladdon") then return end
    for _,key in ipairs({"character","content","community"}) do
        local b,n=bar:GetChild("hudGroup_"..key),bar:GetChild("hudNotice_"..key)
        if b and n then
            local orig,m=b:GetOriginalMargin(),n:GetOriginalMargin()
            local x,y=b:GetX()+33,b:GetY()+2
            if b:GetX()==orig.left+50 and b:GetY()==orig.top and n:GetX()==x-50 and n:GetY()==y
                and n:GetX()==m.left and n:GetY()==m.top then n:SetMargin(x,y,m.right,m.bottom) end
        end
    end
end

local function update()
    if not g.started then return end
    local time=now()
    if time<g.nextTick then return end
    g.nextTick=time+0.03
    local w,h,ratio,iw,ih=viewport()
    if not w then return end
    local resized=w~=g.w or h~=g.h
    local native=ui.IsFrameVisible("hud_editor")==1
    if resized or native~=g.native then
        g.native=native
        release()
        g.w,g.h,g.ratio,g.iw,g.ih=w,h,ratio,iw,ih
        if g.mode then
            g.selected,g.draft,g.mode,g.drag,g.armed=nil,nil,nil,nil,nil
            draw()
        end
        g.nextScan=0
    end
    g.ratio=ratio
    if native then return end
    if time>=g.nextScan then
        scan(time)
        g.nextScan=time+0.065
    end
    if not g.mode then return end
    if frame:IsVisible()==0 then return show(nil) end
    local pressed=mouse.IsLBtnPressed()==1
    if g.mode=="pick" then
        if not pressed then
            local first=candidates(cursor())[1]
            if first~=g.hover then
                g.hover=first
                label("hover",104,6,348,first and short(title(first.id),32) or tr("編集する UI をクリック","Click a frame"),teal,16)
            end
            outline(first)
        end
    elseif g.mode=="edit" then
        if g.drag then
            if pressed then drag() else g.drag=nil; draw() end
        else
            local r=g.selected
            if r.visible~=g.wasVisible or r.conflict~=g.wasConflict then
                if not pressed then g.wasVisible,g.wasConflict=r.visible,r.conflict; draw() end
            else outline(r) end
        end
    elseif time>=g.listDue and not pressed then
        refresh(time)
        hideChildren(g.panel)
        drawList(time)
    end
end

local function guard(fn,...)
    local ok,err=pcall(fn,...)
    if not ok then
        g.mode,g.selected,g.draft,g.drag,g.armed=nil,nil,nil,nil,nil
        g.paused=true
        release()
        frame:ShowWindow(0)
        g.lastError=tostring(err)
        g.errors=g.errors+1
        if not g.warned then say("Paused: "..g.lastError); g.warned=true end
    end
end

function HUDTUNER_ACTION(_,_,key)
    guard(action,key)
end
function HUDTUNER_OPEN()
    if ui.IsFrameVisible("hud_editor")==1 then return say("Close the game HUD editor first.") end
    if not g.w then return end
    if not g.mode then guard(show,"list") end
end
function HUDTUNER_ESCAPE()
    if g.mode then guard(show,nil) end
end
function HUDTUNER_TICK()
    guard(update)
    return 1
end
function HUDTUNER_REGISTER()
    pcall(register)
end
function HUDTUNER_LEAVE()
    g.started=false
    g.mode,g.selected,g.draft,g.hover,g.armed,g.drag=nil,nil,nil,nil,nil,nil
    release()
    frame:ShowWindow(0)
    for _,r in pairs(g.rows) do r.visible,r.live=false,false end
end
function HUDTUNER_START()
    HUDTUNER_LEAVE()
    g.started,g.nextTick,g.nextScan=true,0,0
    HUDTUNER_REGISTER()
    HUDTUNER_TICK()
end
function HUDTUNER_LOGOUT()
    HUDTUNER_LEAVE()
    g.rows,g.count,g.ever,g.page,g.filter={},0,{},1,recent()
    g.paused,g.warned,g.errors,g.lastError=false,false,0,nil
end
function HUDTUNER_CAST()
    if g.started and not g.native then check("castingbar",now()); g.nextScan=0 end
end

local function command(args)
    local key=string.lower(args[1] or "")
    if key=="off" or key=="on" then
        guard(pause,key=="off")
        say(g.paused and "Overrides paused." or "Overrides active.")
    elseif key=="status" then
        say(string.format("%s | %s | observed %d | indexed %s | errors %d",VERSION,
            g.paused and "paused" or "active",g.count,g.enumerate and "yes" or "no",g.errors))
        if g.lastError then say(g.lastError) end
    else HUDTUNER_OPEN() end
end

function HUDTUNER_ON_INIT(addon, owner)
    if g then HUDTUNER_LEAVE() end
    frame=owner
    frame:ShowWindow(0)
    g={rows={},ever={},count=0,errors=0,quick={},pool={},known={},cursor=0,index=-1,
       filter=recent(),page=1,fast=names(quick),jp=option.GetCurrentCountry()=="Japanese",
       enumerate=type(ui.GetFrameCount)=="function" and type(ui.GetFrameByIndex)=="function"}
    for id in (quick.." "..hints):gmatch("%S+") do
        if permitted(id) and not g.known[id] then
            g.known[id]=true
            local ids=g.fast[id] and g.quick or g.pool
            ids[#ids+1]=id
        end
    end
    local ok,lib=pcall(require,"acutil")
    if not ok or type(lib)~="table" then say("Install AC-Util to use HUD Tuner."); return end
    acutil=lib
    acutil.slashCommand("/hudtune",command)
    addon:RegisterMsg("GAME_START","HUDTUNER_START")
    addon:RegisterMsg("GAME_START_3SEC","HUDTUNER_REGISTER")
    addon:RegisterMsg("BARRACK_GOSELECT","HUDTUNER_LOGOUT")
    addon:RegisterMsg("ESCAPE_PRESSED","HUDTUNER_ESCAPE")
    addon:RegisterMsg("FPS_UPDATE","HUDTUNER_TICK")
    for _,event in ipairs({"CAST_BEGIN","CAST_END","DYNAMIC_CAST_BEGIN","DYNAMIC_CAST_END"}) do
        addon:RegisterMsg(event,"HUDTUNER_CAST")
    end
    local timer=GET_CHILD_RECURSIVELY(frame,"watch")
    if timer then
        if frame.EnableHideProcess then frame:EnableHideProcess(1) end
        timer:EnableHideUpdate(1)
        timer:SetUpdateScript("HUDTUNER_TICK")
        timer:Start(0.04)
    end
end
