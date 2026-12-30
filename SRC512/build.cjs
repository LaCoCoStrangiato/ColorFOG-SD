// Build the 512K HOME and Utilities images from pinned inputs. Never deploys.
const fs = require('fs');
const path = require('path');
const os = require('os');
const { randomUUID } = require('node:crypto');
const cp = require('child_process');
const assert = require('assert/strict');
const { isDeepStrictEqual } = require('util');
const { records } = require('./diskformat.cjs');
const { readDisk, hash } = require('./diskcheck.cjs');
const { buildNative } = require('./pathtail.cjs');

const branch = __dirname;
const root = path.resolve(branch, '..');
const accepted = JSON.parse(fs.readFileSync(path.join(branch, 'BRANCH.json')));
const working = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/SEED.json')));
const diet = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/DIET.json')));
const render = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/DIETBG.json')));
const final = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/DIETFIN.json')));
const font = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/FONTFIN.json')));
const paths = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/PATHSD.json')));
const refs = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/REFSD.json')));
const fast = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/FASTPATH.json')));
const tail = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/PATHTAIL.json')));
const direct = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/DIRECT.json')));
const hilite = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/HILITE.json')));
const bevel = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/BEVEL.json')));
const hitInfo = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/HITINFO.json')));
const linkFix = JSON.parse(fs.readFileSync(path.join(branch, 'WORK/LINKFIX.json')));
const args = process.argv.length > 2
  ? process.argv.slice(2)
  : ['--candidate', 'LOCALCHK', path.join(root, 'VCCTEST', 'POLISH'),
     path.join(root, '.scratch', 'build-' + randomUUID())];
const archives = new Map([['--recon', diet], ['--diet', render], ['--render', final], ['--final', font], ['--font', paths], ['--paths', refs], ['--refs', fast], ['--fastpath', tail], ['--pathtail', direct], ['--direct', hilite], ['--hilite', bevel], ['--bevel', hitInfo], ['--hitinfo', linkFix]]);
const candidate = args[0] === '--linkfix';
// --omit-config (distribution build): FOG.CFG is left out of HOME and the freed granules are scrubbed to 0xFF; SETUP regenerates the complete factory file on first launch. The configSeed machinery below stays available for development and test builds.
const omitConfig = args[0] === '--candidate' && args.length === 5 && args[4] === '--omit-config';
const polishCandidate = args[0] === '--candidate' && (args.length === 4 || omitConfig);
assert(args.length === 0 || polishCandidate || (args.length === 1 && (archives.has(args[0]) || candidate)),
  'Usage: node SRC512/build.cjs [--candidate NAME POLISH-DIRECTORY OUTPUT-DIRECTORY [--omit-config] | --linkfix | archive option]');
if (polishCandidate) assert(/^[A-Z0-9]{1,8}$/.test(args[1]), 'Use an 8.3 candidate name');
const out = polishCandidate ? path.resolve(args[3])
  : path.join(root, '.scratch', 'linkfix-' + randomUUID());
const decb = process.env.COLORFOG_DECB || 'decb';
const meaningful = rows => rows.filter(row => row.line !== 0 || row.hex !== '');
const resolve = name => path.resolve(branch, name);

if (archives.has(args[0])) {
  const archive = archives.get(args[0]);
  for (const input of [archive, archive.utilities]) {
    assert.equal(readDisk(resolve(input.seed)).sha256, input.imageSha256, 'Archived image changed');
    console.log(input.seed, input.imageSha256);
  }
  process.exit(0);
}
const scratch = fs.mkdtempSync(path.join(os.tmpdir(), 'colorfog-512-build-'));

if (!polishCandidate) {
  const archive = resolve(working.acceptedBaseline);
  assert.equal(working.acceptedImageSha256, accepted.imageSha256);
  assert.equal(hash(fs.readFileSync(archive)), accepted.imageSha256, 'Accepted archive changed');
  for (const [name, entry] of Object.entries(accepted.resources)) {
    assert.equal(hash(fs.readFileSync(resolve(path.join(accepted.resourceDirectory, name)))), entry.sha256, name + ' accepted resource changed');
  }
  for (const [name, digest] of Object.entries(working.kernelSources)) {
    assert.equal(hash(fs.readFileSync(resolve(name))), digest, name + ' kernel source changed');
  }
}

