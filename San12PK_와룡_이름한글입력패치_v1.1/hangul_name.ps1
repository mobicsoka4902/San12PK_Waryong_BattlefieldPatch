# 삼국지12 PK 이름 한글 입력 패치 v1.1 — 켜기 / 끄기. 게임 폴더에 있는 아래 두 실행 파일을 모두 다룬다.
#   San12PK CostModZ.exe (와룡패치) : 글자 처리 5바이트 + 빈 자리 코드·글자표 4,956바이트
#   San12PK.exe (일본판 1.0.0.7)    : 글자 처리 5바이트 + 파일 끝에 구역(.hangul, 5,120바이트)을 덧붙임. 빈 자리가 없기 때문
#   HangulName_On.bat  : 켜기. 바꾸기 전 exe 는 이 폴더 backup 에 보관
#   HangulName_Off.bat : 끄기 (이 패치가 바꾼 곳만 되돌림. 다른 패치는 그대로)
param([ValidateSet('on','off')][string]$Mode = 'on', [string]$Game = '')
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot; if (-not $here) { $here = Split-Path -Parent $MyInvocation.MyCommand.Path }
$cmName = 'San12PK CostModZ.exe'; $jpName = 'San12PK.exe'
trap { Write-Host ''; Write-Host ('오류: ' + $_) -ForegroundColor Red; exit 1 }

# ---- 게임 폴더 찾기 ----
# Join-Path 는 없는 드라이브(예: D:)를 받으면 오류를 내므로 경로 문자열만 잇는다.
function GameIn([string]$d) {
  if (-not $d) { return $false }
  try { foreach ($n in @($cmName, $jpName)) { if (Test-Path -LiteralPath ([System.IO.Path]::Combine($d, $n))) { return $true } } } catch { }
  return $false
}
$Game = $Game.Trim().Trim('"')
if ($Game -and -not (GameIn $Game)) { throw "지정한 게임 폴더에 $cmName 나 $jpName 가 없습니다: $Game" }
$up1 = Split-Path $here -Parent; $up2 = ''; if ($up1) { $up2 = Split-Path $up1 -Parent }
$gdir = $null
foreach ($c in @($Game, $here, $up1, $up2, 'D:\Program Files (x86)\Steam\steamapps\common\San12WPK', 'C:\Program Files (x86)\Steam\steamapps\common\San12WPK')) { if (GameIn $c) { $gdir = $c; break } }
while (-not $gdir) {
  $c = (Read-Host "게임 폴더($cmName 나 $jpName 가 있는 곳)의 경로를 입력해 주세요").Trim().Trim('"')
  if (GameIn $c) { $gdir = $c } else { Write-Host "그 폴더에 $cmName 나 $jpName 가 없습니다." -ForegroundColor Yellow }
}
Write-Host "게임 폴더: $gdir"
if (Get-Process | Where-Object { $_.ProcessName -like 'San12*' }) { throw '게임이 켜져 있습니다. 게임을 끈 뒤 다시 실행해 주세요. 아무것도 바꾸지 않았습니다.' }

# ---- 도구 ----
function Hx([string]$s) { $b = New-Object 'byte[]' ($s.Length / 2); for ($i = 0; $i -lt $b.Length; $i++) { $b[$i] = [Convert]::ToByte($s.Substring(2 * $i, 2), 16) }; return ,$b }
function ShaB([byte[]]$b) { $h = [System.Security.Cryptography.SHA256]::Create(); return ([BitConverter]::ToString($h.ComputeHash($b))).Replace('-', '') }
function Same([byte[]]$d, [int]$off, [byte[]]$b) { if ($d.Length -lt $off + $b.Length) { return $false }; for ($i = 0; $i -lt $b.Length; $i++) { if ($d[$off + $i] -ne $b[$i]) { return $false } }; return $true }
function PutB([byte[]]$d, [int]$off, [byte[]]$b) { [Array]::Copy($b, 0, $d, $off, $b.Length) }
function LoadData([string]$name, [string]$sha) {
  $p = [System.IO.Path]::Combine($here, 'data', $name)
  if (-not (Test-Path -LiteralPath $p)) { throw "data\$name 이 없습니다. 압축을 모두 풀고 실행해 주세요." }
  $b = [System.IO.File]::ReadAllBytes($p); if ((ShaB $b) -ne $sha) { throw "data\$name 내용이 다릅니다(손상)." }
  return ,$b
}
$hookOld = Hx '6685C97418'

