// Assemble linked native modules and repack their integrity chain.
const assert = require('node:assert/strict');
const { execFileSync } = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');
const { hash } = require('./diskcheck.cjs');

const reservation = 0x1200;
const stagedFirstLength = 0x0c00;
const sum = bytes => bytes.reduce((total, byte) => (total + byte) & 0xffff, 0);

function decode(payload) {
  const blocks = new Map();
  let offset = 0;
  while (payload[offset] === 0) {
    const length = payload.readUInt16BE(offset + 1);
    const address = payload.readUInt16BE(offset + 3);
    assert(!blocks.has(address));
    blocks.set(address, Buffer.from(payload.subarray(offset + 5, offset + 5 + length)));
    offset += 5 + length;
  }
  assert.equal(payload[offset], 0xff);
  assert.equal(offset + 5, payload.length);
  return { blocks, end: payload.subarray(offset) };
}

function encode({ blocks, end }) {
  const output = [];
  for (const [address, bytes] of blocks) {
    const header = Buffer.alloc(5);
    header.writeUInt16BE(bytes.length, 1);
    header.writeUInt16BE(address, 3);
    output.push(header, bytes);
  }
  return Buffer.concat([...output, end]);
}

function nativeAssembler(scratch) {
  const asm = process.env.COLORFOG_LWASM || 'lwasm';
  const source = path.join(__dirname, 'ML', 'SRC');
  return (name, defines = {}, phase = '') => {
    const output = path.join(scratch, name + phase + '.decb');
    const symbolFile = path.join(scratch, name + phase + '.sym');
    execFileSync(asm, [
      '--6809', ...(name === 'HOST16' ? [] : ['--pragma=autobranchlength']),
      '--format=decb', '--output=' + output,
      '--includedir=' + source, '--includedir=' + scratch, '--symbol-dump=' + symbolFile,
      ...Object.entries(defines).map(([key, value]) => '--define=' + key + '=' + value),
      path.join(source, name + '.ASM'),
    ], { cwd: source, stdio: ['ignore', 'ignore', 'inherit'] });
    const { blocks } = decode(fs.readFileSync(output));
    const symbols = new Map(Array.from(fs.readFileSync(symbolFile, 'utf8')
      .matchAll(/^(\w+)\s+EQU\s+\$([0-9a-f]+)\s*$/gim),
      ([, label, value]) => [label, Number.parseInt(value, 16)]));
    return { name, blocks, symbols };
  };
}

function symbol(image, label) {
  const value = image.symbols.get(label);
  assert.notEqual(value, undefined, image.name + ' missing symbol ' + label);
  return value;
}

function fixedEntries(image, entries) {
  for (const [label, address] of Object.entries(entries)) {
    assert.equal(symbol(image, label), address, image.name + ' fixed entry moved: ' + label);
  }
}

function importSymbols(scratch, filename, image, names) {
  const equates = Object.entries(names).map(([alias, label]) =>
    alias + ' EQU $' + symbol(image, label).toString(16));
  fs.writeFileSync(path.join(scratch, filename), equates.join('\n') + '\n');
}

function verifyCalls(caller, provider, calls) {
  for (const [site, target, opcode = 0xbd] of calls) {
    const address = symbol(caller, site);
    const block = Array.from(caller.blocks).find(([start, bytes]) =>
      address >= start && address + 3 <= start + bytes.length);
    assert(block, caller.name + ' missing assembled instruction at ' + site);
    const offset = address - block[0];
    assert.equal(block[1][offset], opcode, caller.name + ' call opcode at ' + site);
    assert.equal(block[1].readUInt16BE(offset + 1), symbol(provider, target),
      caller.name + ' call target at ' + site + ' must match ' + provider.name + '.' + target);
  }
}

function flatten(image, base, length) {
  const bytes = Buffer.alloc(length);
  for (const [address, block] of image.blocks) {
    assert(address >= base && address + block.length <= base + length,
      image.name + ' exceeds its native reservation');
    block.copy(bytes, address - base);
  }
  return bytes;
}

