"""적벽을 전장패치 묶음 폴더에 더한다.  python3 add_cb.py <묶음 폴더> <준비판 폴더> [newmap 해시]
묶음 폴더 = San12PK_와룡_전장패치_공개판_v1.1.0 (와롵판은 이 다음에 build_rot.py). 이미 더한 폴더면 멈춘다."""
import sys, os, re, json, shutil, hashlib
K, P = sys.argv[1:3]; ARC = sys.argv[3] if len(sys.argv) > 3 else 'F' * 63 + 'E'
def rd(n): b = open(f'{K}/{n}', 'rb').read(); return b.decode('utf-8-sig').replace('\r\n', '\n'), b[:3] == b'\xef\xbb\xbf', b'\r\n' in b
def wr(n, s, bom, crlf): open(f'{K}/{n}', 'wb').write((b'\xef\xbb\xbf' if bom else b'') + (s.replace('\n', '\r\n') if crlf else s).encode())
def one(s, a, b): assert s.count(a) == 1, (a[:80], s.count(a)); return s.replace(a, b)
E = json.load(open(f'{P}/exe_바뀌는자리.json')); s, *f = rd('patch.ps1'); assert "id='cb'" not in s
# 1. 실행 파일 줄: 새값(꺼짐·켜짐 자리는 묶음의 기준 값을 따름)
rows = [(m, int(m[1])) for m in re.finditer(r"^  @\((\d+)L,'([0-9A-F]*)','([0-9A-F]*)'\)", s[s.index('\n$patches = @('):s.index('\n$patchesJp')], re.M)]
new = {}; v1 = []
OUT = {32867360: ('0B', 'C8'), 32874584: ('06', 'C8')}   # 광정·분지가 쓰던 도시 자리
for x in E:
    o = x['파일자리']; n = len(x['새값']) // 2; hit = [(m, a) for m, a in rows if a <= o and o + n <= a + len(m[3]) // 2]; assert len(hit) == 1, (o, len(hit)); m, a = hit[0]
    b = new.setdefault(a, [m, bytearray.fromhex(m[3])])[1]; ov, nv = bytes.fromhex(x['옛값']), bytes.fromhex(x['새값']); cur = bytes(b[o - a:o - a + n])
    diff = [k for k in range(n) if cur[k] != ov[k]]; assert all(o + k in OUT for k in diff), (o, cur.hex(), ov.hex())
    b[o - a:o - a + n] = nv
    k0 = 0
    for c in sorted(q for q in OUT if o <= q < o + n) + [o + n]:     # 도시 자리를 빼고 앞 판 값 → 이 판 값
        if c > o + k0 and x['옛값'][2 * k0:2 * (c - o)] != x['새값'][2 * k0:2 * (c - o)]: v1.append((o + k0, x['옛값'][2 * k0:2 * (c - o)], x['새값'][2 * k0:2 * (c - o)]))
        k0 = c - o + 1
