# 삼국지12 PK 와룡패치(CostModZ) 출진 표식 v1.0 : 켜기 / 끄기
#   켜면: 출진 편성 화면에서 총대장·부대장 특기가 있는 무장이 자리와 능력을 모두 채우면 카드가 반짝인다. 얼굴에 마우스를 올리면 필요한 능력이 보인다.
# 바꾸는 곳은 San12PK CostModZ.exe 의 네 자리뿐: 5바이트(파일 0x10848E), 6바이트(파일 0x198C8D0), 빈 자리 3984바이트(파일 0x1F55180), 빈 자리 641바이트(파일 0x1F5F400).
# 파일 전체가 아니라 이 네 자리만 보고 판단하므로 같은 exe 의 다른 자리를 바꾸는 패치와 함께 쓸 수 있다. 세이브와 다른 게임 파일은 건드리지 않는다.
# 끝 값: 0 됨(이미 되어 있음 포함), 1 오류, 2 게임 폴더 없음, 3 다른 값, 4 게임이 켜져 있음, 5 백업 실패, 6 자료 손상, 8 읽기 전용, 10 쓰기 실패
param([Parameter(Mandatory=$true)][ValidateSet('On','Off')][string]$Mode,[string]$Game='')
$ErrorActionPreference='Stop'
$here=$PSScriptRoot; if(-not $here){ $here=Split-Path -Parent $MyInvocation.MyCommand.Path }
$name='San12PK CostModZ.exe'
function Die($m,$c){ Write-Host ''; Write-Host ('멈춤: '+$m+' 아무것도 바꾸지 않았습니다.') -ForegroundColor Yellow; exit $c }
trap { Write-Host ''; Write-Host ('오류: '+$_) -ForegroundColor Red; exit 1 }
function GameIn([string]$d){ if(-not $d){ return $false }; try{ return (Test-Path -LiteralPath ([IO.Path]::Combine($d,$name))) }catch{ return $false } }
$Game=$Game.Trim().Trim('"')
if($Game -and -not (GameIn $Game)){ Die ("지정한 폴더에 $name 가 없습니다: $Game") 2 }
$up1=Split-Path $here -Parent; $up2=''; if($up1){ $up2=Split-Path $up1 -Parent }
$gdir=$null
foreach($c in @($Game,$here,$up1,$up2,'D:\Program Files (x86)\Steam\steamapps\common\San12WPK','C:\Program Files (x86)\Steam\steamapps\common\San12WPK')){ if(GameIn $c){ $gdir=$c; break } }
while(-not $gdir){
  $c=([string](Read-Host "게임 폴더($name 가 있는 곳)의 경로를 입력해 주세요")).Trim().Trim('"')
  if(GameIn $c){ $gdir=$c } else { Write-Host "그 폴더에 $name 가 없습니다." -ForegroundColor Yellow }
}
Write-Host "게임 폴더: $gdir"
if(Get-Process | Where-Object { $_.ProcessName -like 'San12*' }){ Die '게임이 켜져 있습니다. 게임을 끈 뒤 다시 실행해 주세요.' 4 }

