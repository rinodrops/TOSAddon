// Minimal Tree of Savior IPF reader/writer for the small, compressed Lua/XML files used here.
// Layout reference: https://github.com/coronen/treeofsavior-ipf-tools
// IPF byte transformation: https://github.com/r1emu/IPFUnpacker
const fs = require('node:fs');
const zlib = require('node:zlib');
const assert = require('node:assert/strict');

const crcTable = Array.from({ length: 256 }, (_, value) => {
  for (let bit = 0; bit < 8; bit++) {
    value = (value >>> 1) ^ ((value & 1) ? 0xedb88320 : 0);
  }
  return value;
});
const crcByte = (a, b) => crcTable[(a ^ b) & 255] ^ (a >>> 8);

function transform(input, encode) {
  const bytes = Buffer.from(input);
  let a = 0x12345678, b = 0x23456789, c = 0x34567890;
  function update(byte) {
    a = crcByte(a, byte);
    b = Math.imul(b + (a & 255), 134775813) + 1;
    c = crcByte(c, b >>> 24);
  }
  Buffer.from('6f664f316130756558413f205bff73206820253f', 'hex').forEach(update);
  for (let i = 0; i < bytes.length; i += 2) {
    const n = c | 2;
    bytes[i] ^= Math.imul(n, n ^ 1) >>> 8;
    update(encode ? input[i] : bytes[i]);
  }
  return bytes;
}

function readRange(file, offset, length) {
  assert(offset >= 0 && length >= 0 && length <= 32 * 1024 * 1024);
  const bytes = Buffer.alloc(length);
  const fd = fs.openSync(file, 'r');
  try {
    assert.equal(fs.readSync(fd, bytes, 0, length, offset), length);
  } finally {
    fs.closeSync(fd);
  }
  return bytes;
}

function open(file) {
  const end = fs.statSync(file).size - 24;
  const footer = readRange(file, end, 24);
  assert.equal(footer.readUInt32LE(12), 0x06054b50, file);
  const start = footer.readUInt32LE(2);
  const index = readRange(file, start, end - start);
  const files = new Map();
  let pos = 0;
  for (let i = 0; i < footer.readUInt16LE(0); i++) {
    const len = index.readUInt16LE(pos), groupLen = index.readUInt16LE(pos + 18);
    const crc = index.readUInt32LE(pos + 2), packed = index.readUInt32LE(pos + 6);
    const size = index.readUInt32LE(pos + 10), offset = index.readUInt32LE(pos + 14);
    pos += 20;
    const key = index.toString('utf8', pos, pos + groupLen) + '/' +
      index.toString('utf8', pos + groupLen, pos + groupLen + len);
    pos += groupLen + len;
    files.set(key, () => {
      assert(offset + packed <= start && size > 0 && size <= 2 ** 22, key);
      const result = zlib.inflateRawSync(transform(readRange(file, offset, packed), false),
        { maxOutputLength: size });
      assert.equal(result.length, size, key);
      assert.equal(zlib.crc32(result), crc, key);
      return result;
    });
  }
  // Patch archives can append a second table of file names after the file records.
  assert(pos <= index.length);
  return { files, base: footer.readUInt32LE(16), revision: footer.readUInt32LE(20) };
}

function pack(entries, { base, revision }) {
  const bodies = [], index = [];
  let offset = 0;
  for (const [key, bytes] of entries) {
    const slash = key.indexOf('/');
    assert(slash > 0 && /\.(lua|xml)$/.test(key));
    const group = Buffer.from(key.slice(0, slash)), name = Buffer.from(key.slice(slash + 1));
    const body = transform(zlib.deflateRawSync(bytes, { level: 9 }), true);
    const record = Buffer.alloc(20);
    record.writeUInt16LE(name.length);
    record.writeUInt32LE(zlib.crc32(bytes), 2);
    record.writeUInt32LE(body.length, 6);
    record.writeUInt32LE(bytes.length, 10);
    record.writeUInt32LE(offset, 14);
    record.writeUInt16LE(group.length, 18);
    bodies.push(body);
    index.push(record, group, name);
    offset += body.length;
  }
  const footer = Buffer.alloc(24);
  footer.writeUInt16LE(bodies.length);
  footer.writeUInt32LE(offset, 2);
  footer.writeUInt32LE(offset - bodies.at(-1).length, 8);
  footer.writeUInt32LE(0x06054b50, 12);
  footer.writeUInt32LE(base, 16);
  footer.writeUInt32LE(revision, 20);
  return Buffer.concat([...bodies, ...index, footer]);
}

module.exports = { open, pack };