# ---- CostModZ: 빈 자리에 넣는다 ----
$cave = LoadData 'hangul_cave.bin' '7CC49FF55A431DC71F295DEA0D56CBA0CF71E3C06B5F99F994956897550E8535'
$zero = New-Object 'byte[]' $cave.Length
$CM_CAVE = 0x1F56400; $CM_HOOK = 0x331FE0; $cmHook = Hx 'E91B58E236'
$CM_HEAD = 0x331FC0; $cmHead = Hx '558BEC8BC18B0DECF4B4033981A4052D00757B8B55080FB748708A521C885508'   # 글자 처리 함수의 앞부분
function CmState([byte[]]$d) {
  if (-not (Same $d $CM_HEAD $cmHead)) { return 'other' }
  if ((Same $d $CM_HOOK $hookOld) -and (Same $d $CM_CAVE $zero)) { return 'off' }
  if ((Same $d $CM_HOOK $cmHook) -and (Same $d $CM_CAVE $cave)) { return 'on' }
  return 'other'
}
function CmBuild([byte[]]$d, [bool]$on) {
  $b = [byte[]]$d.Clone()
  if ($on) { PutB $b $CM_CAVE $cave; PutB $b $CM_HOOK $cmHook } else { PutB $b $CM_CAVE $zero; PutB $b $CM_HOOK $hookOld }
  return ,$b
}

# ---- 일본판: 파일 끝에 구역을 덧붙인다 ----
#   a = 원본, b = 전장패치가 구역(.s12bf)을 덧붙인 일본판. len 끄면 길이 / raw 구역이 놓이는 자리 / cnt 구역 수 / img 이미지 크기 / tab 구역 표 칸
$JP_HOOK = 0x3322F0; $JP_HEAD = 0x3322D0; $jpHead = Hx '558BEC8BC18B0DEC04B5033981A4052D00757B8B55080FB748708A521C885508'
$JP_CNT = 302; $JP_IMG = 376
$jpKinds = @(
  @{ len = 28696400; raw = 28696576; tab = 704; cntOld = Hx '0400'; cntNew = Hx '0500'; imgOld = Hx '0000D636'; imgNew = Hx '0020D636'; hook = Hx 'E90BD1A236'
     sec = Hx '2E68616E67756C00002000000000D6360014000000E0B50100000000000000000000000020000060'
     body = LoadData 'hangul_jp_a.bin' '5718C52D51D44CC94010C28747EB78D8610FF4AB31280495A99F61008B34F9A9' },
  @{ len = 28737536; raw = 28737536; tab = 744; cntOld = Hx '0500'; cntNew = Hx '0600'; imgOld = Hx '00A0D636'; imgNew = Hx '00C0D636'; hook = Hx 'E90B71A336'
     sec = Hx '2E68616E67756C000020000000A0D636001400000080B60100000000000000000000000020000060'
     body = LoadData 'hangul_jp_b.bin' 'E6C5DC2DB1F96A529D28F0C241346C679C6F6B6E8D127A894CBE539F229FE772' }
)
$secZero = New-Object 'byte[]' 40
function JpFind([byte[]]$d) {   # 돌려주는 값: @(상태, 종류)
  if (Same $d $JP_HEAD $jpHead) {
    foreach ($k in $jpKinds) {
      if ($d.Length -eq $k.len -and (Same $d $JP_CNT $k.cntOld) -and (Same $d $JP_IMG $k.imgOld) -and (Same $d $k.tab $secZero) -and (Same $d $JP_HOOK $hookOld)) { return @('off', $k) }
      if ($d.Length -eq ($k.raw + $k.body.Length) -and (Same $d $JP_CNT $k.cntNew) -and (Same $d $JP_IMG $k.imgNew) -and (Same $d $k.tab $k.sec) -and (Same $d $JP_HOOK $k.hook) -and (Same $d $k.raw $k.body)) { return @('on', $k) }
    }
  }
  return @('other', $null)
}
function JpState([byte[]]$d) { return (JpFind $d)[0] }
function JpBuild([byte[]]$d, [bool]$on) {
  $k = (JpFind $d)[1]
  if ($on) {
    $b = New-Object 'byte[]' ($k.raw + $k.body.Length); [Array]::Copy($d, $b, $d.Length)
    PutB $b $k.raw $k.body; PutB $b $JP_CNT $k.cntNew; PutB $b $JP_IMG $k.imgNew; PutB $b $k.tab $k.sec; PutB $b $JP_HOOK $k.hook
  } else {
    $b = New-Object 'byte[]' $k.len; [Array]::Copy($d, $b, $k.len)
    PutB $b $JP_CNT $k.cntOld; PutB $b $JP_IMG $k.imgOld; PutB $b $k.tab $secZero; PutB $b $JP_HOOK $hookOld
  }
  return ,$b
}

