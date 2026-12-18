const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { build } = require('../../../tools/build.cjs');
const { open } = require('../../../tools/ipf.cjs');

const { files, prefix, manual } = build('popupquestwarp_rd');
assert.equal(path.basename(manual), '_popupquestwarp_rd-💧-v1.0.1.ipf');
assert.equal(files.size, 2);
const xml = files.get(prefix + 'popupquestwarp_rd.xml')().toString();
assert.match(xml, /<timer name="refresh"/);
const source = files.get(prefix + 'popupquestwarp_rd.lua')().toString();
assert.doesNotMatch(source, /BuildInvItemSortedList|movie\.QuestWarp|packet\.ClientDirect|item\.UseByGUID/);
function quote(s) {
  assert(!s.includes(']======]'));
  return '[======[' + s + ']======]';
}
const script = ["local test = dofile('warp.lua')", "local source = " + quote(source), 'test(source)'];
const base = process.argv[2];
if (base) {
  function read(patch, key) {
    return open(path.join(base, 'patch', patch + '_001001.ipf')).files.get(key)().toString();
  }
  function helper(lua, name) {
    const match = lua.match(new RegExp('^( *)function ' + name + '\\([^]*?^\\1end\\b', 'm'));
    assert(match, name);
    return match[0];
  }
  const tracker = read(417421, 'addon.ipf/questinfoset_2/questinfoset_2.lua');
  const shared = read(417723, 'shared.ipf/script/sharedscript.lua');
  const quest = read(417421, 'shared.ipf/script/SCR_QUESTPROGRESS_CHECK.lua');
  const frames = read(417421, 'ui.ipf/uiscp/lib_frame.lua');
  const inventory = read(417723, 'ui.ipf/uiscp/base.lua');
  const codec = fs.readFileSync(path.join(base, 'release/lua/json_imc.lua'), 'utf8').replace(/^\uFEFF/, '');
  const helpers = ['SCR_QUEST_CHECK_Q', 'SCR_QUESTINFO_GET_PC', 'GET_QUESTINFO_PC_FID',
    'MAKE_QUEST_INFO_COMMON', 'QUESTION_QUEST_WARP'].map(n => helper(tracker, n)).concat(
    helper(shared, 'SCR_MAIN_QUEST_WARP_CHECK'), helper(quest, 'GET_QUEST_NPC_STATE'),
    helper(frames, 'FRAME_HUD_SCREEN_BOUNDS'), helper(inventory, 'INV_ICON_USE'));
  script.push('test(source, ' + quote(helpers.join('\n')) + ', assert(loadstring(' + quote(codec) + '))())');
}
const proc = spawnSync(process.env.NVIM_EXE || 'nvim',
  ['--headless', '-u', 'NONE', '-i', 'NONE', '-n', '--noplugin', '-l', '-'],
  { cwd: __dirname, input: script.join('\n'), encoding: 'utf8', timeout: 20000 });
if (proc.error) throw proc.error;
const report = proc.stdout + proc.stderr;
console.log(report);
assert.equal(proc.status, 0);
assert.equal((report.match(/PASS Popup Quest Warp RD/g) || []).length, base ? 2 : 1);
