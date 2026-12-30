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
function TM([string]$n){
  $s=State;$b=Ram
  Write-Host ("ml t {0} DR={1} DN={2} F={3} OF={4} FC={5} FS={6} S={7} HM={8} CX={9} CY={10} B=[{11}] Names={12} frame={13} menu={14}" -f $n,$s.DR,$s.DN,$s.F,$s.OF,$s.FC,$s.FS,$s.PS,$s.HM,$s.CX,$s.CY,(Labels $b),$s.Names,$s.Frame,(RegionHash $b 8 40 130 130))
  $s
}
function HoverTo([int]$tx,[int]$ty){ $x=[int](116+($tx-96)/1.25);$y=[int](19+($ty-21)/1.1);$lab.Hover($x,$y) }
function Rows([string]$n){ $b=Ram;Write-Host ("ml rows {0} top={1} count-line={2}" -f $n,(RegionHash $b 0 40 319 63),(RegionHash $b 0 40 200 55)) }
try{
  $s=Await {param($x) Ready $x} 40;$s=Settle;$b=Ram
  Write-Host "ml START mode=$mode HD=$($s.HD) DR=$($s.DR) DN=$($s.DN) size=$($s.Size) bytes=$FogBytes"
  $null=TM 'start'
  if($mode -eq 'O'){
    # E1: line 78 (OS-9 media: *DOS* entry, shared init at 77) and line 1016 (no disk, shared init at 77)
    $lab.Key(48,220,500);$s=TM 'os9-key0';Dump 'os9'
    Ck 'os9-listing' (($s.DR -eq 0) -and ($s.FC -eq 1)) "DR=$($s.DR) FC=$($s.FC) Names=$($s.Names)"
    $lab.Key(49,220,500);$null=Settle;$null=TM 'home'
    $lab.Key(50,220,600);Start-Sleep -Milliseconds 1500;$s=TM 'no-disk-key2'
    $lab.Key(49,220,500);$null=Settle;$s=TM 'home-again'
    $lab.Key(48,220,500);$null=Settle;$null=TM 'os9-again'
    $lab.Key(49,220,500);$null=Settle;$null=TM 'home-3'
    ExitFog;$b=Ram;$m=Mem $b;Write-Host ("ml mem exit program={0} freTop-arrayEnd={1} (OS-9 and no-disk workload)" -f $m.Program,$m.Free)
  }
  if($mode -eq 'T'){
    # E2/E4: the vertical file menu (READ captions, quantized joystick rows), E3: selected-count text, E7: marking (success and drive mismatch)
    $lab.Key(13,220,900);Start-Sleep -Milliseconds 1200;$null=TM 'menu-open';Dump 'menu'
    foreach($k in @(40,40,38,40)){ $lab.Key($k,110,400);Start-Sleep -Milliseconds 400;$null=TM ("menu-key-$k") }
    foreach($ty in 52,68,84,100,116,84,52){ HoverTo 30 $ty;Start-Sleep -Milliseconds 500;$null=TM ("menu-ptr-$ty") }
    $lab.Key(113,220,900);Start-Sleep -Milliseconds 800;$null=Settle;$null=TM 'menu-cancel'
    # marks: Ctrl+Enter marks the selected file; text "N file(s) selected" (singular/plural)
    $lab.Key(13,220,900,$true);$null=Settle;$s=TM 'mark-1';Rows 'mark-1'
    Ck 'mark-1' ($s.FS -eq 1) "FS=$($s.FS)"
    $lab.Key(40,110,500);$null=Settle;$lab.Key(13,220,900,$true);$null=Settle;$s=TM 'mark-2';Rows 'mark-2'
    Ck 'mark-2' ($s.FS -eq 2) "FS=$($s.FS)"
    $lab.Key(40,110,500);$null=Settle;$lab.Key(13,220,900,$true);$null=Settle;$s=TM 'mark-3'
    Ck 'mark-3' ($s.FS -eq 3) "FS=$($s.FS)"
    # drive mismatch: switch to slot 0 and try to mark a file from another drive (swap-file source mismatch is rejected)
    $lab.Key(48,220,500);$null=Settle;$null=TM 'slot0'
    $lab.Key(13,220,900,$true);$null=Settle;$s=TM 'mark-mismatch'
    Write-Host ("ml note drive switch clears the marks (FS=0 at slot0); marking in slot 0 then gives FS=$($s.FS); the swap-file drive-mismatch rejection is not reachable by plain drive switching")
    $lab.Key(49,220,500);$null=Settle;$null=TM 'home-after-mismatch'
    # horizontal assignment menu (750/760): open the dialog and move across the choices by pointer, then cancel
    $p=Aim 4;$lab.Mouse($p[0],$p[1],$true);Start-Sleep -Milliseconds 1000;$null=TM 'dlg-open'
    foreach($tx in 70,130,190,250,130){ HoverTo $tx 96;Start-Sleep -Milliseconds 500;$b=Ram;Write-Host ("ml t dlg-ptr-$tx S={0} CX={1} region={2}" -f ([LoaderWatch]::Num($b,'S')),([LoaderWatch]::Num($b,'CX')),(RegionHash $b 40 88 280 104)) }
    foreach($k in @(39,39,37)){ $lab.Key($k,110,400);Start-Sleep -Milliseconds 400;$b=Ram;Write-Host ("ml t dlg-key-$k S={0} region={1}" -f ([LoaderWatch]::Num($b,'S')),(RegionHash $b 40 88 280 104)) }
    $lab.Key(113,220,900);Start-Sleep -Milliseconds 800;$null=Settle;$null=TM 'dlg-cancel'
    ExitFog;$b=Ram;$m=Mem $b;Write-Host ("ml mem exit program={0} freTop-arrayEnd={1} (menu, marks and dialog workload)" -f $m.Program,$m.Free)
  }
  if($mode -eq 'F'){
    # E7 at line 600: a single-file Copy from the file menu goes through GOSUB83 and loads FOGOPS (8,248 bytes)
    $lab.Key(13,220,900);Start-Sleep -Milliseconds 1200;$null=TM 'menu-open'
    $lab.Key(40,110,400);$lab.Key(40,110,400);Start-Sleep -Milliseconds 400;$s=TM 'menu-copy'
    $lab.Key(13,220,900);Start-Sleep -Milliseconds 15000;$b=Ram;$sz=[Lab]::W($b,27)-[Lab]::W($b,25)
    Write-Host ("ml t fogops-size={0} line={1}" -f $sz,[Lab]::W($b,104));Dump 'fogops'
    Ck 'copy-reached-fogops' ($sz -eq 8248) "size=$sz"
  }
  Finish
} finally {$lab.Stop()}
