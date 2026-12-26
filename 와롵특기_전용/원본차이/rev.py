"""옛 폴더와 backup 이 없어도 되돌리고 새 판으로 올릴 수 있게 한다. jp24.py 다음에 돌린다.
python3 -I rev.py <묶음 폴더> <바뀐 자리를 원본으로 돌리는 차이 자료(.xr) 폴더>"""
import sys, os, re, hashlib, shutil, gzip
O, X = sys.argv[1:3]; F = O + '/patch.ps1'; s = open(F, encoding='utf-8-sig', newline='').read(); crlf = '\r\n' in s; s = s.replace('\r\n', '\n')
def sub1(t, a, b):
    assert t.count(a) == 1, a; return t.replace(a, b)
def sub(*R):
    global s
    for a, b in R: assert s.count(a) == 1, (s.count(a), a[:120]); s = s.replace(a, b)
def cut(a, b, new):   # a 부터 b 앞까지를 바꾼다
    global s; assert s.count(a) == 1 and s.count(b) == 1, (s.count(a), s.count(b), a[:80]); i, j = s.index(a), s.index(b); assert i < j; s = s[:i] + new + s[j:]
os.makedirs(O + '/data/orig', exist_ok=True); H = {}
need = [(n, st) for n, body in re.findall(r"@\{ grp='[^']*'; name='([^']+)';(.*?)\}", s, re.S) if "mode='append'" not in body for st, v in (('new', "mode='back'" not in body), ('prev', "prev='" in body)) if v]
for n, st in need:
    p = f'{X}/{n}.{st}.xr'
    if not os.path.exists(p): print('자료 없음', n, st); assert st == 'prev', p; continue
    b = open(p, 'rb').read(); gzip.decompress(b); open(f'{O}/data/orig/{n}.{st}.xr', 'wb').write(b); H[f'{n}.{st}'] = hashlib.sha256(b).hexdigest().upper()
