# 와롵특기 전용 묶음의 창 시험 + 게임을 켜 볼 사본 만들기. 사본에서만, 실제 게임·_원본자료·game_orig 는 읽기만
#   powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File test_rot2.ps1
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot; $M = 'D:\12pk 와룡모드'; $gdir = "$root\game_rot"; $kit = "$gdir\kit"; $res = "$root\result_rot2.txt"; $real = 'D:\Program Files (x86)\Steam\steamapps\common\San12WPK'; $orig = "$M\v014시험\game_orig"; $dj = "$M\v014시험\덕왕합친판시험"
$script:pass = 0; $script:fail = 0
if ($root -ne "$M\v014시험\와롵호환시험") { throw 'bad folder' }
[IO.File]::WriteAllText($res, "PS $($PSVersionTable.PSVersion) $(Get-Date)`r`n", (New-Object System.Text.UTF8Encoding($true)))
function L([string]$t) { [IO.File]::AppendAllText($res, "$t`r`n", (New-Object System.Text.UTF8Encoding($false))); Write-Host $t }
function Chk([string]$t, $c) { if ($c) { $script:pass++; L "ok   $t" } else { $script:fail++; L "FAIL $t sum=[$($lbSum.Text)] said=[$($S.said)]" } }
function FHash([string]$p) { (Get-FileHash -LiteralPath $p).Hash }
function Hs() { $m = @{}; Get-ChildItem -LiteralPath $gdir -Recurse -File | Where-Object { $_.FullName -notlike "$kit\*" } | ForEach-Object { $m[$_.FullName] = (FHash $_.FullName) }; $m }
function Same($a, $b) { $d = @(@($a.Keys) + @($b.Keys) | Sort-Object -Unique | Where-Object { $a[$_] -ne $b[$_] }); if ($d) { L ('     다른 파일: ' + ($d -join ', ')) }; $d.Count -eq 0 }
function Entries([string]$p) {   # 묶음 안 항목마다 크기:해시
  $h = [Security.Cryptography.SHA256]::Create(); $fs = [IO.File]::OpenRead($p); try { $br = New-Object IO.BinaryReader($fs); [void]$br.ReadUInt32(); $n = $br.ReadUInt32(); [void]$br.ReadUInt64()
    $t = for ($i = 0; $i -lt $n; $i++) { ,@($br.ReadUInt32(), $br.ReadUInt32()) }
    $o = foreach ($e in $t) { $fs.Position = $e[0]; "$($e[1]):" + [BitConverter]::ToString($h.ComputeHash($br.ReadBytes([int]$e[1]))) } } finally { $fs.Close() }; ,@($o) }
trap { L "STOP $_ $($_.InvocationInfo.PositionMessage)"; [Environment]::Exit(1) }
if (Get-Process | Where-Object { $_.ProcessName -like 'San12*' }) { L 'STOP game is running'; exit 2 }
$stamp = { @(Get-ChildItem -LiteralPath $real -Recurse -File | Sort-Object FullName | ForEach-Object { "$($_.FullName) $($_.Length) $($_.LastWriteTimeUtc.Ticks)" }) -join "`n" }; $real0 = & $stamp

if (Test-Path -LiteralPath $kit) { throw '이미 있음: kit' }
Add-Type -AssemblyName System.IO.Compression.FileSystem
$mz = "$dj\ma.zip"; if ((FHash $mz) -notlike '08AABA82*') { throw 'ma.zip' }; if ((FHash "$root\delta_rot.zip") -ne '456BA0A1D7622F0AC29002CA73C2C7084276E7A1A05C5BD50946ED74AD649366') { throw 'delta' }
[IO.Compression.ZipFile]::ExtractToDirectory($mz, "$root\unz2"); Move-Item -LiteralPath @(Get-ChildItem -LiteralPath "$root\unz2" -Directory)[0].FullName $kit; Remove-Item -LiteralPath "$root\unz2"
[IO.Compression.ZipFile]::ExtractToDirectory("$root\delta_rot.zip", "$root\unz3"); $list = [IO.File]::ReadAllLines("$root\unz3\_list.txt"); Remove-Item -LiteralPath "$root\unz3\_list.txt"
Get-ChildItem -LiteralPath "$root\unz3" -Recurse -File | ForEach-Object { Copy-Item -LiteralPath $_.FullName ($kit + $_.FullName.Substring("$root\unz3".Length)) -Force }; Remove-Item -LiteralPath "$root\unz3" -Recurse
$bad = @($list | Where-Object { (FHash "$kit\$($_.Substring(65))") -ne $_.Substring(0, 64) }); if ($bad -or @(Get-ChildItem -LiteralPath $kit -Recurse -File).Count -ne $list.Count) { throw "kit 이 zip 과 다름: $bad" }
L "kit = 와롵특기 전용 묶음, 파일 $($list.Count)개 모두 zip 과 같음"
$h0 = Hs; $arcs = 'resfiles_00.bin', 'resfiles_05_pk.bin', 'resfiles_23_pk.bin'; $e0 = @{}; foreach ($x in $arcs) { $e0[$x] = Entries "$gdir\$x" }

