// Exercise the shipped bytes. Optional input is a local, read-only client snapshot.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const zlib = require('node:zlib');
const { spawnSync } = require('node:child_process');
const { build } = require('../../../tools/build.cjs');
const { open } = require('../../../tools/ipf.cjs');

const id = 'mini_addons_rd';
const { files, prefix, manual } = build(id);
assert.equal(path.basename(manual), '_mini_addons_rd-💧-v0.1.0.ipf');
assert.equal(files.size, 2);
const source = files.get(prefix + id + '.lua')().toString();
const xml = files.get(prefix + id + '.xml')().toString();
assert.match(xml, /<timer name="refresh"/);
assert.match(xml, /LBtnUpScp="MINI_ADDONS_RD_PANEL"/);
const license = fs.readFileSync(path.join(__dirname, '../LICENSE'), 'utf8');
assert(source.includes(license.replace(/\r\n/g, '\n').trim()));
assert.doesNotMatch(source, /Indun_panel_|INVENTORY_TOTAL_LIST_GET|ICON_USE|UseByGUID|DialogTransaction|BroadMsg|inventory_accpropinv|g_invenTypeStrList|ui\.Chat\(|loadstring|dofile\(/i);

const quote = text => {
  assert(!text.includes(']======]'));
  return '[======[' + text.replace(/^\uFEFF/, '') + ']======]';
};
const script = ["local test = dofile('display.lua')", 'local source = ' + quote(source), 'test(source)'];

// The optional client argument also accepts an offline copy of the relevant entries.
function fixtures(base) {
  const read = name => JSON.parse(zlib.gunzipSync(fs.readFileSync(path.join(base, name + '.json.gz'))));
  if (fs.existsSync(path.join(base, 'client.json.gz'))) return [read('client'), read('addons')];
  const data = {}, addons = {};
  const wanted = {
    378067: ['addon.ipf/charbaseinfo1_my/charbaseinfo1_my.xml'],
    389073: ['shared.ipf/script/shared_item_relic.lua'],
    417421: ['addon.ipf/questinfoset_2/questinfoset_2.lua', 'addon.ipf/buff_separatedlist/buff_separatedlist.xml'],
    417551: ['ui.ipf/uiscp/lib_ui.lua'],
    417723: ['addon.ipf/partyinfo/partyinfo.lua', 'ui.ipf/uixml/controlset.xml']
  };
  for (const [rev, names] of Object.entries(wanted)) {
    const archive = open(path.join(base, 'patch', rev + '_001001.ipf')).files;
    for (const key of names) {
      const bytes = archive.get(key)();
      data[key] = {src: bytes.toString(bytes[0] === 255 || bytes[1] === 0 ? 'utf16le' : 'utf8')};
    }
  }
  addons['release/lua/json_imc.lua'] = {src: fs.readFileSync(path.join(base, 'release/lua/json_imc.lua'), 'utf8')};
  const file = fs.readdirSync(path.join(base, 'data')).find(name => /^_new_nexus_addons-.*\.ipf$/i.test(name));
  if (file) {
    for (const [key, bytes] of open(path.join(base, 'data', file)).files) {
      if (key.endsWith('/_nexus_addons.lua')) addons[key] = {src: bytes().toString()};
    }
  }
  return [data, addons];
}

if (process.argv[2]) {
  const [data, addons] = fixtures(process.argv[2]);
  const lua = addons['release/lua/json_imc.lua'].src;
  const lib = data['ui.ipf/uiscp/lib_ui.lua'].src;
  const relic = data['shared.ipf/script/shared_item_relic.lua'].src;
  const tracker = data['addon.ipf/questinfoset_2/questinfoset_2.lua'].src;
  for (const name of ['_Q_', 'MON_', 'groupQuest_title', 'QUESTINFOMAP']) assert(tracker.includes(name), name);
  assert.match(data['addon.ipf/partyinfo/partyinfo.lua'].src, /"PTINFO_" \.\. aid/);
  assert.match(data['ui.ipf/uixml/controlset.xml'].src, /name="partyinfo"[^>]*width="456" height="78"/);
  assert.match(data['addon.ipf/charbaseinfo1_my/charbaseinfo1_my.xml'].src, /name="pcStaGauge"/);
  assert.match(data['addon.ipf/buff_separatedlist/buff_separatedlist.xml'].src, /name="gbox"[^>]*skin="blackbox_op_80"/);
  const select = (s, re) => {
    const match = s.match(re);
    assert(match, String(re));
    return match[0];
  };
  const helpers = [
    select(lib, /^function GET_CHILD\([^]*?^end\b/m),
    select(lib, /^local inventoryEquipSlots = [^]*?^function GET_CHILD_RECURSIVELY\([^]*?^end\b/m),
    select(lib, /^function AUTO_CAST\([^]*?^end\b/m),
    select(relic, /^shared_item_relic\.get_rp = function\([^]*?^end\b/m)
  ];
  script.push('test(source, ' + quote(helpers.join('\n')) + ', assert(loadstring(' + quote(lua) + '))())');
  const nexus = Object.entries(addons).find(([k]) => k.endsWith('/_nexus_addons.lua'));
  if (nexus) {
    const callbacks = [
      select(nexus[1].src, /^function Indun_panel_always_init\([^]*?^end\b/m),
      select(nexus[1].src, /^function Separate_buff_custom_frame_move\([^]*?^end\b/m)
    ].join('\n');
    for (const first of [true, false]) {
      script.push('test(source, ' + quote(helpers.join('\n')) + ', assert(loadstring(' + quote(lua) +
        '))(), ' + quote(callbacks) + ', ' + first + ')');
    }
  }
}
const result = spawnSync(process.env.NVIM_EXE || 'nvim', ['--headless', '-u', 'NONE', '-i', 'NONE', '-n', '--noplugin', '-l', '-'],
  { cwd: __dirname, encoding: 'utf8', input: script.join('\n'), timeout: 20000 });
if (result.error) throw result.error;
const report = result.stdout + result.stderr;
console.log(report);
assert.equal(result.status, 0);
assert.equal((report.match(/PASS Mini Addons RD/g) || []).length, script.length - 2);
