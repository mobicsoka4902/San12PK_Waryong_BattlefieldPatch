# 삼국지12 PK 와룡패치(CostModZ) 일기토 등용 이벤트 패치 v1.0 — 켜기 / 끄기
#   DuelRecruit_On.bat  : 켜기. settings.txt 의 값을 읽음. 값을 고친 뒤에는 다시 실행
#   DuelRecruit_Off.bat : 끄기 (이 패치가 바꾼 곳만 되돌림. 다른 패치는 그대로)
# San12PK CostModZ.exe 끝에 구역(.duelrec, 12,288바이트)을 덧붙이고 두 곳(5바이트, 7바이트)을 그 구역으로 잇는다.
# 다른 패치가 덧붙인 구역이 있으면 그 뒤에 놓고, 놓이는 자리에 맞춰 주소를 옮긴다(data\reloc.bin).
param([Parameter(Mandatory=$true)][ValidateSet('On','Off')][string]$Mode,[string]$Game='')
$ErrorActionPreference='Stop'
$here=$PSScriptRoot; if(-not $here){ $here=Split-Path -Parent $MyInvocation.MyCommand.Path }
$name='San12PK CostModZ.exe'
function Die($m,$c){ Write-Host ''; Write-Host ('멈춤: '+$m+' 아무것도 바꾸지 않았습니다.') -ForegroundColor Yellow; exit $c }
trap { Write-Host ''; Write-Host ('오류: '+$_) -ForegroundColor Red; exit 1 }

# ---- 게임 폴더 찾기 ----
# Join-Path 는 없는 드라이브(예: D:)를 받으면 오류를 내므로 경로 문자열만 잇는다.
function GameIn([string]$d){ if(-not $d){ return $false }; try{ return (Test-Path -LiteralPath ([IO.Path]::Combine($d,$name))) }catch{ return $false } }
$Game=$Game.Trim().Trim('"')
if($Game -and -not (GameIn $Game)){ Die ("지정한 게임 폴더에 $name 가 없습니다: $Game") 2 }
$up1=Split-Path $here -Parent; $up2=''; if($up1){ $up2=Split-Path $up1 -Parent }
$gdir=$null
foreach($c in @($Game,$here,$up1,$up2,'D:\Program Files (x86)\Steam\steamapps\common\San12WPK','C:\Program Files (x86)\Steam\steamapps\common\San12WPK')){ if(GameIn $c){ $gdir=$c; break } }
while(-not $gdir){
  $c=([string](Read-Host "게임 폴더($name 가 있는 곳)의 경로를 입력해 주세요")).Trim().Trim('"')
  if(GameIn $c){ $gdir=$c } else { Write-Host "그 폴더에 $name 가 없습니다." -ForegroundColor Yellow }
}
Write-Host "게임 폴더: $gdir"
$exe=[IO.Path]::Combine($gdir,$name)
if(Get-Process | Where-Object { $_.ProcessName -like 'San12*' }){ Die '게임이 켜져 있습니다. 게임을 끈 뒤 다시 실행해 주세요.' 4 }
if((Get-Item -LiteralPath $exe).IsReadOnly){ Die "$name 가 읽기 전용입니다. 파일 속성에서 읽기 전용을 끈 뒤 다시 실행해 주세요." 8 }

# ---- 넣을 코드와 설정 값 ----
function LoadData([string]$n,[string]$sha){
  $p=[IO.Path]::Combine($here,'data',$n)
  if(-not (Test-Path -LiteralPath $p)){ Die "data\$n 이 없습니다. 압축을 모두 풀고 실행해 주세요." 9 }
  if((Get-FileHash -LiteralPath $p).Hash -ne $sha){ Die "data\$n 이 손상됐습니다. 압축을 다시 풀어 주세요." 9 }
  return ,[IO.File]::ReadAllBytes($p)
}
$sec=LoadData 'section.bin' '44AA96F310F00B986E870A869A387D123C11E831E6133A37AB2451BB504422AB'
$R=LoadData 'reloc.bin' '2C8C4C990B5F14DC376D9E68F6C3A85BCEA613CF547981FE86906BCF7E09C69A'
$CFG=0x2500
# 이름 = 구역 안 자리, 최소, 최대
$S=[ordered]@{chance=@(8,0,100); might=@(12,0,150); loyalty=@(16,0,255); undiscovered=@(20,0,1); log=@(24,0,1)}
if($Mode -eq 'On'){
  $set=[IO.Path]::Combine($here,'settings.txt')
  if(-not (Test-Path -LiteralPath $set)){ Die 'settings.txt 가 없습니다.' 6 }
  $found=@{log=0}   # log 는 만든 사람의 시험용이라 안 적어도 된다
  foreach($line in [IO.File]::ReadAllLines($set)){
    $t=($line -split '#')[0].Trim(); if($t -eq ''){ continue }
    if($t -notmatch '^([a-z]+)\s*=\s*([0-9]{1,3})$' -or -not $S.Contains($Matches[1])){ Die ("settings.txt 에 알 수 없는 줄이 있습니다: $t") 6 }
    $k=$Matches[1]; $v=[int]$Matches[2]
    if($v -lt $S[$k][1] -or $v -gt $S[$k][2]){ Die ('settings.txt 의 값이 범위를 벗어났습니다: '+$t+' ('+$S[$k][1]+'~'+$S[$k][2]+')') 6 }
    $found[$k]=$v
  }
  foreach($k in $S.Keys){ if(-not $found.ContainsKey($k)){ Die ("settings.txt 에 $k 가 없습니다.") 6 }; [Array]::Copy([BitConverter]::GetBytes([int]$found[$k]),0,$sec,$CFG+$S[$k][0],4) }
}

