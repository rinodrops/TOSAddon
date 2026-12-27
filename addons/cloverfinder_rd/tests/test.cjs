const assert = require('node:assert/strict');
const { spawnSync } = require('node:child_process');
const path = require('node:path');
const { build } = require('../../../tools/build.cjs');
const { open } = require('../../../tools/ipf.cjs');

const { addon, files, prefix } = build('cloverfinder_rd');
assert.equal(addon.name, 'ObjectFinder');
const xml = files.get(prefix + 'cloverfinder_rd.xml')().toString();
assert.match(xml, /<timer name="scan_timer"/);
const source = files.get(prefix + 'cloverfinder_rd.lua')().toString();

const { assertHudLayer } = require('../../../tools/test_hud_layers.cjs');
assertHudLayer(xml, process.argv[2]);
assert.match(xml, /<skin frameskin="None"/);
assert.match(xml, /<groupbox name="body_bg" [^>]*skin="blackbox_op_80" hittest="false" scrollbar="false"/);
assert(xml.indexOf('name="body_bg"') < xml.indexOf('<checkbox'));
assert(source.includes('"' + addon.fileVersion + '"'));
const switches = [...xml.matchAll(/<checkbox name="(sw_\d+_\d+)"/g)].map(m => m[1]);
assert.equal(new Set(switches).size, 42);
for (const size of [100, 115, 130]) {
  for (let i = 1; i <= 14; i++) assert(switches.includes('sw_' + size + '_' + i));
}
function quote(text) {
  assert(!text.includes(']======]'));
  return '[======[' + text + ']======]';
}

const tests = ["local check = dofile('scan.lua')", 'local source = ' + quote(source), 'local switches = {' + switches.map(s => JSON.stringify(s)).join(',') + '}', 'check(source, nil, switches)'];
const game = process.argv[2];
if (game) {
  // Run selected client helpers locally. No game assets are distributed.
  const read = (revision, key) => {
    const file = path.join(game, 'patch', revision + '_001001.ipf');
    const entry = open(file).files.get(key);
    assert(entry, key);
    return entry().toString();
  };
  const popup = read(380473, 'addon.ipf/hair_gacha_popup/hair_gacha_popup.xml');
  for (const id of ['itemimg', 'itembgimg', 'bonusimg']) {
    assert(popup.includes('name="' + id + '"'));
  }
  const lib = read(417421, 'ui.ipf/uiscp/lib_frame.lua');
  const ui = read(417551, 'ui.ipf/uiscp/lib_ui.lua');
  const extract = (text, name) => {
    const match = text.match(new RegExp('^function ' + name + '\\([^]*?^end\\b', 'm'));
    assert(match, name);
    return match[0];
  };
  const mini = read(417723, 'addon.ipf/minimap/minimap.lua');
  const kupole = read(417551, 'addon.ipf/cupole_item/cupole_item.lua');
  const shared = read(409316, 'shared.ipf/script/shared_cupole.lua');
  const helpers = ['local inventoryEquipSlots = {}', extract(ui, 'GET_CHILD_RECURSIVELY'),
    extract(kupole, 'GET_EQUIP_CUPOLE_LIST'), extract(shared, 'GET_CUPOLE_CLASS_BY_INDEX'),
    extract(mini, 'MINIMAP_CHAR_UDT'),
    extract(lib, '_FRAME_AUTOPOS'), extract(lib, 'FRAME_AUTO_POS_TO_OBJ')];
  const codec = require('node:fs').readFileSync(path.join(game, 'release/lua/json.lua'), 'utf8');
  tests.push('check(source,' + quote(helpers.join('\n')) + ',switches,' + quote(codec) + ')');
}
const result = spawnSync(process.env.NVIM_EXE || 'nvim', [
  '--headless', '-u', 'NONE', '-i', 'NONE', '-n', '--noplugin', '-l', '-',
], { input: tests.join('\n'), cwd: __dirname, encoding: 'utf8', timeout: 15000 });
if (result.error) throw result.error;
const report = result.stdout + result.stderr;
console.log(report);
assert.equal(result.status, 0);
assert.equal((report.match(/PASS ObjectFinder settings/g) || []).length, game ? 2 : 1);
