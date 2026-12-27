const assert = require('node:assert/strict');
const { spawnSync } = require('node:child_process');
const path = require('node:path');
const fs = require('node:fs');
const os = require('node:os');
const { build } = require('../../../tools/build.cjs');
const { open } = require('../../../tools/ipf.cjs');
const { assertHudLayer } = require('../../../tools/test_hud_layers.cjs');

const { addon, files, prefix } = build('tpjoyext_rd');
assert.equal(addon.name, 'RD tpJoyExt');
const quote = bytes => {
  const text = bytes.toString('utf8').replace(/^\uFEFF/, '');
  assert(!text.includes(']======]'));
  return '[======[' + text + ']======]';
};
const script = [
  'local source = ' + quote(files.get(prefix + 'tpjoyext_rd.lua')()),
  "local actions = dofile('actions.lua')",
  "local check = dofile('controls.lua')",
  "local settings = dofile('settings.lua')",
  'settings(source)',
  'check(source)',
];
const game = process.argv[2];
const editor = files.get(prefix + 'tpjoyext_rd.xml')().toString('utf8');
assertHudLayer(editor, game);
assert.match(editor, /<skin frameskin="None"/);
assert.match(editor, /<groupbox name="body_bg" rect="0 38 432 432" skin="blackbox_op_80" hittest="false" scrollbar="false"/);
assert.match(editor, /width="432" height="470"/);
assert.match(editor, /<timer name="action_timer"/);
assert.match(editor, /<option visible="false"/);
let client = 'nil';
if (game) {
  const get = (revision, ext) => {
    const archive = open(path.join(game, 'patch', revision + '_001001.ipf'));
    const key = 'addon.ipf/joystickquickslot/joystickquickslot.' + ext;
    return quote(archive.files.get(key)());
  };
  script.push('check(source,' + get(417421, 'xml') + ',' + get(417723, 'lua') + ')');
  client = get(417723, 'lua');
}
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'tpjoyext-'));
let result;
try {
  script.push('actions(source,' + quote(dir.replaceAll('\\', '/')) + ',' + client + ')');
  result = spawnSync(process.env.NVIM_EXE || 'nvim', [
    '--headless', '-u', 'NONE', '-i', 'NONE', '-n', '--noplugin', '-l', '-',
  ], { cwd: __dirname, input: script.join('\n'), timeout: 20000, encoding: 'utf8' });
} finally {
  for (const name of fs.readdirSync(dir)) {
    if (/^bindings_\d+\.txt(?:\.tmp|\.bak)?$/.test(name)) fs.unlinkSync(path.join(dir, name));
  }
  fs.rmdirSync(dir);
}
if (result.error) throw result.error;
const report = result.stdout + result.stderr;
console.log(report);
assert.equal(result.status, 0);
assert.match(report, /PASS new settings/);
assert.match(report, /PASS truncated settings/);
assert.equal((report.match(/PASS 80/g) || []).length, game ? 2 : 1);
if (game) assert.match(report, /PASS deferred refresh/);
