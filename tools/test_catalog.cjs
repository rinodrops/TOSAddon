const assert = require('node:assert/strict');
const { validateCatalog } = require('./build.cjs');

function entry(name, file, fileVersion = 'v1.0.0') {
  return { name, file, fileVersion, releaseTag: file + '-' + fileVersion, extension: 'ipf', unicode: '💧' };
}

const original = entry('My Addon 2', 'my_addon2');
const fork = entry('RD Sample', 'sample_rd');
validateCatalog([original, fork]);
validateCatalog([entry('ObjectFinder', 'cloverfinder_rd', 'v2.0.0')]);
validateCatalog();
for (const entries of [
  [], [original, original], [original, entry(original.name, original.file, 'v1.0.1')],
  [entry('Sample', 'sample_rd')], [entry('RD Sample', 'sample')],
  [entry('Sample RD', 'sample_rd')], [entry('Sample RD', 'sample')],
  [entry('ObjectFinder', 'objectfinder')], [entry('ObjectFinder', 'sample_rd')],
  [entry('Sample', 'cloverfinder_rd')],
  [entry('RD CloverFinder', 'cloverfinder_rd'), entry('ObjectFinder', 'cloverfinder_rd', 'v2.0.0')],
  ...['', '   ', ' RD', 'Sample RD ', null].map(name => [{ ...original, name }]),
  ...['', '0file', '_file', 'File', 'a/b', 'a\\b', '..', 'a..', 'a-b', 'a b', 'a💧']
    .map(id => [entry('Test', id)]),
  [entry('Test', 'test', '1.0.0')], [entry('Test', 'test', 'v1.0')],
  [{ ...original, releaseTag: fork.releaseTag }],
  [{ ...original, extension: 'zip' }], [{ ...original, unicode: '🐈' }],
]) {
  assert.throws(() => validateCatalog(entries), assert.AssertionError, JSON.stringify(entries));
}
console.log('PASS catalog validation');
