// Read-only checks for the project's ordinary 35-track Disk BASIC images.
const fs=require('fs'),assert=require('assert/strict'),crypto=require('crypto');
const {diskFiles}=require('./diskformat.cjs');
const hash=b=>crypto.createHash('sha256').update(b).digest('hex');
function inspect(image){
 assert.equal(image.length,161280,'Expected a 35-track raw image');
 const files=diskFiles(image),fat=image.subarray(17*18*256+256,17*18*256+324),owners=new Map(),entries=[];
 let ended=false;
 for(let n=0;n<72;n++){
  const e=image.subarray((17*18+2)*256+n*32,(17*18+2)*256+(n+1)*32);
  if(e[0]===255){ended=true;continue;}if(e[0]===0)continue;
  assert(!ended,'Active directory entry after end marker');
  const name=e.subarray(0,8).toString('ascii').trimEnd()+'.'+e.subarray(8,11).toString('ascii').trimEnd(),chain=[];
  let g=e[13];
  for(;;){assert(g<68&&!owners.has(g),'Loop/cross-link at granule '+g);owners.set(g,name);chain.push(g);const next=fat[g];if(next>=193&&next<=201)break;assert(next<68,'Invalid FAT link');g=next;}
  const f=files[name];assert(f,'Directory/payload disagreement');assert.equal(chain.length,f.granules);
  entries.push({name,slot:n,type:f.type,ascii:f.ascii,bytes:f.payload.length,granules:chain.length,chain,sha256:hash(f.payload)});
 }
 for(let g=0;g<68;g++)assert.equal(owners.has(g),fat[g]!==255,'Orphan allocation at granule '+g);
 assert.equal(entries.length,Object.keys(files).length);
 const freeGranules=68-owners.size;
 return {files,entries,freeGranules,freeBytes:freeGranules*2304,freeDirectorySlots:72-entries.length,sha256:hash(image)};
}
function readDisk(file){return inspect(fs.readFileSync(file));}
module.exports={inspect,readDisk,hash};
