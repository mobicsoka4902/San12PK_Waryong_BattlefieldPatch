# 와룡 전장패치 v1.0.0 (신 맵 단독판) — 골라서 적용하는 창 (Windows PowerShell 5.1, 적용.bat 이 엶)
#   이 창은 고르기만 합니다. 게임 파일을 읽고 쓰는 일은 모두 run.ps1 이 합니다(상태 읽기 -Status, 적용 -Pick, 되돌리기 -Restore).
#   -NoShow : 창을 만들기만 하고 띄우지 않음(시험용)
param([switch]$NoShow)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$here = $PSScriptRoot
$title = '와룡 전장패치 v1.0.0 - 맵 골라서 적용하기'
$patchPs = Join-Path $here 'run.ps1'
$rememberFile = Join-Path $here 'game_folder.txt'   # 직접 고른 게임 폴더를 기억
trap { [void][System.Windows.Forms.MessageBox]::Show("창을 여는 중 오류가 났습니다. 게임 파일은 바꾸지 않았습니다.`n`n$_", $title, 'OK', 'Error'); break }

# ---- 고를 수 있는 것 (id 는 patch.ps1 의 이름과 같음) ----
# g = 묶음, n = 이름, a = 짧은 설명, def = 추천, t = 자세한 설명
function Obj([string]$w) { $c = [int][char]$w[$w.Length - 1] - 0xAC00; if ($c % 28) { '을' } else { '를' } }
function M($id, $g, $n, $from, $city, $body, $def) {
  $fromS = $from -replace '·', ', '
  if ($id -eq 'gd') { $t = "어느 쪽에서 ${city}$(Obj $city) 공격하든 이 맵이 열립니다." }
  else { $t = "${fromS}에서 ${city}$(Obj $city) 공격할 때 이 맵이 열립니다. 다른 방향에서 공격하면 원래 ${city} 맵 그대로입니다." }
  $off = $(if ($id -eq 'gd') { "체크를 끄면 원래 ${city} 맵이 열립니다." } else { "체크를 끄면 ${fromS}에서 공격해도 원래 ${city} 맵이 열립니다." })
  @{ id=$id; g=$g; n=$n; a="$from → $city"; def=$def; t="$t`r`n`r`n$body`r`n`r`n$off" }
}
$groups = @(@('h', '역사 전투 맵'), @('c', '대전맵'))
$opts = @(
  (M 'jt' 'h' '가정' '장안' '천수' "부수는 성문은 없습니다. 작은 성은 열린 성문으로만 들어갑니다.`r`n병법진 1개, 강화진 1개, 중립 진 2개" $true)
  (M 'jq' 'h' '계교' '남피' '업' "성이 없는 맵입니다.`r`n병법진 1개, 중립 진 4개" $true)
  (M 'gd' 'h' '관도' '모든 방향' '허창' "성문 3개`r`n병법진 1개, 중립 진 5개" $true)
  (M 'kj' 'h' '광정' '낙양·허창' '진류' "성이 없는 맵입니다.`r`n병법진 1개, 중립 진 4개" $true)
  (M 'bw' 'h' '박망' '허창' '완' "성이 없는 맵입니다.`r`n병법진 1개, 강화진 2개, 중립 진 1개" $true)
  (M 'bm' 'h' '백마' '업' '복양' "성문 1개 (내구 800)`r`n병법진 1개, 중립 진 2개" $true)
  (M 'sy' 'h' '상용' '양양' '상용' "성문 2개 (내구 800, 800)`r`n병법진 1개, 강화진 5개" $true)
  (M 'sj' 'h' '석정' '수춘' '여강' "성문 1개 (내구 1200)`r`n병법진 1개, 강화진 3개, 중립 진 1개" $true)
  (M 'sz' 'h' '소요진' '여강' '수춘' "맵 모양은 원래 수춘 맵과 같고, 성문과 진의 내구만 다릅니다.`r`n성문 내구 1200과 200, 병법진 300, 강화진 100" $true)
  (M 'yk' 'h' '역경' '남피' '계' "성문 3개 (내구 1200, 400, 200)`r`n병법진 1개, 강화진 2개, 중립 진 1개" $true)
  (M 'ys' 'h' '유수구' '수춘' '건업' "성이 없는 맵입니다.`r`n병법진 1개, 강화진 2개" $true)
  (M 'yl' 'h' '이릉' '영안' '강릉' "성문 1개 (내구 1200)`r`n병법진 1개, 강화진 5개`r`n강화진 5개는 처음부터 공격하는 쪽 것입니다." $true)
  (M 'jp' 'h' '장판파' '신야' '양양' "성문 3개 (내구 1200, 1200, 200)`r`n병법진 1개, 강화진 2개, 중립 진 2개" $true)
  (M 'py' 'c' '분지' '업' '평원' "성이 없는 맵입니다.`r`n병법진 1개, 강화진 2개, 중립 진 2개" $false)
  (M 'sh' 'c' '도하' '강릉·강하·장사' '시상' "성벽과 성문이 없는 강 맵입니다.`r`n병법진 1개, 강화진 2개, 중립 진 1개" $false)
  (M 'gj' 'c' '숲·절벽' '운남' '강주' "성문 3개 (내구 1200, 600, 200)`r`n병법진 1개, 강화진 2개, 중립 진 1개" $false)
  (M 'ml' 'c' '장성' '강릉' '무릉' "성문 3개 (내구 1100, 800, 800)`r`n병법진 1개, 강화진 2개, 중립 진 1개" $false)
  (M 'gh' 'c' '팔진' '시상' '강하' "성문 3개 (내구 800, 800, 800)`r`n병법진 1개, 강화진 3개, 중립 진 1개" $false)
)
$byId = @{}; foreach ($o in $opts) { $byId[$o.id] = $o }

