// THMLOAD source edits. Regenerates SRC512/THEME.BAZ from the accepted POPLEAN commit 0e2c837 (SETUP.BAZ is unchanged).
// Usage (repository root): node VCCTEST/THMLOAD/tools/apply-edits.cjs
const fs=require('fs'),cp=require('child_process');
const BASE='0e2c837';
function load(f){return cp.execSync('git show '+BASE+':SRC512/'+f,{maxBuffer:1<<26}).toString('latin1').replace(/\r\n/g,'\n').split('\n')}
function mk(L){
  const idx=n=>L.findIndex(l=>l.startsWith(n+' '));
  const once=(s,a)=>{const p=s.split(a).length-1;if(p!==1)throw new Error('anchor x'+p+': '+a)};
  return {
    sub(n,a,b){const i=idx(n);if(i<0)throw new Error('no line '+n);once(L[i],a);L[i]=L[i].split(a).join(b)},
    set(n,t){const i=idx(n);if(i<0)throw new Error('no line '+n);L[i]=n+' '+t},
    del(n){const i=idx(n);if(i<0)throw new Error('no line '+n);L.splice(i,1)},
    add(n,t){if(idx(n)>=0)throw new Error('line exists '+n);const i=L.findIndex(l=>{const m=/^(\d+) /.exec(l);return m&&+m[1]>n});L.splice(i<0?L.length-1:i,0,n+' '+t)}
  }}
function save(f,L){fs.writeFileSync('SRC512/'+f,L.join('\n'),'latin1')}
const L=load('THEME.BAZ'),e=mk(L);
e.sub(2,'THEME-261220.8','THEME-261220.9');
// 1: FOG.CFG is opened once for the whole theme scan (slots 5-12, then the factory source slot when SN<5); the FIELD is bound once.
//    Each record is validated into U() first and only then copied to R() (and its name taken) before the next GET overwrites the FIELD.
e.sub(6,'GOSUB490:GOSUB600:GOTO621','GOSUB490:GOSUB611:GOTO621');
e.del(600);e.del(601);e.del(602);
e.set(603,'FORL=0TO10:R(N-1,L)=U(L):NEXTL:IFN>4THENGOSUB605');
e.set(611,'PRINT"Reading FOG.CFG themes...":OPEN"D",#2,"FOG.CFG",32:FIELD#2,32 AS U$:FORQ=5TO13:N=Q:IFQ>12THENN=SN:IFSN>4THEN616');
e.set(612,'IFQ>12THENPRINT"Reading FOG.CFG source..."');
e.set(613,'IFLOF(2)<N+10THEN616ELSEGET#2,N+10:IFLEFT$(U$,4)<>"CF"+CHR$(1)+CHR$(16+N)THEN616');
e.set(614,'FORL=0TO10:K=ASC(MID$(U$,L+5,1)):IFK>63OR(L>5AND(K>15OR(K>9ANDK<13)))THEN616ELSEU(L)=K:NEXTL');
e.add(615,'GOSUB603');
e.add(616,'NEXTQ:CLOSE#2:RETURN');
e.del(617);
// the recoverable-error window covers the new scan lines (an error there still abandons the scan and goes on to 621)
e.sub(1001,'EL>=611ANDEL<=614','EL>=611ANDEL<=616');
// 2: the four user slots share the built-in Blue Sky colours (they were identical DATA); the names stay
e.set(490,'RESTORE:FORN=0TO7:READF$(N+1):FORL=0TO10:READR(N,L):NEXTL,N:FORN=8TO11:READF$(N+1):FORL=0TO10:R(N,L)=R(1,L):NEXTL,N:RETURN');
e.set(497,'DATAUser 1,User 2,User 3,User 4');
// 3: unreachable
e.del(719);e.del(720);
save('THEME.BAZ',L);
console.log('edits applied');
