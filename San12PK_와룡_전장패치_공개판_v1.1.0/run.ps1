# 삼국지12 PK 와룡 전장패치 v1.0.0 (신 맵 단독판) — 창과 되돌리기.bat 이 부르는 곳
#   게임 폴더를 찾고, 다른 모드가 바꾼 파일을 살핀 뒤 patch.ps1 을 부릅니다.
#   옵션은 patch.ps1 과 같습니다: -Status, -Pick 이름들|default|all|none, -Restore, -Game, -Out
param([switch]$Restore, [string]$Game = '', [string]$Pick = 'default', [switch]$Status, [string]$Out = '')
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$lines = New-Object System.Collections.Generic.List[string]
function Report([string]$s) { $lines.Add($s); if ($Out) { [System.IO.File]::WriteAllLines($Out, $lines.ToArray(), (New-Object System.Text.UTF8Encoding($false))) } }
function Finish([string]$err) {
  if ($err) { Report ('ERROR ' + ($err -replace '[\r\n]+', ' ')); Write-Host ('오류: ' + ($err -replace '¶', "`n")) -ForegroundColor Red } else { Report 'OK' }
  if ($script:logOn) { try { Stop-Transcript | Out-Null } catch {} }
  exit $(if ($err) { 1 } else { 0 })
}
trap { Finish ([string]$_) }

function Others() {
  # 다른 모드가 바꿨지만 이 묶음이 쓰는 자리와는 겹치지 않는 파일. 알리기만 하고 건드리지 않는다. 목록 = data\others.txt
  #   F 이름 크기 해시 설명 : 이 묶음이 안 바꾸는 파일 (해시가 - 이면 크기만 봄)
  #   X 이름 길이 해시 설명 자리:길이,... : 이 묶음이 쓰는 자리를 0 으로 채우고 견줌
  $h = [System.Security.Cryptography.SHA256]::Create(); $r = @(); $cls = [System.IO.Path]::Combine($gdir, 'rules', 'CLS', 'Scenario0')
  foreach ($l in [System.IO.File]::ReadAllLines((Join-Path $here 'data\others.txt'), [System.Text.Encoding]::UTF8)) {
    $f = $l.Split("`t"); if ($f.Length -lt 5) { continue }
    $p = [System.IO.Path]::Combine($gdir, $f[1]); if (-not [System.IO.File]::Exists($p)) { continue }
    $n = [long]$f[2]; $len = (New-Object System.IO.FileInfo($p)).Length
    $same = $(if ($f[0] -eq 'X') { $len -ge $n } else { $len -eq $n })
    if ($same -and $f[3] -ne '-') {
      $b = [System.IO.File]::ReadAllBytes($p)
      if ($f[0] -eq 'X') { foreach ($x in $f[5].Split(',')) { $o = $x.Split(':'); [Array]::Clear($b, [int]$o[0], [int]$o[1]) } }
      $same = ([BitConverter]::ToString($h.ComputeHash($b, 0, [int]$n)) -replace '-', '') -eq $f[3]
    }
    if (-not $same) { $r += "$($f[1]) ($($f[4]))" }
  }
  if ([System.IO.Directory]::Exists($cls)) { foreach ($p in [System.IO.Directory]::GetFiles($cls, '*.cls')) { $n = [System.IO.Path]::GetFileName($p); if ($n -ne 'Logic00.cls') { $r += "rules\CLS\Scenario0\$n (더 넣은 규칙)" } } }
  return ,$r
}
function RunBase($a) {
  # patch.ps1 을 부르고 그 결과 줄을 내 결과에 이어 붙인다. 도는 동안에는 patch.ps1 이 -Out 에 바로 적어서 창이 진행을 볼 수 있다
  $o = $(if ($Out) { $Out } else { [System.IO.Path]::GetTempFileName() })
  $msg = ''
  try { & (Join-Path $here 'patch.ps1') -Game $script:gdir -Out $o @a *>&1 | Out-Host } catch { $msg = [string]$_ }
  $r = @([System.IO.File]::ReadAllLines($o, [System.Text.Encoding]::UTF8)); if (-not $Out) { [System.IO.File]::Delete($o) }
  $e = @($r | Where-Object { $_ -like 'ERROR *' })
  if ($e.Count) { throw $e[0].Substring(6) }
  if ($r -notcontains 'OK') { throw $(if ($msg) { $msg } else { '맵을 넣는 중에 멈췄습니다. log_ 로 시작하는 파일을 봐 주세요.' }) }
  return ,@($r | Where-Object { $_ -ne 'OK' })
}

