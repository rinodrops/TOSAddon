const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { build } = require('../../../tools/build.cjs');
const { open } = require('../../../tools/ipf.cjs');

const { addon, files, prefix, manual } = build('skipswitch');
assert.equal(addon.name, 'SkipSwitch');
assert.equal(addon.fileVersion, 'v1.2.1');
assert.equal(path.basename(manual), '_skipswitch-💧-' + addon.fileVersion + '.ipf');
const xml = files.get(prefix + 'skipswitch.xml')().toString();
assert.match(xml, /<uiframe [^>]*create="open"/);
const hud = require('../../../tools/test_hud_layers.cjs').assertHudLayer(xml, process.argv[2]);
assert.match(xml, /<button name="settings"[^>]+skin="None"/);
for (const key of ['NPC', 'BOOK']) {
  assert.match(xml, new RegExp('<button name="' + key + '"[^>]+skin="None"'));
  for (const [scale, dimensions] of [[100, '38 22'], [115, '44 26'], [130, '50 29']]) {
    const marker = xml.match(new RegExp('<checkbox name="' + key + scale + '"[^>]+>'))?.[0];
    assert(marker?.includes('imagesize="' + dimensions + '"'), key + scale);
    assert(marker.includes('hittest="false"') && marker.includes('skin="skillability_trait_switch"'));
  }
}
assert.match(xml, /<button name="SS"[^>]+LBtnUpScp="SKIPSWITCH_TOGGLE_PANEL"/);
for (const name of ['NPC', 'BOOK']) {
  assert.match(xml, new RegExp('<button name="' + name + '"[^>]+LBtnUpScp="SKIPSWITCH_TOGGLE_' + name + '"'));
}
assert.match(xml, /<timer name="addontimer"/);
const quote = text => {
  assert(!text.includes(']======]'));
  return '[======[' + text + ']======]';
};
const source = files.get(prefix + 'skipswitch.lua')().toString();
const tests = ["local check = assert(loadfile('switches.lua'))(" + hud + ")", 'local source = ' + quote(source), 'check(source)'];
const game = process.argv[2];
if (game) {
  // Use the client's JSON codec and selected UI functions with a simulated session.
  function helpers(revision, name, functions) {
    const file = path.join(game, 'patch', revision + '_001001.ipf');
    const lua = open(file).files.get('addon.ipf/' + name + '/' + name + '.lua')().toString();
    return functions.map(fn => {
      const match = lua.match(new RegExp('^function ' + fn + '\\([^]*?^end\\b', 'm'));
      assert(match, fn);
      return match[0];
    }).join('\n');
  }
  const dialog = helpers(402785, 'dialog', [
    'DIALOG_ON_MSG', 'DIALOG_ON_SKIP', 'DIALOG_SEND_OK', 'DIALOG_ON_DIRECT_SELECT_DLG_LIST',
  ]);
  const inventory = helpers(417723, 'inventory', [
    'BEFORE_APPLIED_NON_EQUIP_ITEM_OPEN', 'REQUEST_SUMMON_BOSS_TX', 'INV_ITEM_YES_SCP',
  ]);
  const codec = fs.readFileSync(path.join(game, 'release/lua/json_imc.lua'), 'utf8').replace(/^\uFEFF/, '');
  tests.push('local json = assert(loadstring(' + quote(codec) + '))()');
  tests.push('check(source,' + quote(dialog + '\n' + inventory) + ', json)');
}
const run = spawnSync(process.env.NVIM_EXE || 'nvim', [
  '--headless', '-u', 'NONE', '-i', 'NONE', '-n', '--noplugin', '-l', '-',
], { input: tests.join('\n'), cwd: __dirname, encoding: 'utf8', timeout: 15000 });
if (run.error) throw run.error;
const report = run.stdout + run.stderr;
console.log(report);
assert.equal(run.status, 0);
assert.equal((report.match(/PASS SkipSwitch/g) || []).length, game ? 2 : 1);
