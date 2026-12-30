const assert = require('node:assert/strict');

function records(buffer, start = 0) {
  const rows = [];
  let offset = start;
  while (offset + 2 <= buffer.length && buffer.readUInt16BE(offset)) {
    const text = offset + 4;
    const end = buffer.indexOf(0, text);
    assert(end >= text, 'Missing BASIC line terminator');
    rows.push({
      line: buffer.readUInt16BE(offset + 2),
      hex: buffer.subarray(text, end).toString('hex')
    });
    offset = end + 1;
  }
  assert(buffer.subarray(offset).every(byte => byte === 0), 'Unexpected BASIC trailer');
  return rows;
}

function diskFiles(image) {
  const sectorSize = 256;
  const sectorsPerTrack = 18;
  const granuleSize = 9 * sectorSize;
  const directoryTrack = 17;
  assert.equal(image.length, 35 * sectorsPerTrack * sectorSize);
  const fatStart = (directoryTrack * sectorsPerTrack + 1) * sectorSize;
  const fat = image.subarray(fatStart, fatStart + sectorSize);
  const directory = fatStart + sectorSize;
  const files = {};

  for (let slot = 0; slot < 72; slot++) {
    const start = directory + slot * 32;
    const entry = image.subarray(start, start + 32);
    if (entry[0] === 255) break;
    if (entry[0] === 0) continue;
    const base = entry.subarray(0, 8).toString('ascii').trimEnd();
    const extension = entry.subarray(8, 11).toString('ascii').trimEnd();
    const name = base + '.' + extension;
    const chunks = [];
    const visited = new Set();
    let granule = entry[13];

    for (;;) {
      assert(granule < 68 && !visited.has(granule), 'Invalid granule chain for ' + name);
      visited.add(granule);
      let track = granule >> 1;
      if (track >= directoryTrack) track++;
      const offset = track * sectorsPerTrack * sectorSize + (granule % 2) * granuleSize;
      const next = fat[granule];
      if (next < 68) {
        chunks.push(image.subarray(offset, offset + granuleSize));
        granule = next;
        continue;
      }
      assert(next >= 193 && next <= 201, 'Invalid final granule for ' + name);
      const lastSectorBytes = entry.readUInt16BE(14);
      assert(lastSectorBytes >= 1 && lastSectorBytes <= sectorSize);
      const length = (next - 193) * sectorSize + lastSectorBytes;
      chunks.push(image.subarray(offset, offset + length));
      break;
    }
    assert(!files[name], 'Duplicate entry for ' + name);
    files[name] = {
      payload: Buffer.concat(chunks),
      type: entry[11],
      ascii: entry[12],
      granules: visited.size
    };
  }
  return files;
}

module.exports = { diskFiles, records };