// DECB geometry: 35 tracks of 18 sectors, granule = 9 sectors, track 17 is the directory track.
const granuleOffset = g => { let t = Math.floor(g / 2); if (t >= 17) t++; return t * 18 * 256 + (g % 2) * 9 * 256; };
const scrubOnRemoval = new Set(omitConfig ? ['FOG.CFG'] : []);
function buildImage(input, output, modules, resources, omitted, renames = {}, copies = {}, removals = [], additions = {}, newModules = {}) {
  const seed = resolve(input.seed);
  const base = readDisk(seed);
  assert.equal(base.sha256, input.imageSha256, 'Working seed changed');
  const image = path.join(scratch, output);
  fs.copyFileSync(seed, image);
  for (const name of omitted) assert(!base.files[name], name + ' should be absent from ' + output);

  const expected = new Map();
  const scrubbed = [];
  const rebuiltModules = [];
  const replacedResources = [];
  for (const [name, source] of Object.entries(modules)) {
    const file = base.files[name];
    assert(file && file.type === 0 && file.ascii === 0 && file.payload[0] === 255, 'Missing tokenized module ' + name);
    const tok = path.join(scratch, name + '.TOK');
    cp.execFileSync(decb, ['copy', '-t', '-r', resolve(source), tok]);
    const wanted = meaningful(records(fs.readFileSync(tok)));
    fs.unlinkSync(tok);
    if (isDeepStrictEqual(wanted, meaningful(records(file.payload, 3)))) continue;
    cp.execFileSync(decb, ['kill', image + ',' + name]);
    cp.execFileSync(decb, ['copy', '-0', '-b', '-t', resolve(source), image + ',' + name]);
    expected.set(name, { lines: wanted });
    rebuiltModules.push(name);
  }

  for (const [name, entry] of Object.entries(resources)) {
    const source = resolve(entry.path);
    const payload = fs.readFileSync(source);
    assert.equal(hash(payload), entry.sha256, name + ' working resource changed');
    const file = base.files[name];
    assert(file, name + ' missing from working seed');
    if (payload.equals(file.payload)) continue;
    cp.execFileSync(decb, ['kill', image + ',' + name]);
    cp.execFileSync(decb, ['copy', '-' + file.type, file.ascii ? '-a' : '-b', source, image + ',' + name]);
    expected.set(name, { payload });
    replacedResources.push(name);
  }

  // Copies make one seed file the content of another (IBM.FNT becomes the default font FOG.FNT); same type and flags, payload taken from the seed.
  for (const [target, from] of Object.entries(copies)) {
    const source = base.files[from], file = base.files[target];
    assert(source && file && source.type === file.type && source.ascii === file.ascii, 'Cannot copy ' + from + ' over ' + target);
    if (source.payload.equals(file.payload)) continue;
    const temp = path.join(scratch, target + '.COPY');
    fs.writeFileSync(temp, source.payload);
    cp.execFileSync(decb, ['kill', image + ',' + target]);
    cp.execFileSync(decb, ['copy', '-' + file.type, file.ascii ? '-a' : '-b', temp, image + ',' + target]);
    fs.unlinkSync(temp);
    expected.set(target, { payload: source.payload });
    replacedResources.push(target);
  }

  // Removals drop seed files and additions add new ones (font distribution); every added payload is pinned by SHA-256.
  for (const name of removals) {
    assert(base.files[name], name + ' to remove is missing from ' + output);
    if (scrubOnRemoval.has(name)) {
      // decb kill frees the granules but leaves their data; scrub them so no stale copy of the removed file can remain on the distribution image
      const chain = base.entries.find(entry => entry.name === name).chain;
      cp.execFileSync(decb, ['kill', image + ',' + name]);
      const bytes = fs.readFileSync(image);
      for (const g of chain) bytes.fill(0xFF, granuleOffset(g), granuleOffset(g) + 2304);
      fs.writeFileSync(image, bytes);
      scrubbed.push({ name, granules: chain });
      continue;
    }
    cp.execFileSync(decb, ['kill', image + ',' + name]);
  }
  for (const [name, entry] of Object.entries(additions)) {
    assert(!base.files[name], name + ' already exists in ' + output);
    const source = resolve(entry.path);
    const payload = fs.readFileSync(source);
    assert.equal(hash(payload), entry.sha256, name + ' working resource changed');
    cp.execFileSync(decb, ['copy', '-' + entry.type, entry.ascii ? '-a' : '-b', source, image + ',' + name]);
    expected.set(name, { payload, type: entry.type, ascii: entry.ascii });
  }

  // New tokenized modules (DISKOPS.BAZ on HOME): the ASCII source is pinned by SHA-256, tokenized by decb and verified line by line.
  for (const [name, entry] of Object.entries(newModules)) {
    assert(!base.files[name], name + ' already exists in ' + output);
    assert.equal(hash(Buffer.from(fs.readFileSync(resolve(entry.path)).toString('latin1').split('\r\n').join('\n'), 'latin1')), entry.sha256, name + ' source changed (the pin is the SHA-256 of the LF-normalized text, so autocrlf checkouts hash the same)');
    const tok = path.join(scratch, name + '.NEW');
    cp.execFileSync(decb, ['copy', '-t', '-r', resolve(entry.path), tok]);
    expected.set(name, { lines: meaningful(records(fs.readFileSync(tok))) });
    fs.unlinkSync(tok);
    cp.execFileSync(decb, ['copy', '-0', '-b', '-t', resolve(entry.path), image + ',' + name]);
  }

  // Renames run last so the replacements above still address the seed names.
  for (const [name, target] of Object.entries(renames)) {
    assert(base.files[name] && !base.files[target], 'Unexpected file inventory for ' + name);
    cp.execFileSync(decb, ['rename', image + ',' + name, target]);
  }

  const built = readDisk(image);
  assert.deepEqual(Object.keys(built.files).sort(),
    [...Object.keys(base.files).filter(name => !removals.includes(name)).map(name => renames[name] ?? name), ...Object.keys(additions), ...Object.keys(newModules)].sort());
  for (const name of Object.keys(newModules)) {
    const file = built.files[name];
    assert(file.type === 0 && !file.ascii, name + ' type');
    assert.deepEqual(meaningful(records(file.payload, 3)), expected.get(name).lines, name + ' tokenization');
  }
  for (const [name, entry] of Object.entries(additions)) {
    const file = built.files[name];
    assert.equal(file.type, entry.type, name);
    assert.equal(file.ascii ? 1 : 0, entry.ascii ? 1 : 0, name);
    assert(file.payload.equals(expected.get(name).payload), name + ' payload differs');
  }
  for (const [name, original] of Object.entries(base.files)) {
    if (removals.includes(name)) continue;
    const file = built.files[renames[name] ?? name];
    assert.equal(file.type, original.type, name);
    assert.equal(file.ascii, original.ascii, name);
    const replacement = expected.get(name);
    if (replacement?.lines) assert.deepEqual(meaningful(records(file.payload, 3)), replacement.lines, name);
    else assert(file.payload.equals(replacement?.payload ?? original.payload), name + ' payload differs');
  }
  assert.equal(hash(fs.readFileSync(seed)), base.sha256, 'Input image was modified');
  return { image, seed: path.relative(root, seed), seedSha256: base.sha256, output, built, rebuiltModules, replacedResources, renames, scrubbed };
}

