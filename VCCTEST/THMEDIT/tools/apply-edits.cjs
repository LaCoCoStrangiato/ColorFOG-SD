// THMEDIT source edits. Regenerates SRC512/THEME.BAZ from the accepted THMLOAD commit d89b20d (SETUP.BAZ is unchanged).
// Usage (repository root): node VCCTEST/THMEDIT/tools/apply-edits.cjs
const fs=require('fs'),cp=require('child_process');
const BASE='d89b20d';
function load(f){return cp.execSync('git show '+BASE+':SRC512/'+f,{maxBuffer:1<<26}).toString('latin1').replace(/\r\n/g,'\n').split('\n')}
function mk(L){
  const idx=n=>L.findIndex(l=>l.startsWith(n+' '));
  const once=(s,a)=>{const p=s.split(a).length-1;if(p!==1)throw new Error('anchor x'+p+': '+a)};
  return {
    sub(n,a,b){const i=idx(n);if(i<0)throw new Error('no line '+n);once(L[i],a);L[i]=L[i].split(a).join(b)},
    set(n,t){const i=idx(n);if(i<0)throw new Error('no line '+n);L[i]=n+' '+t},
    add(n,t){if(idx(n)>=0)throw new Error('line exists '+n);const i=L.findIndex(l=>{const m=/^(\d+) /.exec(l);return m&&+m[1]>n});L.splice(i<0?L.length-1:i,0,n+' '+t)}
  }}
const L=load('THEME.BAZ'),e=mk(L);
e.sub(2,'THEME-261220.9','THEME-261220.10');
// Apply/Save button: drawn with the Colors button in 38 (greyed while editing), so every redraw path keeps both in step
e.set(28,'GOSUB38');
e.set(38,'HCOLOR TT-(TT-8)*ES,11:HPRINT(28,10),"Colors":HCOLOR TT,11:HPRINT(28,12),MID$("Apply Save  ",1-6*(ES<>0),6):RETURN');
// dim the selection labels when an edit session opens (the selected label keeps its colour); Save and Cancel redraw them through 830/833
e.sub(641,'IFS=1THENK$="H":GOTO664','IFS=1THENHCOLOR8,14:GOSUB833:K$="H":GOTO664');
// Help opened during an edit session redraws the grid in 385; the labels are dimmed again afterwards
e.sub(385,':GOSUB830:SW=0:GOSUB20',':GOSUB830:SW=0:GOSUB20:IFES THENHCOLOR8,14:GOSUB833');
// the swatch redraw also blanks columns 15-16 of the name field, so a cancelled name editor leaves no residue (same pixels as before otherwise)
e.sub(26,'HPRINT(17,13),LEFT$(F$(SN)+"          ",10)','HPRINT(15,13),"  "+LEFT$(F$(SN)+"          ",10)');
// confirmation wording follows the button label; S selects Save
e.set(652,'GOSUB10:T2$="Save "+F$(TN)+"?":GOSUB15:M$(1)="Save":M$(2)="Cancel":MK$="SC":M=2:S=1:GOSUB750:IF S<>1 THENGOSUB19:GOTO660ELSE653');
// every Cancel entry goes through 910: in an edit session it discards the pending changes, otherwise it leaves THEME as before
e.sub(655,'THEN900','THEN910');
e.sub(671,'THEN900','THEN910');
e.sub(683,'GOTO900ELSEIFBUTTON(B)=0','GOTO910ELSEIFBUTTON(B)=0');
e.sub(684,'GOTO900ELSEIFCY>=80','GOTO910ELSEIFCY>=80');
e.add(910,'IFES=0THEN900ELSEES=0:GOSUB14:HCOLORTC,14:GOSUB833:GOSUB630:GOTO660');
// keyboard legend: no Apply/Cancel text; the row 6 is cleared here, which also clears the field label when a field edit ends
e.set(660,'EA=0:HCOLORTC,14:HPRINT(10,4),"-=<Theme Editor>=-":HPRINT(19,5),"- keyboard controls":HPRINT(1,6),STRING$(38,32):HCOLORMC:HPRINT(1,5),"H D L   T M S P B ":HCOLORTC:GOTO663');
// field label moves from row 4 to row 6 (the title stays); the key hints move to the right of "Now:" on row 5
e.set(667,'HCOLORTC,14:HPRINT(1,6),LEFT$(P$+STRING$(38,32),38):HPRINT(1,5),"Now:       UP/DOWN SHIFT ENTER BREAK  ":GOSUB673');
// the title is never overwritten now; rows 5-6 are cleared by 902
e.set(901,'HCOLORTC,14');
fs.writeFileSync('SRC512/THEME.BAZ',L.join('\n'),'latin1');
console.log('edits applied');
