# MEMSHARE focused capture (C1 vertical menu, C4 wait-for-key). Same deterministic sequence is run against MEMLOCAL and MEMSHARE;
# the selected row (S) is logged after every step and the raw 320x192 frame is saved for pixel comparison (compare-frames.cjs).
# ML_PART: menu (keyboard walks up/down with wraparound for three file types, then pointer-driven moves),
#          error (controlled file-operation error from a non-binary .PM3, dismissal by key and by mouse),
#          marked (marked-file list popup, dismissal by key and by mouse).
param([string]$Fixture,[int]$FogBytes)
$ErrorActionPreference='Stop'
$H="$PSScriptRoot/../../YELMARK/harness"
. "$H/Root.ps1"
Import-Module "$auto/PrivateVcc.psm1" -Force
$process=Get-PrivateVccProcess -Fixture $Fixture
Add-Type -Path @("$auto/Lab.cs","$auto/LoaderWatch.cs","$H/Poke.cs")
$lab=[Lab]::new($process.Id,$Fixture,[long](Get-Content "$Fixture/ram-address.txt"),$FogBytes)
. "$H/lib.ps1"
$out=$env:ML_OUT;New-Item -ItemType Directory -Path $out -Force | Out-Null
$part=$env:ML_PART
function SelN { [int][LoaderWatch]::Num((Ram),'S') }
function Frame([string]$tag){
  $b=Ram;$f=New-Object byte[] 30720;[Array]::Copy($b,0x60000,$f,0,30720);[IO.File]::WriteAllBytes("$out/$tag.bin",$f)
  $s=State
  Write-Host ("ymms frame {0} S={1} F={2} FS={3} line={4} hash={5}" -f $tag,(SelN),$s.F,[int][LoaderWatch]::Num($b,'FS'),$s.Line,(FrameHash $b))
}
function Chk([string]$n,[bool]$ok){ Write-Host ("ymms CHECK {0} {1}" -f $n,$(if($ok){'PASS'}else{'FAIL'})); if(-not $ok){$script:Failures++} }
function Park { $p=AimAt 150 184;$lab.Hover($p[0],$p[1]);Start-Sleep -Milliseconds 1200 }
# The menu loops do not update CX/CY, so AimAt cannot converge there; use the calibrated raw mapping directly.
function HoverPx([int]$tx,[int]$ty){ $x=[int](116+($tx-96)/1.25);$y=[int](19+($ty-21)/1.1);$lab.Hover($x,$y) }
function Ready2 { $s=State; $s.Size -eq $FogBytes -and $s.Line -ge 125 -and $s.Line -le 140 }
function Back { for($i=0;$i -lt 30 -and -not (Ready2);$i++){Start-Sleep -Milliseconds 400}; $null=Settle }
function SelFirst { $lab.Key(36,110,500);$null=Settle;for($i=0;$i -lt 3;$i++){$lab.Key(39,110,400);Start-Sleep -Milliseconds 400} }
function OpenMenu { $lab.Key(32,220,330);Start-Sleep -Milliseconds 900 }
function CloseMenu { $lab.Key(113,110,400);Start-Sleep -Milliseconds 900;Back }
function Walk([string]$tag,[int]$vk,[int]$n,[string]$label){
  $seq=@()
  for($i=1;$i -le $n;$i++){ $lab.Key($vk,110,400);Start-Sleep -Milliseconds 350;$seq+=(SelN);Frame ('{0}-{1}{2:D2}' -f $tag,$label,$i) }
  Write-Host ("ymms S-trajectory {0} {1}: {2}" -f $tag,$label,($seq -join ','))
}
try{
  $s=Await {param($x) Ready $x} 20;$null=Settle
  switch($part){
    'menu' {
      $null=Press 52 'floppy';Park
      $n=[LoaderWatch]::ArrayText((Ram),'F');Write-Host ('ymms names ['+($n[1..6] -join '|')+']')
      for($f=1;$f -le 3;$f++){
        $lab.Key(36,110,500);$null=Settle
        for($i=1;$i -lt ($f+3);$i++){$lab.Key(39,110,400);Start-Sleep -Milliseconds 400}
        $tag="f$f";OpenMenu;Frame "$tag-open";Write-Host ("ymms entry {0} S={1}" -f $tag,(SelN))
        Walk $tag 40 12 'dn'
        Walk $tag 38 12 'up'
        Walk $tag 40 3 'dn2'
        CloseMenu;Frame "$tag-closed"
      }
      # pointer (joystick) driven moves on the first file: down three bands, then up three bands, in 15-pixel steps
      $lab.Key(36,110,500);$null=Settle;OpenMenu;Frame 'p-open'
      $seq=@();foreach($y in 100,115,130,145,130,115,100,85,70,55){ HoverPx 40 $y;Start-Sleep -Milliseconds 900;$seq+=(SelN);Frame ('p-y{0}' -f $y) }
      Write-Host ("ymms S-trajectory pointer: {0}" -f ($seq -join ','))
      CloseMenu;Frame 'p-closed'
    }
    'error' {
      $null=Press 52 'floppy';Park;SelFirst
      $n=[LoaderWatch]::ArrayText((Ram),'F');Write-Host ('ymms names ['+($n[1..6] -join '|')+']')
      OpenMenu;Write-Host ("ymms menu-open S={0}" -f (SelN));Frame 'x-menu'
      $lab.Key(13,220,330)
      $limit=[DateTime]::UtcNow.AddSeconds(25);$inwait=$false;$lines=@()
      while([DateTime]::UtcNow -lt $limit){ $s=State;$lines+=$s.Line;if($s.Line -eq 1022){$inwait=$true;break};Start-Sleep -Milliseconds 150 }
      Start-Sleep -Milliseconds 800
      Chk 'file-operation error popup is waiting for a key (line 1022)' $inwait
      Frame 'x-popup1';Write-Host ("ymms popup T=[{0}]" -f ([LoaderWatch]::Str((Ram),'T1')))
      Start-Sleep -Milliseconds 1500;Chk 'popup keeps waiting without input' ((State).Line -eq 1022)
      $lab.Key(32,110,300);Start-Sleep -Milliseconds 1500;Back
      Frame 'x-after-key1';Chk 'key dismissed the popup and returned to the listing' (Ready2)
      # same again, dismissed by a mouse click
      SelFirst;OpenMenu;$lab.Key(13,220,330)
      $limit=[DateTime]::UtcNow.AddSeconds(25);$inwait=$false
      while([DateTime]::UtcNow -lt $limit){ if((State).Line -eq 1022){$inwait=$true;break};Start-Sleep -Milliseconds 150 }
      Start-Sleep -Milliseconds 800;Chk 'second popup waiting (line 1022)' $inwait;Frame 'x-popup2'
      $lab.Mouse([int](116+(160-96)/1.25),[int](19+(96-21)/1.1),$false);Start-Sleep -Milliseconds 1500;Back
      Frame 'x-after-click';Chk 'mouse click dismissed the popup and returned to the listing' (Ready2)
    }
    'marked' {
      $null=Press 52 'floppy';Park
      function CC([int]$col){ $p=AimAt (20+104*($col-1)) 68;$lab.Mouse($p[0],$p[1],$true);Start-Sleep -Milliseconds 900 }
      CC 1;CC 2;Park;Frame 'm-marked'
      for($r=1;$r -le 2;$r++){
        $p=AimAt 18 52;$lab.Mouse($p[0],$p[1],$false);Start-Sleep -Milliseconds 2500
        $w=[DateTime]::UtcNow.AddSeconds(10);$inw=$false;while([DateTime]::UtcNow -lt $w){ $ln=(State).Line;if($ln -eq 815 -or $ln -eq 1022){$inw=$true;break};Start-Sleep -Milliseconds 100 }
        Chk "marked-list popup $r waiting (line 815, or 1022 where the wait is shared)" $inw;Frame "m-popup$r"
        if($r -eq 1){$lab.Key(13,110,900)}else{$lab.Mouse([int](116+(160-96)/1.25),[int](19+(96-21)/1.1),$false)}
        Start-Sleep -Milliseconds 1500;Back;Park;Frame "m-closed$r";Chk "popup $r dismissed" (Ready2)
      }
    }
    default { Write-Host "ymms ASSERT-FAIL unknown part '$part'";$script:Failures++ }
  }
  Finish
} finally {$lab.Stop()}
