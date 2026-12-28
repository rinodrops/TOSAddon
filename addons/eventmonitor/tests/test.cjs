// Check the Manager build or an explicitly supplied copy of the same IPF.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const os = require('node:os');
const { spawnSync } = require('node:child_process');
const { open } = require('../../../tools/ipf.cjs');
const { build } = require('../../../tools/build.cjs');
const { assertHudLayer } = require('../../../tools/test_hud_layers.cjs');

const addon = require('../../../addons.json').find(entry => entry.file === 'eventmonitor');
assert.equal(addon.name, 'Event Monitor');
const read = name => fs.readFileSync(path.join(__dirname, name));
const entries = new Map(['lua', 'xml'].map(ext => [
  'addon_d.ipf/eventmonitor/eventmonitor.' + ext, read('../src/eventmonitor.' + ext)
]));
const target = process.argv[2] || build(addon.file).output;
const archive = open(target);
assert.equal(archive.files.size, entries.size);
const files = {};
for (const [key, bytes] of entries) {
  const actual = archive.files.get(key)();
  assert.deepEqual(actual, bytes);
  assert(!actual.includes(0) && !actual.toString('hex').startsWith('efbbbf'));
  files[path.extname(key)] = new TextDecoder('utf8', { fatal: true }).decode(actual);
}
const lua = files['.lua'], xml = files['.xml'];
assert(lua.includes(`local ID, VERSION = "eventmonitor", "${addon.fileVersion}"`));
assert.equal((lua.match(/\bui\.Chat,\s*"\/event"/g) || []).length, 1);
assert.doesNotMatch(lua, /CHAT_SYSTEM|ui\.SysMsg|:SetDuration|os\.execute/);
assert.match(xml, /uiframe name="eventmonitor"/);
assert.match(xml, /name="message" parent="viewport"/);
assert.match(xml, /timer name="addontimer"/);
assert.match(xml, /richtext name="startup"/);
assert.match(xml, /button name="startup_hide".*LBtnUpScp="EVENTMONITOR_CLOSE"/);
for (const id of ['startup_back', 'startup_gear']) {
  assert(xml.split('\n').some(line => line.includes('name="' + id + '"') &&
    line.includes('LBtnUpScp="EVENTMONITOR_SIMPLE_SETTINGS"')));
}
assert.doesNotMatch(xml, /startup_close|moveable="true"/);
assertHudLayer(xml, process.env.EVGAME);

const temp = fs.mkdtempSync(path.join(os.tmpdir(), 'eventmonitor-'));
const cwd = path.join(temp, 'release');
try {
  fs.mkdirSync(cwd);
  fs.mkdirSync(path.join(temp, 'addons/eventmonitor'), { recursive: true });
  const json = process.env.EVGAME
    ? fs.readFileSync(path.join(process.env.EVGAME, 'release/lua/json_imc.lua'), 'utf8')
    : 'return vim.json';
  const input = ['package.preload.json_imc = function()', json, 'end', 'do', lua, 'end', read('test.lua')].join('\n');
  const result = spawnSync('nvim', ['--headless', '-u', 'NONE', '-i', 'NONE', '-n', '--noplugin', '-l', '-'],
    { cwd, input, encoding: 'utf8', timeout: 15000 });
  if (result.error) throw result.error;
  console.log(result.stdout + result.stderr);
  assert.equal(result.status, 0);
  assert.match(result.stdout + result.stderr, /PASS final/);
} finally {
  fs.rmSync(temp, { recursive: true, force: true });
}
console.log('PASS IPF entries, UTF-8 and CRC', target);
