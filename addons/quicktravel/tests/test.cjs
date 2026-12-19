const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { build } = require('../../../tools/build.cjs');
const { open } = require('../../../tools/ipf.cjs');

const built = build('quicktravel');
const file = process.argv[3] || built.manual;
const { files } = open(file);
assert.equal(files.size, 2);
for (const [name, read] of files) assert.deepEqual(read(), built.files.get(name)());
const xml = files.get(built.prefix + 'quicktravel.xml')().toString();
const src = files.get(built.prefix + 'quicktravel.lua')().toString();
assert.match(xml, /<timer name="refresh"/);
assert.doesNotMatch(src, /packet\.|movie\.|item\.UseByGUID|RUN_GAMEEXIT_TIMER\(|RunGameExitTimer\(|RequestForceReturn|ReqReturn\(|SetUserValue\("EXIT_TYPE"|quicktravelprobe/i);
const quote = s => {
  assert(!s.includes(']======]'));
  return '[======[' + s + ']======]';
};
const test = fs.readFileSync(path.join(__dirname, 'travel.lua'), 'utf8');
const input = ['local source = ' + quote(src), 'local native, codec, nexus'];
const game = process.argv[2];
if (game) {
  const helpers = [];
  const read = (rev, entry, names) => {
    const file = rev ? path.join(game,'patch',rev+'_001001.ipf') : path.join(game,'data','addon.ipf');
    const lua = open(file).files.get(entry)().toString('utf8');
    for (const name of names.split(' ')) {
      const fn = lua.match(new RegExp('^( *)function '+name+'\\([^]*?^\\1end\\b','m'));
      assert(fn, name);
      helpers.push(fn[0]);
    }
  };
  read(417421,'addon.ipf/questinfoset_2/questinfoset_2.lua','SCR_QUEST_CHECK_Q GET_QUESTINFO_PC_FID QUESTION_QUEST_WARP');
  read(417421,'shared.ipf/script/SCR_QUESTPROGRESS_CHECK.lua','GET_QUEST_NPC_STATE');
  read(417723,'ui.ipf/fixframe/apps/apps.lua','APPS_TRY_MOVE_BARRACK APPS_TRY_LEAVE');
  read(417421,'addon.ipf/gameexitpopup/gameexitpopup.lua','RUN_GAMEEXIT_TIMER GAMEEXIT_TIMER_CANCEL ON_GAMEEXIT_TIMER_END');
  read(0,'addon.ipf/expireditem_alert/expireditem_alert.lua','EXPIREDITEM_ALERT_CANCEL_BTN EXPIREDITEM_ALERT_OK_BTN');
  read(417723,'ui.ipf/uiscp/base.lua','INV_ICON_USE');
  read(417421,'addon.ipf/guildEventSelect/guildEventSelect.lua','MOVE_GUILD_EVENT_RUN');
  read(417723,'addon.ipf/channel/channel.lua','SELECT_ZONE_MOVE_CHANNEL');
  const nx = path.join(game,'data','_new_nexus_addons-⛄-v1.3.3.ipf');
  if (fs.existsSync(nx)) {
    const lua = open(nx).files.get('addon_d.ipf/_nexus_addons/_nexus_addons.lua')().toString();
    input.push('nexus = '+quote(lua.match(/^function Instant_cc_do_cc\([^]*?^end\b/m)[0]));
  }
  input.push('native = '+quote(helpers.join('\n')));
  input.push('codec = assert(loadstring('+quote(fs.readFileSync(path.join(game,'release/lua/json_imc.lua'),'utf8').replace(/^\uFEFF/,''))+'))()');
}
input.push(test);
const result = spawnSync(process.env.NVIM_EXE || 'nvim',
  ['--headless','-u','NONE','-i','NONE','-n','--noplugin','-l','-'],
  {cwd: __dirname, input: input.join('\n'), encoding: 'utf8', timeout: 30000});
if (result.error) throw result.error;
console.log(result.stdout + result.stderr);
assert.equal(result.status,0);
