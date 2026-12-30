param([string]$Fixture,[int]$FogBytes)
$ErrorActionPreference='Stop'
$project=(Resolve-Path '.').Path
$auto="$project/VCCTEST/AUTOMATION"
Import-Module "$auto/PrivateVcc.psm1" -Force
$process=Get-PrivateVccProcess -Fixture $Fixture
Add-Type -Path @("$auto/Lab.cs","$auto/LoaderWatch.cs")
$lab=[Lab]::new($process.Id,$Fixture,[long](Get-Content "$Fixture/ram-address.txt"),$FogBytes)
. "$project/VCCTEST/FOLCLICK/harness/lib.ps1"

function Check([string]$Name,[bool]$Passed,[string]$Details) {
    if(!$Passed){Fail "$Name $Details"}
    Write-Host "PASS $Name $Details"
}
function PathIn($b,[int]$base=8000) {
    $n=[int]$b[$base]
    if($n -le 0 -or $n -gt 31){return "<$n>"}
    [Text.Encoding]::ASCII.GetString($b,$base+1,$n)
}
function MountPath([int]$Slot) {
    $b=Ram;$start=7296+256*$Slot;$n=0
    while($b[$start+$n] -ne 0 -and $n -lt 255){$n++}
    [Text.Encoding]::ASCII.GetString($b,$start,$n)
}
function WaitLine([int[]]$Lines,[int]$Seconds=25) {
    $until=[DateTime]::UtcNow.AddSeconds($Seconds)
    do {
        $b=Ram;$line=[Lab]::W($b,104)
        if($line -in $Lines){return ,$b}
        Start-Sleep -Milliseconds 180
    } while([DateTime]::UtcNow -lt $until)
    $lab.Save('line-timeout')
    throw "Expected lines $Lines, reached $line instead"
}
function AimSetup([int]$tx,[int]$ty) {
    $x=[int](116+($tx-96)/1.25);$y=[int](19+($ty-21)/1.1)
    for($i=0;$i -lt 8;$i++) {
        $lab.Hover($x,$y);Start-Sleep -Milliseconds 1200;$b=Ram
        $cx=[int][LoaderWatch]::Num($b,'CX');$cy=[int][LoaderWatch]::Num($b,'CY')
        if([math]::Abs($cx-$tx) -le 6 -and [math]::Abs($cy-$ty) -le 3){return @($x,$y)}
        $x+=[int][math]::Round(($tx-$cx)/1.25);$y+=[int][math]::Round(($ty-$cy)/1.1)
    }
    throw "Cannot aim at $tx,$ty"
}
function OpenEditor {
    $lab.Key(13,220,500)
    WaitLine (455..457)
}
function ClearEditor {
    $b=WaitLine (455..457)
    $n=([LoaderWatch]::Str($b,'T')).Length
    for($i=0;$i -lt $n;$i++){$lab.Key(8,110,120)}
    $b=WaitLine (455..457);$value=[LoaderWatch]::Str($b,'T')
    Check 'backspace clears working text' ($value -eq '') "[$value]"
}
function TypeAndEnter([string]$Value) {
    foreach($c in $Value.ToCharArray()) {
        $key=if($c -eq '/') {191} else {[int]$c}
        $lab.Key($key,100,130)
    }
    $lab.Key(13,220,550)
}

