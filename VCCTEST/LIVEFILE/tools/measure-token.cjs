// Measures the tokenized size of the LIVEFILE change (line 73 filter + line 2 marker) against the accepted MEMSHARE source (08dc4df), using decb.
// Usage: node measure-token.cjs [scratch dir]   (run from the project root; needs decb on PATH)
const fs=require('fs'),cp=require('child_process'),path=require('path'),os=require('os');
const D=process.argv[2]||fs.mkdtempSync(path.join(os.tmpdir(),'lf-'));
const base=cp.execFileSync('git',['show','08dc4df:SRC512/FOG.BAZ'],{maxBuffer:1e7}).toString('latin1');
const cur=fs.readFileSync('SRC512/FOG.BAZ','latin1');
function sz(t,tag){const f=path.join(D,'m_'+tag+'.txt'),o=path.join(D,'m_'+tag+'.tok');fs.writeFileSync(f,t,'latin1');try{fs.unlinkSync(o)}catch(e){}cp.execFileSync('decb',['copy','-t','-r',f,o]);return fs.statSync(o).size;}
const b=sz(base,'base'),c=sz(cur,'cur');
console.log('MEMSHARE FOG.BAZ tokenized (raw, no disk header):',b);
console.log('LIVEFILE FOG.BAZ tokenized:',c);
console.log('difference:',c-b,'bytes');