const homeModules = Object.fromEntries(Object.keys(accepted.modules)
  .filter(name => !working.omittedFiles.includes(name)).map(name => [name, name]));
// Font distribution (polish candidates): the eight original fonts live on Utilities, HOME keeps only FOG.FNT, and FONTS.FOG on HOME links to them.
const FONTS = ['COCO3.FNT', 'DIGITAL.FNT', 'HIR.FNT', 'IBM.FNT', 'ITALICS.FNT', 'KAT.FNT', 'NEWAVE.FNT', 'STYLE.FNT'];
const FONT_SHA256 = {
  'COCO3.FNT': 'dc503de7074afaffa6d8ed238871349ea9e344b30fc9f1a387c0bc4bfdc66c68',
  'DIGITAL.FNT': '7b6c2ac7c215dd8a710bec9b91600aa19d9a1c12ca2a9ffa2de908ae5a73f7cc',
  'HIR.FNT': 'fc0c5a2af28592ca70589971d4b4114b623d8aa9bbcf5d62b0c62d6f220c4ec0',
  'IBM.FNT': '56b3050923a28098acb10a63e8bcc609e4832600cfe2a5dd7c7dcfe69fd7f4ec',
  'ITALICS.FNT': 'f42f9f1fcec2f707a9eed1eed0a7fcc7a7bcd4e7409a62d4ce54e047ed07a25d',
  'KAT.FNT': 'c1888c8c2d2b99c43b79dfce30cab090be78c9284df2e8fea589df8cfeca1470',
  'NEWAVE.FNT': '2cacd06dc58aff41f4e9386cafe22b34ecb0f16cc4bfabce946bb28d4dad7fb6',
  'STYLE.FNT': '647d0e75ad818eea314655992dffe330a7db78cb33c80dda7f63ba3d8645b13f',
  'FONTS.FOG': '4bd3621e02bdf1e9eac854200bff5b14d974c18950857a537c427615c5e5f2b1',
};
function fontResource(name, type, ascii) {
  return { path: 'RES/' + name, sha256: FONT_SHA256[name], type, ascii };
}
const polish = polishCandidate ? JSON.parse(fs.readFileSync(resolve('WORK/POLISH.json'))) : null;
// Release guards for the pinned DISKOPS.BAZ (INFODRW2, DISKOPS-261227.1, which keeps the NOFMT Format guard). The hash pin alone could be repointed at the unrestricted FACTORY source, so the content is checked too:
// the build marker, the unconditional interception of every Format entry at line 430 (the entries at lines 97, 170 and 402 all reach it) and the refusal notice at line 408.
if (polish) {
  assert(polish.diskops && polish.diskops.marker, 'WORK/POLISH.json must pin diskops with its marker');
  const rows = fs.readFileSync(resolve(polish.diskops.path), 'latin1').split(/\r?\n/);
  const row = number => rows.filter(text => text.startsWith(number + ' '));
  assert.deepEqual(row(2), ["2 '* " + polish.diskops.marker], 'DISKOPS build marker does not match WORK/POLISH.json');
  assert.equal(row(430).length, 1, 'DISKOPS line 430 missing');
  assert(row(430)[0].startsWith('430 GOTO408:'), 'DISKOPS line 430 must branch to the Format refusal at line 408: refusing a build that restores physical Format');
  assert.equal(row(408).length, 1, 'DISKOPS line 408 missing');
  for (const text of ['Format not available.', 'Use BACKUP with', 'BLANK.DSK instead.']) assert(row(408)[0].includes(text), 'DISKOPS Format refusal notice changed: ' + text);
}
// acceptedBuilds (WORK/POLISH.json): a build run under an accepted baseline's name must reproduce its hardware-accepted images byte for byte. Any other candidate name builds freely, so a new candidate never needs the reference hashes changed; advance an entry only when a new checkpoint has been physically accepted.
const acceptedBuild = polish && polish.acceptedBuilds && polish.acceptedBuilds[args[1]];
const homeInput = polish ? { ...polish.home, seed: path.resolve(args[2], polish.home.name) } : linkFix;
const utilitiesInput = polish
  ? { ...polish.utilities, seed: path.resolve(args[2], polish.utilities.name) }
  : linkFix.utilities;
