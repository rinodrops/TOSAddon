-- Tweak UI by rinodrops. Only confirmed changes to stable frames persist.
local ID, VERSION = "tweakui", "v0.3.1"
local g, frame
local floor, min, max = math.floor, math.min, math.max
local function round(x) return floor(x + 0.5) end
local function clamp(x, lo, hi) return max(lo, min(x, hi)) end
local function now() return imcTime.GetAppTime() end
local function tr(jp, en) return g.jp and jp or en end
local function say(text) ui.SysMsg("[Tweak UI] " .. text) end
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

-- Frame and linked party tile identifiers from the Japanese client, build 418936.
-- These are discovery hints only. Never populate the history from this table.
local hints = [[
partyinfo summonsinfo ancient_summonsinfo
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
tweakui hud_editor chat chatpopup_main apps menu systemmenu
login barrack character_select loading loadingscreen opening quit exit gameexit
dialog dialogselect dialogselect_etc restart restart_contents death resurrection
trade trade_request market_buy buywithcoll confirm popup fade screenfade blackscreen
map worldmap startgame inputstring inputnum keyconfig
systemoption messagebox notice_on_pc balloon_gauge skilltooltip itemtooltip
]])
-- Only the native editor may modify these frames. Followers share their parent's entry.
local modules = {
    {key="hp", frame="headsupdisplay", fixed=true},
    {key="buff", frame="buff", scalable=true},
    {key="target", frame="targetinfo"},
    {key="map", frame="minimap", scalable=true,
        followers="channel time mapareatext minimapname minimap_outsidebutton minimap_region_info minimap_region_info_detail"},
    {key="quest", frame="questinfoset_2", followers="chaseinfo achieveinfoset"},
    {key="chat", frame="chatframe"},
    {key="quickslot", frame="quickslotnexpbar", fixed=true},
    {key="loot", frame="fieldloot"},
    {key="party", frame="partyinfo", followers="summonsinfo ancient_summonsinfo"},
    {key="menu", frame="sysmenu", fixed=true},
    {key="targetEffects", frame="targetbuff", fixed=true},
    {key="repair", frame="durnotify", fixed=true},
    {key="cupolePotion", frame="cupole_external_addon", fixed=true},
    {key="eventButtons", frame="minimized_winter_event", followers="minimized_popoboost_2023"}
}
local nativeModule = {}
for index, module in ipairs(modules) do
    module.index = index
    nativeModule[module.frame] = module
    for id in (module.followers or ""):gmatch("%S+") do nativeModule[id] = module end
end
local linked = names([[
minimized_tp_button openingameshopbtn minimized_godprotection_button minimizedalarm minimized_guild_colony_info
]])
-- These high-layer frames ignore mouse input. Interactive popups stay protected.
local transparent = names("notice monsterskilluse monsterskilluse_normalmon sequentialpickitem sequentialpickitem2")
-- Only the two mouse-transparent trial frames may assume a unit scale.
local unit = names("castingbar notice")
local labels = {
    castingbar={"詠唱バー","Casting bar"}, notice={"画面通知","Notifications"},
    ctrltargetui={"ターゲット固定","Target lock"}, fps={"FPS","FPS"},
    joystickquickslot={"パッドのスロット","Gamepad slots"},
    joystickrestquickslot={"パッドの休息スロット","Gamepad rest slots"},
    restquickslot={"休息スロット","Rest slots"}, quickslotnexpbar={"クイックスロット","Quickslots"},
    buff_separatedlist={"分離バフ","Separate buffs"}, charbaseinfo={"経験値バー","XP bar"},
    partyinfo={"パーティー","Party"}, questinfoset_2={"クエスト","Quests"},
    buff={"バフ","Buffs"}, targetinfo={"ターゲット","Target"}, minimap={"ミニマップ","Minimap"},
    chatframe={"チャット","Chat"}, sysmenu={"システムメニュー","System menu"},
    targetbuff={"ターゲットの効果","Target effects"}, durnotify={"耐久度","Durability"},
    cupole_external_addon={"クポルポーション","Kupole potion"}, minimized_winter_event={"イベントボタン","Event buttons"},
    headsupdisplay={"HP・SP","HP / SP"}, fieldloot={"獲得リスト","Loot tracker"},
    inventory={"インベントリ","Inventory"}, status={"キャラクター情報","Character info"},
    localareaname={"地域名","Area name"}, mini_addons_rd_shops={"RD Mini 商店","RD Mini shops"}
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
        "confirm","tweakui","inputstring","cutscene","cinematic","tutorial","systemmenu"}) do
        if k:find(token, 1, true) then return false end
    end
    return true
end

-- Only stable, named frames can be matched across launches. Unknown frames remain editable.
local stable=names(hints.." "..quick)
local directory="../addons/tweakui"
local function character()
    local me=session.GetMySession()
    local id=me and tostring(me:GetCID())
    if id and #id<=32 and id:match("^%d+$") and not id:match("^0+$") then return id end
end