sub(("    static byte[] Gunzip(byte[] b)\n", """    // 이 패치가 바꾼 것을 원본으로: [자리][길이][바뀐 것 XOR 원본] 이 이어진 자료(gzip)
    public static byte[] Unxor(byte[] cur, byte[] gz)
    {
        byte[] r = Gunzip(gz), b = (byte[])cur.Clone(); int i = 0;
        while (i < r.Length)
        {
            int o = (int)BitConverter.ToUInt32(r, i), n = (int)BitConverter.ToUInt32(r, i + 4); i += 8;
            for (int k = 0; k < n; k++) b[o + k] ^= r[i + k];
            i += n;
        }
        return b;
    }
    static byte[] Gunzip(byte[] b)
"""),
("$featData = @{}\n", "$xrSha = @{   # data\\orig: 바뀐 맵 자료를 원본으로 돌리는 차이 자료. 옛 폴더의 backup 이 없어도 되돌릴 수 있게 한다\n" + ''.join(f"  '{k}'='{v}'\n" for k, v in H.items()) + """}
function OrigBytes($p) {
  # 바뀐 항목의 원본: 이 폴더의 backup 이 맞으면 그것, 아니면 지금 내용과 차이 자료로 만든다. 원본 해시와 다르면 쓰지 않는다
  $it = $p.it; $bf = Join-Path $bak ($it.name + '.orig')
  if (Test-Path -LiteralPath $bf) { $b = [System.IO.File]::ReadAllBytes($bf); if ((HashOf $b) -eq $it.orig) { return ,$b } }
  $k = "$($it.name).$($p.state)"; $xf = Join-Path $data "orig\\$k.xr"
  if (-not $xrSha.ContainsKey($k) -or -not (Test-Path -LiteralPath $xf)) { return $null }
  $x = [System.IO.File]::ReadAllBytes($xf); if ((HashOf $x) -ne $xrSha[$k]) { throw "data\\orig\\$k.xr 파일이 손상됐습니다. 패치 묶음을 다시 받아 새 폴더에 풀어 주세요." }
  $b = [S12Pub]::Unxor((ReadAt $p.path $p.toc[0] $it.size), $x)
  if ((HashOf $b) -ne $it.orig) { return $null }
  return ,$b
}
function OrigAt($p) {
  # 파일 끝에 붙인 항목은 원본이 제자리에 그대로 남아 있다. 그 자리를 찾는다(없으면 -1)
  $it = $p.it; $c = @(); $of = Join-Path $bak ($it.name + '.off'); $v = 0L
  if ((Test-Path -LiteralPath $of) -and [long]::TryParse((Get-Content -LiteralPath $of -Raw).Trim(), [ref]$v)) { $c += $v }
  $c += [long]$it.off; $n = (Get-Item -LiteralPath $p.path).Length
  foreach ($a in $c) { if ($a -ge 0 -and $a + $it.size -le $n -and (HashOf (ReadAt $p.path $a $it.size)) -eq $it.orig) { return $a } }
  return -1L
}
function DataEnd([string]$path) {
  # 목차가 가리키는 자료 가운데 가장 뒤의 끝
  $n = [int][BitConverter]::ToUInt32((ReadAt $path 4 4), 0); $b = ReadAt $path 16 (8 * $n); $m = 0L
  for ($i = 0; $i -lt $n; $i++) { $e = [long][BitConverter]::ToUInt32($b, 8 * $i) + [long][BitConverter]::ToUInt32($b, 8 * $i + 4); if ($e -gt $m) { $m = $e } }
  return $m
}
$featData = @{}
"""),
("  foreach ($f in [S12Pub]::BadSources($game, $data, [bool]$arcCur)) { Clash $f '맵을 만들 때 읽는 원본 자료' }\n",
 "  $redoArcs = @($plan | Where-Object { $redo -and $_.state -ne 'orig' } | ForEach-Object { $_.it.arc })\n  foreach ($f in [S12Pub]::BadSources($game, $data, [bool]$arcCur)) { if ($redoArcs -notcontains $f) { Clash $f '맵을 만들 때 읽는 원본 자료' } }\n"),
("if (-not $Restore -and $arcCur -ne $arcSha) {\n", "# 옛 판이 든 채로 맵 파일만 없어진 게임: 먼저 원본으로 되돌린 뒤 처음부터 넣는다\n$redo = (-not $Restore) -and (-not $arcCur) -and (@($plan | Where-Object { $_.state -ne 'orig' }).Count -gt 0 -or ($hasCm -and $en -gt 0))\nif (-not $Restore -and $arcCur -ne $arcSha) {\n"))
cut("# 이 맵들이 이미 들어 있는데 원본(backup)이", "if ($Status) {\n  # 바꾸지 않고", """# 이미 들어 있는 맵의 원본을 구할 수 있는지 본다. 옛 폴더의 backup 이 없어도 이 묶음의 차이 자료로 만든다
$doneMark = Join-Path $bak '되돌림.txt'; $undone = Test-Path -LiteralPath $doneMark
$noOrig = @()
foreach ($p in $plan) {
  if ($p.state -eq 'orig') { continue }
  if ($p.it.mode -eq 'append') { $p.at = OrigAt $p; if ($p.at -lt 0) { $noOrig += $p } }
  elseif ($Status) { $k = "$($p.it.name).$($p.state)"; if (-not $xrSha.ContainsKey($k) -and -not (Test-Path -LiteralPath (Join-Path $bak ($p.it.name + '.orig')))) { $noOrig += $p } }
  elseif ($Restore -or $p.state -eq 'prev' -or $redo) { $p.ob = OrigBytes $p; if (-not $p.ob) { $noOrig += $p } }
}
if ($noOrig.Count -gt 0) {
  $haveMsg = '이미 들어 있음: 이 게임에 든 맵은 이 묶음만으로 원본을 되살릴 수 없습니다. 아무것도 바꾸지 않았습니다.¶¶원본이 없는 자료¶' + (@($noOrig | ForEach-Object { "- $($_.it.arc) : $($_.it.name)" }) -join '¶') + '¶¶처음 넣은 폴더(backup 폴더가 있는 곳)의 되돌리기.bat 을 써 주세요. 그 폴더가 없으면 위의 파일을 원본으로 다시 깐 뒤 이 창을 다시 열어 주세요.'
  if (-not $Status) { throw $haveMsg }
  Report "HAVE $haveMsg"; Report 'OK'; exit 0
}
""")
sub(("$nmBytes = $null\n$arcOk =", """if ($redo) {
  foreach ($a in @(@('-Restore'), @('-Pick'))) {
    $tmp = [System.IO.Path]::GetTempFileName()
    if ($a[0] -eq '-Restore') { Report 'STEP 옛 판을 먼저 원본으로 되돌리는 중'; & $PSCommandPath -Game $game -Restore -Out $tmp } else { & $PSCommandPath -Game $game -Pick $Pick -Out $tmp }
    $r = @([System.IO.File]::ReadAllLines($tmp, [System.Text.Encoding]::UTF8)); [System.IO.File]::Delete($tmp)
    $e = @($r | Where-Object { $_ -like 'ERROR *' }); if ($e.Count) { throw ($(if ($a[0] -eq '-Pick') { '옛 판은 원본으로 되돌렸지만 새로 넣지 못했습니다.¶¶' } else { '' }) + $e[0].Substring(6)) }
    if ($r -notcontains 'OK') { throw '옛 판을 되돌리고 다시 넣는 중에 멈췄습니다. log_ 로 시작하는 파일을 봐 주세요.' }
  }
  Report 'OK'; exit 0
}
$nmBytes = $null
$arcOk ="""),
("if ($p.state -eq 'prev') { $ob = [System.IO.File]::ReadAllBytes($bf) } else", "if ($p.state -eq 'prev' -and $it.mode -ne 'append') { $ob = $p.ob } elseif ($p.state -eq 'prev') { $ob = ReadAt $p.path $p.at $it.size } else"),
("# 이전 판이 적용된 자리는 backup 의 원본에서 다시 만든다(위 검사에서 백업이 있는 것을 확인함)", "# 이전 판이 적용된 자리는 위에서 구한 원본에서 다시 만든다"),
("    if (-not (Test-Path $bf)) { [System.IO.File]::WriteAllBytes($bf, $ob) }\n    if ((HashOf ([System.IO.File]::ReadAllBytes($bf))) -ne $it.orig) { throw \"백업 $bf 이 원본과 다릅니다.\" }",
 "    if ((HashOf $ob) -ne $it.orig) { throw \"$($it.name): 원본 확인 실패\" }\n    if (-not (Test-Path $bf) -or (HashOf ([System.IO.File]::ReadAllBytes($bf))) -ne $it.orig) { [System.IO.File]::WriteAllBytes($bf, $ob) }"),
("    $at = $(if ($it.mode -eq 'append') { $it.off } else { $p.toc[0] })\n", "    $at = $p.toc[0]\n"),
("      $len = (Get-Item $p.path).Length\n", "      $len = (Get-Item $p.path).Length\n      Set-Content -Path (Join-Path $bak ($it.name + '.off')) -Value $at -Encoding ASCII   # 원래 자리\n"),
("앞 판이 붙여 둔 자리에 그대로 덮어쓴다(이 판 것이 더 짧다). 원래 길이 기록(.len)은 앞 판의 것을 쓴다", "앞 판이 붙여 둔 자리에 그대로 덮어쓴다(이 판 것이 더 짧다)"),
("    foreach ($pt in $patches) { WriteAt $exe $pt[0] (FromHex $pt[1]) }; V1Clear; Write-Host \"되돌림 $exeName\"\n",
 "    foreach ($pt in $patches) { WriteAt $exe $pt[0] (FromHex $pt[1]) }; V1Clear\n    foreach ($pt in $patches) { if ((Hex (ReadAt $exe $pt[0] ($pt[1].Length/2))) -ne $pt[1]) { throw \"$exeName 되돌리기 확인 실패\" } }; Write-Host \"되돌림 $exeName\"\n"))