# ---- 바꿀 자리 ----
$BASELEN=0x1f6ac00; $BASEIMG=0x3716cbf2; $BASEVA=0x3756d000; $VSIZE=0x12000
$NAME8=[byte[]](0x2e,0x64,0x75,0x65,0x6c,0x72,0x65,0x63)
$Hooks=@(
  @{Off=0x3080c9; Old=[byte[]](0xe8,0xf2,0x6f,0x01,0x00); New=[byte[]](0xe8,0x32,0x43,0xe6,0x36); Now=$null},
  @{Off=0x42640; Old=[byte[]](0x55,0x8b,0xec,0x53,0x8b,0x5d,0x0c); New=[byte[]](0xe9,0xbe,0xa2,0x12,0x37,0x90,0x90); Now=$null}
)
function U32($b,$o){ [BitConverter]::ToUInt32($b,$o) }
function PutU32($b,$o,$v){ $x=[BitConverter]::GetBytes([uint32]$v); [Array]::Copy($x,0,$b,$o,4) }
function Same($buf,$off,$b){ if($buf.Length -lt $off+$b.Length){return $false}; for($i=0;$i -lt $b.Length;$i++){ if($buf[$off+$i] -ne $b[$i]){return $false} }; $true }
function Up($v){ [uint32]([Math]::Ceiling($v/4096)*4096) }
$E=[IO.File]::ReadAllBytes($exe)
if($E.Length -lt $BASELEN -or ($E.Length % 512) -ne 0){ Die '지원하는 와룡패치 실행 파일이 아닙니다.' 3 }
$pe=[BitConverter]::ToInt32($E,0x3c)
if($pe -lt 0x40 -or $pe -gt 0x200 -or (U32 $E $pe) -ne 0x4550){ Die '지원하는 와룡패치 실행 파일이 아닙니다.' 3 }
$tab=$pe+24+[BitConverter]::ToUInt16($E,$pe+20); $n=[BitConverter]::ToUInt16($E,$pe+6)
if($n -lt 6 -or $n -gt 9 -or $tab+40*($n+1) -gt 0x400){ Die '지원하는 와룡패치 실행 파일이 아닙니다.' 3 }
# 원래 여섯 구역 뒤에 덧붙은 것 가운데 이 패치의 구역을 찾는다
$k=-1; for($i=6;$i -lt $n;$i++){ if(Same $E ($tab+40*$i) $NAME8){ $k=$i } }
$old=$true; foreach($h in $Hooks){ if(-not (Same $E $h.Off $h.Old)){ $old=$false } }
$mine=$false; $sameCode=$false
if($k -ge 0){
  $s=$tab+40*$k; $rva=U32 $E ($s+12); $raw=U32 $E ($s+20)
  if((U32 $E ($s+8)) -ne $VSIZE -or (U32 $E ($s+16)) -ne $sec.Length -or $raw+$sec.Length -gt $E.Length){ Die '이 패치가 쓰는 자리가 예상과 다릅니다(같은 자리를 쓰는 다른 패치가 있음).' 3 }
} else {
  $s=$tab+40*$n; $p=$s-40; $rva=Up ((U32 $E ($p+12))+[Math]::Max((U32 $E ($p+8)),(U32 $E ($p+16)))); $raw=$E.Length
}
# 이 exe 에서 놓이는 자리에 맞춰 주소를 옮긴다
$d=[int64]$rva+0x400000-$BASEVA
if($d -ne 0){
  for($i=0;$i -lt $R.Length;$i+=4){ $o=[BitConverter]::ToInt32($R,$i); $g=1; if($o -lt 0){ $o=-$o; $g=-1 }
    PutU32 $sec $o (([int64](U32 $sec $o)+$g*$d) -band 0xffffffffL) }
}
foreach($h in $Hooks){ $x=[byte[]]$h.New.Clone(); PutU32 $x 1 (([int64](U32 $x 1)+$d) -band 0xffffffffL); $h.Now=$x }
if($k -ge 0 -and -not $old){
  # 켜진 상태: 두 곳이 모두 이 패치의 구역으로 이어져 있어야 한다
  $mine=$true; $sameCode=$true
  foreach($h in $Hooks){
    $t=[int64]$h.Off+0x400c05+[BitConverter]::ToInt32($E,$h.Off+1)-0x400000-$rva
    if($E[$h.Off] -ne $h.New[0] -or $t -lt 0 -or $t -ge $sec.Length){ $mine=$false }
    for($i=5;$i -lt $h.New.Length;$i++){ if($E[$h.Off+$i] -ne $h.New[$i]){ $mine=$false } }
    if(-not (Same $E $h.Off $h.Now)){ $sameCode=$false } }
}
if(-not $old -and -not $mine){ Die '이 패치가 쓰는 자리가 예상과 다릅니다(같은 자리를 쓰는 다른 패치가 있음).' 3 }
if($sameCode){ $sameCode=Same $E $raw $sec }
if(($Mode -eq 'On' -and $sameCode) -or ($Mode -eq 'Off' -and $old -and ($k -lt 0 -or $k -lt $n-1))){ if($Mode -eq 'On'){ Write-Host '이미 같은 값으로 켜져 있습니다. 바꾼 것이 없습니다.' } else { Write-Host '이미 꺼져 있습니다. 바꾼 것이 없습니다.' }; exit 0 }
$bk=Join-Path $here 'backup'; if(-not (Test-Path -LiteralPath $bk)){ New-Item -ItemType Directory -Path $bk | Out-Null }
# 켜기 전 / 값만 바꾸기 전 / 끄기 전 파일을 따로 보관
$b=Join-Path $bk ($name+$(if($Mode -eq 'Off'){'.before_off'}elseif($mine){'.before_change'}else{'.before_on'}))
Copy-Item -LiteralPath $exe -Destination $b -Force
if((Get-FileHash -LiteralPath $b).Hash -ne (Get-FileHash -LiteralPath $exe).Hash){ Die '백업 파일이 원본과 다릅니다.' 5 }
if($Mode -eq 'On'){
  if($k -lt 0){
    if(-not (Same $E $s (New-Object byte[] 40))){ Die '이 패치가 쓰는 자리가 예상과 다릅니다(같은 자리를 쓰는 다른 패치가 있음).' 3 }
    $Out=New-Object byte[] ($E.Length+$sec.Length); [Array]::Copy($E,0,$Out,0,$E.Length)
    [Array]::Copy($NAME8,0,$Out,$s,8); PutU32 $Out ($s+8) $VSIZE; PutU32 $Out ($s+12) $rva; PutU32 $Out ($s+16) $sec.Length; PutU32 $Out ($s+20) $raw; PutU32 $Out ($s+36) 0xE00000E0L
    $Out[$pe+6]=[byte]($n+1); PutU32 $Out ($pe+80) ($rva+$VSIZE)
  } else { $Out=[byte[]]$E.Clone() }
  [Array]::Copy($sec,0,$Out,$raw,$sec.Length)
  foreach($h in $Hooks){ [Array]::Copy($h.Now,0,$Out,$h.Off,$h.Now.Length) }
} else {
  if($k -eq $n-1 -and $raw+$sec.Length -eq $E.Length){
    $Out=New-Object byte[] $raw; [Array]::Copy($E,0,$Out,0,$raw)
    [Array]::Copy((New-Object byte[] 40),0,$Out,$s,40); $Out[$pe+6]=[byte]($n-1)
    $p=$s-40; if($n -eq 7){ PutU32 $Out ($pe+80) $BASEIMG } else { PutU32 $Out ($pe+80) (Up ((U32 $E ($p+12))+[Math]::Max((U32 $E ($p+8)),(U32 $E ($p+16))))) }
  } else { $Out=[byte[]]$E.Clone() }   # 뒤에 다른 패치의 구역이 있으면 잇는 곳만 되돌리고 구역은 쓰지 않는 채로 둔다
  foreach($h in $Hooks){ [Array]::Copy($h.Old,0,$Out,$h.Off,$h.Old.Length) }
}
$sha=[Security.Cryptography.SHA256]::Create(); $want=[BitConverter]::ToString($sha.ComputeHash($Out)).Replace('-','')
try{ [IO.File]::WriteAllBytes($exe,$Out); $ok=((Get-FileHash -LiteralPath $exe).Hash -eq $want) }catch{ $ok=$false; Write-Host $_ -ForegroundColor Red }
if(-not $ok){ Write-Host "쓰기에 실패했습니다. 게임이 안 켜지면 $b 를 게임 폴더에 $name 이름으로 복사해 주세요." -ForegroundColor Red; exit 10 }
if($Mode -eq 'On'){ Write-Host ('켰습니다. 한 달에 '+$found['chance']+'%, 무력 '+$found['might']+' 이상, 충성 '+$found['loyalty']+' 이상') -ForegroundColor Green }
else{ Write-Host '껐습니다. 다른 패치는 그대로입니다.' -ForegroundColor Green }
exit 0
