// DRAWLEAN source edits. Regenerates SRC512/SETUP.BAZ and SRC512/THEME.BAZ from the accepted THEMEMOV commit 5c798c2.
// Usage (repository root): node VCCTEST/DRAWLEAN/tools/apply-edits.cjs
const fs=require('fs'),cp=require('child_process');
function load(f){return cp.execSync('git show 5c798c2:SRC512/'+f,{maxBuffer:1<<26}).toString('latin1').replace(/\r\n/g,'\n').split('\n')}
function mk(L){
  const idx=n=>L.findIndex(l=>l.startsWith(n+' '));
  const once=(s,a)=>{const p=s.split(a).length-1;if(p!==1)throw new Error('anchor x'+p+': '+a)};
  return {
    sub(n,a,b){const i=idx(n);if(i<0)throw new Error('no line '+n);once(L[i],a);L[i]=L[i].split(a).join(b)},
    del(n){const i=idx(n);if(i<0)throw new Error('no line '+n);L.splice(i,1)},
    add(n,t){if(idx(n)>=0)throw new Error('line exists '+n);const i=L.findIndex(l=>{const m=/^(\d+) /.exec(l);return m&&+m[1]>n});L.splice(i<0?L.length-1:i,0,n+' '+t)}
  }}
function save(f,L){fs.writeFileSync('SRC512/'+f,L.join('\n'),'latin1')}
// ---------------- SETUP ----------------
{const L=load('SETUP.BAZ'),e=mk(L);
 e.sub(2,'SETUP-261220.4','SETUP-261220.5');
 // F1: first dispatch target (key code 103) opens Help (line 300) instead of doing nothing
 e.sub(130,'ONINSTR(C$,K$)GOTO130,500,','ONINSTR(C$,K$)GOTO300,500,');
 // 3a: line 100 split; the cold-start and Colors-return path (972) has already cleared the screen at 934 and enters at 101
 e.sub(100,'HCLS14:T=14:','T=14:');
 {const i=L.findIndex(l=>l.startsWith('100 '));L.splice(i,0,'100 HCLS14');L[i+1]=L[i+1].replace(/^100 /,'101 ')}
 e.sub(972,'GOTO100','GOTO101');
 // 8: the pointer background is captured by line 85 before the first use
 e.sub(120,'HGET(CX-6,CY)-(CX,CY+4),1:','');
 // 3b: line 100 clears the whole screen; the rows 4-6 clear and HCOLOR before it were redundant
 e.sub(953,':HCOLORTC,14:FORL=4TO6:HPRINT(1,L),CL$:NEXT','');
 // 5: popup artwork depends on MC and BC only (pixel indices), not on the desktop shade
 e.sub(962,'OR(LPEEK(432717+T)<>U(T+1))','');
 // 9: unreachable (and its target 878 no longer exists in SETUP)
 e.del(1190);
 // 3c: the rows 8-15 clear after line 100's HCLS14 is redundant; DRAWLEAN_3C=move relocates it to 390 (used only if the Help return needs it)
 e.sub(800,'FORL=8TO15:HPRINT(1,L),CL$:NEXT:','');
 if(process.env.DRAWLEAN_3C==='move') e.sub(390,'HCLS:POKE&HE6E2,32:RETURN','HCLS:POKE&HE6E2,32:FORL=8TO15:HPRINT(1,L),CL$:NEXT:RETURN');
 save('SETUP.BAZ',L);}
// ---------------- THEME ----------------
{const L=load('THEME.BAZ'),e=mk(L);
 e.sub(2,'THEME-261220.6','THEME-261220.7');
 // 1: keep the swatch frame across selection changes (385 and 1005 still reset SW)
 e.sub(630,'GOSUB19:SW=0:GOSUB20','GOSUB19:GOSUB20');
 // 1a: blank the name field only; 630 repaints the name
 e.sub(656,':HPRINT(16,13),LEFT$(NM$+"          ",10):GOTO625',':GOTO625');
 // 2: shade registers are written only when a shade field changes
 e.sub(40,'D=3*(1-MM):PALETTE10,U(D):PALETTE11,U(D+1):PALETTE12,U(D+2):IF EI=9','IF EI=9');
 e.sub(40,'ELSE GOSUB38','ELSE D=3*(1-MM):PALETTE10,U(D):PALETTE11,U(D+1):PALETTE12,U(D+2):GOSUB38');
 // 6: at launch 834 has just drawn the first grid row, so rows 2 and 3 only are pasted
 e.sub(830,'HCOLORTC,14:FORN=1TO3:','N=1\n831 HCOLORTC,14:FORN=N TO3:');
 e.sub(621,'GOSUB834:GOSUB830:','GOSUB834:N=2:GOSUB831:');
 save('THEME.BAZ',L);}
console.log('edits applied');
