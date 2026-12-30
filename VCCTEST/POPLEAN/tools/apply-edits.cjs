// POPLEAN source edits. Regenerates SRC512/SETUP.BAZ and SRC512/THEME.BAZ from the accepted DRAWLEAN commit 44f1734.
// Usage (repository root): node VCCTEST/POPLEAN/tools/apply-edits.cjs
const fs=require('fs'),cp=require('child_process');
const BASE='44f1734';
function load(f){return cp.execSync('git show '+BASE+':SRC512/'+f,{maxBuffer:1<<26}).toString('latin1').replace(/\r\n/g,'\n').split('\n')}
function mk(L){
  const idx=n=>L.findIndex(l=>l.startsWith(n+' '));
  const once=(s,a)=>{const p=s.split(a).length-1;if(p!==1)throw new Error('anchor x'+p+': '+a)};
  return {
    sub(n,a,b){const i=idx(n);if(i<0)throw new Error('no line '+n);once(L[i],a);L[i]=L[i].split(a).join(b)},
    set(n,t){const i=idx(n);if(i<0)throw new Error('no line '+n);L[i]=n+' '+t},
    del(n){const i=idx(n);if(i<0)throw new Error('no line '+n);L.splice(i,1)}
  }}
function save(f,L){fs.writeFileSync('SRC512/'+f,L.join('\n'),'latin1')}
// ---------------- SETUP ----------------
{const L=load('SETUP.BAZ'),e=mk(L);
 e.sub(2,'SETUP-261220.5','SETUP-261220.6');
 // popup templates: one shared routine. R (from 962) is 0 shade only (routine skipped), 1 MC only (HPUT the existing artwork), 2-3 BC changed (HPRINT background + HDRAW shadow).
 // Both paths then HLINE the MC border and HGET it back. HDRAW's C command persists, so each string ends with C=MC; before the HLINE.
 e.set(840,'GOSUB19:HCOLORMC,BC:IFR>1THENHCLS14:FORL=1TO9:HPRINT(3,L+5),"       ":NEXT:HDRAW"BM21,44C=BC;D78R2U78LR60D2L2ND75L58DR60D73NL58D2L59BM23,123C0NR60DR60U78RD78C=MC;"ELSEHPUT(21,44)-(85,124),3,PSET');
 e.set(841,'HLINE(22,45)-(81,121),PSET,B:HGET(21,44)-(85,124),3');
 e.set(842,'IFR>1THENFORL=9TO12:HPRINT(12,L),LEFT$(CL$,23):NEXT:HDRAW"BM96,71C=BC;ND35R183ND35UL183U2R183DLBM277,104C=BC;L179UR179BD3RL181RBDC0DNR183UR183U37LD36C=MC;"ELSEHPUT(96,68)-(281,108),2,PSET');
 e.set(843,'HLINE(97,69)-(278,105),PSET,B:HGET(96,68)-(281,108),2:GOTO16');
 e.sub(962,'R=(MC<>U(8))OR(BC<>U(10))','R=-(MC<>U(8))-2*(BC<>U(10))');
 e.sub(626,'THENMC=ASC(MID$(U$,9,1))','THENR=2:MC=ASC(MID$(U$,9,1))');
 // loading message
 e.sub(608,'HPRINT(10,5),"Loading Theme Editor"','HPRINT(13,5),"Loading Themes..."');
 save('SETUP.BAZ',L);}
// ---------------- THEME ----------------
{const L=load('THEME.BAZ'),e=mk(L);
 e.sub(2,'THEME-261220.7','THEME-261220.8');
 // Colors button: theme text colour when available, grey (8) while an edit session is open; no contrast guard
 e.set(38,'HCOLOR TT-(TT-8)*ES,11:HPRINT(28,10),"Colors":RETURN');
 // grey the button as soon as an edit session starts (Save redraws it through 659 > 630 > 20 > 28 > 38)
 e.sub(665,'EA=1:ES=1:','EA=1:ES=1:GOSUB38:');
 save('THEME.BAZ',L);}
console.log('edits applied');
