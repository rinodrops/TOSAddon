const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { build } = require('../../../tools/build.cjs');
const { open } = require('../../../tools/ipf.cjs');

const { addon, files, prefix, manual } = build('vakarineswitch');
assert.equal(path.basename(manual), '_vakarineswitch-💧-v1.0.20.ipf');
const xml = files.get(prefix + 'vakarineswitch.xml')().toString();
const lua = files.get(prefix + 'vakarineswitch.lua')().toString();
assert(lua.includes('local version = "' + addon.fileVersion + '"'));
assert.match(xml, /width="150" height="65"/);
assert.match(xml, /<richtext name="hp"[^>]+textalign="right center"/);
assert.match(xml, /<button name="pot"[^>]+skin="None"/);
for (const name of ['hpBg', 'hpTrack', 'hpFill', 'rowLine', 'colLine', 'potRim', 'potbg', 'bottle', 'slash']) {
  const picture = xml.match(new RegExp('<picture name="' + name + '"[^>]+>'));
  assert(picture && picture[0].includes('hittest="false"') && picture.index < xml.indexOf('<button name="pot"'), name);
}
const hud = require('../../../tools/test_hud_layers.cjs').assertHudLayer(xml, process.argv[2]);
assert.match(xml, /<button name="settings"[^>]+skin="None"/);
for (const key of ['gear', 'neck']) {
  const action = xml.indexOf('<button name="' + key + '"');
  assert(action > 0, key);
  for (const part of ['Rim', 'bg', 'Icon', 'Arrow']) {
    const picture = xml.match(new RegExp('<picture name="' + key + part + '"[^>]+>'));
    assert(picture && picture.index < action && picture[0].includes('hittest="false"'), key + part);
  }
}
for (const key of ['gearAuto', 'neckAuto']) {
  assert.match(xml, new RegExp('<button name="' + key + '"[^>]+skin="None"'));
  for (const [scale, dimensions] of [[100, '38 22'], [115, '44 26'], [130, '50 29']]) {
    const marker = xml.match(new RegExp('<checkbox name="' + key + scale + '"[^>]+>'))?.[0];
    assert(marker?.includes('imagesize="' + dimensions + '"'), key + scale);
    assert(marker.includes('hittest="false"') && marker.includes('skin="skillability_trait_switch"'));
  }
}
const names = [...xml.matchAll(/<(?:button|picture|timer|richtext|checkbox) name="(\w+)"/g)].map(m => m[1]);
assert.equal(new Set(names).size, names.length);
const quote = s => {
  assert(!s.includes(']======]'));
  return '[======[' + s + ']======]';
};
const tests = ["local run = assert(loadfile('switch.lua'))(" + hud + ")", 'local source = ' + quote(lua),
  'local names = {' + names.map(n => JSON.stringify(n)).join(',') + '}', 'run(source, names)'];
const base = process.argv[2];
if (base) {
  const read = (revision, key) =>
    open(path.join(base, 'patch', revision + '_001001.ipf')).files.get(key)().toString();
  const skins = fs.existsSync(path.join(base, 'patch', '418851_001001.ipf')) ? 418851 : 417421;
  const skinSet = read(skins, 'ui.ipf/baseskinset/baseskinset.xml');
  assert.match(skinSet, /<image name="goldf_reset_button"/);
  assert.match(skinSet, /<image name="btn_worldmap_zoomin"/);
  assert.match(skinSet, /<image name="btn_worldmap_zoomout"/);
  assert.match(skinSet, /<skin name="context_select"/);
  assert(read(417421, 'addon.ipf/notice/notice.lua').includes("RegisterMsg('NOTICE_Dm_!'"));
  assert(read(417421, 'addon.ipf/fieldloot/fieldloot.lua').includes("RegisterMsg('TAKE_DAMAGE'"));
  assert(read(417421, 'script_client.ipf/skill/skill_buff_checkcontinue_c.lua').includes('actor:IsBattleState()'));
  const lockSamples = new Set();
  for (const [language, key] of [['Japanese', 'ETC_20210805_061144'], ['English', 'ETC_20210809_062619']]) {
    const file = path.join(base, 'release', 'languageData', language, 'ETC.tsv');
    if (!fs.existsSync(file)) continue;
    const row = fs.readFileSync(file, 'utf8').split(/\r?\n/).find(line => line.startsWith(key + '\t'));
    assert(row, language + ' equipment lock message not found');
    for (const text of row.split('\t').slice(1, 3)) {
      if (text.includes('{second}')) lockSamples.add(quote(text.replace('{second}', '8')));
    }
  }
  const inventory = read(417723, 'addon.ipf/inventory/inventory.lua');
  const status = read(417723, 'addon.ipf/status/status.lua');
  const gear = read(417421, 'addon.ipf/inventory_old/inventory_old.lua');
  const frames = read(417421, 'ui.ipf/uiscp/lib_frame.lua');
  const inventoryHelpers = read(417421, 'ui.ipf/uiscp/lib_inventory.lua');
  assert.match(helperSource(status, 'STATUS_F1_WEAPON_SET'), /DO_WEAPON_SLOT_CHANGE\(ui.GetFrame\(INV_EQUIP_FRAME_NAME\), index\)/);
  const game = read(417551, 'ui.ipf/uiscp/game.lua');
  const codec = fs.readFileSync(path.join(base, 'release/lua/json_imc.lua'), 'utf8').replace(/^\uFEFF/, '');
  for (const token of ['EQUIP_ITEM_LIST_GET', 'GetEquipItemBySpot', 'INV_USER_SLOT_LIMIT']) {
    assert(inventory.includes(token));
  }
  function helperSource(src, name) {
    const fn = src.match(new RegExp('^function ' + name + '\\([^]*?^end\\b', 'm'));
    assert(fn, name);
    return fn[0];
  }
  const functions = ['ITEM_EQUIP', 'ITEM_EQUIP_EXCEPTION', 'ITEM_EQUIP_MSG']
    .map(name => helperSource(game, name)).concat(helperSource(status, 'GET_SPECIAL_OPTION_VALUE'),
      helperSource(gear, 'DO_WEAPON_SLOT_CHANGE'), helperSource(frames, 'FRAME_HUD_SCREEN_BOUNDS'),
      helperSource(inventoryHelpers, 'GET_ITEM_ICON_IMAGE'));
  tests.push('local json = assert(loadstring(' + quote(codec) + '))()',
    'run(source, names, json, ' + quote(functions.join('\n')) + ',{' + [...lockSamples].join(',') + '})');
}
const proc = spawnSync(process.env.NVIM_EXE || 'nvim',
  ['--headless', '-u', 'NONE', '-i', 'NONE', '-n', '--noplugin', '-l', '-'],
  { cwd: __dirname, input: tests.join('\n'), encoding: 'utf8', timeout: 20000 });
if (proc.error) throw proc.error;
const report = proc.stdout + proc.stderr;
console.log(report);
assert.equal(proc.status, 0);
assert.equal((report.match(/PASS VakarineSwitch/g) || []).length, base ? 2 : 1);
