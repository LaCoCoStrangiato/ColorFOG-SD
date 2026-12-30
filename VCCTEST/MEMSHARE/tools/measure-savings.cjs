// Measures the tokenized size effect of each MEMSHARE change (C1 vertical menu, C4 shared wait-for-key) alone and combined
// against the accepted MEMLOCAL source (109c322), using decb.
// Usage: MS_SCRATCH=<scratch dir> node measure-savings.cjs   (run from the project root; needs decb on PATH)
const fs=require('fs'),cp=require('child_process'),path=require('path');
const D=process.env.MS_SCRATCH||require('os').tmpdir();
const base=cp.execFileSync('git',['show',process.env.MS_BASE||'109c322:SRC512/FOG.BAZ'],{maxBuffer:1e7}).toString('latin1');
function sz(t,tag){const f=path.join(D,'m_'+tag+'.txt'),o=path.join(D,'m_'+tag+'.tok');fs.writeFileSync(f,t,'latin1');try{fs.unlinkSync(o)}catch(e){}cp.execFileSync('decb',['copy','-t','-r',f,o]);return fs.statSync(o).size;}
function rep(t,a,b){const c=t.split(a).length-1;if(c!==1)throw new Error('count '+c+' for '+a.slice(0,80));return t.split(a).join(b);}
const T={};
// C1: the two direction tests keep their original shape (and idle-poll cost); the move, wrap and skip loop are shared through N (-1 up, +1 down).
T.C1=t=>{
 t=rep(t,':TY=INT(FNY(JOYSTK(J+1))/15)*15:GOTO521',':TY=INT(FNY(JOYSTK(J+1))/15)*15:N=1:GOTO520');
 t=rep(t,'IFK$="^"ORJY<TY THENTY=JY:T=S:S=S-1:EXEC43345ELSE520\n516 IFS<1THENS=9\n518 IFM$(S)=" "ORFNM(S)=8THENS=S-1:GOTO516ELSE510\n520 IFK$=CHR$(10)ORJY>TY THENTY=JY:T=S:S=S+1:EXEC43345ELSE525\n521 IFS>9THENS=1\n522 IFM$(S)=" "ORFNM(S)=8THENS=S+1:GOTO521ELSE510\n',
 'IFK$="^"ORJY<TY THENN=-1:GOTO518\n516 IFK$=CHR$(10)ORJY>TY THENN=1ELSE525\n518 TY=JY:T=S:S=S+N:EXEC43345\n520 IFS<1THENS=9ELSEIFS>9THENS=1\n521 IFM$(S)=" "ORFNM(S)=8THENS=S+N:GOTO520ELSE510\n');
 return t;};
// C4: the identical wait loop at lines 815 and 1022 becomes one subroutine at 1022.
T.C4=t=>{
 t=rep(t,'815 IFINKEY$=""ANDBUTTON(B)=0ANDBUTTON(B+1)=0THEN815ELSEHCOLORTC,14','815 GOSUB1022:HCOLORTC,14');
 t=rep(t,'T3$="Press a key":GOSUB10:K$=INKEY$\n1022 IFINKEY$=""ANDBUTTON(B)=0ANDBUTTON(B+1)=0THEN1022ELSES=0:GOTO790','T3$="Press a key":GOSUB10:K$=INKEY$:GOSUB1022:S=0:GOTO790\n1022 IFINKEY$=""ANDBUTTON(B)=0ANDBUTTON(B+1)=0THEN1022ELSERETURN');
 return t;};
module.exports={base,sz,rep,T,D};
if(require.main===module){const B=sz(base,'base');console.log('base',B);
 for(const k of Object.keys(T))console.log(k,'alone',sz(T[k](base),k)-B);
 let c=base;for(const k of Object.keys(T))c=T[k](c);console.log('combined',sz(c,'all')-B,'->',sz(c,'all'));}
