// Builds FOG.CFG variants for the THMLOAD theme-scan check and writes them into copies of a HOME disk.
// usage: node make-fixtures.cjs <HOME.DSK> <outPrefix>   -> <outPrefix>-A.DSK (active theme 7, invalid/missing records) and <outPrefix>-B.DSK (factory source: active theme 1 = Blue Sky with a saved override)
const fs=require('fs'),cp=require('child_process');
const DEC=process.env.COLORFOG_DECB+'.exe';const [home,out]=process.argv.slice(2);
const tmp=out+'-cfg.bin';
cp.execFileSync(DEC,['copy','-b','-r',home+',FOG.CFG',tmp]);
const base=fs.readFileSync(tmp);
function variant(name,fn){
  const b=Buffer.from(base);fn(b);const t=out+'-'+name+'.cfg';fs.writeFileSync(t,b.slice(0,21*32));   // 21 records: slot 12 (record 22) is missing
  const d=out+'-'+name+'.DSK';fs.copyFileSync(home,d);
  try{cp.execFileSync(DEC,['kill',d+',FOG.CFG'])}catch(e){}
  cp.execFileSync(DEC,['copy','-0','-a','-r',t,d+',FOG.CFG']);
  const chk=out+'-'+name+'.chk';cp.execFileSync(DEC,['copy','-b','-r',d+',FOG.CFG',chk]);
  const back=fs.readFileSync(chk);if(Buffer.compare(back.slice(0,21*32),fs.readFileSync(t))!==0)throw new Error('CFG round trip differs '+name+' '+back.length);
  console.log(name,'written',back.length,'bytes');
}
const rec=n=>(n-1)*32;
variant('A',b=>{
  b[rec(16)+4]=0x41;            // slot 6: shade > 63 -> record rejected (built-in Navy)
  b[rec(17)+3]=0x99;            // slot 7: bad signature -> built-in Rose
  b[rec(19)+15+2]=0x22;         // slot 9: quote in the name -> colours kept, name stays "User 1"
  b[rec(20)+4+6]=0x0A;          // slot 10: colour role 10 -> record rejected (Blue Sky colours, "User 2")
});                              // slot 12 absent -> Blue Sky colours, "User 4"
variant('B',b=>{
  b[rec(1)+5]=0x01;             // active theme P = 1 (slot 2, Blue Sky): THEME reads its factory-source record
  b[rec(12)+4]=0x2C;            // saved override of slot 2
  b[rec(12)+10]=0x03;
});