. "$kit\selector.ps1" -NoShow
$S.quiet = $true; $all = @([Windows.Forms.Screen]::AllScreens); $sc = $all | Where-Object { $_.DeviceName -like '*DISPLAY3' } | Select-Object -First 1
if (-not $sc -and $all.Count -eq 1) { $sc = $all[0] }
if (-not $sc) { L 'STOP no screen'; exit 3 }
L "dpi $dpiK screen $($sc.DeviceName) form $($form.Size) rows $($gv.Rows.Count)"
$form.StartPosition = 'Manual'; $form.Location = New-Object Drawing.Point(($sc.WorkingArea.X + 60), ($sc.WorkingArea.Y + 20))
Add-Type -TypeDefinition @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text;
public static class Gd {
  delegate bool EP(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(EP p, IntPtr l);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern bool IsWindow(IntPtr h);
  [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, int[] r);
  [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  static List<IntPtr> W = new List<IntPtr>(); static IntPtr fg; static uint me; public static int Back = 0;
  static uint Pid(IntPtr h) { uint p; GetWindowThreadProcessId(h, out p); return p; }
  static string Txt(IntPtr h) { var s = new StringBuilder(200); GetWindowText(h, s, 200); return s.ToString(); }
  // 시험 화면(x,y,w,h) 밖에 떠 있는 남의 창을 적어 둔다
  public static int Start(int x, int y, int w, int h, uint pid) {
    me = pid; fg = GetForegroundWindow();
    EnumWindows(delegate(IntPtr q, IntPtr l) {
      if (!IsWindowVisible(q) || IsIconic(q) || Txt(q) == "" || Pid(q) == me) return true;
      var r = new int[4]; GetWindowRect(q, r); int cx = (r[0] + r[2]) / 2, cy = (r[1] + r[3]) / 2;
      if (r[2] - r[0] > 200 && !(cx >= x && cx < x + w && cy >= y && cy < y + h)) W.Add(q); return true; }, IntPtr.Zero);
    return W.Count; }
  // 시험 창이 앞자리를 가져왔으면 쓰던 창에 돌려준다. 다른 모니터의 창이 하나라도 내려갔으면 true
  public static bool Check() {
    var f = GetForegroundWindow();
    if (f != IntPtr.Zero && Pid(f) == me) { if (fg != IntPtr.Zero && IsWindow(fg) && !IsIconic(fg) && Pid(fg) != me && SetForegroundWindow(fg)) Back++; }
    else if (f != IntPtr.Zero) fg = f;
    foreach (var q in W) if (IsWindow(q) && IsIconic(q)) return true;
    return false; }
}
'@
L "다른 모니터에 떠 있는 창 $([Gd]::Start($sc.Bounds.X, $sc.Bounds.Y, $sc.Bounds.Width, $sc.Bounds.Height, $PID))개를 지켜봄"
function Guard() { if ([Gd]::Check()) { L 'STOP 다른 모니터의 창이 내려감'; $form.Hide(); [Environment]::Exit(9) } }
function Pump([int]$ms) { $q = [Diagnostics.Stopwatch]::StartNew(); while ($q.ElapsedMilliseconds -lt $ms) { [Windows.Forms.Application]::DoEvents(); Guard; Start-Sleep -Milliseconds 20 } }
function Idle([string]$what) { $q = [Diagnostics.Stopwatch]::StartNew(); $last = ''; Pump 300; while ($S.busy -and $q.Elapsed.TotalMinutes -lt 9) { if ($lbSum.Text -ne $last) { $last = $lbSum.Text; L "     … $last" }; Pump 100 }; Pump 300; L "     ($what $([int]$q.Elapsed.TotalSeconds)초) $($lbSum.Text)"; -not $S.busy }
function Shot([string]$t) {
  if ($form.WindowState -eq 'Minimized') { $form.WindowState = 'Normal' }; OnScreen; $form.TopMost = $true; $form.Refresh(); Pump 400
  $x = New-Object Drawing.Bitmap($form.Width, $form.Height); $g2 = [Drawing.Graphics]::FromImage($x); $g2.CopyFromScreen($form.Location, [Drawing.Point]::Empty, $form.Size); $g2.Dispose(); $x.Save("$root\win_$t.png"); $x.Dispose(); $form.TopMost = $false
}
function OnList() { ($opts | Where-Object { $S.on[$_.id] } | ForEach-Object { $_.id }) -join ',' }
function CurList() { ($opts | Where-Object { $S.cur[$_.id] -eq 'on' } | ForEach-Object { $_.id }) -join ',' }
function OnScreen() { $x = [Windows.Forms.Screen]::FromHandle($form.Handle); if ($x.DeviceName -ne $sc.DeviceName -or -not $sc.Bounds.Contains($form.Bounds)) { L "STOP 창이 다른 모니터에 걸침: $($x.DeviceName) $($form.Bounds)"; $form.Hide(); exit 6 } }
$form.Show(); Pump 100; OnScreen; Guard; Pump 3000; L "창이 뜬 화면 $([Windows.Forms.Screen]::FromHandle($form.Handle).DeviceName) $($form.Bounds)"
Chk 'finds the copy first' ($S.game -eq $gdir); if ($S.game -ne $gdir) { L "     game=[$($S.game)]"; $form.Close(); [Environment]::Exit(6) }
$cex = "$gdir\San12PK CostModZ.exe"; $newmap = "$gdir\resfiles_newmap.bin"; $def = @($opts | Where-Object { $_.def } | ForEach-Object { $_.id }) -join ','
Chk 'ready on rot' ((Idle 'status') -and $S.ready -and $S.base -eq 'off' -and (OnList) -eq $def); Shot '01_ready'
Chk 'rot itself is not reported as another mod' ($S.other.Count -eq 0); L "     other=[$($S.other -join ' / ')]"
$S.said = ''; $btGo.PerformClick(); Chk 'applied defaults' ((Idle 'apply') -and $S.base -eq 'on' -and (CurList) -eq $def -and $S.said -like '적용이 끝났습니다*'); Shot '02_applied'
Chk 'exe and newmap as public' ((FHash $cex) -like '7EFB93A3*' -and (FHash $newmap) -like '20019E69*')
foreach ($x in $arcs) { $e1 = Entries "$gdir\$x"; $d = @(for ($i = 0; $i -lt $e1.Count; $i++) { if ($e1[$i] -ne $e0[$x][$i]) { $i } }); L "     $x 바뀐 항목: $($d -join ',') / 전체 $($e1.Count)"
  $ok = @{ 'resfiles_00.bin' = @(53,56,59,62,77,80,86); 'resfiles_05_pk.bin' = @(20); 'resfiles_23_pk.bin' = @(0,2,3,4,5,7,8,9,10,11,12,13,16,17,18,19,22,23,24,25,26,27,30,31,72,73) }[$x]; Chk "$x only map entries changed" (($d -join ',') -eq ($ok -join ',')) }
Toggle 'yl'; $btGo.PerformClick(); Chk 'yl off alone' ((Idle 'yl off') -and $S.cur['yl'] -eq 'off' -and @($opts | Where-Object { $S.cur[$_.id] -eq 'on' }).Count -eq 12)
$S.said = ''; $btOff.PerformClick(); Chk 'restored' ((Idle 'restore') -and $S.base -eq 'off'); Shot '03_restored'; Chk 'same as original rot' (Same $h0 (Hs))
Chk 'no grid errors' ($S.gridErr -eq 0); $form.Close()

L '== 게임을 켜 볼 사본'
$R0 = @(Get-ChildItem -LiteralPath "$M\_원본자료" -Directory | Where-Object { $_.Name -like '와롵특기 한방패치*' })[0].FullName; $dst = "$root\게임사본_와롵"
if (Test-Path -LiteralPath $dst) { throw '이미 있음: 게임사본_와롵' }
robocopy $real $dst /E /MT:8 /R:1 /W:1 /NFL /NDL /NJH /NP /XD "$real\_wk_backup_20261123_222904" "$real\얼굴에디터KOR" "$real\(원본판)전용특기_Ver_7.91" "$real\mujang_repair_backup" /XF Merchant*.* resfiles_newmap.bin resfiles_intercept.bin | Out-Null; if ($LASTEXITCODE -ge 8) { throw "robocopy $LASTEXITCODE" }
Get-ChildItem -LiteralPath $dst -Recurse -File | Where-Object { $_.IsReadOnly } | ForEach-Object { $_.IsReadOnly = $false }
$ErrorActionPreference = 'Continue'; $o = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$dj\game dir\kit\parts\mj\mujang.ps1" -Mode Off -GameDir $dst 2>&1 | ForEach-Object { "$_" }); $rc = $LASTEXITCODE; $ErrorActionPreference = 'Stop'; L "     mujang off rc=$rc $($o | Select-Object -Last 1)"; if ($rc) { throw '사본에서 무장패치 끄기 실패' }
foreach ($x in 'PK\Scenario\Scenario26.dat', 'PK\Scenario\Scenario27.dat', 'PK\Scenario\Scenario28.dat', 'PK\Scenario\Scenario92.dat') { if (Test-Path -LiteralPath "$dst\$x") { Remove-Item -LiteralPath "$dst\$x"; L "     지움 $x" } }
if (Test-Path -LiteralPath "$dst\rules") { Remove-Item -LiteralPath "$dst\rules" -Recurse -Force }
foreach ($x in 'resfiles_02.bin', 'resfiles_03.bin', 'resfiles_22_pk.bin') { Copy-Item -LiteralPath "$orig\$x" "$dst\$x" -Force }
robocopy $R0 $dst /E /MT:8 /R:1 /W:1 /NFL /NDL /NJH /NP | Out-Null; if ($LASTEXITCODE -ge 8) { throw "robocopy2 $LASTEXITCODE" }
Get-ChildItem -LiteralPath $dst -Recurse -File | Where-Object { $_.IsReadOnly } | ForEach-Object { $_.IsReadOnly = $false }
$miss = @(Get-ChildItem -LiteralPath $R0 -Recurse -File | Where-Object { $q = $dst + $_.FullName.Substring($R0.Length); -not (Test-Path -LiteralPath $q) -or (Get-Item -LiteralPath $q).Length -ne $_.Length }); Chk 'copy holds every rot file' (-not $miss)
[void](New-Item -ItemType Directory "$dst\_kit"); Get-ChildItem -LiteralPath $kit | Where-Object { $_.Name -ne 'backup' -and $_.Name -notlike 'log_*' -and $_.Name -ne 'game_folder.txt' } | ForEach-Object { Copy-Item -LiteralPath $_.FullName "$dst\_kit" -Recurse }
$ErrorActionPreference = 'Continue'; & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$dst\_kit\run.ps1" -Game $dst -Pick default -Out "$dst\_kit\out.txt" 2>&1 | Out-Null; $rc = $LASTEXITCODE; $ErrorActionPreference = 'Stop'
Chk 'full copy applied' ($rc -eq 0 -and (FHash "$dst\San12PK CostModZ.exe") -like '7EFB93A3*' -and (FHash "$dst\resfiles_newmap.bin") -like '20019E69*')
Chk 'real game folder untouched' ($real0 -eq (& $stamp))
L "END pass $($script:pass) fail $($script:fail)"
[Environment]::Exit(0)