function Load($f,$n,$h){
  $p=[IO.Path]::Combine($here,'data',$f)
  if(-not (Test-Path -LiteralPath $p)){ Die "data\$f 이 없습니다. 압축을 모두 풀었는지 확인해 주세요." 6 }
  [byte[]]$x=[IO.File]::ReadAllBytes($p)
  if($x.Length -ne $n -or (Get-FileHash -LiteralPath $p).Hash -ne $h){ Die "data\$f 이 이 판의 것이 아닙니다. 묶음을 다시 받아 주세요." 6 }
  return ,$x
}
[byte[]]$Code1=Load 'code1.bin' 3984 'C7EF8649ED84367A2C27E846040F5DC81BDCBF0579D891A581734C6AE9005860'
[byte[]]$Code2=Load 'code2.bin' 641 '569D34E1C9B7B6732CE37D912E01412548784B82842E90A59B252E244B1EE423'
$R=@(
  @{Off=0x10848E; Old=[byte[]](0xE8,0x0D,0xE7,0x03,0x00); New=[byte[]](0xE8,0x71,0xF0,0x04,0x37)},
  @{Off=0x198C8D0; Old=[byte[]](0x8B,0x40,0x04,0x8B,0x48,0x08); New=[byte[]](0xE9,0x8F,0x41,0x7D,0x35,0x90)},
  @{Off=0x1F55180; Old=(New-Object byte[] $Code1.Length); New=$Code1},
  @{Off=0x1F5F400; Old=(New-Object byte[] $Code2.Length); New=$Code2}
)
function Same($b,$o,[byte[]]$x){ if($b.Length -lt $o+$x.Length){ return $false }; for($i=0;$i -lt $x.Length;$i++){ if($b[$o+$i] -ne $x[$i]){ return $false } }; return $true }
$exe=[IO.Path]::Combine($gdir,$name); $fi=Get-Item -LiteralPath $exe
if($fi.IsReadOnly){ Die "$name 가 읽기 전용입니다. 파일 속성에서 읽기 전용을 끈 뒤 다시 실행해 주세요." 8 }
[byte[]]$b=[IO.File]::ReadAllBytes($exe)
$all=@(foreach($x in $R){ if(Same $b $x.Off $x.Old){'orig'}elseif(Same $b $x.Off $x.New){'new'}else{'other'} })
$s=$(if($all -contains 'other'){'other'}elseif($all -notcontains 'new'){'off'}elseif($all -notcontains 'orig'){'on'}else{'part'})
Write-Host ("지금 상태: {0}" -f $(switch($s){'off'{'꺼져 있음'} 'on'{'켜져 있음'} 'part'{'반쯤 들어가 있음'} default{'다른 값'}}))
if($s -eq 'other'){ Die '이 패치가 쓰는 자리에 다른 값이 들어 있습니다(다른 패치가 쓰고 있거나, 와룡패치의 다른 판).' 3 }
if($Mode -eq 'On' -and $s -eq 'on'){ Write-Host '이미 켜져 있습니다. 바꾼 것이 없습니다.'; exit 0 }
if($Mode -eq 'Off' -and $s -eq 'off'){ Write-Host '이미 꺼져 있습니다. 바꾼 것이 없습니다.'; exit 0 }
$bk=Join-Path $here 'backup'; if(-not (Test-Path -LiteralPath $bk)){ New-Item -ItemType Directory -Path $bk | Out-Null }
$bf=Join-Path $bk ($name+$(if($Mode -eq 'On'){'.before_on'}else{'.before_off'}))
Copy-Item -LiteralPath $exe -Destination $bf -Force
if((Get-FileHash -LiteralPath $bf).Hash -ne (Get-FileHash -LiteralPath $exe).Hash){ Die '백업 파일이 원본과 다릅니다.' 5 }
foreach($x in $R){ $n=$(if($Mode -eq 'On'){,$x.New}else{,$x.Old}); [Array]::Copy($n,0,$b,$x.Off,$n.Length) }
$sha=[Security.Cryptography.SHA256]::Create(); $want=[BitConverter]::ToString($sha.ComputeHash($b)).Replace('-','')
try{ [IO.File]::WriteAllBytes($exe,$b); $ok=((Get-FileHash -LiteralPath $exe).Hash -eq $want) }catch{ $ok=$false; Write-Host $_ -ForegroundColor Red }
if(-not $ok){
  try{ Copy-Item -LiteralPath $bf -Destination $exe -Force; $back=((Get-FileHash -LiteralPath $exe).Hash -eq (Get-FileHash -LiteralPath $bf).Hash) }catch{ $back=$false }
  if($back){ Write-Host '쓰기에 실패해서 바꾸기 전 파일로 되돌렸습니다. 바뀐 것은 없습니다.' -ForegroundColor Red }
  else { Write-Host "쓰기에 실패했습니다. $bf 를 게임 폴더의 $name 이름으로 복사하면 원래대로 돌아갑니다." -ForegroundColor Red }
  exit 10
}
if($Mode -eq 'On'){ Write-Host '켰습니다. 출진 편성 화면에서 총대장·부대장 카드에 표시가 나옵니다.' -ForegroundColor Green } else { Write-Host '껐습니다. 출진 편성 화면이 원래대로 돌아갑니다.' -ForegroundColor Green }
exit 0
