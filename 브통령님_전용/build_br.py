# 브통령님 게임 전용 전장패치 묶음을 만든다: 와롵특기 전용 묶음(푼 폴더) + 아래에서 바꾼 것
#   python3 build_br.py <와롵특기 전용 묶음을 푼 폴더> <나올 폴더>
# 이 게임이 와롵특기와 다른 점: resfiles_22_pk.bin 이 없음(맵에 쓰지 않는 파일), San12PK.exe 가 우리가 아는 일본판이 아님(손대지 않음)
import os, re, shutil, sys
H = os.path.dirname(os.path.abspath(__file__)); src, dst = sys.argv[1:3]
V = re.search(r'_(v[\d.]+)$', src.rstrip('/')).group(1); out = os.path.join(dst, f'San12PK_브통령님_전장패치_{V}')
assert not os.path.exists(out), out; shutil.copytree(src, out)
CLS = [x for x in open(os.path.join(H, 'cls_br.txt'), encoding='utf-8').read().split('\n') if x]
def text(p):
    b = open(p, 'rb').read(); return b.decode('utf-8-sig').replace('\r\n', '\n'), b[:3] == b'\xef\xbb\xbf', b'\r\n' in b
def save(p, s, bom, crlf): open(p, 'wb').write((b'\xef\xbb\xbf' if bom else b'') + (s.replace('\n', '\r\n') if crlf else s).encode())
def edit(name, reps):
    p = os.path.join(out, name); s, bom, crlf = text(p)
    for a, c, *n in reps:
        k = len(re.findall(a, s, re.S)); assert k == (n[0] if n else 1), (name, a, k); s = re.sub(a, lambda m: m.expand(c) if '\\1' in c else c, s, flags=re.S)
    save(p, s, bom, crlf)
STEAM = r" *'[CD]:\\Program Files \(x86\)\\Steam\\steamapps\\common\\San12WPK'"
edit('patch.ps1', [
    ('와롵특기 한방패치 전용 전장패치', '브통령님 게임 전용 전장패치'),
    (r"\(Split-Path \$here -Parent\)," + STEAM + ',' + STEAM + r'\)', '(Split-Path $here -Parent))   # 다른 게임에 들어가지 않게 스팀 폴더는 찾지 않는다'),
    (r"return \(\(Test-Path -LiteralPath \(\[System\.IO\.Path\]::Combine\(\$d, \$exeName\)\)\) -or [^\n]*?\$jpName\)\)\)\)", 'return (Test-Path -LiteralPath ([System.IO.Path]::Combine($d, $exeName)))'),
    (r'San12PK CostModZ\.exe 도 San12PK\.exe 도 없습니다', 'San12PK CostModZ.exe 가 없습니다', 2),
    (r'San12PK CostModZ\.exe 또는 San12PK\.exe 가', 'San12PK CostModZ.exe 가'),
    (r"\$must = @\(\n[^\n]*resfiles_22_pk\.bin[^\n]*\n\)", '$must = @()   # resfiles_22_pk.bin 은 이 게임에 없고, 맵을 넣거나 만들 때 쓰지도 않는다'),
    (r"Write-Host '확인 AI 지점 원판'\n", ''),
    (r'\$hasJp = Test-Path -LiteralPath \$jpExe', '$hasJp = $false   # San12PK.exe 는 우리가 아는 일본판이 아니므로 읽지도 바꾸지도 않는다'),
    ('파워업키트·와롵특기 한방패치가 설치돼 있어야 합니다', '브통령님 게임 폴더가 맞는지 확인해 주세요'), ('와롵특기의 판이 다르면', '게임의 판이 다르면'), ('와롵특기의 resfiles_05_pk 는 1,552바이트 뒤', '이 게임의 resfiles_05_pk 는 3,648바이트 뒤'), ('와롵특기 기준 원본', '이 묶음이 맞춘 게임의 원본', 2)])
edit('run.ps1', [('와롵특기 전용 전장패치', '브통령님 게임 전용 전장패치'), (r"@\('Logic00\.cls'[^)]*\)", '@(' + ', '.join("'%s'" % x.replace("'", "''") for x in CLS) + ')'),
    (r"@\('San12PK CostModZ\.exe', 'San12PK\.exe'\)", "@('San12PK CostModZ.exe')"),
    (r"  foreach \(\$r in @\(@\('HKCU:.*?San12WPK'\)\n(  foreach \(\$d in \$c\))", r'\1'),
    ('이 폴더의 위, 이 폴더, 스팀이 아는 폴더, 흔한 자리', '이 폴더의 위, 이 폴더 (다른 게임에 들어가지 않게 스팀 폴더는 찾지 않음)')])
