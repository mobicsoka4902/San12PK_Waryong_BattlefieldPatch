# 브통령님 전용 전장패치 시험: 사본에만 넣고 되돌린다. 게임은 켜지 않고 창도 띄우지 않는다 (Windows PowerShell 5.1)
#   powershell.exe -NoProfile -ExecutionPolicy Bypass -File test_br.ps1 -Kit <묶음 폴더> -Game <사본 게임 폴더> -Prot <protected_br.csv> -NewMap <resfiles_newmap.bin 해시> [-Old <앞서 나간 판의 묶음 폴더>]
param([string]$Kit, [string]$Game, [string]$Prot, [string]$NewMap, [string]$Old)
$ErrorActionPreference = 'Stop'; $script:pass = 0; $script:fail = 0; $res = Join-Path $PSScriptRoot 'result_br.txt'
if (-not (Test-Path -LiteralPath (Join-Path $Game '_TEST_COPY.txt'))) { throw '사본 표시 파일 _TEST_COPY.txt 가 없습니다. 실제 게임에는 쓰지 않습니다.' }
[IO.File]::WriteAllText($res, "PS $($PSVersionTable.PSVersion) $(Get-Date)`r`n", (New-Object Text.UTF8Encoding($true)))
function L([string]$t) { [IO.File]::AppendAllText($res, "$t`r`n", (New-Object Text.UTF8Encoding($false))); Write-Host $t }
function Chk([string]$t, $c) { if ($c) { $script:pass++; L "ok   $t" } else { $script:fail++; L "FAIL $t" } }
trap { L "STOP $_ $($_.InvocationInfo.PositionMessage)"; exit 1 }
function FHash([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash }
function Hs() { $m = @{}; Get-ChildItem -LiteralPath $Game -Recurse -File | ForEach-Object { $m[$_.FullName.Substring($Game.Length + 1)] = FHash $_.FullName }; $m }
# diff 는 PowerShell 기본 별칭(Compare-Object)이고 함수보다 먼저 불리므로 그 이름을 쓰지 않는다
function DiffKeys($a, $b) { @(@($a.Keys) + @($b.Keys) | Sort-Object -Unique | Where-Object { $a[$_] -ne $b[$_] }) }
$plist = @(Import-Csv -LiteralPath $Prot -Encoding UTF8); $pc = @($plist[0].PSObject.Properties | ForEach-Object { $_.Name })   # 칸: 경로, 크기, SHA256
function ProtBad($m) {
  $bad = @(); $want = @{}
  foreach ($r in $plist) { $k = ([string]$r.($pc[0])).Replace('/', '\'); $want[$k] = 1; if ($m[$k] -ne $r.($pc[2])) { $bad += $k } }
  foreach ($k in $m.Keys) { if ($k -match '^(rules|PK\\Scenario|PK\\AdjustParam|AdjustParam|Scenario)\\' -and -not $want.ContainsKey($k)) { $bad += "새로 생김 $k" } }
  ,$bad }
function Call([string]$dir, [string[]]$a) {
  $o = Join-Path $PSScriptRoot 'out.txt'; if (Test-Path -LiteralPath $o) { Remove-Item -LiteralPath $o }
  $q = [Diagnostics.Stopwatch]::StartNew(); $ErrorActionPreference = 'Continue'
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir 'run.ps1') -Game $Game -Out $o @a 2>&1 | Out-Null; $rc = $LASTEXITCODE; $ErrorActionPreference = 'Stop'
  $r = @(if (Test-Path -LiteralPath $o) { [IO.File]::ReadAllLines($o, [Text.Encoding]::UTF8) }); L "     [$($a -join ' ')] 끝 값 $rc, $([int]$q.Elapsed.TotalSeconds)초"
  foreach ($x in $r) { if ($x -notlike 'STEP *' -and $x -notlike 'PROG*') { L "       $($x.Substring(0, [Math]::Min(300, $x.Length)))" } }
  ,$r }
function Good($r) { ($r -contains 'OK') -and -not @($r | Where-Object { $_ -like 'ERROR *' }).Count }
$may = 'San12PK CostModZ.exe', 'resfiles_00.bin', 'resfiles_05_pk.bin', 'resfiles_23_pk.bin', 'resfiles_newmap.bin'
function After([string]$t, $h, [bool]$on) {
  $b = ProtBad $h; Chk "$t : 시나리오0, adjust, rules 등 $($plist.Count)개 그대로" ($b.Count -eq 0); if ($b.Count) { L "     $($b -join ', ')" }
  $d = @(DiffKeys $h0 $h)
  if ($on) { L "     바뀐 파일: $($d -join ', ')"; Chk "$t : 정해진 파일만 바뀜" (@($d | Where-Object { $may -notcontains $_ }).Count -eq 0); Chk "$t : newmap 해시" ($h['resfiles_newmap.bin'] -eq $NewMap); L "     exe $($h['San12PK CostModZ.exe'])" }
  else { Chk "$t : 모든 파일이 처음과 같음" ($d.Count -eq 0); if ($d.Count) { L "     다른 파일: $($d -join ', ')" } } }

if (@(DiffKeys @{ a='1'; b='2' } @{ a='1'; b='3'; c='4' }).Count -ne 2) { throw '비교 함수가 동작하지 않음' }
$h0 = Hs; L "사본 파일 $($h0.Count)개"; $b = ProtBad $h0; Chk '넣기 전: 보호 파일이 기준표와 같음' ($b.Count -eq 0); if ($b.Count) { L "     $($b -join ', ')" }
$k1 = Join-Path $PSScriptRoot 'kit1'; $k2 = Join-Path $PSScriptRoot 'kit2'; foreach ($k in $k1, $k2) { if (Test-Path -LiteralPath $k) { throw "이미 있음: $k" }; Copy-Item -LiteralPath $Kit $k -Recurse }

L '== 1. 새로 넣기'
$r = Call $k1 @('-Status'); Chk '상태 읽기' (Good $r); Chk '다른 모드로 잘못 알리지 않음' (@($r | Where-Object { $_ -like 'OTHER *' }).Count -eq 0); After '상태 읽은 뒤' (Hs) $false
$r = Call $k1 @('-Pick', 'default'); Chk '기본 맵 넣기' (Good $r); $h1 = Hs; After '넣은 뒤' $h1 $true
$r = Call $k1 @('-Status'); Chk '넣은 뒤 상태 읽기' (Good $r)
$r = Call $k1 @('-Pick', 'default'); Chk '한 번 더 넣기' (Good $r); Chk '한 번 더 넣어도 그대로' (@(DiffKeys $h1 (Hs)).Count -eq 0)
L '== 2. 맵 켜고 끄기'
$r = Call $k1 @('-Pick', 'all'); Chk '모두 켜기' (Good $r); After '모두 켠 뒤' (Hs) $true
$r = Call $k1 @('-Pick', 'none'); Chk '모두 끄기' (Good $r); After '모두 끈 뒤' (Hs) $true
$r = Call $k1 @('-Pick', 'default'); Chk '다시 기본으로' (Good $r); Chk '기본 상태로 돌아옴' (@(DiffKeys $h1 (Hs)).Count -eq 0)
L '== 3. 되돌리기'
$r = Call $k1 @('-Restore'); Chk '되돌리기' (Good $r); After '되돌린 뒤' (Hs) $false
L '== 4. 넣은 폴더와 backup 없이 되돌리기'
$r = Call $k1 @('-Pick', 'default'); Chk '다시 넣기' (Good $r); Chk '같은 결과' (@(DiffKeys $h1 (Hs)).Count -eq 0)
$r = Call $k2 @('-Status'); Chk '다른 폴더에서 상태 읽기' (Good $r)
$r = Call $k2 @('-Restore'); Chk '다른 폴더에서 되돌리기' (Good $r); After '다른 폴더에서 되돌린 뒤' (Hs) $false
L '== 5. 맵 파일이 없어진 게임에 다시 넣기'
$r = Call $k1 @('-Pick', 'default'); Chk '넣기' (Good $r); Remove-Item -LiteralPath (Join-Path $Game 'resfiles_newmap.bin')
$r = Call $k2 @('-Pick', 'default'); Chk '다시 넣기' (Good $r); Chk '같은 결과' (@(DiffKeys $h1 (Hs)).Count -eq 0)
$r = Call $k2 @('-Restore'); Chk '되돌리기' (Good $r); After '마지막' (Hs) $false
if ($Old) {
  L '== 6. 앞서 나간 판 위에 올리기'
  $k0 = Join-Path $PSScriptRoot 'kit0'; if (Test-Path -LiteralPath $k0) { throw "이미 있음: $k0" }; Copy-Item -LiteralPath $Old $k0 -Recurse
  foreach ($pick in 'default', 'all', 'none') {
    $r = Call $k0 @('-Pick', $pick); Chk "앞 판 넣기 ($pick)" (Good $r); $ho = Hs; Chk "앞 판과 새 판이 다름 ($pick)" (@(DiffKeys $h1 $ho).Count -gt 0)
    $r = Call $k2 @('-Status'); Chk "새 판이 앞 판 상태 읽기 ($pick)" (Good $r); Chk "앞 판을 다른 모드로 잘못 알리지 않음 ($pick)" (@($r | Where-Object { $_ -like 'OTHER *' }).Count -eq 0)
    $r = Call $k2 @('-Pick', 'default'); Chk "앞 판 위에 올리기 ($pick)" (Good $r); $hu = Hs; After "올린 뒤 ($pick)" $hu $true
    Chk "새로 넣은 것과 같은 결과 ($pick)" (@(DiffKeys $h1 $hu).Count -eq 0)
    $r = Call $k2 @('-Restore'); Chk "새 판으로 되돌리기 ($pick)" (Good $r); After "올렸다가 되돌린 뒤 ($pick)" (Hs) $false
  }
}
L "END pass $($script:pass) fail $($script:fail)"; exit $script:fail
