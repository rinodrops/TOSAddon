const assert = require('node:assert/strict');
const { spawnSync } = require('node:child_process');
const path = require('node:path');
const { build } = require('../../../tools/build.cjs');
const { open } = require('../../../tools/ipf.cjs');

const { addon, files, prefix } = build('cloverfinder_rd');
assert.equal(addon.name, 'CloverFinder RD');
const xml = files.get(prefix + 'cloverfinder_rd.xml')().toString();
assert.match(xml, /<timer name="scan_timer"/);
const source = files.get(prefix + 'cloverfinder_rd.lua')().toString();

function quote(text) {
  assert(!text.includes(']======]'));
  return '[======[' + text + ']======]';
}

const tests = ["local check = dofile('scan.lua')", 'local source = ' + quote(source), 'check(source)'];
const game = process.argv[2];
if (game) {
  // Read only the helper functions used by the marker. No game assets are distributed.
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
  const helpers = ['local inventoryEquipSlots = {}', extract(ui, 'GET_CHILD_RECURSIVELY'),
    extract(lib, '_FRAME_AUTOPOS'), extract(lib, 'FRAME_AUTO_POS_TO_OBJ')];
  tests.push('check(source,' + quote(helpers.join('\n')) + ')');
}
const result = spawnSync(process.env.NVIM_EXE || 'nvim', [
  '--headless', '-u', 'NONE', '-i', 'NONE', '-n', '--noplugin', '-l', '-',
], { input: tests.join('\n'), cwd: __dirname, encoding: 'utf8', timeout: 15000 });
if (result.error) throw result.error;
const report = result.stdout + result.stderr;
console.log(report);
assert.equal(result.status, 0);
assert.equal((report.match(/PASS CloverFinder RD/g) || []).length, game ? 2 : 1);
