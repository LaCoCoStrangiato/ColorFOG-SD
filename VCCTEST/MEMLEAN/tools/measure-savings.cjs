// Measures the tokenized size effect of each MEMLEAN change alone and combined against the accepted UTLHOME source (2187021), using decb.
// Usage (project root): COLORFOG_DECB=<decb> node VCCTEST/MEMLEAN/tools/measure-savings.cjs
const fs=require('fs'),cp=require('child_process'),path=require('path'),os=require('os');
const DECB=process.env.COLORFOG_DECB||'decb';
const W=fs.mkdtempSync(path.join(os.tmpdir(),'memlean-'));
const base=cp.execFileSync('git',['show','2187021:SRC512/FOG.BAZ'],{maxBuffer:1e7}).toString('latin1');
let k=0;function sz(t){const f=path.join(W,'t'+k+'.txt'),o=path.join(W,'t'+(k++)+'.tok');fs.writeFileSync(f,t,'latin1');cp.execFileSync(DECB,['copy','-t','-r',f,o]);return fs.statSync(o).size-3;}
function apply(t,edits){const L=t.split('\n');for(const e of edits){
 if(e[0]==='new'){const i=L.findIndex(l=>{const m=/^(\d+) /.exec(l);return m&&+m[1]>e[1]});L.splice(i,0,e[1]+' '+e[2]);continue;}
 const [n,a,b]=e;const i=L.findIndex(l=>l.startsWith(n+' '));if(i<0)throw new Error('no line '+n);const c=L[i].split(a).length-1;if(c!==1)throw new Error('line '+n+' count '+c);L[i]=L[i].split(a).join(b);}return L.join('\n');}
const items=[
['221  drop VAL range tests',[[221,'ORVAL(B$(D))<0ORVAL(B$(D))>3','']]],
['249/260 reuse the 195 tail',[[249,'DN=Q:GOSUB193:DR=Q:GOTO225','D=Q:GOTO195'],[260,'DN=V:GOSUB193:DR=Q:GOTO225','D=V:GOTO195']]],
['79   drop unused empty-directory assignments',[[79,'F$(0)="blank disk":FA(0,2)=6:FA(0,1)=6:','']]],
['980  FNX arithmetic',[[980,'DEFFNX(X)=INT(X*10/2)+6','DEFFNX(X)=X*5+6']]],
['1162 drop F$(0) copy',[[1162,'F$(0)=F$(F-OF):GOSUB27','GOSUB27']]],
['235-242 variable reuse (NV->W, OL$->T$)',[[235,'OL$=B$(V)','T$=B$(V)'],[235,'NV=VAL(M$(S))','W=VAL(M$(S))'],[240,'=NV THENB$(I)=OL$','=W THENB$(I)=T$'],[242,'STR$(NV)','STR$(W)']]],
['300/395/990 shared HDRAW routine (line 26)',[['new',26,'HDRAW"A2;XD$(6);A0":RETURN'],[300,'X=247:HDRAW"A2;XD$(6);A0":PLAYP1$','X=247:GOSUB26:PLAYP1$'],[395,'X=275:HDRAW"A2;XD$(6);A0":T$','X=275:GOSUB26:T$'],[990,'X=303:HDRAW"A2;XD$(6);A0":PLAYP1$','X=303:GOSUB26:PLAYP1$']]],
];
const B=sz(base);console.log('base payload (scratch tokenization)',B);let all=[],sum=0;
for(const [n,e] of items){const d=sz(apply(base,e))-B;sum+=d;all.push(...e);console.log(String(d).padStart(5),n);}
console.log('sum of items',sum,' combined',sz(apply(base,all))-B);