edit('selector.ps1', [('와롵특기 전용 전장패치', '브통령님 게임 전용 전장패치', 2),
    (r"foreach \(\$n in 'San12PK CostModZ\.exe', 'San12PK\.exe', 'San12WPK\.exe'\)", "foreach ($n in @('San12PK CostModZ.exe'))"),
    (r"  \$steam = @\(\)\n.*?San12WPK'\)\n(  foreach \(\$d in \$c\))", r'\1'),
    ('와롵특기 실행 파일이 없음', '코스트모드 실행 파일이 없음'),
    ('이 게임에는 와롵특기 한방패치가 없습니다.*?다시 확인»을 누르면 됩니다', '이 폴더에는 San12PK CostModZ.exe 가 없습니다. 브통령님 게임 폴더를 골라 주세요'),
    (r'`r`n일본판 San12PK\.exe에는 성벽 있는 대전맵 3곳만 들어갑니다\.', '`r`n게임은 San12PK CostModZ.exe로 켜 주세요. 새 맵은 거기에서만 열립니다.'),
    (r'삼국지12 파워업키트가 깔린 폴더\(San12WPK\.exe 가 있는 곳\)', '브통령님 게임 폴더(San12PK CostModZ.exe 가 있는 곳)'),
    ('그 폴더에는 삼국지12 파워업키트가 없습니다', '그 폴더에는 San12PK CostModZ.exe 가 없습니다'),
    ('평소처럼 게임을 실행하세요', 'San12PK CostModZ.exe로 게임을 실행하세요', 3)])
p = os.path.join(out, '읽어주세요.txt'); s, bom, crlf = text(p)
m = re.search(r'역사 전투 맵 \d+개.*?(?=항상 들어가는 것 )', s, re.S).group(0); m, n = re.subn(r'  - (?:\d+개 맵 모두|만드는 도중의 판을) .*?(?=  - 주 성문은)', '', m, flags=re.S); assert n == 1
# 이번 판에서 바뀐 것: 맵이 같으므로 와롵특기 전용판의 글을 그대로 옮기고, 올리는 방법과 확인한 것은 이 묶음에 맞게 따로 쓴다
new = re.search(r'  %s 에서 바뀐 것\n(.*?)    - 와롵특기 전용 전장패치 v' % re.escape(V), s, re.S).group(1)
new = f'{V} 에서 바뀐 것\n' + re.sub(r'^  ', '', new, flags=re.M) + '  - 앞서 받은 판을 이미 넣었다면, 이 묶음을 새 폴더에 풀고 「적용.bat」을 열어 «적용하기»를 누르면 됩니다. 옛 폴더는 없어도 됩니다.\n'
size = re.search(r'resfiles_newmap\.bin +새로 만듦\(약 (\d+)MB\)', s).group(1)
r = open(os.path.join(H, '읽어주세요_틀.txt'), encoding='utf-8').read().replace('@V@', V).replace('@NEW@', new).replace('@SIZE@', size).replace('@MAPS@\n', m).replace('@CHECK@\n', open(os.path.join(H, '확인.txt'), encoding='utf-8').read())
save(p, r, bom, crlf); # 다른 모드 살피기 목록: 실행 파일 줄(X)은 와롵특기 전용판의 것 그대로, 나머지는 이 게임 파일의 크기와 해시
o = os.path.join(out, 'data/others.txt'); s, bom, crlf = text(o)
x = [l for l in s.split('\n') if l.startswith('X\t')]; assert len(x) == 1; save(o, x[0] + '\n' + open(os.path.join(H, 'others_br.txt'), encoding='utf-8').read(), bom, crlf)
for f in ('patch.ps1', 'run.ps1', 'selector.ps1', '읽어주세요.txt', 'data/others.txt'):   # 남은 옛 글이 없는지
    for i, l in enumerate(text(os.path.join(out, f))[0].split('\n'), 1):
        if '와롵' in l or 'steamapps' in l or ('22_pk' in l and '$must' not in l): print('확인할 줄', f, i, l[:140])
print(out)
