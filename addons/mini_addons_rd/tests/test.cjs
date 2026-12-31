// Exercise the shipped bytes. Optional input is a local, read-only client snapshot.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const zlib = require('node:zlib');
const { spawnSync } = require('node:child_process');
const { build } = require('../../../tools/build.cjs');
const { open } = require('../../../tools/ipf.cjs');

const id = 'mini_addons_rd';
const { addon, files, prefix, manual } = build(id);
assert.equal(path.basename(manual), '_mini_addons_rd-💧-v1.3.0.ipf');
assert.equal(files.size, 2);
const source = files.get(prefix + id + '.lua')().toString();
assert(source.includes(`"RD Mini Addons   ${addon.fileVersion}"`));
// Every installation guide must point to the same asset as the catalog.
const archive = addon.releaseTag + '-manual.zip';
for (const [guide, copies] of [
  ['../../../README.md', 2], ['../README.md', 1], ['../README.en.md', 1], ['../README.ko.md', 1]
]) {
  const doc = fs.readFileSync(path.join(__dirname, guide), 'utf8');
  const names = doc.match(/mini_addons_rd-v[\d.]+-manual\.zip/g) || [];
  assert.deepEqual(names, Array(copies).fill(archive), guide);
}
console.log('PASS release version, in-game title and manual ZIP references');
// Cross-check the fixture against the live page definitions and the three detail settings.
const pages = source.split('local pages = {')[1].split('\n}')[0].trim().split('\n');
const optionKeys = pages.flatMap(row => [...row.matchAll(/"(\w+)"/g)].slice(1).map(m => m[1]));
optionKeys.push('weekly_boss_reward', 'keep_first', 'coin_use');
const suite = fs.readFileSync(path.join(__dirname, 'nexus_p.lua'), 'utf8');
const tested = [...suite.split('local keys = {')[1].split('}')[0].matchAll(/"(\w+)"/g)].map(m => m[1]);
assert.equal(new Set(optionKeys).size, 50);
assert.deepEqual(tested, optionKeys.filter(key => key !== 'boss_entry'));
assert.doesNotMatch(source, /ReqEnter(?:Weekly|Field)BossIndun|WEEKLY_BOSS_JOIN_PRACTICE_ENTER_CLICK|FAVORITE_INDUN_\d/);
// Check all translations, including rarely reached error and notification paths.
const catalog = source.split('local messages = {')[1].split('local language =')[0];
const translations = [...catalog.matchAll(/^\s*(\w+) = \{\s*"([^"]+)"\s*,\s*"([^"]+)"\s*,\s*"([^"]+)"\s*\}/gm)];
assert.equal(translations.length, (catalog.match(/^\s*\w+ = \{/gm) || []).length);
const keys = new Set(translations.map(row => row[1]));
assert.equal(keys.size, translations.length);
for (const [, key, ja, en, ko] of translations) {
  const formats = s => s.match(/%[-+0-9.]*[sdfi%]/g) || [];
  assert.deepEqual(formats(en), formats(ja), key);
  assert.deepEqual(formats(ko), formats(ja), key);
  assert.doesNotMatch(en, /[ぁ-んァ-ヶ一-龠가-힣]/, key);
}
for (const [, key] of source.matchAll(/\btr\("(\w+)"\)/g)) assert(keys.has(key), key);
console.log('PASS ' + keys.size + ' Japanese, English and Korean message triples');
assert.doesNotMatch(source, /ReqSoloDungeon(?:Ranking|Reward\s*\()|SOLODUNGEON_SCOREBOARD_OPEN/);
assert.doesNotMatch(source, /RequestBidFieldBossWorldEvent|GODPROTECTION_AUTO_START|world\.Leave|control\.Dialog(?:Item)?Select\s*\(\s*\d|session\.SetSelectDlgList/);
assert.doesNotMatch(source, /RequestAcceptAbsoluteRewardAll|RequestAccpetClassRankingReward/);
const xml = files.get(prefix + id + '.xml')().toString();
require('../../../tools/test_hud_layers.cjs').assertHudLayer(xml, process.argv[2]);
assert.match(xml, /<richtext name="grip"/);
assert.match(xml, /<timer name="refresh"/);
assert.match(xml, /LBtnUpScp="MINI_ADDONS_RD_PANEL"/);
assert.match(xml, /<groupbox name="options"/);
const switches = [...xml.matchAll(/<checkbox name="toggle_(\d+)_(\d+)"[^>]+\/>/g)];
assert.equal(new Set(switches.map(m => m[1] + '_' + m[2])).size, 30);
for (const [tag, pct] of switches) {
  assert(tag.includes('parent="options"') && tag.includes('skin="skillability_trait_switch"'));
  assert(tag.includes('visible="false"') && tag.includes('resizebytext="false"'));
  assert(tag.includes('imagesize="' + {100: '38 22', 115: '44 26', 130: '50 29'}[pct] + '"'));
  assert.doesNotMatch(tag, /LBtn(Down|Up)Scp=/);
}
const license = fs.readFileSync(path.join(__dirname, '../LICENSE'), 'utf8');
assert(source.includes(license.replace(/\r\n/g, '\n').trim()));
const query = 'ui.Chat("/memberinfo " .. name)';
assert.equal(source.split(query).length, 2);
const upgradePrompt = 'ui.MsgBox(message, callback .. ",1)", callback .. ",0)")';
assert.equal(source.split(upgradePrompt).length, 2);
assert.doesNotMatch(source.replace(upgradePrompt, ''), /ReqUnderstaffEnterAllowMode|ui\.MsgBox|indun_panel_understaff_req\s*=[^=]|Indun_panel_understaff_allow\s*\(/);
assert.doesNotMatch(source, /ReqExecuteTx_Item|UPGRADE_ACC|["']UPGRADE_EQUIP["']|COMMON_EQUIP_UPGRADE_PROGRESS/);
assert.doesNotMatch(source, /AUTOOPTION_START_BTN|HIGH_HAIRENCHANT_(?:START_REPEAT|SEND_BTN|REPEAT_NEXT)|HAIRENCHANT_REQUEST/);
const readOnly = source.replace(/\bnx\.indun_panel_understaff_req\b|_G\.Indun_panel_understaff_allow\b/g, '');
const coinUse = 'INV_ICON_USE(inv)';
assert.equal(source.split(coinUse).length, 2);
const rpUse = 'item.DialogTransaction("RELIC_CHARGE_RP", list)';
assert.equal(source.split(rpUse).length, 2);
assert.doesNotMatch(source, /ReqMoveToIndun|ReqRaidAutoUIOpen|config\.SetRelicAutoCharge|\.dungeon_rp_charger\.use\s*=[^=]/);
assert.doesNotMatch(readOnly.replace(query, '').replace(coinUse, '').replace(rpUse, ''), /Indun_panel_|INVENTORY_TOTAL_LIST_GET|ICON_USE|UseByGUID|DialogTransaction|BroadMsg|inventory_accpropinv|g_invenTypeStrList|ReqChangeProperty|RequestWeeklyBossRankingInfoList|CRAFT_DETAIL_CRAFT_EXEC|ui\.Chat\s*\(|RUN_GAMEEXIT_TIMER|loadstring|dofile\(/i);

const quote = text => {
  assert(!text.includes(']======]'));
  return '[======[' + text.replace(/^\uFEFF/, '') + ']======]';
};
const script = ["local test = assert(loadfile('display.lua'))(" + quote(xml) + ")", 'local source = ' + quote(source), 'test(source)'];

// The optional client argument also accepts an offline copy of the relevant entries.
function fixtures(base) {
  const read = name => JSON.parse(zlib.gunzipSync(fs.readFileSync(path.join(base, name + '.json.gz'))));
  if (fs.existsSync(path.join(base, 'client.json.gz'))) return [read('client'), read('addons')];
  const data = {}, addons = {};
  const wanted = {
    310779: ['addon.ipf/chat/chat.xml'],
    325831: ['addon.ipf/chatpopup_main/chatpopup_main.lua'],
    340085: ['addon.ipf/indun_editmsgbox/indun_editmsgbox.lua'],
    346206: ['addon.ipf/chat/chat.lua', 'ui.ipf/uiscp/chat.lua'],
    354969: ['shared.ipf/script/reputation_shared.lua'],
    362229: ['addon.ipf/bgmplayer/bgmplayer.lua'],
    367699: ['addon.ipf/reroll_item_option/reroll_item_option.lua',
      'addon.ipf/restart_contents/restart_contents.xml'],
    378067: ['addon.ipf/charbaseinfo1_my/charbaseinfo1_my.xml', 'addon.ipf/charbaseinfo1/charbaseinfo1.xml',
      'addon.ipf/weeklyboss_reward/weeklyboss_reward.xml'],
    383844: ['addon.ipf/weeklyboss_reward/weeklyboss_reward.lua'],
    389073: ['shared.ipf/script/shared_enchant_special_option.lua', 'shared.ipf/script/shared_item_relic.lua'],
    402201: ['ui.ipf/uiscp/link.lua'],
    406198: ['shared.ipf/script/shared_upgrade_equip.lua'],
    406368: ['addon.ipf/godprotection/godprotection.xml'],
    407247: ['shared.ipf/script/lib_recipe.lua'],
    411371: ['addon.ipf/godprotection/godprotection.lua', 'ui.ipf/uiscp/zoneinst_lib.lua'],
    413920: ['addon.ipf/chat_grouplist/chat_grouplist.lua'],
    417421: ['addon.ipf/buff_separatedlist/buff_separatedlist.xml', 'addon.ipf/dialogselect/dialogselect.lua',
      'addon.ipf/hairenchant_option/hairenchant_option.xml', 'addon.ipf/high_hairenchant/high_hairenchant.lua',
      'addon.ipf/induninfo/induninfo.lua', 'addon.ipf/induninfo/induninfo.xml',
      'addon.ipf/itemcraft/itemCraft.lua', 'addon.ipf/notice/notice.lua',
      'addon.ipf/questinfoset_2/questinfoset_2.lua', 'addon.ipf/raid_record/raid_record.lua',
      'addon.ipf/raid_record/raid_record.xml', 'addon.ipf/relicmanager/relicmanager.lua',
      'addon.ipf/reroll_item/reroll_item.lua', 'addon.ipf/restart/restart.lua',
      'addon.ipf/solodungeonrankingpage/solodungeonrankingpage.lua', 'ui.ipf/baseskinset/itemicon.xml',
      'ui.ipf/baseskinset/skillability_trait_controls.xml'],
    417448: ['addon.ipf/minimized_godprotection_button/minimized_godprotection_button.lua'],
    417551: ['addon.ipf/induninfo_class_selector/induninfo_class_selector.lua', 'ui.ipf/uiscp/lib_ui.lua'],
    417723: ['addon.ipf/compare/compare.lua', 'addon.ipf/channel/channel.lua', 'addon.ipf/chatframe/chatframe.lua',
      'addon.ipf/petcommand/petcommand.lua'],
    417731: ['ui.ipf/baseskinset/sacred_frame.xml'],
    418851: ['addon.ipf/monsterbaseinfo/monsterbaseinfo.lua', 'addon.ipf/common_skill_enchant/common_skill_enchant.lua', 'addon.ipf/dialog/dialog.lua',
      'addon.ipf/goddess_equip_manager/goddess_equip_manager.lua',
      'addon.ipf/goddess_equip_manager/goddess_equip_manager.xml',
      'addon.ipf/hairenchant_option/hairenchant_option.lua', 'addon.ipf/headsupdisplay/headsupdisplay.lua',
      'addon.ipf/indunenter/indunenter.lua', 'addon.ipf/indunenter/indunenter.xml',
      'addon.ipf/party/party.lua', 'addon.ipf/partyinfo/partyinfo.lua',
      'addon.ipf/solo_d_timer/solo_d_timer.lua', 'addon.ipf/solodungeonrankingpage/solodungeonrankingpage.xml',
      'addon.ipf/sysmenu/sysmenu.lua', 'addon.ipf/sysmenu/sysmenu.xml', 'shared.ipf/script/inventory_item_tags.lua',
      'shared.ipf/script/sharedscript.lua', 'ui.ipf/baseskinset/baseskinset.xml', 'ui.ipf/uiscp/base.lua',
      'ui.ipf/uixml/controlset.xml'],
    418936: ['addon.ipf/inventory/inventory.lua', 'addon.ipf/systemoption/systemoption.lua'],
    420940: ['addon.ipf/induninfo/induninfo_v3.lua']
  };
  for (const [rev, names] of Object.entries(wanted)) {
    const archive = open(path.join(base, 'patch', rev + '_001001.ipf')).files;
    for (const key of names) {
      const bytes = archive.get(key)();
      data[key] = {src: bytes.toString(bytes[0] === 255 || bytes[1] === 0 ? 'utf16le' : 'utf8')};
    }
  }
  addons['release/lua/json_imc.lua'] = {src: fs.readFileSync(path.join(base, 'release/lua/json_imc.lua'), 'utf8')};
  const optional = 'release/lua/acutil.lua';
  if (fs.existsSync(path.join(base, optional))) {
    addons[optional] = {src: fs.readFileSync(path.join(base, optional), 'utf8')};
  }
  // Inspect the audited builds only. Do not execute P or load real account settings.
  const installed = fs.readdirSync(path.join(base, 'data'));
  for (const p of installed.filter(name => /^_nexus_addons_p-.*-v2\.33\.[12]\.ipf$/i.test(name))) {
    const archive = open(path.join(base, 'data', p)).files;
    const entry = [...archive.keys()].find(k => k.endsWith('/_nexus_addons_p.lua'));
    const mini = archive.get(entry)().toString().split('local addon_name = "MINI_ADDONS_P"')[1];
    const defaults = mini.split('local DEFAULT_SETTINGS = {')[1].split(/\r?\n}/)[0];
    const nested = source.split('local nested = {')[1].split('}')[0];
    for (const key of tested) {
      const value = defaults.split(new RegExp('^    ' + key + ' = ', 'm'))[1];
      assert(value, key);
      if (nested.includes(key + '=true')) assert.match(value.split('    }')[0], /^\{[^]*?\buse = [01]\b/, key);
      else assert.match(value, /^[01]\b/, key);
    }
    assert(mini.includes('core_g.badge_children["mini_addons"] = all'));
    for (const key of ['cupole_portion', 'separated_buff', 'party_info']) {
      const definition = mini.split('name = "' + key + '"')[1].split('}')[0];
      assert.equal(definition.includes('updated = "2.33.2"'), p.endsWith('v2.33.2.ipf'), key);
    }
    console.log('PASS', p, '49 settings, five nested switches and three HUD update stamps');
  }
  const files = installed.filter(name => /^_(?:new_nexus_addons|minigaugetext)-.*\.ipf$/i.test(name));
  for (const file of files) {
    for (const [key, bytes] of open(path.join(base, 'data', file)).files) {
      if (/\/(?:_nexus_addons|minigaugetext)\.lua$/.test(key)) addons[key] = {src: bytes().toString()};
    }
  }
  return [data, addons];
}

if (process.argv[2]) {
  const [data, addons] = fixtures(process.argv[2]);
  const lua = addons['release/lua/json_imc.lua'].src;
  const lib = data['ui.ipf/uiscp/lib_ui.lua'].src;
  const relic = data['shared.ipf/script/shared_item_relic.lua'].src;
  const tracker = data['addon.ipf/questinfoset_2/questinfoset_2.lua'].src;
  const menu = data['addon.ipf/sysmenu/sysmenu.xml'].src;
  const actions = data['addon.ipf/sysmenu/sysmenu.lua'].src;
  assert(menu.includes('name="hudMenuDock"'));
  assert(data['addon.ipf/restart_contents/restart_contents.xml'].src.includes('name="btn_restart_1"'));
  assert(data['addon.ipf/petcommand/petcommand.lua'].src.includes('ringCmdType == "COMPANION"'));
  assert(data['addon.ipf/headsupdisplay/headsupdisplay.lua'].src.includes("nameRichText:SetText('{@st41}'..CharName)"));
  const record = data['addon.ipf/raid_record/raid_record.xml'].src;
  assert.match(record, /name="raid_record"[^>]*width="700" height="500"/);
  assert.match(record, /frameskin="test_pvp_skin"/);
  assert.match(record, /moveable="true"/);
  assert.match(record, /name="gboxRecordList"[^>]*rect="0 0 520 80" margin="0 170 0 0"/);
  assert.match(record, /name="gboxRecordList2"[^>]*rect="0 0 520 140" margin="0 260 0 0"/);
  assert.match(record, /name="bgIndunClear" rect="0 0 550 104" margin="0 65 0 0"/);
  assert.match(record, /name="picribbon" rect="0 0 112 164" margin="35 6 0 0"/);
  assert.equal((record.match(/name="(?:name|time)"[^>]*fontname="black_16"/g) || []).length, 8);
  for (const [name, fn] of [['market', 'MARKET'], ['pvpShop', 'PVPMINE_SHOP'], ['certificateShop', 'CERTIFICATE_SHOP']]) {
    const label = menu.split('\n').find(line => line.includes('name="hudLabel_' + name + '"'));
    assert.match(label, /\{img \w+ /);
    assert(actions.includes(name + ' = { script = "MINIMIZED_' + fn + '_BUTTON_CLICK()"'));
  }
  for (const name of ['_Q_', 'MON_', 'groupQuest_title', 'QUESTINFOMAP']) assert(tracker.includes(name), name);
  assert.match(data['addon.ipf/partyinfo/partyinfo.lua'].src, /"PTINFO_" \.\. aid/);
  assert.match(data['ui.ipf/uixml/controlset.xml'].src, /name="partyinfo"[^>]*width="456" height="78"/);
  assert.match(data['ui.ipf/uixml/controlset.xml'].src, /<checkbox name="toggle"[^>]*imagesize="44 26"[^>]*skin="skillability_trait_switch"/);
  const skin = data['ui.ipf/baseskinset/skillability_trait_controls.xml'].src;
  const assets = data['ui.ipf/baseskinset/baseskinset.xml'].src;
  for (const name of ['market_shortcut_btn02', 'pvpmine_shop_btn_total', 'goddess6_shop_btn']) {
    assert(menu.includes('{img ' + name + ' '), name);
    for (const state of ['', '_cursoron', '_clicked']) {
      assert.match(assets, new RegExp('<image name="' + name + state + '"[^>]*imgrect="\\d+ \\d+ 44 44"'));
    }
  }
  for (const icon of ['btn_worldmap_zoomin', 'btn_worldmap_zoomout']) {
    assert(assets.includes('name="' + icon + '"'), icon);
  }
  console.log('PASS client shop icons, hover and pressed images, and size controls');
  assert.match(assets, /<image name="option_icon"[^>]*imgrect="\d+ \d+ 21 21"/);
  assert.match(assets, /<image name="fullwhite"/);
  assert.match(data['ui.ipf/baseskinset/sacred_frame.xml'].src, /<skin name="tos_renewal_vscroll"/);
  console.log("PASS native gear, selection marks and scrollbar");
  assert.match(skin, /<skin name="skillability_trait_switch"[^]*?<img name="on" imgrect="0 76 44 26"[^]*?<img name="off" imgrect="48 76 44 26"/);
  const overhead = data['addon.ipf/charbaseinfo1_my/charbaseinfo1_my.xml'].src;
  assert.match(overhead, /name="name" rect="0 0 400 24" margin="0 56 0 0"/);
  assert.match(overhead, /name="pcStaGauge" rect="0 0 104 11" margin="0 47 0 0"/);
  const miniGauge = Object.entries(addons).find(([k]) => k.endsWith('/minigaugetext.lua'));
  if (miniGauge) {
    assert(miniGauge[1].src.includes('sptext:SetOffset(sp:GetX(), sp:GetY() + 19)'));
    console.log('PASS MiniGaugeText SP anchor');
  }
  const other = data['addon.ipf/charbaseinfo1/charbaseinfo1.xml'].src;
  assert.match(overhead, /name="pcHpGauge" rect="0 0 104 11" margin="0 29 0 0"/);
  assert.match(overhead, /name="pcSpGauge" rect="0 0 104 8" margin="0 39 0 0"/);
  assert.match(other, /name="pcHpGauge" rect="0 0 103 12" margin="-1 31 0 0"/);
  assert.match(other, /name="pcSpGauge" rect="0 0 103 13" margin="-1 43 0 0"/);
  assert.match(overhead, /name="pcShieldGauge" rect="0 0 104 15" margin="0 4 0 0" layout_gravity="center top"/);
  assert.match(other, /name="pcShieldGauge" rect="0 0 104 15" margin="0 7 0 0" layout_gravity="center top"/);
  for (const hud of [overhead, other]) {
    for (const key of ['pcSpGauge', 'pcinfo_bg_L', 'pcinfo_bg_R']) {
      assert(hud.includes('name="' + key + '"'));
    }
  }
  for (const suffix of ['_bg_L', '_bg_R', '3_bg_L', '3_bg_R']) {
    assert(assets.includes('name="pcinfo' + suffix + '"'));
  }
  assert.match(data['addon.ipf/monsterbaseinfo/monsterbaseinfo.lua'].src, /"charbaseinfo1_"\s*\.\.\s*handle/);
  const comparison = data['addon.ipf/compare/compare.lua'].src;
  assert(comparison.includes('otherpcinfo:GetEquipList()') && comparison.includes('SetUserValue("VIEWAID"'));
  assert.match(data['addon.ipf/partyinfo/partyinfo.lua'].src, /SetPoint\(stat\.hp, stat\.maxhp\)/);
  assert.match(data['addon.ipf/partyinfo/partyinfo.lua'].src, /SetPoint\(stat\.sp, stat\.maxsp\)/);
  assert.doesNotMatch(source, /session\.otherPC\.Req|RequestOtherPC|UPDATE_PARTYINFO_HP\s*=/);
  console.log('PASS live field gauge controls, skins, party data and read-only character view');
  assert.match(data['addon.ipf/buff_separatedlist/buff_separatedlist.xml'].src, /name="gbox"[^>]*skin="blackbox_op_80"/);
  const select = (s, re) => {
    const match = s.match(re);
    assert(match, String(re));
    return match[0];
  };
  const party = data['addon.ipf/partyinfo/partyinfo.lua'].src;
  assert.match(party, /addon:RegisterMsg\("PARTY_BUFFLIST_UPDATE", "ON_PARTYINFO_BUFFLIST_UPDATE"\)/);
  const legacyParty = /^function IS_PARTY_INFO_SHOWICON\(/m.test(party);
  if (legacyParty) {
    assert.match(party, /IS_PARTY_INFO_SHOWICON\(cls\.ShowIcon\) == true and cls\.ClassName ~= "TeamLevel"/);
  } else {
    assert.match(party, /GetClass\("party_buff_display", cls\.ClassName\) ~= nil/);
  }
  if (!fs.existsSync(path.join(process.argv[2], 'client.json.gz'))) {
    assert(!legacyParty, 'The installed client test must exercise the party display list.');
  }
  assert.doesNotMatch(source, /function (?:ON_PARTYINFO_|IS_PARTY_INFO_SHOWICON)|(?:loadfile|loadstring)\s*\(/);
  const stock = name => data['addon.ipf/' + name + '/' + name + '.lua'].src;
  const goddess = data['addon.ipf/godprotection/godprotection.xml'].src;
  assert.match(goddess, /name="multiple_count_edit"[^>]*minnumber="1" maxnumber="20"/);
  assert.match(goddess, /name="auto_edit"[^>]*maxnumber="99999999"/);
  assert.match(goddess, /name="auto_okbtn"[^>]*GODPROTECTION_AUTO_STOP_BTN_CLICK/);
  assert.match(stock('godprotection'), /WORLD_EVENT_CLICK_DELAY \* 1000\s+delay = delay \+ 100/);
  const rewards = stock('weeklyboss_reward');
  const rewardFrame = data['addon.ipf/weeklyboss_reward/weeklyboss_reward.xml'].src;
  assert(rewardFrame.includes('width="500" height="714"'));
  assert(rewardFrame.includes('name="btn_reward" rect="0 0 120 40" margin="0 0 0 18"'));
  assert(rewardFrame.includes('name="rewardgb" rect="0 0 458 570"'));
  for (const call of ['GetWeeklyBossAccumulatedDamage', 'GetMyBaseJobRankInfo', 'CanAcceptAbsoluteReward',
    'CanAcceptRankingReward', 'RequestAcceptAbsoluteReward', 'RequestAccpetRankingReward']) {
    assert(rewards.includes('.' + call + '('), call);
  }
  for (const call of ['RequestWeeklyBossAbsoluteRewardList', 'RequestGetReceiveAbsoluteReward',
    'RequestWeeklyBossRankingRewardList', 'RequestGetReceiveRankingReward']) {
    assert(stock('induninfo').includes('.' + call + '(week)'), call);
  }
  assert(rewards.includes("RegisterMsg('WEEKLY_BOSS_RECEIVE_REWARD'"));
  assert(rewards.includes('argStr ~= rewardType') && rewards.includes('week_num ~= argNum'));
  assert(rewards.includes('SetEventScriptArgString(ui.LBUTTONUP, argNum)'));
  assert.match(stock('indunenter'), /SetUserValue\('AUTOMATCH_MODE', 'YES'\)/);
  assert.match(stock('solo_d_timer'), /SOLO_D_TIMER_TEXT_GAUGE_UPDATE/);
  assert.match(stock('induninfo'), /INDUNINFO_MOVE_TO_SOLO_DUNGEON_PRECHECK/);
  assert.match(party, /stat\.hp, stat\.maxhp/);
  assert.doesNotMatch(source, /ReqEnterSoloIndun|COMMON_SKILL_ENCHANT_DO|ReqUnderstaff|ACCEPT_UNDERSTAFF|EquipItemByGuid/);
  const inv = stock('inventory');
  assert.match(inv, /local INV_FILTER_DIM_ALPHA = 35\b/);
  assert.match(inv, /^function INV_FIXED_SLOTSET_OF_TAB\(frame, t\)/m);
  assert.match(inv, /^function INV_FIXED_SLOT_BY_GUID\(frame, guid\)/m);
  assert.doesNotMatch(source, /(?:function\s+|_G\.)INV_FIXED_APPLY_FILTER|GetInvItemSortedList/);
  const craft = data['addon.ipf/itemcraft/itemCraft.lua'].src;
  const link = data['ui.ipf/uiscp/link.lua'].src;
  const chat = data['ui.ipf/uiscp/chat.lua'].src;
  const chatXml = data['addon.ipf/chat/chat.xml'].src;
  assert.match(chatXml, /<uitile name="chat"[^>]*width="500" height="36"/);
  assert.match(chatXml, /<input [^>]*minheight="150"/);
  assert.match(chatXml, /<edit name="mainchat"[^>]*rect="0 0 415 30"[^>]*layout_gravity="left center"/);
  assert.match(chatXml, /name="edit_to_bg"[^>]*layout_gravity="left center"/);
  assert.match(chatXml, /name="title_to"[^>]*parent="edit_to_bg"[^>]*hittest="true"/);
  assert.match(stock('chat_grouplist'), /chatlist_group/);
  assert.match(stock('chat_grouplist'), /GetByStringID\(roomID\)/);
  assert.match(stock('notice'), /NOTICE_Dm_Global_Shout/);
  assert.match(stock('channel'), /RequestChannelTraffics/);
  assert.match(stock('chatframe'), /"cluster_" \.\. clusterinfo:GetMsgInfoID\(\)/);
  assert.match(chatXml, /name="button_emo"[^>]*rect="0 0 36 36" margin="0 0 6 0" layout_gravity="right top"/);
  const recipe = data['shared.ipf/script/lib_recipe.lua'].src;
  assert.match(stock('reroll_item'), /'PROPERTY_CSET_' \.\. ctrl_count/);
  assert.match(stock('reroll_item_option'), /get_option_value_range_icor/);
  assert.match(stock('induninfo'), /return weeklyRows.state, weeklyDetail.state, weeklyRows.snapshot, selectedJob/);
  assert.match(stock('induninfo'), /function INDUNINFO_TRY_COMBAT_WEEKLY_RANK\(week, job\)/);
  assert.match(stock('induninfo_class_selector'), /function GET_JOB_LIST\(baseJobID\)/);
  assert.match(craft, /"EACHMATERIALITEM_" \.\. i,/);
  const functions = (s, ...names) => names.map(name => select(s, new RegExp('^function ' + name + '\\([^]*?^end\\b', 'm')));
  const entry = data['addon.ipf/indunenter/indunenter.xml'].src;
  for (const name of ['understaffEnterAllowBtn', 'smallUnderstaffEnterAllowBtn']) {
    assert.match(entry, new RegExp('name="' + name + '"[^>]+LBtnUpScp="INDUNENTER_REQ_UNDERSTAFF_ENTER_ALLOW"'));
  }
  const shared = data['shared.ipf/script/sharedscript.lua'].src;
  assert.match(shared, /SEASON_COIN_PREFIX_NAME = 'SauleCertificateCoin'/);
  assert.match(shared, /return 1000000, '11202091'/);
  for (const value of ['1p', '100p', '1000p', '5000p', '10000p', '50000p', '1M']) {
    assert(data['ui.ipf/baseskinset/itemicon.xml'].src.includes('name="icon_item_SauleCertificateCoin_' + value + '"'));
  }
  const base = data['ui.ipf/uiscp/base.lua'].src;
  const manager = stock('goddess_equip_manager');
  const managerXml = data['addon.ipf/goddess_equip_manager/goddess_equip_manager.xml'].src;
  assert.match(managerXml, /name="ref_upgrade_bg"[^>]*rect="0 0 1010 548"/);
  assert.match(managerXml, /name="upg_do_btn" parent="ref_upgrade_bg"[^>]*margin="818 505 0 0"[^>]*LBtnUpScp="GODDESS_MGR_UPG_EXEC"/);
  assert.match(manager, /RegisterMsg\('COMMON_EQUIP_UPGRADE_RESULT', 'GODDESS_MGR_ON_UPGRADE_RESULT'\)/);
  assert.match(manager, /SetUserValue\('UPG_LAST_BEFORE_RANK', arg_num\)/);
  for (const name of ['GODDESS_EQUIP_MANAGER_CLOSE', 'GODDESS_MGR_TAB_CHANGE', 'GODDESS_MGR_UPG_CLEAR', 'GODDESS_MGR_UPG_UPDATE']) {
    assert(manager.includes('function ' + name + '('), name);
  }
  const hairXml = data['addon.ipf/hairenchant_option/hairenchant_option.xml'].src;
  const hair = data['shared.ipf/script/shared_enchant_special_option.lua'].src;
  assert.match(hairXml, /name="repeatBack"[^>]*margin="208 /);
  assert.match(hairXml, /name="repeatStart"[^>]*LBtnUpScp="AUTOOPTION_START_BTN"/);
  assert.match(stock('high_hairenchant'), /function HIGH_HAIRENCHANT_IS_REPEATING\(\)/);
  assert.match(stock('hairenchant_option'), /list:AddItem\(j \+ 1, name, cls.ClassID\)/);
  const solo = stock('solodungeonrankingpage');
  assert.match(data['addon.ipf/solodungeonrankingpage/solodungeonrankingpage.xml'].src,
    /name="getRewardBtn"[^>]*LBtnUpScp="SOLODUNGEON_RANKINGPAGE_GET_REWARD"/);
  assert.match(solo, /function SOLODUNGEON_RANKINGPAGE_GET_REWARD\(\)\s*soloDungeonClient\.ReqSoloDungeonReward\(\)\s*end/);
  assert.match(data['addon.ipf/induninfo/induninfo_v3.lua'].src, /imcTime\.AddSec\(now, -passed\)/);
  const acutil = addons['release/lua/acutil.lua']?.src;
  const boardXml = data['addon.ipf/induninfo/induninfo.xml']?.src;
  const reputation = data['shared.ipf/script/reputation_shared.lua']?.src;
  if (boardXml) {
    assert.match(boardXml, /name="v3ListRows" parent="v3ListBox"[^>]+scrollbar="true"/);
    for (const name of ['tab', 'joinenter', 'field_boss_joinenter', 'v3FavOverlay']) {
      assert(boardXml.includes('name="' + name + '"'), name);
    }
  }
  const helpers = [
    ...(reputation ? [
      'function TEST_BOSS_ENTRY()',
      ...functions(reputation, 'SCR_REPUTAION_WEEKQUEST_POSSIBLECHECK'),
      ...functions(stock('induninfo'), 'SET_WEEKLYBOSS_INDUN_COUNT', 'FIELD_BOSS_GET_SCHEDULE_CLASS',
        'WEEKLY_BOSS_JOIN_ENTER_CLICK', 'WEEKLY_BOSS_JOIN_ENTER_CLICK_MSG',
        'FIELD_BOSS_JOIN_ENTER_CLICK', 'FIELD_BOSS_JOIN_ENTER_CLICK_MSG'),
      ...functions(data['addon.ipf/induninfo/induninfo_v3.lua'].src, 'INDUNINFO_V3_FIELDBOSS_HOURS'),
      'end'
    ] : []),
    ...(acutil ? [
      'function TEST_ACUTIL(acutil)',
      ...functions(acutil, 'acutil.tableLength', 'acutil.slashCommand', 'acutil.addSysIcon',
        'ACUTIL_SYSMENU_ICON', 'SYSMENU_CHECK_HIDE_VAR_ICONS_HOOKED'),
      'end'
    ] : []),
    ...functions(solo, 'SOLODUNGEON_RANKINGPAGE_GET_REWARD'),
    'function TEST_HAIR_PRESETS()',
    select(hair, /^shared_enchant_special_option\.get_item_rank = function\([^]*?^end\b/m),
    select(hair, /^shared_enchant_special_option\.get_enchant_item_grade = function\([^]*?^end\b/m),
    stock('hairenchant_option').replace(/^\uFEFF/, ''),
    'return read_settings',
    'end',
    'function TEST_STATUS_UPGRADE()',
    data['shared.ipf/script/shared_upgrade_equip.lua'].src.replace(/^\uFEFF/, ''),
    ...functions(stock('inventory'), 'IS_TEMP_LOCK'),
    ...functions(manager, 'GODDESS_MGR_UPG_GET_MODE'),
    select(manager, /^local function GODDESS_MGR_UPG_GET_COST\([^]*?^end\b/m),
    ...functions(manager, 'GODDESS_MGR_RENDER_MAT_LIST', 'GODDESS_MGR_UPG_EXEC'),
    'end',
    'function TEST_RP_CHARGE()',
    ...functions(stock('indunenter'), 'SHOW_INDUNENTER_DIALOG', 'INDUNENTER_INIT_REENTER_UNDERSTAFF_BUTTON', 'INDUNENTER_SET_ENABLE'),
    ...functions(shared, 'IS_NO_EQUIPITEM'),
    select(relic, /^shared_item_relic\.get_rp_material_name_list = function\([^]*?^shared_item_relic\.get_rp_material_value_list = function\([^]*?^end\b/m),
    select(stock('relicmanager'), /^local function RELICMANAGER_GET_EQUIP_RELIC\([^]*?^end\b/m),
    ...functions(stock('relicmanager'), 'RELIC_AUTO_CHARGE', 'RELICMANAGER_RPMAT_COUNT_CHANGE'),
    'end',
    'function TEST_COINS()',
    select(base, /^ function RUN_CLIENT_SCP\(invItem\)[^]*?^ function INV_ICON_USE\(invItem\)[^]*?^ end\b/m),
    ...functions(stock('inventory'), 'IS_TEMP_LOCK'),
    'end',
    'function TEST_UNDERSTAFF()',
    ...functions(stock('indunenter'), 'INDUNENTER_REQ_UNDERSTAFF_ENTER_ALLOW', '_INDUNENTER_REQ_UNDERSTAFF_ENTER_ALLOW',
      'INDUNENTER_UNDERSTAFF_BTN_ENABLE', 'INDUNENTER_CHECK_UNDERSTAFF_MODE_WITH_PARTY', 'INDUNENTER_AUTOMATCH_TYPE'),
    'end',
    'function TEST_GODDESS()',
    select(stock('godprotection'), /^local max_godprotection_multivalue = [^]*?^local function GODPROTECTION_MULTI_COUNT_UPDATE\([^]*?^end\b/m),
    ...functions(stock('godprotection'), 'GODPROTECTION_DO_OPEN', 'GODPROTECTION_MULTI_COUNT_TYPING',
      'AUTO_GODPROTECTION_DEDICATION_CLICK',
      'GODPROTECTION_ITEM_GET', 'GODPROTECTION_LEGEND_ITEM_GET', 'GODPROTECTION_DEDICATION_ITEM_GET',
      'GODPROTECTION_AUTO_COUNT_UPDATE', 'GODPROTECTION_AUTO_STOP_BTN_CLICK', 'GODPROTECTION_AUTO_STOP',
      'AUTO_godproduction', 'STOP_godproduction', 'GODPROTECTION_CLOSE', 'AUTO_GODPROTECTION_DEDICATION_INIT'),
    'end',
    'function TEST_HELPERS()',
    ...functions(stock('minimized_godprotection_button'), 'IS_GODPROTECTION_MAP'),
    ...functions(stock('godprotection'), 'GODPROTECTION_DO_OPEN'),
    ...functions(stock('dialog'), 'DIALOG_ON_DIRECT_SELECT_DLG_LIST'),
    ...functions(stock('dialogselect'), 'DIALOGSELECT_ON_MSG', 'DIALOGSELECT_ITEM_ADD', 'DIALOGSELECT_ITEM_SELECT'),
    ...functions(rewards, 'WEEKLYBOSSREWARD_GET_ABSOLUTED_REWARD_LIST', 'WEEKLYBOSSREWARD_ITEM_BUTTON_SET',
      'WEEKLYBOSSREWARD_REWARD_LIST_CLICK', 'WEEKLYBOSS_REWARD_GET_ALL'),
    ...functions(craft, 'CRAFT_RECIPE_FOCUS', 'ITMCRAFT_BUTTON_UP', 'ITEMCRAFT_SET_MATERIAL_REGISTERED'),
    ...functions(recipe, 'GET_MATERIAL_VALIDATION_SCRIPT', 'IS_VALID_RECIPE_MATERIAL_BY_NAME', 'GET_RECIPE_MATERIAL_INFO'),
    select(inv, /^local INV_FIXED_SLOTSET = .*$/m),
    ...functions(inv, 'IS_TEMP_LOCK', 'INVENTORY_OP_POP', 'INV_FIXED_IS_FIXED_SLOT'),
    ...functions(stock('chatpopup_main'), '_PROCESS_MOVE_MAIN_POPUPCHAT_FRAME'),
    ...functions(stock('party'), 'LINK_PARTY_INVITE'),
    ...functions(chat, 'GET_CHATFRAME', 'SET_CHAT_TEXT_TO_CHATFRAME'),
    ...functions(stock('chat'), 'CHAT_OPEN_INIT', 'CHAT_SET_TO_TITLENAME'),
    ...functions(link, 'LINK_MAP_POS', 'SET_LINK_TEXT'),
    ...functions(stock('chatframe'), 'CHAT_RBTN_POPUP', 'RESIZE_CHAT_CTRL', 'DRAW_CHAT_MSG'),
    ...functions(stock('chat'), 'CHAT_SYSTEM'),
    ...functions(stock('channel'), 'SELECT_ZONE_MOVE_CHANNEL'),
    ...functions(data['ui.ipf/uiscp/zoneinst_lib.lua'].src, 'GET_CHANNEL_STRING'),
    ...functions(data['shared.ipf/script/sharedscript.lua'].src,
      'IS_ARCHEOLOGY_DUNGEON_BUFF_APPLIED', 'IS_BOUNTY_BATTLE_BUFF_APPLIED', 'IS_JUMP_MAP_BUFF_APPLIED'),
    'end',
    select(data['shared.ipf/script/inventory_item_tags.lua'].src, /^function INV_GET_ITEM_TAG\([^]*?^end\b/m),
    select(inv, /^local INV_SLOT_LIFETIME = [^]*?^local function _INV_SET_SLOT_ALPHA\([^]*?^end\b/m),
    select(inv, /^local INV_FILTER_DIM_ALPHA = [^]*?^local function _INV_FILTER_PASS\([^]*?^end\b/m),
    select(inv, /^local function _INV_SLOT_ALPHA\([^]*?^end\b/m),
    select(inv, /^function INV_FIXED_APPLY_FILTER\([^]*?^end\b/m),
    select(inv, /^function INV_REFRESH_SLOT_FILTER_ALPHA\([^]*?^end\b/m),
    select(stock('common_skill_enchant'), /^function COMMON_SKILL_ENCHANT_ADD_MAT\([^]*?^end\b/m),
    select(stock('common_skill_enchant'), /^function COMMON_SKILL_ENCHANT_CHECK_EQUIP_STATE\([^]*?^end\b/m),
    select(stock('indun_editmsgbox'), /^function INDUN_EDITMSGBOX_FRAME_OPEN\([^]*?^end\b/m),
    select(stock('indun_editmsgbox'), /^function _INDUN_EDITMSGBOX_FRAME_OPEN_YES\([^]*?^end\b/m),
    select(stock('bgmplayer'), /^function BGMPLAYER_PLAY\([^]*?^end\b/m),
    ...(legacyParty ? functions(party, 'IS_PARTY_INFO_SHOWICON') : []),
    select(party, /^local function PARTYINFO_RESIZE_STACK\([^]*?^local function PARTYINFO_DRAW_MEMBER_BUFF\([^]*?^end\b/m)
      + '\nTEST_STOCK_PARTY_BUFFS = PARTYINFO_DRAW_MEMBER_BUFF',
    select(data['addon.ipf/raid_record/raid_record.lua'].src,
      /^local function sort_by_value\([^]*?^function RAID_RECORD_SET_DATA\([^]*?^end\b/m),
    select(data['addon.ipf/raid_record/raid_record.lua'].src,
      /^function RAID_RECORD_INIT\([^]*?^function REQ_PLAYER_CONTENTS_RECORD\([^]*?^end\b/m),
    select(lib, /^function GET_CHILD\([^]*?^end\b/m),
    select(lib, /^local inventoryEquipSlots = [^]*?^function GET_CHILD_RECURSIVELY\([^]*?^end\b/m),
    select(lib, /^function AUTO_CAST\([^]*?^end\b/m),
    select(relic, /^shared_item_relic\.get_rp = function\([^]*?^end\b/m)
  ];
  if (miniGauge) {
    helpers.push('function TEST_INSTALL_GUILD_UPDATE()',
      select(miniGauge[1].src, /^[ \t]*MINIGAUGETEXT_ON_UPDATE_GUILDINFO = function\(ctrl\)[^]*?^[ \t]+end\b/m),
      'end');
  }
  const settings = data['addon.ipf/systemoption/systemoption.lua'].src;
  const builtins = [
    select(settings, /^local function get_system_option_pc_settings\([^]*?^end\b/m),
    select(settings, /^local EFFECT_TRANSPARENCY_KEY [^]*?^function APPLY_EFFECT_TRANSPARENCY_OPTION\([^]*?^end\b/m),
    ...['MY_EFFECT', 'OTHER_EFFECT', 'BOSSMON_EFECT'].map(name =>
      select(settings, new RegExp('^function CONFIG_' + name + '_TRANSPARENCY\\([^]*?^end\\b', 'm'))),
    select(data['addon.ipf/channel/channel.lua'].src, /^function UPDATE_CURRENT_CHANNEL_TRAFFIC\([^]*?^end\b/m),
    select(data['addon.ipf/restart/restart.lua'].src, /^function COLONY_WAR_RESTART_UPDATE\([^]*?^end\b/m)
  ];
  script[0] += "\nlocal standard = dofile('standard.lua')\nstandard(" + quote(builtins.join('\n')) + ')';
  script.push('test(source, ' + quote(helpers.join('\n')) + ', assert(loadstring(' + quote(lua) + '))())');
  const nexus = Object.entries(addons).find(([k]) => k.endsWith('/_nexus_addons.lua'));
  if (nexus) {
    const callbacks = [
      ...functions(nexus[1].src, 'Silent_velnice_ranking_keypress'),
      ...functions(nexus[1].src, 'Continue_reinforce_v2_tab_open', 'Continue_reinforce_v2_on',
        'Continue_reinforce_v2_stop', 'Continue_reinforce_v2_on_tab', 'Continue_reinforce_v2_on_reg_item'),
      ...functions(nexus[1].src, 'No_check_SELECT_ZONE_MOVE_CHANNEL', 'Archeology_helper_DRAW_CHAT_MSG', 'Indun_panel_CHAT_SYSTEM', 'Indun_panel_understaff_allow',
        'Inventory_plus_invtree_MSG', 'Pick_item_tracker_ITEMMSG_ITEM_COUNT', 'Dungeon_rp_charger_auto_charge',
        'dungeon_rp_charger_on_init'),
      select(nexus[1].src, /^function Inventory_plus_on\([^]*?^function Inventory_plus_merge_set\([^]*?^end\b/m),
      select(nexus[1].src, /^local INV_PLUS_PIC = [^]*?^function Inventory_plus_INV_FIXED_APPLY_FILTER\([^]*?^end\b/m),
      select(nexus[1].src, /^function Indun_panel_always_init\([^]*?^end\b/m),
      select(nexus[1].src, /^function Indun_panel_INDUNENTER_AUTOMATCH_TYPE\([^]*?^end\b/m),
      select(nexus[1].src, /^function Indun_panel_enter_velnice_solo\([^]*?^end\b/m),
      select(nexus[1].src, /^function Quickslot_operate_SHOW_INDUNENTER_DIALOG\([^]*?^end\b/m),
      select(nexus[1].src, /^function Separate_buff_custom_frame_move\([^]*?^end\b/m)
    ].join('\n');
    for (const first of [true, false]) {
      script.push('test(source, ' + quote(helpers.join('\n')) + ', assert(loadstring(' + quote(lua) +
        '))(), ' + quote(callbacks) + ', ' + first + ')');
    }
  }
}
const result = spawnSync(process.env.NVIM_EXE || 'nvim', ['--headless', '-u', 'NONE', '-i', 'NONE', '-n', '--noplugin', '-l', '-'],
  { cwd: __dirname, encoding: 'utf8', input: script.join('\n'), timeout: 20000 });
if (result.error) throw result.error;
const report = result.stdout + result.stderr;
console.log(report);
assert.equal(result.status, 0);
assert.equal((report.match(/PASS RD Mini Addons/g) || []).length, script.length - 2);
