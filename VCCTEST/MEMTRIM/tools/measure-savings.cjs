// Measures the tokenized size effect of each MEMTRIM proposal alone and combined against the accepted CFSDX source (2230199), using decb.
// Usage (project root): COLORFOG_DECB=<decb> node VCCTEST/MEMTRIM/tools/measure-savings.cjs
const fs=require('fs'),cp=require('child_process'),path=require('path'),os=require('os');
const DECB=process.env.COLORFOG_DECB||'decb';
const W=fs.mkdtempSync(path.join(os.tmpdir(),'memtrim-'));
const base=cp.execFileSync('git',['show','2230199:SRC512/FOG.BAZ'],{maxBuffer:1e7}).toString('latin1');
let k=0;function sz(t){const f=path.join(W,'t'+k+'.txt'),o=path.join(W,'t'+(k++)+'.tok');fs.writeFileSync(f,t,'latin1');cp.execFileSync(DECB,['copy','-t','-r',f,o]);return fs.statSync(o).size-3;}
function apply(t,edits){const L=t.split('\n');for(const e of edits){
 if(e[0]==='new'){const i=L.findIndex(l=>{const m=/^(\d+) /.exec(l);return m&&+m[1]>e[1]});if(i<0)L.push(e[1]+' '+e[2]);else L.splice(i,0,e[1]+' '+e[2]);continue;}
 const [n,a,b]=e;const i=L.findIndex(l=>l.startsWith(n+' '));if(i<0)throw new Error('no line '+n);const c=L[i].split(a).length-1;if(c!==1)throw new Error('line '+n+' count '+c+' '+a);L[i]=L[i].split(a).join(b);}return L.join('\n');}
const E=require('./items.cjs');
const B=sz(base);console.log('base payload (scratch tokenization)',B);
let sum=0,all=[];
for(const [n,e,inc] of E.items){const d=sz(apply(base,e))-B;console.log(String(d).padStart(5),n,inc?'':'(variant, not combined)');if(inc){sum+=d;all.push(...e);}}
console.log('sum of included items',sum,' combined',sz(apply(base,all))-B);
if(process.env.WRITE){fs.writeFileSync(process.env.WRITE,apply(base,all),'latin1');}