# ---- 게임 폴더와 지금 상태 ----
function HasExe([string]$d) {
  foreach ($n in @('San12PK CostModZ.exe', 'San12PK.exe')) { try { if ($d -and [System.IO.File]::Exists([System.IO.Path]::Combine($d, $n))) { return $true } } catch { return $false } }
  return $false
}
function FindGame() {
  # 창(selector.ps1)과 같은 순서: 창에서 직접 고른 폴더, 이 폴더의 위, 이 폴더, 스팀이 아는 폴더, 흔한 자리
  $c = New-Object System.Collections.Generic.List[string]
  try { $c.Add([System.IO.File]::ReadAllText((Join-Path $here 'game_folder.txt')).Trim()) } catch {}
  $c.Add((Split-Path $here -Parent)); $c.Add($here)
  foreach ($r in @(@('HKCU:\Software\Valve\Steam', 'SteamPath'), @('HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'InstallPath'))) {
    $v = ''; try { $v = ([string](Get-ItemProperty -Path $r[0] -ErrorAction Stop).($r[1])) -replace '/', '\' } catch {}
    if (-not $v) { continue }
    $c.Add([System.IO.Path]::Combine($v, 'steamapps\common\San12WPK'))
    try {
      foreach ($m in [regex]::Matches([System.IO.File]::ReadAllText([System.IO.Path]::Combine($v, 'steamapps\libraryfolders.vdf')), '"path"\s+"([^"]+)"')) { $c.Add([System.IO.Path]::Combine(($m.Groups[1].Value -replace '\\\\', '\'), 'steamapps\common\San12WPK')) }
    } catch {}
  }
  $c.Add('C:\Program Files (x86)\Steam\steamapps\common\San12WPK'); $c.Add('D:\Program Files (x86)\Steam\steamapps\common\San12WPK')
  foreach ($d in $c) { if (HasExe $d) { return $d } }
  return ''
}
$Game = $Game.Trim().Trim('"')
if (-not $Game) { $Game = FindGame }
if (-not $Game) {
  $no = '게임 폴더를 찾지 못했습니다. 아무것도 바꾸지 않았습니다. 「적용.bat」의 창에서 «다른 폴더 고르기»로 게임 폴더를 고른 뒤 다시 해 주세요.'
  if ($Out -or $Status) { throw $no }
  Write-Host '게임 폴더를 찾지 못했습니다. San12PK CostModZ.exe 가 있는 폴더의 경로를 넣고 Enter 를 눌러 주세요.' -ForegroundColor Yellow
  try { $Game = ([string](Read-Host '게임 폴더')).Trim().Trim('"') } catch { $Game = '' }
  if (-not (HasExe $Game)) { throw $no }
}
if (-not $Out) { Write-Host "게임 폴더: $Game" }
$script:gdir = $Game
if (-not $Status) { try { Start-Transcript -Path (Join-Path $here ('log_all_' + (Get-Date -Format 'MMdd_HHmmss') + '.txt')) | Out-Null; $script:logOn = $true } catch {} }
if ($Status) {
  $base = RunBase @{ Status=$true }
  $lines.Clear()
  foreach ($l in $base) { if ($l -notlike 'STEP *') { Report $l } }
  if (-not @($base | Where-Object { $_ -like 'HAVE *' }).Count) {
    try { foreach ($x in (Others)) { Report "OTHER $x" } } catch { Write-Host "다른 모드 살피기를 건너뜀: $_" }   # 알림일 뿐이라 여기서 막히지 않게 한다
  }
  Finish ''
}
[void](RunBase $(if ($Restore) { @{ Restore=$true } } else { @{ Pick=$Pick } }))
Write-Host $(if ($Restore) { '전부 되돌렸습니다.' } else { '모두 마쳤습니다.' }) -ForegroundColor Green
Finish ''