# ---- 게임 폴더 찾기 ----
function HasGame([string]$d) {
  if (-not $d) { return $false }
  foreach ($n in 'San12PK CostModZ.exe', 'San12PK.exe', 'San12WPK.exe') { try { if ([System.IO.File]::Exists([System.IO.Path]::Combine($d, $n))) { return $true } } catch { return $false } }
  return $false
}
function IsVanilla([string]$d) {
  # 스팀판만 있고 와룡패치 실행 파일이 없음
  return ([System.IO.File]::Exists([System.IO.Path]::Combine($d, 'San12WPK.exe')) -and -not [System.IO.File]::Exists([System.IO.Path]::Combine($d, 'San12PK CostModZ.exe')) -and -not [System.IO.File]::Exists([System.IO.Path]::Combine($d, 'San12PK.exe')))
}
function FindGame() {
  $c = New-Object System.Collections.Generic.List[string]
  try { if ([System.IO.File]::Exists($rememberFile)) { $c.Add([System.IO.File]::ReadAllText($rememberFile).Trim()) } } catch {}
  $c.Add((Split-Path $here -Parent)); $c.Add($here)
  $steam = @()
  foreach ($r in @(@('HKCU:\Software\Valve\Steam', 'SteamPath'), @('HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'InstallPath'))) {
    try { $v = (Get-ItemProperty -Path $r[0] -ErrorAction Stop).($r[1]); if ($v) { $steam += ($v -replace '/', '\') } } catch {}
  }
  foreach ($s in $steam) {
    $c.Add([System.IO.Path]::Combine($s, 'steamapps\common\San12WPK'))
    try {
      $vdf = [System.IO.File]::ReadAllText([System.IO.Path]::Combine($s, 'steamapps\libraryfolders.vdf'))
      foreach ($m in [regex]::Matches($vdf, '"path"\s+"([^"]+)"')) { $c.Add([System.IO.Path]::Combine(($m.Groups[1].Value -replace '\\\\', '\'), 'steamapps\common\San12WPK')) }
    } catch {}
  }
  $c.Add('C:\Program Files (x86)\Steam\steamapps\common\San12WPK'); $c.Add('D:\Program Files (x86)\Steam\steamapps\common\San12WPK')
  foreach ($d in $c) { if (HasGame $d) { return $d } }
  return ''
}

# ---- 상태 ----
$clash = '다른 모드와 겹칩니다: *'   # run.ps1 이 적는 «다른 모드 때문에 못 넣는» 까닭의 첫머리
$S = @{ gridErr=0; view=''; game=''; cur=@{}; on=@{}; lock=@{}; base='unknown'; jpOnly=$false; ready=$false; busy=$false; proc=$null; kind=''; out=''; count=0; other=@(); told='' }

# ---- 창 ----
[System.Windows.Forms.Application]::EnableVisualStyles()
# 화면 배율(125%, 150% 등)에서 글자가 흐려지지 않게 한다. 아래 자리·크기는 100% 기준으로 적고 $dpiK 를 곱해 쓴다.
try { Add-Type -Namespace WrSel -Name Dpi -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetProcessDPIAware(); [DllImport("user32.dll")] public static extern bool ShowWindow(System.IntPtr h, int n);'; [void][WrSel.Dpi]::SetProcessDPIAware() } catch {}
$dpiK = 1.0; try { $gr0 = [System.Drawing.Graphics]::FromHwnd([IntPtr]::Zero); $dpiK = $gr0.DpiX / 96.0; $gr0.Dispose() } catch {}
function Px([double]$v) { [int][Math]::Round($v * $dpiK) }
$cInk = [System.Drawing.Color]::FromArgb(27, 27, 27); $cGrey = [System.Drawing.Color]::FromArgb(95, 95, 95)
$cIn = [System.Drawing.Color]::FromArgb(31, 107, 52); $cNew = [System.Drawing.Color]::FromArgb(0, 80, 181); $cDel = [System.Drawing.Color]::FromArgb(176, 28, 28)
$font = New-Object System.Drawing.Font('Malgun Gothic', 9.5); $fontB = New-Object System.Drawing.Font('Malgun Gothic', 9.5, [System.Drawing.FontStyle]::Bold)
$form = New-Object System.Windows.Forms.Form
$form.Text = $title; $form.Font = $font; $form.StartPosition = 'CenterScreen'; $form.AutoScaleMode = 'None'
$area = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$W = [Math]::Min(1040, [int]($area.Width / $dpiK) - 20); $H = [Math]::Min(800, [int]($area.Height / $dpiK) - 60)
$form.ClientSize = New-Object System.Drawing.Size((Px $W), (Px $H))
$form.MinimumSize = New-Object System.Drawing.Size((Px 900), (Px ([Math]::Min(620, $H))))
function Put($ctl, $x, $y, $w, $h, $anchor) { $ctl.SetBounds((Px $x), (Px $y), (Px $w), (Px $h)); $ctl.Anchor = $anchor; $form.Controls.Add($ctl) }

$lbGame = New-Object System.Windows.Forms.Label; $lbGame.Text = '게임 폴더'; $lbGame.TextAlign = 'MiddleLeft'; Put $lbGame 16 14 70 28 'Top,Left'
$tbGame = New-Object System.Windows.Forms.TextBox; $tbGame.ReadOnly = $true; $tbGame.BackColor = [System.Drawing.Color]::White; Put $tbGame 88 16 ($W - 88 - 160) 26 'Top,Left,Right'
$btGame = New-Object System.Windows.Forms.Button; $btGame.Text = '다른 폴더 고르기'; Put $btGame ($W - 148) 13 132 30 'Top,Right'

# 목록은 표(DataGridView)로 그린다. 켬/끔은 $S.on 에 들고 있고 표는 보여 주기만 한다.
$gv = New-Object System.Windows.Forms.DataGridView
$gv.ReadOnly = $true; $gv.AllowUserToAddRows = $false; $gv.AllowUserToDeleteRows = $false; $gv.AllowUserToResizeRows = $false; $gv.AllowUserToResizeColumns = $false
$gv.RowHeadersVisible = $false; $gv.ColumnHeadersVisible = $false; $gv.MultiSelect = $false; $gv.SelectionMode = 'FullRowSelect'; $gv.CellBorderStyle = 'None'; $gv.BorderStyle = 'FixedSingle'
$gv.BackgroundColor = [System.Drawing.Color]::White; $gv.ScrollBars = 'Vertical'; $gv.StandardTab = $true; $gv.RowTemplate.Height = Px 25; $gv.ShowCellToolTips = $false
$gv.DefaultCellStyle.SelectionBackColor = [System.Drawing.Color]::FromArgb(204, 232, 255); $gv.DefaultCellStyle.SelectionForeColor = $cInk; $gv.DefaultCellStyle.ForeColor = $cInk
$cc = New-Object System.Windows.Forms.DataGridViewCheckBoxColumn; $cc.Width = Px 38; [void]$gv.Columns.Add($cc)
foreach ($x in @(188, 100, 96)) { $c1 = New-Object System.Windows.Forms.DataGridViewTextBoxColumn; $c1.Width = Px $x; [void]$gv.Columns.Add($c1) }
$gv.Columns[2].AutoSizeMode = 'Fill'; $gv.Columns[3].DefaultCellStyle.Alignment = 'MiddleRight'; $gv.Columns[3].DefaultCellStyle.Padding = New-Object System.Windows.Forms.Padding(0, 0, (Px 8), 0)
$rowOf = @{}; $grpRow = @{}
$cBlue = [System.Drawing.Color]::FromArgb(0, 51, 153)
foreach ($g in $groups) {
  $i = $gv.Rows.Add(); $r = $gv.Rows[$i]; $grpRow[$g[0]] = $r
  # 제목 줄에는 체크 칸이 없다. 체크 칸 열의 빈 값(false)을 물려받으면 표가 오류 창을 띄우므로 빈 글자로 정해 둔다
  $r.Cells[0] = New-Object System.Windows.Forms.DataGridViewTextBoxCell; $r.Cells[0].Style.NullValue = ''; $r.Cells[0].Value = ''
  $r.DefaultCellStyle.BackColor = [System.Drawing.Color]::FromArgb(243, 246, 251); $r.DefaultCellStyle.SelectionBackColor = $r.DefaultCellStyle.BackColor
  $r.Cells[1].Style.Font = $fontB; $r.Cells[1].Style.ForeColor = $cBlue; $r.Cells[1].Style.SelectionForeColor = $cBlue; $r.Cells[1].Value = $g[1]
  $r.Cells[3].Style.ForeColor = $cGrey; $r.Cells[3].Style.SelectionForeColor = $cGrey
  foreach ($o in $opts) {
    if ($o.g -ne $g[0]) { continue }
    $i = $gv.Rows.Add(); $r = $gv.Rows[$i]; $r.Tag = $o.id; $rowOf[$o.id] = $r; $S.on[$o.id] = $false
    $r.Cells[0].Value = $false; $r.Cells[1].Value = $o.n; $r.Cells[2].Value = $o.a; $r.Cells[2].Style.ForeColor = [System.Drawing.Color]::FromArgb(68, 68, 68)
  }
}
$gv.Add_DataError({ param($src, $e) $e.ThrowException = $false; $S.gridErr++ })   # 표가 스스로 오류 창을 띄우지 않게 함(시험에서는 0 이어야 함)
Put $gv 16 54 540 ($H - 54 - 66) 'Top,Bottom,Left'

$pn = New-Object System.Windows.Forms.Panel; $pn.BackColor = [System.Drawing.Color]::FromArgb(250, 250, 250); $pn.BorderStyle = 'FixedSingle'
Put $pn 568 54 ($W - 568 - 16) ($H - 54 - 66) 'Top,Bottom,Left,Right'
$pw = $pn.ClientSize.Width; $ph = $pn.ClientSize.Height
$pic = New-Object System.Windows.Forms.PictureBox; $pic.SizeMode = 'Zoom'; $pic.SetBounds((Px 12), (Px 12), ($pw - (Px 24)), [int](($pw - (Px 24)) * 0.7225)); $pic.Anchor = 'Top,Left,Right'; $pic.BackColor = $pn.BackColor; $pn.Controls.Add($pic)
$lbName = New-Object System.Windows.Forms.Label; $lbName.Font = New-Object System.Drawing.Font('Malgun Gothic', 13, [System.Drawing.FontStyle]::Bold); $lbName.Anchor = 'Top,Left,Right'; $pn.Controls.Add($lbName)
$tbText = New-Object System.Windows.Forms.TextBox; $tbText.Multiline = $true; $tbText.ReadOnly = $true; $tbText.BorderStyle = 'None'; $tbText.BackColor = $pn.BackColor; $tbText.TabStop = $false; $tbText.ScrollBars = 'None'
$tbText.Anchor = 'Top,Bottom,Left,Right'; $pn.Controls.Add($tbText)
$lbBase = New-Object System.Windows.Forms.Label; $lbBase.ForeColor = $cGrey; $lbBase.Font = New-Object System.Drawing.Font('Malgun Gothic', 8.5)
$lbBase.Text = "항상 들어가는 것: 출진 미리보기 튕김 수정, 전투 AI 수정`r`n일본판 San12PK.exe에는 대전맵 5곳만 들어갑니다."
$lbBase.SetBounds((Px 12), ($ph - (Px 80)), ($pw - (Px 24)), (Px 72)); $lbBase.Anchor = 'Bottom,Left,Right'; $pn.Controls.Add($lbBase)

# 첫 그림(images\first.jpg 가 있을 때만): 창을 열면 오른쪽 칸 전체를 덮고, 목록에서 항목을 누르면 사라진다. 칸 비율이 다르면 남는 자리는 그림 아래쪽의 어두운 색
$cover = New-Object System.Windows.Forms.PictureBox; $cover.SizeMode = 'Zoom'; $cover.Dock = 'Fill'; $cover.BackColor = [System.Drawing.Color]::FromArgb(16, 10, 17); $cover.Visible = $false; $pn.Controls.Add($cover); $cover.BringToFront()

$btDef = New-Object System.Windows.Forms.Button; $btDef.Text = '추천대로 고르기'; Put $btDef 16 ($H - 52) 128 36 'Bottom,Left'
$btOff = New-Object System.Windows.Forms.Button; $btOff.Text = '전부 되돌리기'; Put $btOff 152 ($H - 52) 118 36 'Bottom,Left'
$pb = New-Object System.Windows.Forms.ProgressBar; $pb.Style = 'Marquee'; $pb.MarqueeAnimationSpeed = 30; $pb.Visible = $false; Put $pb 282 ($H - 40) 120 12 'Bottom,Left'
$lbSum = New-Object System.Windows.Forms.Label; $lbSum.TextAlign = 'MiddleRight'; $lbSum.AutoEllipsis = $true; Put $lbSum 410 ($H - 56) ($W - 410 - 152) 44 'Bottom,Left,Right'
$btGo = New-Object System.Windows.Forms.Button; $btGo.Text = '적용하기'; $btGo.Font = $fontB; $btGo.FlatStyle = 'Flat'; $btGo.FlatAppearance.BorderSize = 0; Put $btGo ($W - 140) ($H - 52) 124 36 'Bottom,Right'

# ---- 보이기 ----
# $S.view = 지금 오른쪽 칸에 보이는 것: 'first'(첫 그림), 'done'(적용 끝), 그 밖에는 항목 id
function LoadPic([string]$name) {
  # 그림이 없거나 깨졌으면 $null. 그림 때문에 적용을 못 하는 일이 없게 한다. (새 Bitmap 에 옮겨 그려서 끝까지 읽히는지 여기서 확인)
  $ms = $null; $im = $null
  try {
    $ms = New-Object System.IO.MemoryStream(,[System.IO.File]::ReadAllBytes([System.IO.Path]::Combine($here, 'images', "$name.jpg")))
    $im = [System.Drawing.Image]::FromStream($ms); return (New-Object System.Drawing.Bitmap($im))
  } catch { return $null } finally { if ($im) { $im.Dispose() }; if ($ms) { $ms.Dispose() } }
}
function SetPic($box, $im) { $old = $box.Image; $box.Image = $im; if ($old) { $old.Dispose() } }
function ShowRight($im, [string]$name, [string]$t) {
  $cover.Visible = $false; SetPic $cover $null; SetPic $pic $im
  $pic.Visible = ($null -ne $pic.Image)
  # 그림은 지금 폭에 맞추되, 아래에 이름과 설명이 들어갈 자리(190)는 남긴다
  $pic.Height = [Math]::Max((Px 60), [Math]::Min([int]($pic.Width * 0.7225), $lbBase.Top - (Px 12) - (Px 190)))
  $y = $(if ($pic.Image) { $pic.Bottom + (Px 10) } else { Px 14 })
  $lbName.SetBounds((Px 9), $y, ($pn.ClientSize.Width - (Px 20)), (Px 30)); $lbName.Text = $name
  $tbText.SetBounds((Px 12), ($y + (Px 36)), ($pn.ClientSize.Width - (Px 24)), [Math]::Max((Px 40), $lbBase.Top - $y - (Px 42))); $tbText.Text = $t
  # 설명이 칸보다 길 때만 굴림 막대
  $need = [System.Windows.Forms.TextRenderer]::MeasureText($t, $tbText.Font, (New-Object System.Drawing.Size(($tbText.Width - 8), 0)), 'WordBreak,TextBoxControl').Height
  $tbText.ScrollBars = $(if ($need -gt $tbText.Height) { 'Vertical' } else { 'None' })
}
function ShowDetail([string]$id) {
  $o = $byId[$id]; $S.sel = $id; $S.view = $id
  $t = $o.t; if ($S.lock[$id]) { $t = "지금은 바꿀 수 없습니다: $($S.lock[$id])`r`n`r`n$t" }
  ShowRight (LoadPic $id) $o.n $t
}
function ShowFirst() {
  # 첫 그림을 못 읽으면 $false (부르는 쪽이 첫 항목을 보여 줌)
  $im = LoadPic 'first'; if (-not $im) { return $false }
  SetPic $cover $im; $cover.Visible = $true; $cover.BringToFront(); $S.view = 'first'; return $true
}
function ShowDone() {
  $im = LoadPic 'done'; if (-not $im) { return $false }
  $S.view = 'done'; ShowRight $im '적용이 끝났습니다' "평소처럼 게임을 실행하세요.`r`n`r`n이 폴더의 backup 폴더는 되돌릴 때 필요하니 지우지 마세요."
  $gv.ClearSelection(); return $true
}
function Redraw() { if ($S.view -eq 'done') { [void](ShowDone) } elseif ($S.view -ne 'first') { ShowDetail $S.sel } }
function Changes() {
  # 지금 게임과 다른 것: @(이름, 넣기/빼기)
  $r = @()
  foreach ($o in $opts) {
    if ($S.lock[$o.id]) { continue }
    $on = $S.on[$o.id]; $c = $S.cur[$o.id]
    if ($on -and $c -ne 'on') { $r += ,@($o.n, '넣기') } elseif ((-not $on) -and ($c -eq 'on' -or $c -eq 'part')) { $r += ,@($o.n, '빼기') }
  }
  return ,$r
}
function Refresh-View() {
  foreach ($o in $opts) {
    $row = $rowOf[$o.id]; $on = $S.on[$o.id]; $c = $S.cur[$o.id]; $row.Cells[0].Value = $on; $f = $font
    if (-not $S.ready) { $tx = ''; $co = $cGrey }
    elseif ($S.jpOnly) { $tx = '해당 없음'; $co = $cGrey }
    elseif ($S.lock[$o.id] -like $clash) { $tx = '겹침'; $co = $cDel }
    elseif ($S.lock[$o.id]) { $tx = '바꿀 수 없음'; $co = $cGrey }
    elseif ($on -and $c -eq 'on') { $tx = '들어 있음'; $co = $cIn }
    elseif ($on) { $tx = '넣을 예정'; $co = $cNew; $f = $fontB }
    elseif ($c -eq 'on' -or $c -eq 'part') { $tx = '뺄 예정'; $co = $cDel; $f = $fontB }
    else { $tx = '꺼짐'; $co = $cGrey }
    $cl = $row.Cells[3]; $cl.Value = $tx; $cl.Style.ForeColor = $co; $cl.Style.SelectionForeColor = $co; $cl.Style.Font = $f
  }
  foreach ($g in $groups) {
    $all = @($opts | Where-Object { $_.g -eq $g[0] }); $n = @($all | Where-Object { $S.on[$_.id] }).Count
    $grpRow[$g[0]].Cells[3].Value = "$n/$($all.Count) 고름"
  }
  $ok = $S.ready -and -not $S.busy; $ch = Changes
  $need = ($ch.Count -gt 0) -or ($S.base -ne 'on')
  $retry = (-not $S.ready) -and (-not $S.busy) -and [bool]$S.game   # 상태를 못 읽었으면(게임이 켜져 있는 등) 다시 확인하는 단추로 씀
  $btGo.Text = $(if ($retry) { '다시 확인' } else { '적용하기' })
  $btGo.Enabled = ($ok -and $need) -or $retry; $btGo.BackColor = $(if ($btGo.Enabled) { [System.Drawing.Color]::FromArgb(0, 103, 192) } else { [System.Drawing.Color]::FromArgb(204, 204, 204) }); $btGo.ForeColor = [System.Drawing.Color]::White
  $btOff.Enabled = $ok -and ($S.base -ne 'off' -or @($opts | Where-Object { $S.cur[$_.id] -eq 'on' }).Count -gt 0); $btDef.Enabled = $ok -and -not $S.jpOnly; $btGame.Enabled = -not $S.busy
  $pb.Visible = $S.busy
  if ($S.busy) { return }
  $lbSum.ForeColor = $cInk
  if (-not $S.ready) { return }
  if ($S.jpOnly) { $lbSum.Text = $(if ($need) { '일본판만 있습니다. 적용하면 대전맵 5곳과 항상 들어가는 것이 들어갑니다.' } else { '일본판에 모두 들어 있습니다.' }) }
  elseif ($S.base -eq 'off') { $lbSum.Text = "처음 적용합니다. 고른 것 $(@($opts | Where-Object { $S.on[$_.id] }).Count)개를 넣습니다." }
  elseif ($S.base -eq 'old') { $lbSum.Text = '앞서 받은 v1.0.0 이 들어 있습니다. 적용하기를 누르면 12-26 수정판으로 바뀝니다.' }
  elseif ($ch.Count -gt 0) {
    $w = @($ch | ForEach-Object { "$($_[0]) $($_[1])" })
    $lbSum.Text = "바뀌는 것 $($ch.Count)개: " + $(if ($w.Count -gt 4) { ($w[0..3] -join ', ') + ' 등' } else { $w -join ', ' })
  }
  elseif ($S.base -ne 'on') { $lbSum.Text = '적용이 덜 끝난 상태입니다. 적용하기를 누르면 이어서 마칩니다.' }
  else { $lbSum.Text = '바뀌는 것이 없습니다.' }
  $n = @($opts | Where-Object { $S.lock[$_.id] -like $clash }).Count; if ($n) { $lbSum.Text += " 다른 모드와 겹치는 $($n)개는 뺍니다." }
}
function SetChecks([scriptblock]$rule) {
  foreach ($o in $opts) { if (-not $S.lock[$o.id]) { $S.on[$o.id] = [bool](& $rule $o) } }
  Refresh-View
}
function Toggle($id) {
  if (-not $id -or -not $S.ready -or $S.busy -or $S.jpOnly -or $S.lock[$id]) { return }
  $S.on[$id] = -not $S.on[$id]; Refresh-View
}

# ---- run.ps1 부르기 (숨은 창에서 돌고, 결과는 파일로 받음) ----
function Q([string]$s) { if ($s.EndsWith('\')) { $s += '\' }; '"' + $s + '"' }
function StartJob([string]$kind, [string]$extra) {
  if ($S.view -eq 'done') { ShowDetail $S.sel }   # 다시 적용하거나 되돌리는 동안 «끝났습니다»가 남아 있지 않게
  $S.kind = $kind; $S.busy = $true; $S.out = [System.IO.Path]::GetTempFileName()
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = [System.IO.Path]::Combine($PSHOME, 'powershell.exe')
  $psi.Arguments = "-NoProfile -NonInteractive -ExecutionPolicy Bypass -File $(Q $patchPs) -Game $(Q $S.game) -Out $(Q $S.out) $extra"
  $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
  $lbSum.ForeColor = $cInk; $lbSum.Text = '시작하는 중...'
  Refresh-View
  try { $S.proc = [System.Diagnostics.Process]::Start($psi); $timer.Start() }
  catch { $S.busy = $false; Fail "실행하지 못했습니다: $_" }
}
function ReadOut() {
  try {
    $fs = New-Object System.IO.FileStream($S.out, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try { $rd = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::UTF8); $x = $rd.ReadToEnd() } finally { $fs.Close() }
    return ,@($x -split "`r?`n" | Where-Object { $_ })
  } catch { return ,@() }
}
function Say([string]$text, [string]$icon) { if ($S.quiet) { $S.said = $text } else { [void][System.Windows.Forms.MessageBox]::Show($form, $text, $title, 'OK', $icon) } }
function Ask([string]$text) { if ($S.quiet) { $S.said = $text; return $true }; return ([System.Windows.Forms.MessageBox]::Show($form, $text, $title, 'YesNo', 'Question', 'Button2') -eq 'Yes') }
function Fail([string]$why) {
  $hit = $why -like '다른 모드와 겹쳐서*'; $why = $why -replace '¶', "`n"
  if ($why -match 'denied|거부') { $why += "`n`n게임 폴더에 쓸 권한이 없는 것 같습니다. 적용.bat 을 마우스 오른쪽 단추로 눌러 «관리자 권한으로 실행»해 보세요." }
  $S.busy = $false; Refresh-View
  $lbSum.ForeColor = $cDel; $lbSum.Text = $(if ($hit) { '다른 모드와 겹쳐서 멈췄습니다. 바꾼 것은 없습니다.' } elseif ($S.kind -eq 'status') { '게임 상태를 확인하지 못했습니다.' } else { '끝까지 마치지 못했습니다.' })
  Say $why 'Warning'
}
function LoadStatus([string]$after) {
  $S.after = $after; $S.ready = $false; $S.cur = @{}; $S.lock = @{}; $S.other = @(); $S.base = 'unknown'; $S.jpOnly = $false
  $tbGame.Text = $S.game
  if (-not $S.game) { Refresh-View; $lbSum.ForeColor = $cDel; $lbSum.Text = '게임 폴더를 찾지 못했습니다. «다른 폴더 고르기»를 눌러 주세요.'; return }
  if (IsVanilla $S.game) {
    $S.kind = 'status'; Fail "이 게임에는 와룡패치가 없습니다. 이 맵들은 와룡패치 위에 들어가므로 와룡패치를 먼저 깔아 주세요.`n`n와룡패치를 깐 뒤 «다시 확인»을 누르면 됩니다."; return
  }
  StartJob 'status' '-Status'
}
function FinishJob() {
  $r = ReadOut; try { [System.IO.File]::Delete($S.out) } catch {}
  $err = @($r | Where-Object { $_ -like 'ERROR *' }); $ok = ($r -contains 'OK')
  $kind = $S.kind
  if ($err.Count -gt 0 -or -not $ok) {
    $why = $(if ($err.Count -gt 0) { $err[0].Substring(6) } else { "중간에 멈췄습니다. 이 폴더의 log_ 로 시작하는 파일에 기록이 있습니다." })
    if ($kind -eq 'status') { if ($S.after -eq 'failed') { $why = $S.failed }; Fail $why } else { $S.failed = $why; LoadStatus 'failed' }
    return
  }
  if ($kind -ne 'status') { LoadStatus $kind; return }
  $have = @($r | Where-Object { $_ -like 'HAVE *' })
  if ($have.Count) {   # 덕왕패치 등으로 이미 들어 있음: 알리기만 하고 목록은 잠근 채로 둔다
    $S.busy = $false; Refresh-View; $lbSum.ForeColor = $cIn; $lbSum.Text = '이미 들어 있음. 바꾼 것은 없습니다.'
    Say ($have[0].Substring(5) -replace '¶', "`n") 'Information'; return
  }
  foreach ($l in $r) {
    $p = $l.Split([char[]]' ', 4)
    if ($p[0] -eq 'OPT') {
      $v = $p[2]; if ($v -like 'lock*') { $S.lock[$p[1]] = $l.Substring($l.IndexOf($v) + $v.Length + 1); $S.cur[$p[1]] = $(if ($v -eq 'lockon') { 'on' } else { 'off' }) } else { $S.cur[$p[1]] = $v }
    } elseif ($p[0] -eq 'BASE') { $S.base = $p[1] } elseif ($p[0] -eq 'JPONLY') { $S.jpOnly = $true } elseif ($p[0] -eq 'OTHER') { $S.other += $l.Substring(6) }
  }
  if ($S.base -eq 'unknown' -or (-not $S.jpOnly -and $S.cur.Count -ne $opts.Count)) { throw '상태를 다 읽지 못했습니다.' }
  foreach ($o in $opts) {
    $c = $S.cur[$o.id]
    $S.on[$o.id] = [bool]$(if ($S.jpOnly) { $false } elseif ($S.lock[$o.id]) { $c -eq 'on' } elseif ($S.base -eq 'off') { $o.def -or $c -eq 'on' } else { $c -eq 'on' -or $c -eq 'part' })
  }
  $S.ready = $true; $S.busy = $false; Refresh-View; Redraw
  switch ($S.after) {
    'apply'   { $lbSum.ForeColor = $cIn; $lbSum.Text = '적용이 끝났습니다. 평소처럼 게임을 실행하세요.'; if (-not (ShowDone)) { Say "적용이 끝났습니다.`n평소처럼 게임을 실행하세요.`n`n이 폴더의 backup 폴더는 되돌릴 때 필요하니 지우지 마세요." 'Information' } }
    'restore' {
      $left = @($opts | Where-Object { $S.lock[$_.id] -like $clash })
      $lbSum.ForeColor = $cIn; $lbSum.Text = '전부 되돌렸습니다.'
      if ($left.Count) { $lbSum.Text = "되돌렸습니다. 다른 모드와 겹치는 항목 $($left.Count)개는 그대로 두었습니다."; Say "되돌렸습니다.`n`n다만 아래 항목은 다른 모드와 겹쳐서 건드리지 않았습니다. 이 패치로 넣은 뒤에 다른 모드가 바꾼 것이라면, 그 모드를 먼저 뺀 뒤 다시 되돌려 주세요.`n`n- $(@($left | ForEach-Object { $_.n }) -join "`n- ")" 'Warning' }
      else { Say '전부 되돌렸습니다. 게임이 이 패치를 넣기 전 상태로 돌아갔습니다.' 'Information' }
    }
    'failed'  { $S.kind = 'apply'; Fail $S.failed }
  }
}
$timer = New-Object System.Windows.Forms.Timer; $timer.Interval = 200
$timer.Add_Tick({
  if (-not $S.proc) { $timer.Stop(); return }
  $done = $S.proc.HasExited
  if (-not $done) { $st = @((ReadOut) | Where-Object { $_ -like 'STEP *' }); if ($st.Count -gt 0) { $lbSum.Text = $st[-1].Substring(5) + '...' }; return }
  $timer.Stop(); $S.proc.Dispose(); $S.proc = $null
  try { FinishJob } catch { $S.kind = 'status'; $S.ready = $false; Fail "결과를 읽는 중 오류가 났습니다: $_" }
})
function ModNotice() {
  # 다른 모드가 바꾼 것이 있으면 적용하기 전에 알리는 글. 없으면 빈 글
  $hit = @($opts | Where-Object { $S.lock[$_.id] -like $clash }); $t = ''
  if ($hit.Count) {
    $t = "다른 모드와 겹치는 항목이 있습니다.`n`n" + (@($hit | ForEach-Object { "- $($_.n)`n   $($S.lock[$_.id].Substring($clash.Length - 1))." }) -join "`n")
    $t += "`n`n겹치는 항목만 빼고 넣으면 그 모드가 바꾼 것은 그대로 남습니다."
  }
  if ($S.other.Count) {
    $o = @($S.other); if ($o.Count -gt 6) { $o = @($o[0..5]) + "그 밖에 $($o.Count - 6)개" }
    $t += $(if ($t) { "`n`n아래 파일에는 다른 모드가 바꾼 다른 자리도 있습니다. 이 패치가 쓰는 자리가 아니라서 그대로 두고 넣습니다.`n`n- " } else { "다른 모드가 바꾼 파일이 있지만 이 패치가 쓰는 자리와는 겹치지 않습니다. 그대로 두고 넣습니다.`n`n- " }) + ($o -join "`n- ")
  }
  if ($t) { $t += "`n`n깔린 모드가 많으면 게임 폴더를 따로 하나 더 두고 그쪽에 넣는 것이 가장 안전합니다." }
  return $t
}
function DoApply() {
  $t = ModNotice
  if ($t -and $S.told -ne "$($S.game)|$t") {   # 같은 내용은 창을 연 동안 한 번만 묻는다
    if (-not (Ask "$t`n`n이대로 적용할까요? «아니요»를 누르면 아무것도 바꾸지 않습니다.")) { $lbSum.ForeColor = $cInk; $lbSum.Text = '적용하지 않았습니다. 바꾼 것은 없습니다.'; return }
    $S.told = "$($S.game)|$t"
  }
  $sel = @($opts | Where-Object { $S.on[$_.id] } | ForEach-Object { $_.id })
  $pick = $(if ($sel.Count -gt 0) { $sel -join ',' } else { 'none' })
  StartJob 'apply' "-Pick $pick"
}
function DoRestore() {
  if (Ask "이 패치가 바꾼 것을 전부 되돌릴까요?`n`n맵이 모두 빠지고, 항상 들어가는 것도 함께 빠집니다.") { StartJob 'restore' '-Restore' }
}

$gv.Add_CellClick({ param($src, $e)
  # 이미 골라져 있던 줄을 누르면 SelectionChanged 가 안 오므로 여기서도 설명으로 바꾼다
  if ($e.RowIndex -ge 0) { $id = $gv.Rows[$e.RowIndex].Tag; if ($id -and $S.view -ne $id) { ShowDetail $id } }
  if ($e.RowIndex -ge 0 -and $e.ColumnIndex -eq 0) { Toggle $gv.Rows[$e.RowIndex].Tag } })
$gv.Add_CellDoubleClick({ param($src, $e) if ($e.RowIndex -ge 0 -and $e.ColumnIndex -gt 0) { Toggle $gv.Rows[$e.RowIndex].Tag } })
$gv.Add_KeyDown({ param($src, $e) if ($e.KeyCode -eq 'Space' -and $gv.CurrentRow) { $e.Handled = $true; Toggle $gv.CurrentRow.Tag } })
$gv.Add_SelectionChanged({ if ($S.shown -and $gv.SelectedRows.Count -gt 0 -and $gv.SelectedRows[0].Tag) { ShowDetail $gv.SelectedRows[0].Tag } })
$btDef.Add_Click({ SetChecks { param($o) $o.def } })
$btGo.Add_Click({ if ($S.ready) { DoApply } else { LoadStatus '' } })
$btOff.Add_Click({ DoRestore })
$btGame.Add_Click({
  $d = New-Object System.Windows.Forms.FolderBrowserDialog; $d.Description = '삼국지12 파워업키트가 깔린 폴더(San12WPK.exe 가 있는 곳)를 골라 주세요.'; $d.ShowNewFolderButton = $false
  if ($S.game) { $d.SelectedPath = $S.game }
  if ($d.ShowDialog($form) -eq 'OK') {
    if (HasGame $d.SelectedPath) {
      $S.game = $d.SelectedPath; try { [System.IO.File]::WriteAllText($rememberFile, $S.game) } catch {}
      LoadStatus ''
    } else { Say '그 폴더에는 삼국지12 파워업키트가 없습니다.' 'Warning' }
  }
})
$form.Add_FormClosing({ param($src, $e) if ($S.busy -and $S.kind -ne 'status') { $e.Cancel = $true; Say '게임 파일을 바꾸는 중입니다. 끝날 때까지 기다려 주세요.' 'Information' } })
$form.Add_Resize({ if ($S.shown -and $S.sel) { Redraw } })
$form.Add_Shown({
  # 적용.bat 이 콘솔을 숨기려고 넘긴 "숨김"은 이 프로그램이 처음 보이는 창에 먹는다. 한 번 더 보이게 하면 풀린다
  try { [void][WrSel.Dpi]::ShowWindow($form.Handle, 5) } catch {}
  $form.Activate(); $gv.CurrentCell = $rowOf['jt'].Cells[1]; if ($S.view -eq 'first') { $gv.ClearSelection() }; $S.shown = $true
  if (-not $S.game) { $S.game = FindGame }; LoadStatus '' })
$S.sel = 'jt'; Refresh-View; if (-not (ShowFirst)) { ShowDetail 'jt' }
if (-not $NoShow) {
  # 위와 같은 까닭: 안 보이는 작은 창을 먼저 띄웠다 닫아 "숨김"을 거기에 쓰게 한다
  try { $f0 = New-Object System.Windows.Forms.Form; $f0.ShowInTaskbar = $false; $f0.Opacity = 0; $f0.FormBorderStyle = 'None'; $f0.StartPosition = 'Manual'; $f0.SetBounds(-3000, -3000, 1, 1); $f0.Show(); $f0.Close(); $f0.Dispose() } catch {}
  [System.Windows.Forms.Application]::Run($form)
}
