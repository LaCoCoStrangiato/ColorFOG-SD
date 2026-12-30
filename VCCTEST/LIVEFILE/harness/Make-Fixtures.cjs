// Test-only: builds the two disposable DECB fixture images for LIVEFILES with ToolShed decb.
// Usage: node Make-Fixtures.cjs <out dir>
//  MIXED.DSK : 50 one-granule files D01..D50.TXT written in order (so directory slot = number), then
//              slots 1,2 (before), 5 (between), 9-16 (an entire directory sector), 20, 30, 31 and 49 killed.
//              35 live files: two pages. Killed entries keep their $00 first byte on disk (decb kill).
//  EMPTY.DSK : 16 files, all killed (two full directory sectors of deleted entries, then $FF).
const fs=require('fs'),cp=require('child_process'),path=require('path'),os=require('os');
const out=process.argv[2];fs.mkdirSync(out,{recursive:true});
const tmp=fs.mkdtempSync(path.join(os.tmpdir(),'lfix-'));
const decb=(...a)=>cp.execFileSync('decb',a,{stdio:['ignore','pipe','pipe']}).toString();
function make(name,count,killed){
  const img=path.join(out,name);try{fs.unlinkSync(img)}catch(e){}
  decb('dskini',img);
  for(let i=1;i<=count;i++){const n='D'+String(i).padStart(2,'0');const f=path.join(tmp,n+'.TXT');fs.writeFileSync(f,`source ${n} contents\r`,'ascii');decb('copy','-a','-2',f,`${img},${n}.TXT`);}
  for(const i of killed)decb('kill',`${img},D${String(i).padStart(2,'0')}.TXT`);
  return img;
}
const mixedKill=[1,2,5,9,10,11,12,13,14,15,16,20,30,31,49];
make('MIXED.DSK',50,mixedKill);
make('EMPTY.DSK',16,Array.from({length:16},(_,i)=>i+1));
console.log('MIXED killed',mixedKill.join(','));
