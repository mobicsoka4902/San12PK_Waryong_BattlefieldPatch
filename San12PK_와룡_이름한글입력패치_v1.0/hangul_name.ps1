# 삼국지12 PK 와룡패치(CostModZ) 이름 한글 입력 패치 v1.0 — 켜기 / 끄기
#   HangulName_On.bat  : 켜기 (exe 의 글자 처리 5바이트 + 빈 자리 코드·글자표 4,956바이트). 바꾸기 전 exe 는 이 폴더 backup 에 보관
#   HangulName_Off.bat : 끄기 (바꾼 곳만 원래 바이트로 되돌림. 다른 패치는 그대로)
param([ValidateSet('on','off')][string]$Mode = 'on', [string]$Game = '')
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot; if (-not $here) { $here = Split-Path -Parent $MyInvocation.MyCommand.Path }
$exeName = 'San12PK CostModZ.exe'
trap { Write-Host ''; Write-Host ('오류: ' + $_) -ForegroundColor Red; exit 1 }

# ---- 게임 폴더 찾기 ----
# Join-Path 는 없는 드라이브(예: D:)를 받으면 오류를 내므로 경로 문자열만 잇는다.
function ExeIn([string]$d) { if (-not $d) { return $false }; try { return (Test-Path -LiteralPath ([System.IO.Path]::Combine($d, $exeName))) } catch { return $false } }
$Game = $Game.Trim().Trim('"')
if ($Game -and -not (ExeIn $Game)) { throw "지정한 게임 폴더에 $exeName 가 없습니다: $Game" }
$up1 = Split-Path $here -Parent; $up2 = ''; if ($up1) { $up2 = Split-Path $up1 -Parent }
$gdir = $null
foreach ($c in @($Game, $here, $up1, $up2, 'D:\Program Files (x86)\Steam\steamapps\common\San12WPK', 'C:\Program Files (x86)\Steam\steamapps\common\San12WPK')) { if (ExeIn $c) { $gdir = $c; break } }
while (-not $gdir) {
  $c = (Read-Host "게임 폴더($exeName 가 있는 곳)의 경로를 입력해 주세요").Trim().Trim('"')
  if (ExeIn $c) { $gdir = $c } else { Write-Host "그 폴더에 $exeName 가 없습니다." -ForegroundColor Yellow }
}
Write-Host "게임 폴더: $gdir"
$exe = [System.IO.Path]::Combine($gdir, $exeName)
if ((Get-Item -LiteralPath $exe).IsReadOnly) { throw "읽기 전용 파일이라 바꿀 수 없습니다: $exe (속성에서 읽기 전용을 끈 뒤 다시 실행)" }
if (Get-Process | Where-Object { $_.ProcessName -like 'San12*' }) { throw '게임이 켜져 있습니다. 게임을 끈 뒤 다시 실행해 주세요. 아무것도 바꾸지 않았습니다.' }

# ---- exe 자리 ----
function Hx([string]$s) { $b = New-Object 'byte[]' ($s.Length / 2); for ($i = 0; $i -lt $b.Length; $i++) { $b[$i] = [Convert]::ToByte($s.Substring(2 * $i, 2), 16) }; return ,$b }
function ShaB([byte[]]$b) { $h = [System.Security.Cryptography.SHA256]::Create(); return ([BitConverter]::ToString($h.ComputeHash($b))).Replace('-', '') }
function Same([byte[]]$d, [int]$off, [byte[]]$b) { if ($d.Length -lt $off + $b.Length) { return $false }; for ($i = 0; $i -lt $b.Length; $i++) { if ($d[$off + $i] -ne $b[$i]) { return $false } }; return $true }
$caveFile = [System.IO.Path]::Combine($here, 'data', 'hangul_cave.bin')
if (-not (Test-Path -LiteralPath $caveFile)) { throw 'data\hangul_cave.bin 이 없습니다. 압축을 모두 풀고 실행해 주세요.' }
$cave = [System.IO.File]::ReadAllBytes($caveFile)
if ((ShaB $cave) -ne '7CC49FF55A431DC71F295DEA0D56CBA0CF71E3C06B5F99F994956897550E8535') { throw 'data\hangul_cave.bin 내용이 다릅니다(손상).' }
$zero = New-Object 'byte[]' $cave.Length
$CAVE_OFF = 0x1F56400; $HOOK_OFF = 0x331FE0
$hookOld = Hx '6685C97418'; $hookNew = Hx 'E91B58E236'
# 이름 칸 글자 처리 함수의 앞부분. 이것이 다르면 다른 판의 실행 파일이다.
$HEAD_OFF = 0x331FC0; $head = Hx '558BEC8BC18B0DECF4B4033981A4052D00757B8B55080FB748708A521C885508'