local function readLayout(path)
    local f,_,code=io.open(path,"rb")
    if not f then
        if code==2 then return nil end
        error("Cannot open the layout")
    end
    local data=f:read(32769)
    local closed=f:close()
    assert(data and closed and #data<=32768,"Cannot read the layout")
    return data
end

-- A complete, data-only snapshot. Never execute a settings file or load partial rows.
local function decodeLayout(data)
    local cid,paused,body=data:match("^TUI1 (%d+) ([01])\n(.*)END\n$")
    assert(cid==g.cid,"Invalid layout header")
    local edits,n={},0
    while body~="" do
        local id,hide,scale,pos,tail=body:match("^([%w_]+) ([01]) (%d+)([^\n]*)\n(.*)$")
        assert(permitted(id) and not edits[id] and n<128,"Invalid layout entry")
        scale=tonumber(scale)
        assert(scale and scale>=80 and scale<=120 and scale%5==0,"Invalid layout scale")
        local e={}
        if hide=="1" then e.hide=true end
        if scale~=100 then e.scale=scale end
        if pos~="" then
            local right,x,bottom,y=pos:match("^ ([01]) (%-?%d+) ([01]) (%-?%d+)$")
            x,y=tonumber(x),tonumber(y)
            assert(x and y and math.abs(x)<=65535 and math.abs(y)<=65535,"Invalid layout position")
            e.x,e.y,e.right,e.bottom=x,y,right=="1",bottom=="1"
        end
        assert(next(e),"Empty override")
        edits[id],n,body=e,n+1,tail
    end
    return edits,paused=="1"
end

local function loadLayout()
    local path=directory.."/layout_"..g.cid..".txt"
    local data=readLayout(path)
    if not data then
        assert(not readLayout(path..".bak") and not readLayout(path..".tmp"),"Incomplete layout save")
    else
        local edits,paused=decodeLayout(data)
        g.paused=paused
        for id,e in pairs(edits) do
            -- A saved frame may be missing, renamed or managed by the native editor now.
            g.rows[id]={id=id,edit=e,last=-math.huge,retired=not stable[id]}
            g.ever[id],g.count=true,g.count+1
        end
    end
    g.path,g.disk=path,data
end

local function encodeLayout(target,replacement,paused)
    local lines={}
    for id,r in pairs(g.rows) do
        local e=r.edit
        if r==target then e=replacement end
        if e and (stable[id] or r.retired) then
            local line=string.format("%s %d %d",id,e.hide and 1 or 0,e.scale or 100)
            if e.x then
                line=line..string.format(" %d %d %d %d",e.right and 1 or 0,e.x,e.bottom and 1 or 0,e.y)
            end
            lines[#lines+1]=line.."\n"
        end
    end
    assert(#lines<=128,"Layout limit reached")
    table.sort(lines)
    local data="TUI1 "..g.cid.." "..(paused and "1" or "0").."\n"..table.concat(lines).."END\n"
    decodeLayout(data)
    return data
end

-- Verify the temporary file before moving the previous version to a backup.
local function writeLayout(target,replacement,paused)
    assert(g.ready and g.path and character()==g.cid,"Character not ready")
    local path=g.path
    local data=encodeLayout(target,replacement,paused)
    if data==g.disk and readLayout(path)==data then return end
    if not g.disk then
        assert(MakeDirectory("../addons")~=false and MakeDirectory(directory)~=false,"Cannot create settings folder")
    end
    local tmp,bak=path..".tmp",path..".bak"
    assert(readLayout(path)==g.disk,"Layout changed outside Tweak UI")
    local f=assert(io.open(tmp,"wb"))
    local written=f:write(data)
    local closed=f:close()
    assert(written and closed and readLayout(tmp)==data,"Could not verify temporary layout")
    if g.disk then
        if readLayout(bak) then assert(os.remove(bak)) end
        assert(os.rename(path,bak))
    end
    if not os.rename(tmp,path) then
        if g.disk then os.rename(bak,path) end
        error("Could not replace the layout")
    end
    g.disk=data
end

local function persist(target,replacement,paused)
    if target and not stable[target.id] and not target.retired then return true end
    local ok,err=pcall(writeLayout,target,replacement,paused)
    g.saveError=not ok and tostring(err) or nil
    if not ok then
        say("Layout not saved. Check /tweakui status.")
    end
    return ok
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
    if nativeModule[id] or linked[id] then return true end
    if HUD_EDITOR_IS_MANAGED then
        local ok, v = pcall(HUD_EDITOR_IS_MANAGED, id, false)
        return not ok or v == true or v == 1
    end
    return false
end

-- Use the visible dock or slot bounds, not the full-width transparent parent.
local function nativeBounds(f,id)
    local ox,oy = origin(f)
    local x,y,w,h = f:GetX()+ox,f:GetY()+oy,f:GetWidth(),f:GetHeight()
    if id=="sysmenu" then
        local dock=f:GetChild("hudMenuDock")
        if dock then return x+dock:GetX(),y+dock:GetY(),dock:GetWidth(),dock:GetHeight() end
        return x+w-540,y+h-58,540,58
    elseif id=="quickslotnexpbar" then
        local l,t,r,b
        for i=0,f:GetChildCount()-1 do
            local c=f:GetChildByIndex(i)
            local name=c:GetName()
            if c:IsVisible()==1 and (name:match("^slot%d+$") or name:match("^slot_") or name=="quickactionboardToggle") then
                local a,d=c:GetX(),c:GetY()
                l,t=min(l or a,a),min(t or d,d)
                r,b=max(r or a,a+c:GetWidth()),max(b or d,d+c:GetHeight())
            end
        end
        if l then return x+l,y+t,r-l,b-t end
        return x+(w-560)/2,y+h-154,560,154
    elseif id=="minimized_winter_event" and w<168 then
        return x+w-168,y,168,h
    end
    return x,y,w,h
end

local function scaleOf(f, id)
    if not f.SetScale then return end
    local ok, x, y = pcall(function()
        if f.GetScaleX or f.GetScaleY then
            if not f.GetScaleX or not f.GetScaleY then return end
            local sx,sy=f:GetScaleX(),f:GetScaleY()
            if sx==sy then return sx end
            return
        end
        if f.GetScale then return f:GetScale() end
        if unit[id] then return "unit" end
    end)
    if ok and x=="unit" then return 1,false end
    if ok and type(x)=="number" and x>0 and x<5 and (y==nil or y==x) then return x,true end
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

-- A missing readback is not evidence that a previously readable scale is ours.
local function scaleChanged(r,f,a)
    if not a.scale then return false end
    local value,measured=scaleOf(f,r.id)
    if not measured then return a.measured or not value end
    return math.abs(value-a.base*a.scale/100)>0.001
end

local function moved(f,a)
    return a.x and (f:GetX()~=a.x or f:GetY()~=a.y)
end

-- Relinquish each property independently, even when a pause precedes the next tick.
local function restore(r, f)
    local a = r.applied
    if not a then return end
    if a.frame == f then
        local scaleLost = scaleChanged(r,f,a)
        if scaleLost then r.conflict="scale"
        elseif moved(f,a) then r.conflict="position" end
        if a.x then
            local x,y=f:GetX(),f:GetY()
            if x==a.x or y==a.y then f:SetOffset(x==a.x and a.ox or x,y==a.y and a.oy or y) end
        end
        if a.scale and not scaleLost then f:SetScale(a.base, a.base) end
    end
    r.applied = nil
end

local function apply(r, f, e)
    local a = r.applied
    if not a then
        a = {frame=f, ox=f:GetX(), oy=f:GetY()}
        r.applied = a
    end
    if e.scale and not a.scale then
        a.base,a.measured=scaleOf(f,r.id)
        if not a.base then restore(r,f); r.conflict="scale"; return end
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
    local reposition=e.hide or e.x or (e.scale and (x~=a.ox or y~=a.oy))
    if not reposition then
        if not a.x then return end
        x,y=a.ox,a.oy
    end
    if x ~= f:GetX() or y ~= f:GetY() then
        if not a.x then a.ox,a.oy=f:GetX(),f:GetY() end
        f:SetOffset(x,y)
        a.x, a.y = f:GetX(), f:GetY()
        if math.abs(a.x-x)>1 or math.abs(a.y-y)>1 then
            restore(r,f)
            r.conflict = "position"
        end
    end
    if not reposition then a.x,a.y=nil,nil end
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
    local x,y,width,height = nativeBounds(f,id)
    local layer = f:GetLayerLevel()
    local a = r and r.applied
    if a and a.frame ~= f then r.applied, a = nil, nil end
    if a and (moved(f,a) or scaleChanged(r,f,a)) then
        restore(r,f)
        a=nil
        x,y,width,height=nativeBounds(f,id)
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
    elseif not a.x then
        a.ox,a.oy=f:GetX(),f:GetY()
        r.box.x,r.box.y=x,y
    end
    r.layer, r.live = layer, true
    local e = current(r)
    if not g.paused and not g.native and next(e) and not r.conflict and not r.retired and not managed(id) then
        if e.scale and not r.base then r.conflict = "scale"; restore(r,f)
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
    c:SetEventScript(event,"TWEAKUI_ACTION")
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
    if not r.box then return tr("未表示","Not seen") end
    if r.visible then return tr("表示中","Visible") end
    if r.visible == nil then return tr("不明","Unknown") end
    if r.applied and r.edit and r.edit.hide then return tr("隠した","Hidden") end
    if r.last==-math.huge then return tr("未表示","Not seen") end
    local seconds = max(0,floor(time-r.last))
    if seconds<60 then return seconds..tr("秒前","s ago") end
    return floor(seconds/60)..tr("分前","m ago")
end
local function changes(r)
    local e=r.edit
    if r.conflict then return tr("競合・停止","Conflict") end
    if r.retired or (e and managed(r.id)) then return tr("適用対象外","Inactive") end
    if nativeModule[r.id] then return tr("標準 HUD","Native HUD") end
    if not e then return g.ever[r.id] and tr("復元済み","Reset") or tr("未編集","New") end
    return (stable[r.id] and "" or "* ")..(e.hide and "V " or "")..(e.x and "P " or "")..(e.scale and "S "..e.scale.."%" or "")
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

-- The native draft is private. Read the selected controls once, and consult the
-- client's read-only profile loader only at the boundaries of an edit.
local function readProfile()
    local me=session.GetMySession()
    local cid=me and tostring(me:GetCID())
    if not cid or not cid:match("^%d+$") or cid=="0" then return end
    local dir=SETTINGS_FILE_ACCOUNT_DIR("..\\release\\addon_setting\\hud_editor")
    local data,err=SETTINGS_FILE_TRY_LOAD_JSON(dir.."\\layout_"..cid..".json",65536)
    if err=="NOT_FOUND" then return {missing=true} end
    if type(data)~="table" or type(data.version)~="number" or data.version<1 or data.version>7
        or type(data.sequence)~="number" or type(data.profiles)~="table"
        or type(data.profiles[data.active])~="table" then return end
    return data
end

local function try(fn,...)
    local ok,v=pcall(fn,...)
    if ok then return v end
end

local function positionOf(m)
    local f=ui.GetFrame(m.frame)
    if not f then return {} end
    AUTO_CAST(f)
    local x,y,w,h=nativeBounds(f,m.frame)
    if m.key=="party" and PARTYINFO_GET_HOME_Y then
        local home=try(PARTYINFO_GET_HOME_Y,f)
        if home then y=y-f:GetY()+home end
    end
    local values={x=round(x),y=round(y)}
    if m.key=="chat" then values.w,values.h=w,h end
    if m.scalable and f.GetOriginalWidth then
        local base=f:GetOriginalWidth()
        if base>0 then values.scale=clamp(round(10*w/base)*10,80,120) end
    end
    return values
end

local function nativeControl(editor,key)
    local c=GET_CHILD_RECURSIVELY(editor,key)
    if c then AUTO_CAST(c) end
    return c
end

local function matchingModule(editor,m)
    local box=editor and editor:GetChild("module_"..m.index)
    return box and box:GetChild("text_"..m.key) and ui.GetFrame(m.frame)~=nil
end

local function selectedModule(editor,m)
    local name=nativeControl(editor,"text_"..m.key):GetTextByKey("value")
    return name and name~="" and nativeControl(editor,"selection"):GetTextByKey("name")==name
end

local function initialValues(editor,m,profile)
    local v=positionOf(m)
    local function number(id,key)
        return tonumber(nativeControl(editor,id):GetTextByKey(key))
    end
    v.x=try(number,"coordX","value") or v.x
    v.y=try(number,"coordY","value") or v.y
    if not m.fixed then
        v.policy=try(function()
            local c=nativeControl(editor,"visibility")
            if c:IsVisible()==1 then return c:GetSelItemIndex()+1 end
        end)
    end
    if m.scalable then v.scale=try(number,"hudScale","percent") or v.scale end
    if m.key=="chat" then
        v.w=try(number,"chatSize","width") or v.w
        v.h=try(number,"chatSize","height") or v.h
    elseif m.key=="party" or m.key=="loot" then
        local name=m.key=="party" and "avoidPartyBuffOverlap" or "showLootInTown"
        v.extra=try(function() return nativeControl(editor,name):IsChecked()==1 end)
    end
    v.preset=try(function()
        for _,key in ipairs({"hunt","boss","town"}) do
            if nativeControl(editor,key):GetSkinName()=="bgld9_primary_clay_tab_selected" then return key end
        end
    end) or (profile and profile.active)
    return v
end

local function finalValues(comparison)
    local m,before=comparison.module,comparison.before
    local v=positionOf(m)
    local profile=try(readProfile)
    if not profile then return v end
    if (profile.missing and comparison.missing) or
        (profile.sequence and profile.sequence==comparison.sequence and profile.active==before.preset) then
        -- A canceled draft can still be in the hidden native controls.
        v.policy,v.preset,v.extra=before.policy,before.preset,before.extra
        if m.scalable then v.scale=before.scale end
        return v
    end
    if profile.missing then return v end
    v.preset=profile.active
    local entry=profile.profiles[profile.active][m.key]
    if type(entry)=="table" then
        v.policy=entry.visibility or 1
        if m.scalable then v.scale=clamp(round((tonumber(entry.scale) or 100)/10)*10,80,120) end
        if m.key=="chat" then v.w,v.h=tonumber(entry.width) or v.w,tonumber(entry.height) or v.h end
        if m.key=="party" then v.extra=entry.avoidBuffOverlap==true end
    end
    if m.key=="loot" then v.extra=profile.showLootInTown==true end
    return v
end

-- The capture surface stays at (0,0). Only its child panel moves in pick/edit.
local function floating()
    return g.mode=="pick" or g.mode=="edit"
end
local function positionKey()
    return g.mode=="result" and "native" or g.mode
end
local function moveGrip()
    local grip=g.grip
    if not grip then return end
    local c=grip.control
    local mx,my=cursor()
    local x=clamp(mx-grip.dx,0,max(0,g.w-c:GetWidth()))
    local y=clamp(my-grip.dy,0,max(0,g.h-c:GetHeight()))
    c:SetOffset(x,y)
    g.positions[positionKey()]={x=x,y=y}
end
local function grip(width,height)
    local c=paint(g.panel,"grip",6,5,width-6,height-5,"01000000")
    c:EnableHitTest(1)
    bind(c,ui.LBUTTONDOWN,"grip")
    bind(c,ui.LBUTTONUP,"dropGrip")
    for i=0,1 do paint(g.panel,"handle"..i,14+i*4,floor((height-15)/2)+2,2,15,"FF9ADFFD") end
end

local function drawComparison()
    local info=g.compare
    local m,b,a=info.module,info.before,info.after
    local unknown=tr("不明","Unknown")
    local policies={tr("常時","Always"),tr("戦闘中","In combat"),tr("非戦闘中","Out of combat"),tr("非表示","Hidden")}
    local presets={hunt=tr("狩り","Hunt"),boss=tr("ボス","Boss"),town=tr("街","Town")}
    grip(a and 260 or 388,40)
    label("compareHeading",30,8,232,"Tweak UI   ·   "..title(m.frame),white,16)
    if a then
        button("list",264,7,78,tr("一覧へ","List"))
        button("close",350,7,32,"X")
    end
    label("nativeState",16,40,362,a and tr("標準 HUD の編集終了","Native HUD editor closed")
        or tr("標準 HUD で編集中","Editing in the native HUD editor"),teal,15)
    rule("split",70,396)
    label("before",124,74,124,tr("開始時","Before"),gold,14,"center")
    if a then label("after",254,74,124,tr("終了後","After"),gold,14,"center") end
    local y=101
    local function row(key,name,value)
        local old=value(b) or unknown
        label("field_"..key,16,y,108,name,muted,14)
        label("old_"..key,124,y,124,old,white,14,"center")
        if a then
            local new=value(a) or unknown
            label("new_"..key,254,y,124,new,new~=old and new~=unknown and teal or white,14,"center")
        end
        y=y+25
    end
    row("preset",tr("プリセット","Preset"),function(v) return presets[v.preset] end)
    row("policy",tr("表示","Visibility"),function(v)
        return m.fixed and tr("固定","Required") or policies[v.policy]
    end)
    row("position",tr("位置 X / Y","Position X / Y"),function(v)
        if v.x and v.y then return v.x.." / "..v.y end
    end)
    if m.key=="chat" then
        row("size",tr("幅 × 高さ","W × H"),function(v) if v.w and v.h then return v.w.." × "..v.h end end)
    else
        row("scale",tr("倍率","Scale"),function(v)
            if not m.scalable then return "—" end
            if v.scale then return v.scale.."%" end
        end)
    end
    if m.key=="party" or m.key=="loot" then
        row("extra",m.key=="party" and tr("バフを避ける","Avoid buffs") or tr("街でも表示","In town"),function(v)
            if v.extra~=nil then return v.extra and "ON" or "OFF" end
        end)
    end
    if not a then label("nativeHint",14,y+2,368,tr("標準 HUD 側で保存またはキャンセルしてください","Save or cancel in the native HUD editor."),gold,13,"center") end
end

local function drawList(time)
    local f = g.filter
    grip(202,41)
    label("heading",30,8,171,"Tweak UI  "..VERSION.." β",white,16)
    button("pause",204,8,103,g.paused and tr("再開","Resume") or tr("一時停止","Pause"),nil,g.paused,true)
    button("pick",315,8,154,tr("画面から選ぶ","Pick on screen"))
    button("close",478,8,32,"X")
    rule("headerLine",43,526)
    local hint=g.loadError and tr("設定を読み込めません。停止中です。/tweakui status を確認してください","Could not load settings. Paused. See /tweakui status.")
        or g.saveError and tr("保存できませんでした。/tweakui status を確認してください","Not saved. Check /tweakui status.")
        or tr("変更あり・復元・一時停止は Tweak UI の変更だけが対象です","Changes, reset and pause apply only to Tweak UI overrides.")
    label("session",17,47,492,hint,(g.loadError or g.saveError) and gold or muted,13)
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
    label("scope",191,441,319,g.paused and tr("停止中","Paused") or tr("キャラクター別に保存","Saved per character"),gold,14,"right")
    label("legend",16,468,494,tr("V 表示　P 位置　S 倍率　 * 今回のみ","V Visibility    P Position    S Scale    * Session only"),muted,13)
    g.listDue=time+1
end

local function drawPicker()
    grip(432,57)
    label("hover",32,6,396,g.hover and short(title(g.hover.id),32) or tr("編集する UI をクリック","Click a frame"),teal,16)
    label("tip",32,30,396,tr("重なる場合は選択後に切替  ·  Esc 取消","Cycle overlaps after selection  ·  Esc cancels"),muted,13)
    button("list",440,17,89,tr("一覧へ","List"))
end
local function canEdit(r)
    return not g.paused and not r.conflict and not r.retired and not managed(r.id)
end
local function drawEdit()
    local r,e=g.selected,g.draft
    local x,y,w,h=bounds(r,e)
    local allow=canEdit(r)
    grip(382,58)
    label("target",30,7,344,short(title(r.id),28),white,17)
    label("identifier",30,32,344,short(r.id,40),muted,13)
    if #g.overlap>1 then
        button("cycle",15,65,150,tr("重なり  ","Overlap  ")..g.choice.." / "..#g.overlap.."  ›")
    else
        button("pick",15,65,150,tr("選び直す","Pick again"))
    end
    label("presence",169,65,204,age(r,now()),teal,14,"right")
    rule("split",100,391)
    local module=nativeModule[r.id]
    if module then
        label("managed",16,112,359,tr("標準 HUD の対象　","Native HUD  ·  ")..title(module.frame),gold,16)
        label("group",16,145,359,r.id~=module.frame and tr("親の枠とまとめて位置を変更します","Moves as part of the parent group.")
            or module.followers and tr("連動する枠も一緒に移動します","Linked frames move with this group.")
            or tr("表示や倍率は標準 HUD の対応範囲に従います","Available options depend on the native HUD."),muted,14)
        label("persist",16,179,359,tr("標準 HUD で保存すると次回ログイン後も残ります","Native HUD saves persist across logins."),white,14)
        if HUD_EDITOR_OPEN and HUD_EDITOR_PICK then
            button("native",64,230,263,tr("標準 HUD で編集","Edit in native HUD"))
        else
            label("unavailable",16,230,359,tr("標準 HUD を利用できません","Native editor unavailable"),muted,14)
        end
    elseif allow then
        label("visibility",17,112,98,tr("表示","Visibility"),muted)
        label("pos",17,151,98,tr("位置","Position"),muted)
        label("size",17,226,98,tr("倍率","Scale"),muted)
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
        local hint=g.saveError and tr("未保存です。再試行またはキャンセルしてください","Not saved. Retry or cancel.")
            or not stable[r.id] and tr("一時的な枠のため、ログイン中のみ適用します","Temporary frame. Applies only this session.")
            or tr("枠内をドラッグ  ·  非表示時は次回反映","Drag the outline. Absent frames update on return.")
        label("hint",14,264,361,hint,gold,13,"center")
        button("save",271,309,104,stable[r.id] and tr("保存","Save") or tr("今回のみ","Apply"))
    else
        local text = g.paused and tr("一時停止中です","Overrides paused")
            or r.retired and tr("現在は対象外です","This frame is no longer supported.")
            or r.conflict=="scale" and tr("倍率が変わったか取得できないため停止しました","Scale changed or unavailable. Edit suspended.")
            or r.conflict and tr("位置の変更や競合のため停止しました","Frame changed or rejected the edit")
            or tr("標準 HUD 編集で管理されています","Managed by the native HUD editor")
        label("locked",14,153,363,text,gold,14,"center")
    end
    rule("endline",297,391)
    if r.edit or r.conflict or next(e) then button("reset",14,309,125,tr("元に戻す","Reset frame")) end
    button("cancel",148,309,112,module and tr("一覧へ","List") or tr("キャンセル","Cancel"))
end

local function draw()
    if not g.mode then frame:ShowWindow(0); return end
    local list,full=g.mode=="list",floating()
    local pw,ph=526,496
    local x,y=round((g.w-pw)/2),round((g.h-ph)/2)
    if g.mode=="pick" then
        pw,ph=544,62
        x,y=round((g.w-pw)/2),24
    elseif g.mode=="edit" then
        pw,ph=391,350
        local bx,_,bw=bounds(g.selected,g.draft)
        x,y=bx+bw/2>g.w/2 and 18 or g.w-pw-18,round((g.h-ph)/2)
    elseif g.compare then
        local m=g.compare.module
        pw,ph=396,211
        if m.key=="party" or m.key=="loot" then ph=ph+25 end
        if not g.compare.after then ph=ph+27 end
        x,y=(g.compare.before.x or 0)<g.w/2 and g.w-pw-18 or 18,24
    end
    local pos=g.positions[positionKey()]
    x=clamp(pos and pos.x or x,0,max(0,g.w-pw))
    y=clamp(pos and pos.y or y,0,max(0,g.h-ph))
    frame:SetLayerLevel(full and 110 or list and 92 or g.native and 106 or 92)
    frame:EnableMove(0)
    frame:Resize(full and g.w or pw,full and g.h or ph)
    frame:SetOffset(full and 0 or x,full and 0 or y)
    -- Keep the capture surface behind the panel even when the list was opened first.
    if not frame:GetChild("shield") then ctl(frame,"picture","shield",0,0,1,1) end
    hideChildren(frame)
    -- The shield owns both halves of the click. Never forward an event to a selected frame.
    if full then
        local shield=paint(frame,"shield",0,0,g.w,g.h,"1808131E")
        shield:EnableHitTest(1)
        bind(shield,ui.LBUTTONDOWN,"press")
        bind(shield,ui.LBUTTONUP,"release")
        outline(g.selected or g.hover)
    end
    local panel=ctl(frame,"groupbox","panel",full and x or 0,full and y or 0,pw,ph)
    panel:SetSkinName("None")
    panel:EnableScrollBar(0)
    panel:EnableHitTest(1)
    panel:EnableHittestGroupBox(true)
    panel:EnableDrawFrame(0)
    g.panel=panel
    hideChildren(panel)
    -- Create the backdrop first even when the compact picker is the initial view.
    local top=list and 43 or g.mode=="pick" and 0 or g.mode=="edit" and 58 or 40
    local bg=ctl(panel,"groupbox","body_bg",0,top,pw,ph-top)
    bg:SetSkinName("blackbox_op_80")
    bg:EnableDrawFrame(1)
    bg:EnableScrollBar(0)
    bg:EnableHitTest(0)
    if list then drawList(now())
    elseif g.mode=="pick" then drawPicker()
    elseif g.mode=="edit" then drawEdit()
    else drawComparison() end
    frame:ShowWindow(1)
end

local function discard()
    local r=g.selected
    g.grip,g.compare=nil,nil
    g.selected,g.draft,g.drag,g.armed,g.hover=nil,nil,nil,nil,nil
    g.overlap,g.choice={},1
    if r then check(r.id,now()) end
end

local function show(mode)
    discard()
    g.mode=mode
    if mode then
        local t=now()
        if mode=="pick" then
            -- A new panel may have opened since the last incremental scan.
            for id in pairs(g.known) do check(id,t) end
        else refresh(t) end
    end
    draw()
end

local function reset(r)
    if r.edit and not persist(r,nil,g.paused) then return false end
    if g.selected==r then g.selected=nil end
    if r.applied then restore(r,ui.GetFrame(r.id)) end
    r.edit,r.conflict,r.retired=nil,nil,nil
    check(r.id,now())
    if not r.box then g.rows[r.id],g.count=nil,g.count-1 end
    return true
end

local function selectRow(list,i)
    local r=list[i]
    if not r then return end
    if not r.box then return say("Frame not seen yet. Use Reset in All changes or wait for it to appear.") end
    discard()
    g.mode,g.overlap,g.choice,g.selected,g.draft="edit",list,i,r,copy(r.edit)
    draw()
end

local function pause(value)
    if g.loadError then return say("Cannot resume with an unreadable layout. Check /tweakui status.") end
    -- Even if the disk is full, off must immediately release every live override.
    if not persist(nil,nil,value) and not value then return end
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

local function openNative(m)
    if not m or not HUD_EDITOR_OPEN or not HUD_EDITOR_PICK then return end
    if ui.IsFrameVisible("hud_editor")==1 then
        g.native=true
        release()
        return show(nil)
    end
    local editor=ui.GetFrame("hud_editor")
    if editor and not try(matchingModule,editor,m) then
        return say("Cannot verify the native HUD entry. Select it in the game editor.")
    end
    -- Release all previews and the full-screen mouse capture before opening the editor.
    g.native=true
    show(nil)
    release()
    local opened=pcall(HUD_EDITOR_OPEN)
    if ui.IsFrameVisible("hud_editor")~=1 then
        g.native=false
        show("list")
        if not opened then say("Could not open the native HUD editor.") end
        return
    end
    editor=ui.GetFrame("hud_editor")
    if not opened or not try(matchingModule,editor,m)
        or not pcall(HUD_EDITOR_PICK,nil,nil,nil,m.index) or not try(selectedModule,editor,m) then
        return say("Could not verify selection. Continue in the native HUD editor.")
    end
    local profile=try(readProfile)
    g.compare={module=m,before=initialValues(editor,m,profile),
        sequence=profile and profile.sequence,missing=profile and profile.missing}
    g.mode="native"
    draw()
end

local function action(key)
    if not g.mode then return end
    if key=="grip" then
        local c=floating() and g.panel or frame
        local mx,my=cursor()
        g.drag,g.armed=nil,nil
        g.grip={control=c,dx=mx-c:GetX(),dy=my-c:GetY()}
        return
    elseif key=="dropGrip" then
        moveGrip()
        g.grip=nil
        return
    end
    if g.native or g.grip then return end
    local time=now()
    local r,e=g.selected,g.draft
    if key=="close" then return show(nil)
    elseif key=="list" or key=="cancel" then return show("list")
    elseif key=="pick" then
        if g.paused then return say("Resume overrides before picking a frame.") end
        return show("pick")
    elseif key=="native" and r then return openNative(nativeModule[r.id])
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
            else say("No frame found here. Try the list or hover over the frame before opening Tweak UI.") end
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
        if not reset(r) then return draw() end
        return show("list")
    end
    if not canEdit(r) then return end
    if key=="save" then
        check(r.id,time)
        if not canEdit(r) then return draw() end
        if next(e) then
            if not persist(r,e,g.paused) then return draw() end
            r.edit,g.ever[r.id]=copy(e),true
        elseif not reset(r) then return draw() end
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

local command

local function menuReady()
    local sys=ui.GetFrame("sysmenu")
    local bar=sys and sys:GetChild("hudMenuDock")
    local item=ACUTIL_sysmenuAddons and ACUTIL_sysmenuAddons[ID]
    return bar and bar:GetChild("acutiladdon") and item and item.functionString=="TWEAKUI_OPEN"
end

local function registerCommands(acutil)
    for _,key in ipairs({"/tweakui","/hudtune"}) do
        if not acutil.slashCommands or acutil.slashCommands[key]~=command then
            acutil.slashCommand(key,command)
        end
    end
end

local function register()
    local acutil=require("acutil")
    registerCommands(acutil)
    local sys=ui.GetFrame("sysmenu")
    local bar=sys and sys:GetChild("hudMenuDock")
    if not bar then return false end
    if not menuReady() then acutil.addSysIcon(ID,"option_icon","Tweak UI","TWEAKUI_OPEN") end
    if not menuReady() then return false end
    for _,key in ipairs({"character","content","community"}) do
        local b,n=bar:GetChild("hudGroup_"..key),bar:GetChild("hudNotice_"..key)
        if b and n then
            local orig,m=b:GetOriginalMargin(),n:GetOriginalMargin()
            local x,y=b:GetX()+33,b:GetY()+2
            if b:GetX()==orig.left+50 and b:GetY()==orig.top and n:GetX()==x-50 and n:GetY()==y
                and n:GetX()==m.left and n:GetY()==m.top then n:SetMargin(x,y,m.right,m.bottom) end
        end
    end
    return true
end

-- Map transitions may destroy the owner before GAME_START. Detach without
-- calling methods on the retired frame, its timer, or its children.
local function detach()
    frame,g.panel,g.watching=nil,nil,false
    g.mode,g.selected,g.draft,g.hover,g.armed,g.drag=nil,nil,nil,nil,nil,nil
    g.overlap,g.choice,g.grip,g.compare={},1,nil,nil
    g.wasVisible,g.wasConflict=nil,nil
    release()
    for _,r in pairs(g.rows) do
        r.visible,r.live,r.applied=false,false,nil
    end
    g.nextScan=0
end

local function clearSession()
    g.cid,g.positions=nil,{}
    g.path,g.disk,g.loadError,g.saveError=nil,nil,nil,nil
    g.rows,g.count,g.ever,g.page,g.filter={},0,{},1,recent()
    g.paused,g.warned,g.errors,g.lastError=false,false,0,nil
end

local function watch()
    if not frame then return false end
    if g.watching then return true end
    local timer=GET_CHILD_RECURSIVELY(frame,"watch")
    if not timer then return false end
    if frame.EnableHideProcess then frame:EnableHideProcess(1) end
    if timer.Stop then timer:Stop() end
    timer:EnableHideUpdate(1)
    timer:SetUpdateScript("TWEAKUI_TICK")
    timer:Start(0.04)
    g.watching=true
    return true
end

local function attach(owner)
    if frame==owner then return end
    if frame then detach() end
    g.ready=false
    if not owner then return end
    owner:ShowWindow(0)
    hideChildren(owner)
    frame=owner
end

local function retry()
    g.tries,g.nextRetry=12,0
end

local function recover(time)
    if g.tries<=0 or time<g.nextRetry then return end
    g.tries,g.nextRetry=g.tries-1,time+0.5
    local cid=try(character)
    if cid then
        if g.cid and cid~=g.cid then
            detach()
            clearSession()
            attach(ui.GetFrame(ID))
        end
        if not g.cid then
            g.cid=cid
            local ok,err=pcall(loadLayout)
            if not ok then
                g.paused,g.loadError=true,tostring(err)
                say("Layout unreadable. Overrides paused and file untouched. Check /tweakui status.")
            end
        end
        g.ready=true
    end
    local watching=try(watch)
    local registered=try(register)
    if g.ready and watching and registered and viewport() then
        -- The dock can be rebuilt again after the first registration succeeds.
        if g.tries==11 then g.nextRetry=time+1 else g.tries=0 end
    end
end

local function update()
    if not g.started then return end
    local time=now()
    if time<g.nextTick and time>=g.nextTick-0.04 then return end
    g.nextTick=time+0.03
    g.ticks=g.ticks+1
    local owner=ui.GetFrame(ID)
    if frame~=owner then
        attach(owner)
        retry()
    end
    recover(time)
    if g.openUntil and time>g.openUntil then
        g.openUntil=nil
        say("The editor is still unavailable. Check /tweakui status.")
    end
    if not frame or not g.ready then return end
    local w,h,ratio,iw,ih=viewport()
    if not w then return end
    local resized=w~=g.w or h~=g.h
    local native=ui.IsFrameVisible("hud_editor")==1
    if resized or native~=g.native then
        g.native=native
        g.grip=nil
        release()
        g.w,g.h,g.ratio,g.iw,g.ih=w,h,ratio,iw,ih
        g.nextScan=0
        if g.mode=="native" then
            if not native then
                g.compare.after=finalValues(g.compare)
                g.mode="result"
                refresh(time)
            end
            draw()
        elseif g.mode and native then
            show(nil)
        elseif g.mode and resized then
            if floating() then show("list") else draw() end
        end
    end
    g.ratio=ratio
    if g.grip then
        if mouse.IsLBtnPressed()==1 then moveGrip() else g.grip=nil end
    end
    if native then g.openUntil=nil; return end
    if time>=g.nextScan then
        scan(time)
        g.nextScan=time+0.065
    end
    if g.openUntil then
        g.openUntil=nil
        if not g.mode or frame:IsVisible()==0 then return show("list") end
    end
    if not g.mode then return end
    if frame:IsVisible()==0 then return show(nil) end
    local pressed=mouse.IsLBtnPressed()==1
    if g.mode=="pick" then
        if not pressed then
            local first=candidates(cursor())[1]
            if first~=g.hover then
                g.hover=first
                label("hover",32,6,396,first and short(title(first.id),32) or tr("編集する UI をクリック","Click a frame"),teal,16)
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
    elseif g.mode=="list" and time>=g.listDue and not pressed and not g.grip then
        refresh(time)
        hideChildren(g.panel)
        drawList(time)
    end
end

local function guard(fn,...)
    local ok,err=pcall(fn,...)
    if not ok then
        g.paused,g.openUntil=true,nil
        detach()
        pcall(function()
            local owner=ui.GetFrame(ID)
            if owner then owner:ShowWindow(0) end
        end)
        g.lastError=tostring(err)
        g.errors=g.errors+1
        if not g.warned then say("Paused: "..g.lastError); g.warned=true end
    end
end

local function start()
    TWEAKUI_LEAVE()
    g.barracks,g.started=false,true
    g.nextTick,g.ticks=0,0
    retry()
    update()
end

local function open()
    if ui.IsFrameVisible("hud_editor")==1 then return say("Close the game HUD editor first.") end
    if g.barracks then return end
    if not g.started then start() end
    -- A click can arrive before the scene dimensions or the replacement owner.
    g.openUntil=now()+6
    retry()
    g.nextTick=0
    update()
end

function TWEAKUI_ACTION(_,_,key)
    if frame and frame==ui.GetFrame(ID) then guard(action,key) end
end
function TWEAKUI_OPEN()
    guard(open)
end
function TWEAKUI_ESCAPE()
    g.openUntil=nil
    if g.mode and g.mode~="native" and frame==ui.GetFrame(ID) then guard(show,nil) end
end
function TWEAKUI_TICK()
    guard(update)
    return 1
end
function TWEAKUI_REGISTER()
    if g.barracks then return end
    if not g.started then return guard(start) end
    retry()
    g.nextTick=0
    guard(update)
end
function TWEAKUI_LEAVE()
    g.started,g.ready,g.native,g.tries,g.openUntil=false,false,false,0,nil
    g.w,g.h,g.iw,g.ih,g.ratio=nil,nil,nil,nil,nil
    detach()
end
function TWEAKUI_START()
    guard(start)
end
function TWEAKUI_LOGOUT()
    g.barracks=true
    TWEAKUI_LEAVE()
    clearSession()
    local owner=try(ui.GetFrame,ID)
    if owner then pcall(function() owner:ShowWindow(0) end) end
end
function TWEAKUI_CAST()
    if g.started and g.ready and g.w and not g.native then check("castingbar",now()); g.nextScan=0 end
end

local function status()
    local owner=try(ui.GetFrame,ID)
    local state=not owner and "missing" or owner==frame and "current" or "replaced"
    local shown=try(ui.IsFrameVisible,ID)==1 and "shown" or "hidden"
    local phase=g.ready and g.w and state=="current" and "ready" or g.started and "waiting" or "stopped"
    say(string.format("%s | %s | observed %d | indexed %s | errors %d",VERSION,
        g.paused and "paused" or "active",g.count,g.enumerate and "yes" or "no",g.errors))
    say(string.format("%s | frame %s %s | %s | timer %s | ticks %d | Addons %s",phase,state,shown,
        g.mode or (g.openUntil and "opening" or "closed"),g.watching and "bound" or "unbound",g.ticks or 0,try(menuReady) and "OK" or "missing"))
    local saved,temporary,conflicts=0,0,0
    for id,r in pairs(g.rows) do
        if r.conflict then conflicts=conflicts+1 end
        if r.edit then
            if stable[id] or r.retired then saved=saved+1 else temporary=temporary+1 end
        end
    end
    say(string.format("Saved %d | session only %d | conflicts %d | storage %s",saved,temporary,conflicts,
        g.loadError and "unreadable" or g.saveError and "write failed" or g.path and "ready" or "waiting"))
    if g.loadError then
        say("Exit the game and back up addons/tweakui. Move the affected layout files out before restarting.")
    elseif g.saveError then
        if g.saveError:find("Layout limit reached",1,true) then
            say("Limit of 128 saved frames reached. Reset an unused frame first.")
        else
            say("Check write access to addons/tweakui. If the file changed, back it up and restart.")
        end
    end
    if g.lastError then say(g.lastError) end
end

command=function(args)
    local key=string.lower(args[1] or "")
    if key=="off" or key=="on" then
        if g.native or ui.IsFrameVisible("hud_editor")==1 then return say("Close the game HUD editor first.") end
        if not g.ready or not g.w or not frame or frame~=ui.GetFrame(ID) then
            return say("Waiting for the game UI. Try again after loading.")
        end
        guard(pause,key=="off")
        say(g.paused and "Overrides paused." or "Overrides active.")
    elseif key=="status" then status()
    else TWEAKUI_OPEN() end
end

function TWEAKUI_ON_INIT(addon, owner)
    if g then
        TWEAKUI_LEAVE()
    else
        g={positions={},rows={},ever={},count=0,errors=0,quick={},pool={},known={},cursor=0,index=-1,
           filter=recent(),page=1,fast=names(quick),jp=option.GetCurrentCountry()=="Japanese",
           enumerate=type(ui.GetFrameCount)=="function" and type(ui.GetFrameByIndex)=="function"}
        for id in (quick.." "..hints):gmatch("%S+") do
            if permitted(id) and not g.known[id] then
                g.known[id]=true
                local ids=g.fast[id] and g.quick or g.pool
                ids[#ids+1]=id
            end
        end
    end
    g.barracks=false
    attach(owner)
    local ok,lib=pcall(require,"acutil")
    if not ok or type(lib)~="table" then say("Install AC-Util to use Tweak UI."); return end
    registerCommands(lib)
    addon:RegisterMsg("GAME_START","TWEAKUI_START")
    addon:RegisterMsg("GAME_START_3SEC","TWEAKUI_REGISTER")
    addon:RegisterMsg("BARRACK_GOSELECT","TWEAKUI_LOGOUT")
    addon:RegisterMsg("ESCAPE_PRESSED","TWEAKUI_ESCAPE")
    addon:RegisterMsg("FPS_UPDATE","TWEAKUI_TICK")
    for _,event in ipairs({"CAST_BEGIN","CAST_END","DYNAMIC_CAST_BEGIN","DYNAMIC_CAST_END"}) do
        addon:RegisterMsg(event,"TWEAKUI_CAST")
    end
    try(watch)
end