try {
    $s=Settle;$b=Ram;$homeSlot=[int]$s.HD;$otherSlot=1-$homeSlot
    if(Test-Path -LiteralPath "$Fixture/factory-gap-case") {
        Check 'factory CFG fallback' ((PathIn $b) -eq '/FOG/') (PathIn $b)
        $p=AimAt 275 12;$lab.Mouse($p[0],$p[1],$false)
        Start-Sleep -Seconds 6;$null=WaitLine (130..138) 65
        $lab.Key(40,220,500);$null=OpenEditor;ClearEditor;TypeAndEnter '/ALT';$null=WaitLine (130..138)
        $p=AimSetup 275 12;$lab.Mouse($p[0],$p[1],$false);$null=WaitLine (760..775) 45
        $lab.Key(89,220,750);Start-Sleep -Seconds 5
        $null=Await {param($x) Ready $x} 75
        Check 'factory CFG saves record 13 across the absent font record' ((PathIn (Ram)) -eq '/ALT/') (PathIn (Ram))
        Finish
        exit 0
    }
    if(Test-Path -LiteralPath "$Fixture/root-case") {
        Check 'cold startup reads configured root on HOME 0' ($homeSlot -eq 0 -and (PathIn $b) -eq '/') (PathIn $b)
        $s=Press 54 'root Utilities'
        Check 'root Utilities mount and tracking' ($s.DR -eq 1 -and (MountPath 1) -eq '/CFUTILS.DSK') (MountPath 1)
        $null=Press 48 'HOME before SETUP'
        $p=AimAt 275 12;$lab.Mouse($p[0],$p[1],$false)
        Start-Sleep -Seconds 6;$b=WaitLine (130..138) 65
        Check 'SETUP reads configured root' (([LoaderWatch]::Str($b,'HP')) -eq '/') ([LoaderWatch]::Str($b,'HP'))
        $lab.Key(40,220,500);$null=OpenEditor;ClearEditor;TypeAndEnter '/ALT';$b=WaitLine (130..138)
        $p=AimSetup 30 163;$lab.Mouse($p[0],$p[1],$true)
        $b=WaitLine @(663,680,681,682,684,686) 40
        Check 'Theme handoff carries the unsaved path' ((PathIn $b 432543) -eq '/ALT/') (PathIn $b 432543)
        $lab.Key(67,220,750);Start-Sleep -Seconds 6;$b=WaitLine (130..138) 65
        Check 'Theme cancel returns to SETUP with unsaved edit' (([LoaderWatch]::Str($b,'HP')) -eq '/ALT/' -and [LoaderWatch]::Num($b,'SV') -eq 1 -and (PathIn $b) -eq '/') ([LoaderWatch]::Str($b,'HP'))
        $free=[Lab]::W($b,0x21)-[Lab]::W($b,0x1f)
        Write-Host "SETUP free array-to-string clearance after Theme return: $free"
        Finish
        exit 0
    }
    Check 'old CFG fallback with CWD /PROBE' ((PathIn $b) -eq '/FOG/') (PathIn $b)
    $s=Press 54 'default Utilities'
    Check 'default Utilities mount' ($s.DR -eq $otherSlot -and (MountPath $otherSlot) -eq '/FOG/CFUTILS.DSK') (MountPath $otherSlot)
    $null=Press (48+$homeSlot) 'HOME before SETUP'
    $p=AimAt 275 12;$lab.Mouse($p[0],$p[1],$false)
    Start-Sleep -Seconds 6;$b=WaitLine (130..138) 65
    Check 'SETUP older record fallback' (([LoaderWatch]::Str($b,'HP')) -eq '/FOG/') ([LoaderWatch]::Str($b,'HP'))
    $lab.Key(40,220,500);$b=WaitLine (130..138)
    Check 'keyboard selects Home Path row' (([LoaderWatch]::Num($b,'F')) -eq 15) ([LoaderWatch]::Num($b,'F'))
    $b=OpenEditor
    Check 'popup starts with current Home Path' (([LoaderWatch]::Str($b,'T1')) -eq 'Home Path' -and ([LoaderWatch]::Str($b,'T')) -eq '/FOG/') ([LoaderWatch]::Str($b,'T'))
    $lab.Save('home-path-popup')
    ClearEditor;TypeAndEnter ('/'+'A'*30)
    $b=WaitLine (455..457)
    Check '31 characters without a trailing slash are rejected' (([LoaderWatch]::Str($b,'HP')) -eq '/FOG/' -and ([LoaderWatch]::Str($b,'T')).Length -eq 31) ([LoaderWatch]::Str($b,'T'))
    ClearEditor;$maximum='/A1234567/B1234567/C1234567/AB'
    if($maximum.Length -ne 30){throw 'Bad test path length'}
    TypeAndEnter $maximum;$b=WaitLine (130..138)
    Check '30 characters gain one trailing slash' (([LoaderWatch]::Str($b,'HP')) -eq "$maximum/") ([LoaderWatch]::Str($b,'HP'))
    $p=AimSetup 190 123;$lab.Mouse($p[0],$p[1],$false);$null=WaitLine (455..457)
    ClearEditor;TypeAndEnter '////';$b=WaitLine (130..138)
    Check 'repeated trailing slash normalizes to root' (([LoaderWatch]::Str($b,'HP')) -eq '/') ([LoaderWatch]::Str($b,'HP'))
    $null=OpenEditor;ClearEditor;$lab.Key(65,100,150);$lab.Key(113,220,500);$b=WaitLine (130..138)
    Check 'F2 cancel preserves Home Path' (([LoaderWatch]::Str($b,'HP')) -eq '/') ([LoaderWatch]::Str($b,'HP'))
    $null=OpenEditor;ClearEditor;TypeAndEnter '/ALT';$b=WaitLine (130..138)
    Check 'edited value staged for SETUP save' (([LoaderWatch]::Str($b,'HP')) -eq '/ALT/' -and [LoaderWatch]::Num($b,'SV') -eq 1 -and (PathIn $b) -eq '/FOG/') ([LoaderWatch]::Str($b,'HP'))
    $p=AimSetup 275 12;$lab.Mouse($p[0],$p[1],$false);$b=WaitLine (760..775) 45
    $free=[Lab]::W($b,0x21)-[Lab]::W($b,0x1f)
    Write-Host "SETUP free array-to-string clearance in save-return dialog: $free"
    $lab.Key(89,220,750);Start-Sleep -Seconds 5
    $null=Await {param($x) Ready $x} 75
    $b=Ram;Check 'Loader reads saved value after graphical SETUP return' ((PathIn $b) -eq '/ALT/') (PathIn $b)
    $s=Press 54 'configured Utilities'
    Check 'configured Utilities mount' ($s.DR -eq $otherSlot -and (MountPath $otherSlot) -eq '/ALT/CFUTILS.DSK') (MountPath $otherSlot)
    $lab.Save('configured-utilities')
    Finish
} finally {$lab.Stop()}
