// MEMTRIM proposals: [name, edits, included in the combined candidate]
const S1='F$(1)="no disk":FA(1,1)=6:FA(1,2)=6:FORN=2TO24:F$(N)=" ":NEXT:IFPEEK(230)';
const q9=['"Execute"," ","Copy   ","Move   "," ","Rename ","Kill   "," ","Info   "'];
exports.items=[
['E1 blank-directory init shared (77/78/1016)',[['new',77,'FA(1,1)=6:FA(1,2)=6:FORN=2TO24:F$(N)=" ":NEXT:RETURN'],
  [78,'FA(1,0)=2:FA(1,1)=6:FA(1,2)=6:FORN=2TO24:F$(N)=" ":NEXT:RETURN','FA(1,0)=2:GOTO77'],
  [1016,S1,'F$(1)="no disk":GOSUB77:IFPEEK(230)']],1],
['E2 menu captions DATA/READ with RESTORE (504-506), all quoted (DATA at line 506)',[
  [504,'M$(1)="Execute":M$(2)=" ":M$(3)="Copy   ":M$(4)="Move   "','RESTORE:FORN=1TO9:READM$(N):NEXT'],
  [505,'M$(5)=" ":M$(6)="Rename ":M$(7)="Kill   ":M$(8)=" ":M$(9)="Info   ":GOSUB550','GOSUB550'],
  ['new',506,'DATA'+q9[0]]],0],
['E2v captions, unquoted where safe',[
  [504,'M$(1)="Execute":M$(2)=" ":M$(3)="Copy   ":M$(4)="Move   "','RESTORE:FORN=1TO9:READM$(N):NEXT'],
  [505,'M$(5)=" ":M$(6)="Rename ":M$(7)="Kill   ":M$(8)=" ":M$(9)="Info   ":GOSUB550','GOSUB550'],
  ['new',506,'DATA Execute," ",Copy   ,Move   ," ",Rename ,Kill   ," ",Info   ']],0],
['E2L captions DATA appended to line 3 (RESTORE-to-DATA scan stays at the program start), quoted only where needed',[
  [504,'M$(1)="Execute":M$(2)=" ":M$(3)="Copy   ":M$(4)="Move   "','RESTORE:FORN=1TO9:READM$(N):NEXT'],
  [505,'M$(5)=" ":M$(6)="Rename ":M$(7)="Kill   ":M$(8)=" ":M$(9)="Info   ":GOSUB550','GOSUB550'],
  [3,'<>4THEN9','<>4THEN9:DATA Execute," ",Copy   ,Move   ," ",Rename ,Kill   ," ","Info   "']],1],
['E3 selected-count text (310): MID$ form',[[310,'T$=STR$(FS)+" files selected":IFFS=1THENT$=LEFT$(T$,7)+RIGHT$(T$,9)','T$=STR$(FS)+" file"+MID$("s selected",1-(FS=1))']],1],
['E3v selected-count text: LEFT$ form',[[310,'T$=STR$(FS)+" files selected":IFFS=1THENT$=LEFT$(T$,7)+RIGHT$(T$,9)','T$=STR$(FS)+" file"+LEFT$("s",-(FS>1))+" selected"']],0],
['E4 menu quantization: drop final multiplication (505/515/750/760)',[
  [505,'TY=INT(FNY(JOYSTK(J+1))/15)*15','TY=INT(FNY(JOYSTK(J+1))/15)'],
  [515,'JY=INT(FNY(JOYSTK(J+1))/15)*15','JY=INT(FNY(JOYSTK(J+1))/15)'],
  [750,'TX=INT(FNX(JOYSTK(J))/16)*16','TX=INT(FNX(JOYSTK(J))/16)'],
  [760,'JX=INT(FNX(JOYSTK(J))/16)*16','JX=INT(FNX(JOYSTK(J))/16)']],1],
['E4v as E4 and INT(JOYSTK/5) for FNY(JOYSTK)/15 (identical value)',[
  [505,'TY=INT(FNY(JOYSTK(J+1))/15)*15','TY=INT(JOYSTK(J+1)/5)'],
  [515,'JY=INT(FNY(JOYSTK(J+1))/15)*15','JY=INT(JOYSTK(J+1)/5)'],
  [750,'TX=INT(FNX(JOYSTK(J))/16)*16','TX=INT(FNX(JOYSTK(J))/16)'],
  [760,'JX=INT(FNX(JOYSTK(J))/16)*16','JX=INT(FNX(JOYSTK(J))/16)']],0],
['E5 shared POKEGL routine (876/1156/1157/1200, M carries the offset)',[
  ['new',1199,'POKEGL,(PEEK(GL)AND192)+M:RETURN'],
  [876,'POKEGL,(PEEK(GL)AND192)+M:GOSUB948','GOSUB1199:GOSUB948'],
  [1156,'POKEGL,(PEEK(GL)AND192)+3+OP:LOAD','M=3+OP:GOSUB1199:LOAD'],
  [1157,'POKEGL,(PEEK(GL)AND192)+1+8*FF:LOAD','M=1+8*FF:GOSUB1199:LOAD'],
  [1200,'POKEGL,(PEEK(GL)AND192)+2','M=2:GOSUB1199']],0],
['E6 shared startup module load (line 7, tail at 1018)',[
  [7,'THENPRINT"SETUP.BAZ":LOAD"SETUP.BAZ",R ELSE','THENT$="SETUP.BAZ":GOTO1018ELSE'],
  [7,'THENPRINT"FOGOPS.BAZ":LOAD"FOGOPS.BAZ",R ELSE','THENT$="FOGOPS.BAZ":GOTO1018ELSE'],
  [7,'THENPRINT"GROUP.BAZ":LOAD"GROUP.BAZ",R ELSE','THENT$="GROUP.BAZ":GOTO1018ELSE'],
  ['new',1018,'PRINTT$:LOADT$,R']],0],
['E7 drop SE; failure is D>3 on return from 83',[
  [34,'SE=0:GOSUB83:IFSE THEN','GOSUB83:IFD>3THEN'],
  [84,'IFD>3THENSE=1:RETURNELSE','IFD>3THENRETURNELSE'],
  [86,'THENCLOSE#2:SE=1:DRIVEDR:RETURN','THENCLOSE#2:D=4:DRIVEDR:RETURN'],
  [600,'N=F:SE=0:GOSUB83','N=F:GOSUB83'],
  [601,'IFSE THEN','IFD>3THEN'],
  [871,'N=F:SE=0:GOSUB83:IFSE THEN601','N=F:GOSUB83:IFD>3THEN601']],1],
];