# ---- 먼저 전부 검사 ----
$todo = @(); $known = 0
foreach ($n in @($cmName, $jpName)) {
  $p = [System.IO.Path]::Combine($gdir, $n); if (-not (Test-Path -LiteralPath $p)) { continue }
  $d = [System.IO.File]::ReadAllBytes($p)
  if ($n -eq $cmName) { $st = CmState $d } else { $st = JpState $d }
  if ($st -eq 'other') { Write-Host "건너뜀 $n : 예상과 다른 파일이라 손대지 않습니다(다른 판이거나 같은 자리를 쓰는 다른 패치가 있음)." -ForegroundColor Yellow; continue }
  $known++
  if ($st -eq $Mode) { Write-Host ("건너뜀 $n : 이미 " + $(if ($Mode -eq 'on') { '켜져' } else { '꺼져' }) + ' 있습니다.'); continue }
  if ((Get-Item -LiteralPath $p).IsReadOnly) { throw "읽기 전용 파일이라 바꿀 수 없습니다: $p (속성에서 읽기 전용을 끈 뒤 다시 실행). 아무것도 바꾸지 않았습니다." }
  $todo += ,@($n, $p, $d)
}
if ($known -eq 0) { throw '바꿀 수 있는 실행 파일이 없습니다. 아무것도 바꾸지 않았습니다.' }
if ($todo.Count -eq 0) { Write-Host '바꾼 것이 없습니다.'; exit 0 }

if ($Mode -eq 'on') {
  # 한글 글꼴이 없으면(원래 일본판 글꼴) 한글 대신 한자가 나오므로 켜지 않는다. '가나다라' 네 글자 그림을 원래 글꼴과 견준다.
  $font = [System.IO.Path]::Combine($gdir, 'PK', 'Font', 'F_FONTJ.s12')
  if (-not (Test-Path -LiteralPath $font)) { throw 'PK\Font\F_FONTJ.s12 가 없습니다. 와룡패치 한글판의 글꼴이 필요합니다. 아무것도 바꾸지 않았습니다.' }
  $fd = [System.IO.File]::ReadAllBytes($font); $jp = 0
  foreach ($g in @(@(201080, '747A200F2FDB2D92'), @(582080, '3599D6711474C4C1'), @(500080, '58B0D51570F32E87'), @(714680, '5E2398EDEF48D603'))) {
    if ($fd.Length -ge $g[0] + 200 -and (ShaB ([byte[]]$fd[$g[0]..($g[0] + 199)])).StartsWith($g[1])) { $jp++ }
  }
  if ($jp -eq 4) { throw '한글 글꼴이 들어 있지 않습니다. 와룡패치 한글판을 먼저 설치해 주세요. 아무것도 바꾸지 않았습니다.' }
}

# ---- 바꾸기 ----
$bak = [System.IO.Path]::Combine($here, 'backup')
foreach ($t in $todo) {
  $n = $t[0]; $p = $t[1]; $isCm = ($n -eq $cmName)
  if ($isCm) { $new = CmBuild $t[2] ($Mode -eq 'on'); $chk = CmState $new } else { $new = JpBuild $t[2] ($Mode -eq 'on'); $chk = JpState $new }
  if ($chk -ne $Mode) { throw "$n 조립 결과가 맞지 않습니다. 이 파일은 바꾸지 않았습니다." }
  if (-not (Test-Path -LiteralPath $bak)) { [void](New-Item -ItemType Directory -Path $bak) }
  $b = [System.IO.Path]::Combine($bak, $n + $(if ($Mode -eq 'on') { '.before_on' } else { '.before_off' }))
  [System.IO.File]::WriteAllBytes($b, $t[2])
  if ((Get-FileHash -LiteralPath $b).Hash -ne (Get-FileHash -LiteralPath $p).Hash) { throw "$n 백업이 원본과 다릅니다. 이 파일은 바꾸지 않았습니다." }
  try { [System.IO.File]::WriteAllBytes($p, $new); $ok = ((Get-FileHash -LiteralPath $p).Hash -eq (ShaB $new)) } catch { $ok = $false; Write-Host $_ -ForegroundColor Red }
  if (-not $ok) { throw "$n 쓰기에 실패했습니다. 게임이 안 켜지면 $b 를 게임 폴더에 $n 이름으로 복사해 주세요." }
  if ($Mode -eq 'on') { Write-Host "켰습니다: $n" -ForegroundColor Green } else { Write-Host "껐습니다: $n" -ForegroundColor Green }
}
if ($Mode -eq 'on') {
  Write-Host '이름 칸에 한글을 그대로 치면 됩니다.'
  if (@($todo | Where-Object { $_[0] -eq $jpName }).Count) { Write-Host "$jpName 를 쓰신다면, 전장패치를 적용하거나 되돌리기 전에 HangulName_Off.bat 을 먼저 실행해 주세요." -ForegroundColor Yellow }
} else { Write-Host '다른 패치는 그대로입니다.' }
exit 0
