// Measures the tokenized size effect of each MEMLOCAL change (B1-B6) alone and in sequence against the MEMTIDY source (f61ae40), using decb.
// Usage: ML_SCRATCH=<scratch dir> node measure-savings.cjs   (run from the project root; needs decb on PATH)
const fs=require('fs'),cp=require('child_process'),path=require('path');
const D=process.env.ML_SCRATCH||require('os').tmpdir();
const base=require('child_process').execFileSync('git',['show',process.env.ML_BASE||'f61ae40:SRC512/FOG.BAZ'],{maxBuffer:1e7}).toString('latin1');
function sz(t,tag){const f=path.join(D,'t_'+tag+'.txt'),o=path.join(D,'t_'+tag+'.tok');fs.writeFileSync(f,t,'latin1');try{fs.unlinkSync(o)}catch(e){}cp.execFileSync('decb',['copy','-t','-r',f,o]);return fs.statSync(o).size;}
function rep(t,a,b,n=1){const c=t.split(a).length-1;if(c!==n)throw new Error('count '+c+' (want '+n+') for '+a.slice(0,70));return t.split(a).join(b);}
const T={};
T.B1=t=>{
 t=rep(t,'270 X=INT(V/2)*3+10:Y=(V AND1)+2:IFV=DN THENHCOLORMC,SC ELSEHCOLORSC,MC','270 IFV=DN THENHCOLORMC,SC ELSEHCOLORSC,MC');
 t=rep(t,'271 HPRINT(X,Y),B$(V):','271 X=INT(V/2)*3+10:Y=(V AND1)+2:HPRINT(X,Y),B$(V):');
 t=rep(t,'275 X=INT(V/2)*3+10:Y=(V AND1)+2:HCOLORMC,SC:GOTO271','275 HCOLORMC,SC:GOTO271');return t;};
T.B2=t=>{
 t=rep(t,'F$(R)+LEFT$("            ",14-LEN(F$(R)))','F$(R)+LEFT$(CL$,14-LEN(F$(R)))');
 t=rep(t,'HPRINT(3,6),"              ":IFFC=0','HPRINT(3,6),LEFT$(CL$,14):IFFC=0');
 t=rep(t,'HPRINT(3,6),"              "\n1017','HPRINT(3,6),LEFT$(CL$,14)\n1017');
 t=rep(t,'MID$(M$,L+1,1)+"              ",12)','MID$(M$,L+1,1)+CL$,12)');return t;};
T.B3=t=>{
 t=rep(t,'16 POKE57556,116:POKE58275,116:POKE58635,116:RETURN','16 N=116:GOTO18\n18 POKE57556,N:POKE58275,N:POKE58635,N:RETURN');
 t=rep(t,'19 POKE57556,119:POKE58275,119:POKE58635,119:RETURN','19 N=119:GOTO18');return t;};
T.B4=t=>rep(t,'T$="SETUP":GOSUB308:POKEGL,(PEEK(GL)AND192)+2:GOSUB948:GOTO1201','T$="SETUP":GOSUB308:GOSUB948:GOTO1200');
T.B5=t=>{let n=0;
 t=t.replace(/IF(FS|FC|ND|W)>0THEN/g,(m,v)=>{n++;return 'IF'+v+' THEN';});
 t=rep(t,'AND128)<>0THENEC=20','AND128)THENEC=20');t=rep(t,'IFPEEK(32736)<>0THENEC=20','IFPEEK(32736)THENEC=20');t=rep(t,'IF(PEEK(Z)AND16)<>0THEN255','IF(PEEK(Z)AND16)THEN255');
 if(n!==10)throw new Error('B5 n='+n);return t;};
T.B6=t=>rep(t,'R=FNS(L)-OF:R=-R*(R>0ANDR<25):FA(R,0)=4:NEXT','R=FNS(L)-OF:FA(-R*(R>0ANDR<25),0)=4:NEXT');
module.exports={base,sz,rep,T,D};
if(require.main===module){
 const B=sz(base,'base');console.log('base',B);
 let tot=0;for(const k of Object.keys(T)){const s=sz(T[k](base),k);console.log(k,s-B);}
 let cur=base,prev=B;for(const k of Object.keys(T)){cur=T[k](cur);const s=sz(cur,'c'+k);console.log('cum',k,s-prev,'->',s-B);prev=s;}
 fs.writeFileSync(path.join(D,'combined.txt'),cur,'latin1');
}
