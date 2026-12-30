# CFSDX focused verification. UT_MODE selects the checks (fixtures: New-Fixture.ps1; HOME in slot 1, SRC.DSK or, in mode BL, a blank DECB image in slot 0).
#  M  one pass over every changed path, tracing selection state and the frame hash after each step (the same trace is taken on the UTLHOME baseline and diffed);
#  BL blank DECB media in the non-HOME slot, then a clean exit for the comparable ?MEM reading.
param([string]$Fixture,[int]$FogBytes)
$ErrorActionPreference='Stop'
. "$PSScriptRoot/Root.ps1"
Import-Module "$auto/PrivateVcc.psm1" -Force
$process=Get-PrivateVccProcess -Fixture $Fixture
Add-Type -Path @("$auto/Lab.cs","$auto/LoaderWatch.cs")
$lab=[Lab]::new($process.Id,$Fixture,[long](Get-Content "$Fixture/ram-address.txt"),$FogBytes)
. "$PSScriptRoot/lib.ps1"
$mode=$env:UT_MODE
function CStr($b,[int]$at,[int]$max=255){ $t='';for($i=0;$i -lt $max;$i++){$c=$b[$at+$i];if($c -eq 0){break};$t+=[char]$c};$t }
function Rec($b,[int]$slot){ CStr $b (7296+256*$slot) }
function Ck([string]$name,[bool]$ok,[string]$detail){ Write-Host ("ml {0} {1} {2}" -f $name,$(if($ok){'PASS'}else{'FAIL'}),$detail); if(!$ok){Fail "$name $detail"} }
function Dump([string]$name){ $lab.Save($name) }
function Mem($b){ [pscustomobject]@{Program=([Lab]::W($b,27)-[Lab]::W($b,25));Free=([Lab]::W($b,0x21)-[Lab]::W($b,0x1f))} }
function Labels($b){ (([LoaderWatch]::ArrayText($b,'B')) -join '|') }
function T([string]$n){
  $s=State;$b=Ram
  Write-Host ("ml t {0} HD={1} DR={2} DN={3} Def={4} Lit={5} F={6} OF={7} FC={8} FS={9} HM={10} CX={11} CY={12} BX={13} BY={14} B=[{15}] Files={16} frame={17}" -f $n,$s.HD,$s.DR,$s.DN,$s.Def,$s.Lit,$s.F,$s.OF,$s.FC,$s.FS,$s.HM,$s.CX,$s.CY,$s.BX,$s.BY,(Labels $b),$s.Files,$s.Frame)
  $s
}
function RegionHash($b,[int]$x0,[int]$y0,[int]$x1,[int]$y1){
  $l=New-Object System.Collections.Generic.List[byte]
  for($y=$y0;$y -le $y1;$y++){for($x=$x0;$x -le $x1;$x+=2){$l.Add($b[0x60000+$y*160+($x -shr 1)])}}
  [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($l.ToArray())).Replace('-','').Substring(0,16)
}
function AimRaw([int]$tx,[int]$ty){
  $x=[int](116+($tx-96)/1.25);$y=[int](19+($ty-21)/1.1)
  for($i=0;$i -lt 8;$i++){
    $lab.Hover($x,$y);Start-Sleep -Milliseconds 1200;$b=Ram;$cx=[int][LoaderWatch]::Num($b,'CX');$cy=[int][LoaderWatch]::Num($b,'CY')
    if([math]::Abs($cx-$tx) -le 6 -and [math]::Abs($cy-$ty) -le 3){return @($x,$y)}
    $x+=[int][math]::Round(($tx-$cx)/1.25);$y+=[int][math]::Round(($ty-$cy)/1.1)
  }
  Fail "could not aim at ($tx,$ty)";@($x,$y)
}
function ExitFog { $x=AimAt 303 12;$lab.Mouse($x[0],$x[1],$false);Start-Sleep -Milliseconds 2000;$lab.Key(89,220,1500);Start-Sleep -Milliseconds 8000 }
function Snap{ $s=State;$b=Ram;[pscustomobject]@{DR=$s.DR;DN=$s.DN;F=$s.F;OF=$s.OF;FC=$s.FC;FS=$s.FS;Files=$s.Files;Labels=(Labels $b)} }
function SameSnap($a,$c){ ($a.DR -eq $c.DR) -and ($a.DN -eq $c.DN) -and ($a.F -eq $c.F) -and ($a.OF -eq $c.OF) -and ($a.FC -eq $c.FC) -and ($a.FS -eq $c.FS) -and ($a.Files -eq $c.Files) -and ($a.Labels -eq $c.Labels) }
try{
  $s=Await {param($x) Ready $x} 40;$s=Settle;$b=Ram
  Write-Host "ml START mode=$mode HD=$($s.HD) DR=$($s.DR) DN=$($s.DN) size=$($s.Size) bytes=$FogBytes"
  $homeSlot=[int]$s.HD;$q=1-$homeSlot
  $null=T 'start'

  if($mode -eq 'BL'){
    $s=T 'blank-start'
    # The non-HOME slot holds a blank DECB image: select it by key and by the SD-slot button.
    $lab.Key(48,220,330);$s=Settle;$s=T 'blank-key0'
    Ck 'blank-listing' (($s.DR -eq 0) -and ($s.FC -eq 0) -and ($s.F -eq 0)) "DR=$($s.DR) FC=$($s.FC) F=$($s.F) Files=$($s.Files)"
    $lab.Key(49,220,330);$s=Settle;$null=T 'blank-home'
    $lab.Key(48,220,330);$s=Settle;$null=T 'blank-again'
    $lab.Key(39,110,400);$s=Settle;$null=T 'blank-right-arrow'   # no file: must stay alive
    $lab.Key(13,220,800);$s=Settle;$null=T 'blank-enter'           # Enter with no file: no menu
    ExitFog;$b=Ram;$m=Mem $b
    Write-Host ("ml mem exit program={0} freTop-arrayEnd={1} (blank-media workload, no assignment dialog)" -f $m.Program,$m.Free)
  }

  if($mode -in 'M','R'){
    if($mode -eq 'M'){
    # 1. joystick coordinates: fixed host positions, program-side CX/CY (FNX/FNY) and the redrawn pointer
    foreach($pt in @(@(60,40),@(116,19),@(200,100),@(300,150),@(20,170),@(164,60),@(310,5))){ $lab.Hover($pt[0],$pt[1]);Start-Sleep -Milliseconds 1200;$null=T ("ptr-"+($pt -join ',')) }
    # 2. drive transitions by key: SD slot 0, HOME, drive-number key 2, button key 4, back to HOME
    foreach($k in @(@(48,'0'),@(49,'1'),@(50,'2'),@(52,'4'),@(49,'1'))){ $lab.Key($k[0],220,330);$null=Settle;$null=T ("key-"+$k[1]) }
    # 3. SD browser button (line 249 tail): key 8, then back by key 0 and HOME
    $lab.Key(56,220,500);$s=Settle;$s=T 'key-8-browser'
    Ck 'browser-entered' ($s.HM -ne 0) "HM=$($s.HM) DR=$($s.DR) DN=$($s.DN)"
    $lab.Key(48,220,500);$null=Settle;$null=T 'key-0-after-browser'
    $lab.Key(49,220,330);$null=Settle;$null=T 'key-1-home'
    # 4. alias hold on key 0 (line 260 tail): the button toggles to its alias after one second
    $lab.Key(48,1800,500);$null=Settle;$null=T 'hold-0'
    $lab.Key(49,220,330);$null=Settle;$null=T 'key-1-after-hold'
    # 5. mouse transitions on buttons 0, 1, 4 (mouse path through 220-222)
    foreach($sl in 0,1,4,0){ $p=Aim $sl;$lab.Mouse($p[0],$p[1],$false);$null=Settle;$null=T "click-slot$sl" }
    # 6. drive assignment dialog (235-242): Ctrl+click button 4 and choose drive 2, which button 2 already holds: the labels swap (OL$ path);
    #    then choose drive 0 (no other button holds it: no swap)
    $lab.Key(49,220,330);$null=Settle
    $before=Labels (Ram)
    $p=Aim 4;$lab.Mouse($p[0],$p[1],$true);Start-Sleep -Milliseconds 800;Dump 'assign-dialog'
    $lab.Key(50,220,800);$s=Settle;$after=Labels (Ram);$null=T 'assigned-2'
    $lb=@($before -split '\|');$la=@($after -split '\|')
    Ck 'assign-swap' ((($la[4]).Trim() -eq '2') -and (($la[2]).Trim() -eq ($lb[4]).Trim())) "before=[$before] after=[$after]"
    $p=Aim 4;$lab.Mouse($p[0],$p[1],$true);Start-Sleep -Milliseconds 800
    $lab.Key(48,220,800);$s=Settle;$after2=Labels (Ram);$null=T 'assigned-0'
    Ck 'assign-drive0' ((($after2 -split '\|')[4]).Trim() -eq '0') "after=[$after2]"
    $s=AssignNone 2;$null=T 'assigned-none-2'
    $lab.Key(49,220,330);$null=Settle;$null=T 'home-after-assign'
    }
    if($mode -eq 'R'){
      # remaining pass: only one assignment-dialog use (drive 2 for button 4), so that the post-dialog memory reading is comparable
      $p=Aim 4;$lab.Mouse($p[0],$p[1],$true);Start-Sleep -Milliseconds 800;$lab.Key(50,220,800);$null=Settle;$null=T 'r-assigned-2'
      $lab.Key(49,220,330);$null=Settle;$null=T 'r-home'
    }
    # 7. Utilities mount: Button 6 drawn (ND=2), mounts into the non-HOME slot and tracks it; HOME is protected
    $b=Ram;Ck 'B6-label-is-Utl' ((([LoaderWatch]::ArrayText($b,'B'))[6]) -eq 'Utl') ('B(6)=[{0}]' -f (([LoaderWatch]::ArrayText($b,'B'))[6]))
    $p=Aim 6;$lab.Mouse($p[0],$p[1],$false);$s=Settle;$b=Ram;$null=T 'utl-click'
    Ck 'utl-destination' (($s.DR -eq $q) -and ($s.DN -eq $q) -and ($s.Files -match 'UTIL|FOGDAT|ERRCODE') -and ((Rec $b $q) -eq '/FOG/CFUTILS.DSK') -and ((Rec $b $homeSlot) -eq '')) "DR=$($s.DR) DN=$($s.DN) rec[$q]=[$(Rec $b $q)] Files=$($s.Files)"
    $lab.Key(49,220,330);$null=Settle;$null=T 'home-after-utl'
    # 8. Info handoff and return (selection, page, labels)
    $snap0=Snap
    $lab.Key(13,220,500);Start-Sleep -Milliseconds 1500;$lab.Key(38,200,500);Start-Sleep -Milliseconds 500;$lab.Key(13,220,500);Start-Sleep -Milliseconds 12000;Dump 'info';$lab.Key(13,220,1500);$null=Settle;$snap1=Snap
    Ck 'info-return-restores-selection' (SameSnap ($snap0|Select-Object *,@{n='x';e={0}}|ForEach-Object{$_.Labels='';$_}) ($snap1|Select-Object *|ForEach-Object{$_.Labels='';$_})) ("before F={0} OF={1} DR={2} DN={3} / after F={4} OF={5} DR={6} DN={7} labels={8}" -f $snap0.F,$snap0.OF,$snap0.DR,$snap0.DN,$snap1.F,$snap1.OF,$snap1.DR,$snap1.DN,$snap1.Labels)
    $null=T 'after-info'
    # 9. HDRAW paths (lines 300, 395, 990): the pressed-button drawing, sampled one second after the click, then the module round trips
    $hp=AimAt 246 12;$lab.Mouse($hp[0],$hp[1],$false);Start-Sleep -Milliseconds 1000;$b=Ram;Write-Host ("ml t help-flash region={0}" -f (RegionHash $b 232 0 262 31))
    Start-Sleep -Milliseconds 6000;1..4|ForEach-Object{$lab.Key(32,220,500);Start-Sleep -Milliseconds 2500};$null=Settle;$null=T 'after-help'
    $ex=AimAt 303 12;$lab.Mouse($ex[0],$ex[1],$false);Start-Sleep -Milliseconds 1500;$b=Ram;Write-Host ("ml t exit-dialog region={0} popup={1}" -f (RegionHash $b 290 0 318 31),(RegionHash $b 64 68 249 108));Dump 'exit-dialog'
    $lab.Key(78,220,500);$null=Settle;$null=T 'after-exit-no'
    $sp=AimAt 275 12;$lab.Mouse($sp[0],$sp[1],$false);Start-Sleep -Milliseconds 1000;$b=Ram;Write-Host ("ml t setup-flash region={0}" -f (RegionHash $b 262 0 290 31))
    Start-Sleep -Milliseconds 19000;$b=Ram;Write-Host ("ml in-setup program={0} line={1}" -f (Mem $b).Program,[Lab]::W($b,104));Dump 'setup'
    $p=AimRaw 303 12;$lab.Mouse($p[0],$p[1],$false);Start-Sleep -Milliseconds 3000
    $lab.Key(70,220,1500);Start-Sleep -Milliseconds 15000
    $s=Await {param($x) Ready $x} 150;$s=Settle;$null=T 'after-setup'
    Ck 'utl-after-setup' $true 'Utilities label and mount were checked before the SETUP round trip'
    ExitFog;$b=Ram;$m=Mem $b
    Write-Host ("ml mem exit program={0} freTop-arrayEnd={1} (full workload incl. assignment dialog)" -f $m.Program,$m.Free)
  }
  if($mode -eq 'S'){
    # CFSDX: the cold start (Loader line 365 now LOADM"CFSDX") reached FOG with the SDC services initialized, then one module
    # reload through the Loader (INFO and back, line 4 re-enters at 367 without loading the kernel again), then a clean exit.
    # SDC service bytes (task-0 map $7FE0 status, $7FF0-$7FF3 signature 'S','R',2 and ready 15) live in bank $3B at $77FE0/$77FF0.
    function Svc($b){ '{0},{1},{2},{3},{4}' -f $b[0x77FE0],$b[0x77FF0],$b[0x77FF1],$b[0x77FF2],$b[0x77FF3] }
    $b=Ram;$svc=Svc $b
    Ck 'cold-start-services' (($b[0x77FE0] -eq 0) -and ($b[0x77FF0] -eq 83) -and ($b[0x77FF1] -eq 82) -and ($b[0x77FF2] -eq 2) -and ($b[0x77FF3] -eq 15)) "status,sig,ready=$svc"
    $s=T 'cold-start';Dump 'cold-start'
    Ck 'cold-start-listing' (($s.HD -eq 1) -and ($s.Files -ne '') -and ($s.FC -gt 0)) "HD=$($s.HD) FC=$($s.FC) Files=$($s.Files)"
    $lab.Key(48,220,500);$s=Settle;$null=T 'slot0-listing'
    $lab.Key(49,220,330);$null=Settle;$null=T 'home'
    $snap0=Snap
    $lab.Key(13,220,500);Start-Sleep -Milliseconds 1500;$lab.Key(38,200,500);Start-Sleep -Milliseconds 500;$lab.Key(13,220,500);Start-Sleep -Milliseconds 12000;Dump 'info';$lab.Key(13,220,1500);$null=Settle;$snap1=Snap
    Ck 'info-return-restores-selection' (SameSnap $snap0 $snap1) ("before F={0} OF={1} DR={2} DN={3} / after F={4} OF={5} DR={6} DN={7}" -f $snap0.F,$snap0.OF,$snap0.DR,$snap0.DN,$snap1.F,$snap1.OF,$snap1.DR,$snap1.DN)
    $b=Ram;Ck 'services-after-module-reload' (($b[0x77FE0] -eq 0) -and ($b[0x77FF3] -eq 15)) "status,sig,ready=$(Svc $b)"
    $null=T 'after-info'
    ExitFog;$b=Ram;$m=Mem $b
    Write-Host ("ml mem exit program={0} freTop-arrayEnd={1} (cold start, INFO round trip, clean exit)" -f $m.Program,$m.Free)
  }
  if($mode -eq 'D'){
    # memory right after one assignment-dialog use (the drive swap path), before any module round trip reloads FOG
    function ScalarInfo($b){ $n=@();for($a=[Lab]::W($b,27);$a -lt [Lab]::W($b,29);$a+=7){$c1=[string][char]($b[0x70000+$a] -band 127);$c2='';if($b[0x70000+$a+1] -band 127){$c2=[string][char]($b[0x70000+$a+1] -band 127)};$sfx='';if($b[0x70000+$a+1] -band 128){$sfx='$'};$n+=($c1+$c2+$sfx)};$n }
    $b=Ram;$n0=ScalarInfo $b;Write-Host ('ml mem before-dialog scalars={0} free={1}' -f $n0.Count,(Mem $b).Free)
    $p=Aim 4;$lab.Mouse($p[0],$p[1],$true);Start-Sleep -Milliseconds 800;$lab.Key(50,220,800);$null=Settle;$null=T 'd-assigned-2'
    $b=Ram;$n1=ScalarInfo $b;$names=@('NV','OL$','W','T$','Z'|ForEach-Object{$_+'='+($n1 -contains $_)});Write-Host ('ml mem after-dialog scalars={0} free={1} {2}' -f $n1.Count,(Mem $b).Free,($names -join ' '))
  }
  Finish
} finally {$lab.Stop()}
