const assert = require('node:assert/strict');
const { spawnSync } = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');
const { build } = require('../../../tools/build.cjs');
const { open } = require('../../../tools/ipf.cjs');
const { assertHudLayer } = require('../../../tools/test_hud_layers.cjs');

const { addon, files, prefix } = build('hudtuner');
const xml = files.get(prefix + 'hudtuner.xml')().toString();
const lua = files.get(prefix + 'hudtuner.lua')().toString();
const game = process.argv[2];
assertHudLayer(xml, game);
assert.match(xml, /<timer name="watch"/);
assert.match(xml, /hittestframe="true" hittest="true"/);
assert(lua.includes('"' + addon.fileVersion + '"'));
assert.doesNotMatch(lua, /io\.open|io\.write|ui\.OpenFrame|ui\.CloseFrame|ui\.GetFrame\s*=/);
const hints = new Set(lua.match(/local hints = \[\[([^]*?)\]\]/)[1].trim().split(/\s+/));
assert(hints.size > 700);
for (const id of ['notice', 'castingbar', 'fps', 'joystickquickslot']) assert(hints.has(id));

function quote(s) {
  assert(!s.includes(']======]'));
  return '[======[' + s + ']======]';
}
const tests = ["local test = dofile('editor.lua')", 'local source = ' + quote(lua)];
if (game) {
  const acutil = fs.readFileSync(path.join(game, 'release/lua/acutil.lua'), 'utf8');
  const parts = ['slashCommand', 'addSysIcon'].map(key => {
    const start = acutil.indexOf('function acutil.' + key + '(');
    assert(start >= 0);
    return acutil.slice(start).match(/^function [^]*?^end\b/m)[0];
  });
  tests.push('local client = ' + quote(parts.join('\n')));
  for (const [key, rev] of [['castingbar', 417421], ['notice', 325831]]) {
    const xmlFiles = open(path.join(game, 'patch', rev + '_001001.ipf')).files;
    const body = xmlFiles.get('addon.ipf/' + key + '/' + key + '.xml')().toString();
    assert.match(body, /<input\b[^>]*\bhittest="false"/i);
  }
  const hud = open(path.join(game, 'patch/418851_001001.ipf')).files;
  const layout = hud.get('addon.ipf/hud_editor/hud_editor.lua')().toString();
  assert.match(layout, /function HUD_EDITOR_IS_MANAGED\(/);
  assert.match(layout, /frame:SetOffset\(x, y\)/);
  console.log('PASS client HUD editor and mouse-transparent UI definitions');
}
tests.push('test(source, client, true)', 'test(source, client, false)');
const run = spawnSync(process.env.NVIM_EXE || 'nvim', [
  '--headless', '-u', 'NONE', '-i', 'NONE', '-n', '--noplugin', '-l', '-',
], { input: tests.join('\n'), cwd: __dirname, encoding: 'utf8', timeout: 15000 });
if (run.error) throw run.error;
console.log(run.stdout + run.stderr);
assert.equal(run.status, 0);
assert.equal(((run.stdout + run.stderr).match(/PASS editor session/g) || []).length, 2);