cut("  # 되돌리기 전 검사 — 백업이", "  Report 'STEP 원래대로 되돌리는 중'", "  # 되돌릴 원본은 위 검사에서 모두 구해 두었다(하나라도 없으면 아무것도 쓰지 않고 멈춤)\n")
cut("  [array]::Reverse($plan)\n", "  Write-Host ''; if (Test-Path -LiteralPath $bak) { [System.IO.File]::WriteAllText($doneMark", """  $cutArcs = @{}
  foreach ($p in $plan) {
    $it = $p.it
    if ($p.state -eq 'orig') { continue }
    if ($it.mode -ne 'append') {
      WriteAt $p.path $p.toc[0] $p.ob
      if ((HashOf (ReadAt $p.path $p.toc[0] $it.size)) -ne $it.orig) { throw "$($it.name) 되돌리기 확인 실패" }
    } else {
      SetToc $p.path $it.idx $p.at $it.size
      if (-not $cutArcs.ContainsKey($p.path) -or $p.toc[0] -lt $cutArcs[$p.path]) { $cutArcs[$p.path] = [long]$p.toc[0] }
      $t = TocOf $p.path $it.idx
      if ($t[0] -ne $p.at -or $t[1] -ne $it.size) { throw "$($it.name) 되돌리기 확인 실패" }
    }
    Write-Host "되돌림 $($it.name)"
  }
  foreach ($f in @($cutArcs.Keys)) {
    # 끝에 붙였던 것을 잘라 낸다. 원래 파일은 마지막 자료 뒤에 4바이트가 더 있다. 다른 모드가 그 뒤에 붙인 것이 있으면 거기까지 남긴다
    $end = (DataEnd $f) + 4
    $fs = [System.IO.File]::Open($f, 'Open', 'ReadWrite', 'None')
    try { if ($fs.Length -gt $end) { $fs.SetLength($end) } } finally { $fs.Close() }
  }
""")
# 다른 프로그램(탐색기, 백신)이 파일을 잠깐 잡고 있어도 멈추지 않게: 쓰려고 열 때 몇 번 다시 해 본다
K = "[System.IO.File]::Open("; n0 = s.count("'Open', 'ReadWrite', 'None')"); assert n0 >= 3
s = re.sub(r"\[System\.IO\.File\]::Open\(([^,()]+), 'Open', 'ReadWrite', 'None'\)", r"(OpenRW \1)", s); assert "'Open', 'ReadWrite', 'None')" not in s
s = sub1(s, "function ReadAt($path, [long]$off, [int]$size) {", """function OpenRW($path) {
  # 혼자 쓰려고 연다. 다른 프로그램이 잠깐 잡고 있으면 조금 기다렸다 다시 해 본다(6초쯤까지)
  for ($try = 0; ; $try++) {
    try { return [System.IO.File]::Open($path, 'Open', 'ReadWrite', 'None') }
    catch [System.IO.IOException] { if ($try -ge 20) { throw }; Start-Sleep -Milliseconds 300 }
  }
}
function ReadAt($path, [long]$off, [int]$size) {""")
open(F, 'w', encoding='utf-8-sig', newline='').write(s.replace('\n', '\r\n') if crlf else s); print('ok', len(H), sum(os.path.getsize(f'{O}/data/orig/{x}') for x in os.listdir(O + '/data/orig')))