const seed = readDisk(resolve(homeInput.seed));
assert.equal(seed.sha256, homeInput.imageSha256, 'HOME seed changed');
const native = buildNative(seed.files, scratch);
const resources = polish ? { ...(omitConfig ? {} : { 'FOG.CFG': factoryConfig(seed, polish.factory, polish.configSeed) }), ...(polish.help ? { 'FOG.HLP': polish.help } : {}) } : working.homeResources;
const home = buildImage(homeInput, polish ? args[1] + '.DSK' : candidate ? 'LINKFIX.DSK' : 'CFSD512.DSK',
  homeModules, { ...resources, ...native.resources }, working.omittedFiles,
  { 'SDCX.BIN': 'CFSDX.BIN' }, polish ? { 'FOG.FNT': 'IBM.FNT' } : {},
  polish ? ['COCO3.FNT', 'IBM.FNT', 'HIR.FNT', 'KAT.FNT', 'FOG.USR', ...(omitConfig ? ['FOG.CFG'] : [])] : [], polish ? { 'FONTS.FOG': fontResource('FONTS.FOG', 1, 255) } : {},
  polish && polish.diskops ? { 'DISKOPS.BAZ': polish.diskops } : {});
const utilities = buildImage(utilitiesInput, 'CFUTILS.DSK',
  polish ? { 'UTIL.BAS': 'UTIL.BAS', 'FHEDIT.BAZ': 'FHEDIT.BAZ' } : diet.utilities.modules, {}, ['TAPEXFER.BIN'], {}, {}, [],
  polish ? Object.fromEntries(FONTS.map(name => [name, fontResource(name, 2, 0)])) : {});
