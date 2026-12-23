// Exercise the packaged XML against the standard windows used in the HUD.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { open } = require('./ipf.cjs');

function layer(xml) {
  const match = xml.match(/<layer\b[^>]*\blayerlevel="(\d+)"/i);
  assert(match, 'Missing frame layer');
  return Number(match[1]);
}

function assertHudLayer(xml, game) {
  assert.doesNotMatch(xml, /<layer\b[^>]*\b(?:topmostlayer(?:byclick)?|raisebyclick)="true"/i);
  const hud = layer(xml);
  const popup = hud + 1;
  // Offline tests use the measured client values. A game directory also
  // checks the actual XML and the character window's equipment tab.
  let quick = 91, status = 94, inventory = 95, equipment = 96, gearTab = 98;
  if (game && !fs.existsSync(path.join(game, 'client.json.gz'))) {
    const patch = rev => open(path.join(game, 'patch', rev + '_001001.ipf')).files;
    const base = patch(417421);
    const current = fs.existsSync(path.join(game, 'patch', '418851_001001.ipf')) ? patch(418851) : base;
    const read = (files, name, ext = 'xml') => files.get('addon.ipf/' + name + '/' + name + '.' + ext)().toString();
    quick = layer(read(base, 'joystickquickslot'));
    status = layer(read(base, 'status'));
    inventory = layer(read(current, 'inventory'));
    equipment = layer(read(current, 'goddess_equip_manager'));
    const levels = read(current, 'status', 'lua').match(/SetLayerLevel\(gear and (\d+) or (\d+)\)/);
    assert(levels, 'Check the character window layer change');
    gearTab = Number(levels[1]);
    assert.equal(Number(levels[2]), status);
  }
  assert(quick < hud && popup < status && status < inventory && popup < equipment && popup < gearTab,
    'Unexpected layers: ' + JSON.stringify({ quick, hud, popup, status, inventory, equipment, gearTab }));
  assert.equal(hud, 92, 'Use the channel window layer');
  console.log('PASS HUD layer ordering', { quick, hud, popup, status, inventory, equipment, gearTab });
  return hud;
}

module.exports = { assertHudLayer };