for c, (a, b) in OUT.items(): v1.append((c, a, b))
for a, (m, b) in new.items(): s = one(s, m[0], f"  @({a}L,'{m[2]}','{b.hex().upper()}')")
zero = [r for r in v1 if not int(r[1], 16)]; v1 = [r for r in v1 if int(r[1], 16)]     # 앞 판이 비워 둔 자리는 원본도 비어 있어 $v1Sites 에 두면 안 넣은 게임이 «옛 판»으로 읽힘 → $newFill
s = one(s, "\n$newFill = @(", "\n$newFill = @(" + ''.join(f"@({o}L, '{b}'), " for o, _, b in zero))
s = one(s, "\n$v1Sites = @(\n", "\n$v1Sites = @(\n" + ''.join(f"  @({o}L,'{a}','{b}'),{'   # 적벽: 광정·분지가 쓰던 자리와 빈자리 (아래 ' + str(len(v1)) + '줄)' if k == 0 else ''}\n" for k, (o, a, b) in enumerate(v1)))
# 2. 맵 목록
s = one(s, "@(@(32867360L,11,200), @(32887559L,11,255), @(32874892L,255,11))", "@(@(32887559L,11,255), @(32874892L,255,11))")
s = one(s, "@(@(32867400L,6,200), @(32874584L,6,200), @(32874884L,255,6))", "@(@(32867400L,6,200), @(32874884L,255,6))")
q = re.search(r"  @\{ id='jp'; name='장판파'.*\n", s); s = one(s, q[0], q[0] + "  @{ id='cb'; name='적벽'; def=$true; sites=@(@(32867360L,23,200), @(32874584L,23,200), @(32874912L,255,23)) }\n")
# 3. newmap 목록과 그 해시, 앞 판 파일에서 옮기지 않고 게임 원본에서 만들 것
t, *g = rd('data/newmap.txt'); L = open(f'{P}/newmap_더할줄.txt').read().rstrip('\n').split('\n'); ln = re.search(r'^LEN\t(\d+)$', t, re.M); adds = [l.split('\t') for l in L[1:]]
assert L[0].startswith('LEN\t') and int(adds[0][2]) == int(ln[1]), ('묶음의 newmap 길이가 준비판과 다름: 준비판을 다시 만들 것', ln[1], adds[0][2])
used = {l.split('\t')[1] for l in t.split('\n') if l.startswith('E\t')}; assert not used & {a[1] for a in adds}, '항목 번호가 겹침'
t = t.replace(ln[0], L[0]).rstrip('\n') + '\n' + '\n'.join(L[1:]) + '\n'; wr('data/newmap.txt', t, *g)
raw = open(f'{K}/data/newmap.txt', 'rb').read().decode('utf-8-sig').replace('\r', ''); s = re.sub(r"(\n\$nmSha = ')[0-9A-F]{64}", lambda m: m[1] + hashlib.sha256(raw.encode()).hexdigest().upper(), s, count=1)
fx = [a[8] for a in adds if a[3] == 'runz']; s = one(s, 'static readonly string[] Fixed = { ', 'static readonly string[] Fixed = { ' + ', '.join(f'"{x}"' for x in fx) + ', ')
was = re.search(r"\$arcSha = '([0-9A-F]{64})", s)[1]     # 적벽이 없는 1.1.1 이 만든 것도 앞 판으로 알아봄
if was != 'F' * 63 + 'E': s = one(s, "$arcPrev = @(", f"$arcPrev = @('{was}', ")
s, n = re.subn(r"(\$arcSha = ')[0-9A-F]{64}", lambda m: m[1] + ARC, s, count=1); assert n == 1
wr('patch.ps1', s, *f)
# 4. 다른 모드 알아보기 표: 새로 쓰는 자리
def cover(p):
    u, *h = rd0(p); l = u.split('\n'); c = l[0].split('\t'); r = [tuple(map(int, z.split(':'))) for z in c[5].split(',')]
    for x in E:
        o, n = x['파일자리'], len(x['새값']) // 2
        if not any(a <= o and o + n <= a + b for a, b in r): r.append((o, n))
    c[5] = ','.join('%d:%d' % z for z in sorted(r)); l[0] = '\t'.join(c); open(p, 'wb').write((b'\xef\xbb\xbf' if h[0] else b'') + ('\r\n' if h[1] else '\n').join(l).encode())
def rd0(p): b = open(p, 'rb').read(); return b.decode('utf-8-sig').replace('\r\n', '\n'), b[:3] == b'\xef\xbb\xbf', b'\r\n' in b
cover(f'{K}/data/others.txt'); rot = os.path.join(os.path.dirname(os.path.abspath(K)), '와롵특기_전용/others_rot.txt')
if os.path.exists(rot): cover(rot)
# 5. 고르는 창, 설명, 파일
s, *f = rd('selector.ps1'); q = re.search(r"  \(M 'jp' 'h'.*\n", s); s = one(s, q[0], q[0] + "  (M 'cb' 'h' '적벽' '강릉' '시상' \"성이 없는 맵입니다. 강 위에 이어 묶은 배를 밟고 싸웁니다.`r`n병법진 1개, 강화진 1개, 중립 진 3개\" $true)\n"); wr('selector.ps1', s, *f)
for x in os.listdir(f'{P}/넣을파일'): assert not os.path.exists(f'{K}/data/v/{x}'), x; shutil.copyfile(f'{P}/넣을파일/{x}', f'{K}/data/v/{x}')
for a in adds: assert os.path.exists(f"{K}/data/{a[8] if a[3] == 'runz' else a[4]}"), a
shutil.copyfile(f'{P}/cb.jpg', f'{K}/images/cb.jpg'); print('적벽 더함: exe', len(E), '곳, 앞 판 알아보기', len(v1), '줄, newmap', L[0])
s, *f = rd('읽어주세요.txt'); s = one(s, '역사 전투 맵 12개', '역사 전투 맵 13개'); a = '  이릉      강릉        영안\n'; s = one(s, a, a + '  적벽      시상        강릉 (강 위에 이어 묶은 배를 밟고 싸움)\n')
q = '  - 12개 맵 모두 v1.0.0 때'; s = one(s, q, '  - 적벽은 새로 만든 맵이라 게임 화면에서 아직 확인하지 못했습니다. 배를 앞뒤로 이은 것과 황개의 배 열 척은 기록에 있고, 배 수와 자리, 걸어서 건너는 것은 해석입니다.\n' + q); wr('읽어주세요.txt', s, *f)
