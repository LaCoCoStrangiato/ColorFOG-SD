const {readDisk,hash}=require('../../../SRC512/diskcheck.cjs'); // run from the project root
const a=readDisk('VCCTEST/MEMLEAN/MEMLEAN.DSK'),b=readDisk('VCCTEST/CFSDX/CFSDX.DSK');
const names=new Set([...Object.keys(a.files),...Object.keys(b.files)]);
for(const n of [...names].sort()){
 const x=a.files[n],y=b.files[n];
 if(!x||!y){console.log(n.padEnd(12),x?'only MEMLEAN':'only CFSDX',(x||y).payload.length);continue}
 const same=x.payload.equals(y.payload);
 console.log(n.padEnd(12),same?'identical':'DIFF',x.payload.length,y.payload.length,x.payload.length-y.payload.length?'':'', hash(y.payload).slice(0,12));
}
const s=a.files['SDCX.BIN'],c=b.files['CFSDX.BIN'];
console.log('SDCX vs CFSDX payload equal',s.payload.equals(c.payload),hash(s.payload),hash(c.payload),'type',s.type,c.type,'ascii',s.ascii,c.ascii,'gran',s.granules,c.granules);
console.log('free',a.freeGranules,a.freeBytes,b.freeGranules,b.freeBytes);
// loader diff
const L=a.files['FOG.BAS'].payload,M=b.files['FOG.BAS'].payload;
let d=[];for(let i=0;i<Math.min(L.length,M.length);i++)if(L[i]!==M[i])d.push(i);
console.log('FOG.BAS',L.length,M.length,'first diffs',d.slice(0,8),d.length);
