// Build the Addon Manager asset and a local copy with the in-game filename.
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');
const { open, pack } = require('./ipf.cjs');
const catalog = require('../addons.json');
const root = path.resolve(__dirname, '..');

function validateCatalog(entries = catalog) {
  assert(Array.isArray(entries) && entries.length > 0);
  const ids = new Set();
  const tags = new Set();
  for (const addon of entries) {
    const { name, file, fileVersion, releaseTag, extension, unicode } = addon;
    assert(typeof name === 'string' && name.trim() === name && name.length > 0, 'Invalid display name');
    assert.match(file, /^[a-z][a-z0-9_]*$/);
    // ObjectFinder retains the published CloverFinder RD ID for in-place upgrades.
    if (name === 'ObjectFinder') {
      assert.equal(file, 'cloverfinder_rd', 'Keep the original ObjectFinder update path');
    } else {
      assert(!name.endsWith(' RD'), 'Use the RD prefix for display names');
      assert.equal(name.startsWith('RD '), file.endsWith('_rd'), 'Expected RD name prefix and _rd file suffix');
    }
    assert.match(fileVersion, /^v\d+\.\d+\.\d+$/);
    assert.equal(releaseTag, `${file}-${fileVersion}`);
    assert.equal(extension, 'ipf');
    assert.equal(unicode, '💧');
    assert(!ids.has(file) && !tags.has(releaseTag), 'Duplicate file or releaseTag');
    ids.add(file);
    tags.add(releaseTag);
  }
}

function build(id) {
  validateCatalog();
  const addon = catalog.find(item => item.file === id);
  assert(addon, `Unknown add-on: ${id}`);
  const { fileVersion, extension, unicode } = addon;
  const asset = `${id}-${fileVersion}.${extension}`;
  const installed = `_${id}-${unicode}-${fileVersion}.${extension}`;
  const source = path.join(root, 'addons', id, 'src');
  const prefix = `addon_d.ipf/${id}/`;
  const entries = new Map();
  for (const ext of ['lua', 'xml']) {
    const file = id + '.' + ext;
    const bytes = fs.readFileSync(path.join(source, file));
    const text = bytes.toString('utf8');
    assert(!text.includes('\uFFFD'), 'Expected UTF-8: ' + file);
    if (ext === 'xml') assert.equal(text.match(/<uiframe\s+name="([^"]+)"/)?.[1], id);
    if (ext === 'lua') assert(text.includes(`function ${id.toUpperCase()}_ON_INIT(`));
    entries.set(prefix + file, bytes);
  }

  const dist = path.join(root, '_dist');
  fs.mkdirSync(path.join(dist, 'manual'), { recursive: true });
  const bytes = pack(entries, { base: 0, revision: 0 });
  const output = path.join(dist, asset);
  const manual = path.join(dist, 'manual', installed);
  fs.writeFileSync(output, bytes);
  const built = open(output);
  assert.deepEqual([...built.files.keys()], [...entries.keys()]);
  for (const [file, original] of entries) assert.deepEqual(built.files.get(file)(), original);
  fs.copyFileSync(output, manual);
  assert.deepEqual(fs.readFileSync(manual), bytes);
  const hash = crypto.createHash('sha256').update(bytes).digest('hex');
  fs.writeFileSync(output + '.sha256', `${hash}  ${asset}\n`);
  console.log(`${addon.name} ${fileVersion}\n${asset} → ${installed}\nSHA-256 ${hash}`);
  return { addon, prefix, files: built.files, output, manual };
}

if (require.main === module) {
  const ids = process.argv.slice(2);
  for (const id of ids.length ? ids : catalog.map(a => a.file)) build(id);
}
module.exports = { build, validateCatalog };