function State([byte[]]$d) {
  if (-not (Same $d $HEAD_OFF $head)) { return 'other' }
  if ((Same $d $HOOK_OFF $hookOld) -and (Same $d $CAVE_OFF $zero)) { return 'off' }
  if ((Same $d $HOOK_OFF $hookNew) -and (Same $d $CAVE_OFF $cave)) { return 'on' }
  return 'other'
}
function Put([byte[]]$hook, [byte[]]$body) {
  $f = [System.IO.File]::Open($exe, 'Open', 'ReadWrite', 'None')
  try { foreach ($w in @(@($CAVE_OFF, $body), @($HOOK_OFF, $hook))) { [void]$f.Seek($w[0], 'Begin'); $f.Write($w[1], 0, $w[1].Length) }; $f.Flush() } finally { $f.Close() }
}

$st = State ([System.IO.File]::ReadAllBytes($exe))
if ($st -eq 'other') { throw '실행 파일이 예상과 다릅니다(다른 판이거나 같은 자리를 쓰는 다른 패치가 있음). 아무것도 바꾸지 않았습니다.' }
if ($st -eq $Mode) { if ($Mode -eq 'on') { Write-Host '이미 켜져 있습니다. 바꾼 것이 없습니다.' } else { Write-Host '이미 꺼져 있습니다. 바꾼 것이 없습니다.' }; exit 0 }

if ($Mode -eq 'on') {
  # 한글 글꼴이 없으면(원래 일본판 글꼴) 한글 대신 한자가 나오므로 켜지 않는다. '가나다라' 네 글자 그림을 원래 글꼴과 견준다.
  $font = [System.IO.Path]::Combine($gdir, 'PK', 'Font', 'F_FONTJ.s12')
  if (-not (Test-Path -LiteralPath $font)) { throw 'PK\Font\F_FONTJ.s12 가 없습니다. 와룡패치 한글판이 필요합니다. 아무것도 바꾸지 않았습니다.' }
  $fd = [System.IO.File]::ReadAllBytes($font); $jp = 0
  foreach ($g in @(@(201080, '747A200F2FDB2D92'), @(582080, '3599D6711474C4C1'), @(500080, '58B0D51570F32E87'), @(714680, '5E2398EDEF48D603'))) {
    if ($fd.Length -ge $g[0] + 200 -and (ShaB ([byte[]]$fd[$g[0]..($g[0] + 199)])).StartsWith($g[1])) { $jp++ }
  }
  if ($jp -eq 4) { throw '한글 글꼴이 들어 있지 않습니다. 와룡패치 한글판을 먼저 설치해 주세요. 아무것도 바꾸지 않았습니다.' }
  $bak = [System.IO.Path]::Combine($here, 'backup'); if (-not (Test-Path -LiteralPath $bak)) { [void](New-Item -ItemType Directory -Path $bak) }
  $b = [System.IO.Path]::Combine($bak, 'CostModZ.exe.bak')
  Copy-Item -LiteralPath $exe -Destination $b -Force
  if ((Get-FileHash -LiteralPath $b).Hash -ne (Get-FileHash -LiteralPath $exe).Hash) { throw '백업 파일이 원본과 다릅니다. 아무것도 바꾸지 않았습니다.' }
  Put $hookNew $cave
} else { Put $hookOld $zero }
if ((State ([System.IO.File]::ReadAllBytes($exe))) -ne $Mode) { throw '쓴 뒤 확인에서 내용이 맞지 않습니다. backup\CostModZ.exe.bak 을 게임 폴더의 실행 파일로 되돌려 주세요.' }
if ($Mode -eq 'on') { Write-Host '이름 한글 입력을 켰습니다. 이름 칸에 한글을 그대로 치면 됩니다.' -ForegroundColor Green } else { Write-Host '이름 한글 입력을 껐습니다. 다른 패치는 그대로입니다.' -ForegroundColor Green }
exit 0