if (!polish) assert.equal(hash(home.built.files['FOG.HLP'].payload), working.homeResources['FOG.HLP'].sha256);

// configSeed (WORK/POLISH.json): the master FOG.CFG extracted from references/MasterCFG.DSK, used instead of the HOME seed's FOG.CFG. It already carries record 12 (default font) and record 13 (Home Path).
function factoryConfig(seed, { button, drive, previousLabel }, configSeed) {
  const cfg = Buffer.from(configSeed ? fs.readFileSync(resolve(configSeed.path)) : seed.files['FOG.CFG'].payload);
  if (configSeed) assert.equal(hash(cfg), configSeed.sha256, 'Config seed changed');
  const offset = 2 * 64;
  assert.deepEqual([...cfg.subarray(offset, offset + 4)], [67, 70, 1, 3], 'Factory drive record');
  // configSeed.factoryMap 'as-is' (GOLD): the seed's drive record (record 3) is the authoritative physical configuration, kept byte for byte.
  if (!(configSeed && configSeed.factoryMap === 'as-is')) {
  assert(button >= 2 && button <= cfg[offset + 4] * 2 + 1 && drive >= 0 && drive <= 3);
  const buttons = cfg.subarray(offset + 8, offset + 8 + 30);
  const label = ' ' + drive + ' ';
  for (let i = 2; i < 10; i++) {
    if (i !== button) assert.notEqual(buttons.toString('ascii', i * 3, i * 3 + 3), label, 'Factory drive already assigned');
  }
  const previous = buttons.toString('ascii', button * 3, button * 3 + 3);
  assert(previous === previousLabel || previous === label, 'Unexpected previous factory assignment');
  buttons.write(label, button * 3, 'ascii');
  }
  if (configSeed) {
    assert.equal(cfg.length, 13 * 64, 'Master FOG.CFG record count');
    for (const record of [12, 13]) assert.deepEqual([...cfg.subarray((record - 1) * 64, (record - 1) * 64 + 4)], [67, 70, 1, record], 'Master FOG.CFG record ' + record);
    assert.equal(cfg.toString('latin1', 11 * 64 + 5, 11 * 64 + 5 + cfg[11 * 64 + 4]), 'IBM.FNT', 'Master default font record');
    const target = path.join(scratch, 'FOG.CFG');
    fs.writeFileSync(target, cfg);
    return { path: target, sha256: hash(cfg) };
  }
  // Record 12 names the default font (reference metadata only; FOG.FNT holds the font itself). The seed ends after the 32-byte theme records.
  assert.equal(cfg.length, 704, 'Seed FOG.CFG has no font record');
  const fontRecord = Buffer.alloc(64, 32);
  fontRecord.write('CF', 0, 'latin1');
  fontRecord[2] = 1;
  fontRecord[3] = 12;
  fontRecord[4] = 'IBM.FNT'.length;
  fontRecord.write('IBM.FNT', 5, 'latin1');
  const config = Buffer.concat([cfg, fontRecord]);
  const target = path.join(scratch, 'FOG.CFG');
  fs.writeFileSync(target, config);
  return { path: target, sha256: hash(config) };
}
assert(!home.built.files['FHEDIT.BAZ'] && utilities.built.files['FHEDIT.BAZ'], 'FHEDIT placement changed');