function onlyBlock(image, address, length) {
  assert.deepEqual([...image.blocks.keys()], [address], image.name + ' assembly address');
  const bytes = image.blocks.get(address);
  if (length !== undefined) assert.equal(bytes.length, length, image.name + ' size');
  return bytes;
}

function buildNative(files, scratch) {
  const assemble = nativeAssembler(scratch);
  const entryStack = process.env.COLORFOG_ENTRY_STACK === '1';
  const presentDefines = entryStack ? { SIZEONLY: 1, ENTRYSTACK: 1 } : { SIZEONLY: 1 };
  const gui = decode(files['SDCGUI.BIN'].payload);
  const kernel = decode(files['SDCX.BIN'].payload);
  const oldCodeLength = gui.blocks.get(0x6000).length + gui.blocks.get(0x7100).length;
  const oldHost = kernel.blocks.get(0x7000);
  const legacy = kernel.blocks.get(0x6000).subarray(0, 0x7f0);
  const gate = kernel.blocks.get(0x7f00);
  assert.equal(gui.blocks.get(0x6000).length, stagedFirstLength);
  assert.equal(gate.readUInt16BE(0xf4), sum(legacy), 'Seed legacy checksum');
  assert.equal(gate.readUInt16BE(0xf8), sum(oldHost), 'Seed host checksum');

  const adapterLayout = assemble('ADAPTER', { HGLEN: reservation, HGSUM: 0 }, '-layout');
  importSymbols(scratch, 'ADAPTERIMPORT.INC', adapterLayout, { AdapterMatch: 'Match' });
  const adapterImport = fs.readFileSync(path.join(scratch, 'ADAPTERIMPORT.INC'));
  fs.writeFileSync(path.join(scratch, 'MEDIAIMPORT.INC'), 'SortMediaPath EQU 0\nHostTrackMount EQU 0\n');
  fs.appendFileSync(path.join(scratch, 'MEDIAIMPORT.INC'), adapterImport);
  const presentLayout = assemble('PRESENT', presentDefines, '-layout');
  fixedEntries(presentLayout, { Entry: 0x4010 });
  importSymbols(scratch, 'HGPIMPORT.INC', presentLayout, {
    HgpCheckBasic: 'CheckBasic', HgpFindVar: 'FindVar', HgpUnpack: 'Unpack',
    HgpBindArrays: 'BindArrays', HgpRoot: 'Root', HgpPack8: 'Pack8',
  });


  // The host supplies sorter symbols, and the sorter supplies the host checksum operand.
  const hostLayout = assemble('HOST16', { ADSUM: 0, SORTSUM: 0 }, '-layout');
  importSymbols(scratch, 'HOSTIMPORT.INC', hostLayout, {
    HostIssue: 'Issue', HostCopy32: 'Copy32', HostCmp32: 'Cmp32', HostValidate: 'Validate',
  });
  const sorter = assemble('SORTER');

  importSymbols(scratch, 'TRACKIMPORT.INC', hostLayout, { HostTrackMount: 'TrackMount' });
  importSymbols(scratch, 'MEDIAIMPORT.INC', sorter, { SortMediaPath: 'MediaPath' });
  fs.appendFileSync(path.join(scratch, 'MEDIAIMPORT.INC'), fs.readFileSync(path.join(scratch, 'TRACKIMPORT.INC')));
  fs.appendFileSync(path.join(scratch, 'MEDIAIMPORT.INC'), adapterImport);
  const present = assemble('PRESENT', presentDefines);
  const code = onlyBlock(present, 0x4000);
  assert(code.length > stagedFirstLength && code.length <= reservation, 'HGP1 size ' + code.length);
  const hgpSum = sum(code);
  const adapter = assemble('ADAPTER', { HGLEN: reservation, HGSUM: hgpSum });
  fixedEntries(adapter, { Run: 0x3b90, Compose: 0x3b93, Invalidate: 0x3b96 });
  const adapterBytes = onlyBlock(adapter, 0x3b80, 0x100);
  const adapterSum = sum(adapterBytes);

  fixedEntries(sorter, { OfferEntry: 0x5300, SortEntry: 0x5303, ProjectEntry: 0x5306,
    AnchorEntry: 0x5309, ContainsEntry: 0x530c, PlanEntry: 0x530f });
  const sorterBytes = onlyBlock(sorter, 0x5300, 0x400);
  const sortSum = sum(sorterBytes);
  const hostFinal = assemble('HOST16', { ADSUM: adapterSum, SORTSUM: sortSum });
  fixedEntries(hostFinal, { HostEntry: 0x2b10, Mount: 0x3380 });
  const host = flatten(hostFinal, 0x2b00, oldHost.length);
  verifyCalls(hostFinal, present, [['MountFindQ', 'FindVar'], ['MountSetQ', 'Pack8']]);
  verifyCalls(sorter, hostFinal, [['CompareLast', 'Cmp32'], ['CompareTarget', 'Cmp32'],
    ['CompareEnd', 'Cmp32'], ['CopyOrigin', 'Copy32']]);

  verifyCalls(present, adapter, [['GroupMatch', 'Match', 0x7e]]);
  verifyCalls(present, sorter, [['GroupCheck', 'MediaPath']]);
  verifyCalls(present, hostFinal, [['GroupMount', 'TrackMount']]);
  verifyCalls(sorter, hostFinal, [['MediaValidate', 'Validate']]);
  verifyCalls(sorter, present, [['MediaFindPath', 'FindVar']]);
  const bank = assemble('BANK');
  fixedEntries(bank, { Dispatch: 0x2500, MpiComm: 0x2600, Eject: 0x2630 });
  verifyCalls(bank, present, [['Eject', 'CheckBasic'], ['EjectFindFF', 'FindVar'],
    ['EjectFindDR', 'FindVar'], ['EjectDecodeDR', 'Unpack'], ['EjectBind', 'BindArrays'],
    ['EjectFindFS', 'FindVar'], ['EjectBrowse', 'Root', 0x7e]]);
  verifyCalls(bank, hostFinal, [['EjectSend', 'Issue']]);
  const ejectBytes = bank.blocks.get(0x2630);
  const ejectSlot = legacy.subarray(0x630, 0x700);
  assert(ejectBytes && ejectBytes.length <= ejectSlot.length, 'Eject reservation');
  const oldEjectLength = ejectSlot.findLastIndex(byte => byte !== 0) + 1;
  ejectSlot.fill(0);
  ejectBytes.copy(ejectSlot);

  const installer = assemble('INSTALL', { PACKED: 1, HGLEN: reservation, CODELEN: code.length,
    HGSUM: hgpSum, ADSUM: adapterSum, ADSOURCE: 0x7900, SORTSUM: sortSum });
  gate.writeUInt16BE(sum(legacy), 0xf4);
  gate.writeUInt16BE(sum(host), 0xf8);
  kernel.blocks.set(0x6e00, onlyBlock(installer, 0x6e00, kernel.blocks.get(0x6e00).length));
  kernel.blocks.set(0x7000, host);
  kernel.blocks.set(0x7900, adapterBytes);
  gui.blocks.set(0x6000, code.subarray(0, stagedFirstLength));
  gui.blocks.set(0x7100, code.subarray(stagedFirstLength));
  gui.blocks.set(0x7a00, sorterBytes);

  const resources = {};
  for (const [name, image] of [['SDCX.BIN', kernel], ['SDCGUI.BIN', gui]]) {
    const target = path.join(scratch, name);
    const bytes = encode(image);
    fs.writeFileSync(target, bytes);
    resources[name] = { path: target, sha256: hash(bytes) };
  }
  return {
    resources,
    metrics: {
      helperBefore: oldCodeLength,
      helperAfter: code.length,
      helperReservation: reservation,
      entryStack,
      ejectBefore: oldEjectLength,
      ejectAfter: ejectBytes.length,
      adapter: { used: symbol(adapter, "AdapterEnd") - 0x3b80, reserved: 0x100 },
      sorter: { used: symbol(sorter, "SortEnd") - 0x5300, reserved: 0x400 },
      host: { codeEnd: symbol(hostFinal, "HostCodeEnd"), codeLimit: 0x3400 },
      checksums: { helper: hgpSum, adapter: adapterSum, host: sum(host), sorter: sortSum,
        legacy: sum(legacy) },
    },
  };
}

module.exports = { buildNative };
