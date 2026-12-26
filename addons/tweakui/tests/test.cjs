const assert = require('node:assert/strict');
const { spawnSync } = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');
const os = require('node:os');
const { build } = require('../../../tools/build.cjs');
const { open } = require('../../../tools/ipf.cjs');
const { assertHudLayer } = require('../../../tools/test_hud_layers.cjs');

const { addon, files, prefix } = build('tweakui');
const xml = files.get(prefix + 'tweakui.xml')().toString();
const lua = files.get(prefix + 'tweakui.lua')().toString();
const game = process.argv[2];
assertHudLayer(xml, game);
assert.match(xml, /<timer name="watch"/);
assert.match(xml, /hittestframe="true" hittest="true"/);
assert.equal(addon.name, 'Tweak UI');
assert.equal(addon.file, 'tweakui');
assert.equal(addon.releaseTag, 'tweakui-' + addon.fileVersion);
assert.equal(prefix, 'addon_d.ipf/tweakui/');
assert.match(xml, /<uiframe name="tweakui"/);
assert.match(lua, /local ID, VERSION = "tweakui",/);
assert.match(lua, /function TWEAKUI_ON_INIT\(addon, owner\)/);
assert.doesNotMatch(lua, /HUD_EDITOR_(?:SAVE|CANCEL|PRESET|VISIBILITY|SIZE|NUDGE)|SETTINGS_FILE_(?:ATOMIC_SAVE|ENSURE)|function HUD_EDITOR_/);
assert(lua.includes('"' + addon.fileVersion + '"'));
assert.match(lua, /local directory="\.\.\/addons\/tweakui"/);
assert.deepEqual(lua.match(/io\.open\([^)]+\)/g), ['io.open(path,"rb")', 'io.open(tmp,"wb")']);
assert.doesNotMatch(lua, /io\.write|ui\.OpenFrame|ui\.CloseFrame|ui\.GetFrame\s*=/);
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
  const controls = hud.get('addon.ipf/hud_editor/hud_editor.xml')().toString();
  const modules = [...lua.matchAll(/\{key="(\w+)", frame="(\w+)"/g)];
  assert.equal(modules.length, 14);
  modules.forEach(([, key, id], i) => {
    assert(controls.includes('name="text_' + key + '" parent="module_' + (i + 1) + '"'));
    assert(hints.has(id), id);
  });
  assert.match(controls, /layerlevel="105"/);
  // Run the client's picker, inspector and save/cancel logic with in-memory graphics and storage.
  const lines = layout.split(/\r?\n/);
  const section = (start, end) => lines.slice(start - 1, end).join('\n');
  const fixture = [
    section(1, 230), section(550, 559), section(827, 935),
    fs.readFileSync(path.join(__dirname, 'native_fixture.lua'), 'utf8'),
    section(1133, 1142), section(1202, 1218), section(1235, 1247), section(1262, 1310),
    section(1386, 1474), section(1501, 1532), section(1588, 1603), section(1630, 1663), 'return HUD',
  ].join('\n');
  tests.push('nativeFixture = ' + quote(fixture));
  console.log('PASS client HUD editor, 14 module bindings and mouse-transparent UI definitions');
}
// Exercise the packaged Lua unchanged. Only the working directory and game APIs are isolated.
const temp = fs.mkdtempSync(path.join(os.tmpdir(), 'tweak-ui-'));
let run;
try {
  for (const lang of ['ja', 'en']) {
    const cwd = path.join(temp, lang, 'release');
    fs.mkdirSync(cwd, { recursive: true });
    tests.push('assert(vim.uv.chdir(' + quote(cwd) + '))', 'test(source, client, ' + (lang === 'ja') + ')');
  }
  run = spawnSync(process.env.NVIM_EXE || 'nvim', [
    '--headless', '-u', 'NONE', '-i', 'NONE', '-n', '--noplugin', '-l', '-',
  ], { input: tests.join('\n'), cwd: __dirname, encoding: 'utf8', timeout: 20000 });
} finally {
  for (const lang of ['ja', 'en']) {
    const base = path.join(temp, lang);
    const folder = path.join(base, 'addons', 'tweakui');
    if (fs.existsSync(folder)) {
      for (const name of fs.readdirSync(folder)) {
        if (/^layout_\d+\.txt(?:\.tmp|\.bak)?$/.test(name)) fs.unlinkSync(path.join(folder, name));
      }
    }
    for (const dir of [folder, path.join(base, 'addons'), path.join(base, 'release'), base]) {
      if (fs.existsSync(dir)) fs.rmdirSync(dir);
    }
  }
  fs.rmdirSync(temp);
}
if (run.error) throw run.error;
console.log(run.stdout + run.stderr);
assert.equal(run.status, 0);
if (game) assert.equal(((run.stdout + run.stderr).match(/PASS native picker/g) || []).length, 2);
assert.equal(((run.stdout + run.stderr).match(/PASS pending identity/g) || []).length, 2);
assert.equal(((run.stdout + run.stderr).match(/PASS failed write/g) || []).length, 2);
assert.equal(((run.stdout + run.stderr).match(/PASS editor session/g) || []).length, 2);