if (acceptedBuild) {
  assert.equal(omitConfig, acceptedBuild.omitConfig, 'The accepted ' + args[1] + ' build requires omitConfig=' + acceptedBuild.omitConfig);
  assert.equal(home.output, args[1] + '.DSK', 'The canonical HOME image name changed');
  assert.equal(home.built.sha256, acceptedBuild.homeSha256, 'Accepted ' + args[1] + ' HOME image changed: build ' + home.built.sha256 + ', accepted ' + acceptedBuild.homeSha256);
  assert.equal(utilities.built.sha256, acceptedBuild.utilitiesSha256, 'Accepted ' + args[1] + ' CFUTILS image changed: build ' + utilities.built.sha256 + ', accepted ' + acceptedBuild.utilitiesSha256);
}
fs.mkdirSync(out, { recursive: true });
if (polishCandidate) {
  for (const name of [home.output, utilities.output, 'BUILD.json']) {
    assert(!fs.existsSync(path.join(out, name)), 'Candidate output already exists: ' + name);
  }
}
const candidates = [home, utilities].map(result => {
  const { image, built, output, ...provenance } = result;
  const target = path.join(out, output);
  fs.copyFileSync(image, target, polishCandidate ? fs.constants.COPYFILE_EXCL : 0);
  assert.equal(hash(fs.readFileSync(target)), built.sha256);
  return { ...provenance, output: path.relative(root, target), sha256: built.sha256,
    freeGranules: built.freeGranules, freeBytes: built.freeBytes, files: built.entries };
});
const basicBytes = (image, name) => image.files[name].payload.length - 3;
const report = {
  acceptedBaselineSha256: accepted.imageSha256, deploy: false,
  residentFOG: { before: basicBytes(seed, 'FOG.BAZ'), after: basicBytes(home.built, 'FOG.BAZ') },
  ...(polish ? { baseCommit: polish.commit, omitConfig, factory: omitConfig ? null : polish.factory, configSeed: omitConfig ? null : polish.configSeed, diskops: polish.diskops, help: polish.help, defaultFont: 'IBM.FNT', fontDistribution: { homeKeeps: ['FOG.FNT', 'FONTS.FOG'], homeRemoved: ['COCO3.FNT', 'IBM.FNT', 'HIR.FNT', 'KAT.FNT', 'FOG.USR'], utilitiesAdded: FONTS },
    modules: Object.fromEntries(['SETUP.BAZ', 'FOGOPS.BAZ'].map(name =>
      [name, [seed, home.built].map(image => basicBytes(image, name))])) } : {}),
  nonresidentINFO: { before: basicBytes(seed, 'INFO.BAZ'), after: basicBytes(home.built, 'INFO.BAZ') },
  native: native.metrics, candidates,
};
if (acceptedBuild) report.acceptedBuild = { name: args[1], ...acceptedBuild };
fs.writeFileSync(path.join(out, 'BUILD.json'), JSON.stringify(report, null, 2) + '\n');
console.log(JSON.stringify(candidates.map(({ files, ...summary }) => summary), null, 2));

