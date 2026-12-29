"""전장패치 묶음 폴더(v1.1.0 + 적벽 = 공개된 판)를 다음 판(v1.1.2, 덕왕 1.2.2 의 맵)으로 올린다.
python3 add_112.py <묶음 폴더> <와룡 원본 CostModZ.exe> [newmap 해시]
넣는 것: 박망(걷는 숲·목책·중립 진 둘·화면 아래), 역경(화면 아래), 장판파(숲·다리 앞 중립 진·성벽 높이), 이릉(여울 그림),
        부대 창 등짝 글(목표가 중립 진일 때), 계교의 성문 없음 표. 자료는 프로젝트 파일의 넘김 폴더에서 해시를 확인하고 가져온다.
이미 올린 폴더면 멈춘다. newmap 해시는 PC 에서 구한 뒤 다시 돌려 넣는다(없으면 임시 값)."""
import sys, os, re, shutil, hashlib, gzip, struct
K, ORIG = sys.argv[1:3]; ARC = sys.argv[3].upper() if len(sys.argv) > 3 else 'F' * 63 + 'E'
PF = '/mnt/project-files/'; DWMODE = bool(os.environ.get('DW'))   # DW=1: 덕왕패치 폴더에 같은 맵 고침만 넣음(글과 판 번호는 덕왕 쪽 스크립트가 함)
SRC = [  # (폴더, 파일, sha256 앞 16)
 ('박망_원본나무_숲_1229/넣을파일', 'bw_StageData_bf27_HS.rz', '66e6ce3479c94bc7'), ('박망_원본나무_숲_1229/넣을파일', 'bw_BtlMapInfo_BF27_Fixed.rz', '728ee5e1923386c0'),
 ('박망_원본나무_숲_1229/넣을파일', 'bw_BmpMapColor_s_bf27_HS.rz', 'e1a5e9924cf192c0'), ('박망_원본나무_숲_1229/넣을파일', 'mid_bw.g1t', '74952ce416ba4fce'),
 ('박망_원본나무_숲_1229/넣을파일', 'bw_MiniMap_bf27_HS.rz', 'cf6d4e1a05c8dd19'), ('박망_원본나무_숲_1229/넣을파일', 'bw_BmpMapZ_s_bf27_HS.rz', '20454638823ea02d'),
 ('박망_중립진_둘_1228/넣을파일', 'bw_BtlObjRelocatable_bf27_pk53.s12', '4dd6fe49de8d5320'), ('박망_중립진_둘_1228/넣을파일', 'bw_BtlObjRelocatable_bf27_pk26.mz', '9a57b34daffcd186'),
 ('박망_중립진_둘_1228/넣을파일', 'bw_bw_23pk75.rz', '6e8cdfde9938c2ec'),
 ('장판파_통째숲_1229/넣을파일', 'jp_StageData_bf24_KH.rz', 'bfe5798d99a78f4b'), ('장판파_통째숲_1229/넣을파일', 'jp_BtlMapInfo_BF24_Fixed.rz', '8671193b6e9294a6'),
 ('장판파_통째숲_1229/넣을파일', 'jp_BmpMapColor_s_bf24_KH.rz', '73b63cde2a511218'), ('장판파_통째숲_1229/넣을파일', 'mid_jp.g1t', '10593370baa9b320'),
 ('장판파_통째숲_1229/넣을파일', 'jp_MiniMap_bf24_KH.rz', '7bbdaae9e2ca6bc7'), ('장판파_통째숲_1229/넣을파일', 'jp_BmpMapXY_s_bf24_KH.rz', '7ecfe54f01a06b45'),
 ('장판파_통째숲_1229/넣을파일', 'jp_BmpMapZ_s_bf24_KH.rz', '8b24680fdc808665'), ('장판파_통째숲_1229/넣을파일', 'jp_Bmp2WorldTbl_bf24_KH.rz', '253e1a3baf1f6bca'),
 ('장판파_통째숲_1229/넣을파일', 'jp_GridsRenderd_s_bf24_KH.rz', '778b4ee43bda891e'), ('장판파_통째숲_1229/넣을파일', 'jp_GridsRenderdFlat_s_bf24_KH.rz', '96cde7170e213919'),
 ('장판파_통째숲_1229/넣을파일', 'jp_GridsRenderdStairs_s_bf24_KH.rz', '6ae00888b5280244'),
 ('장판파_고갯길_시안_1228/게임파일/넣을파일', 'jp_BtlObjRelocatable_bf24_pk50.s12', '8864e434e85f3d72'), ('장판파_고갯길_시안_1228/게임파일/넣을파일', 'jp_BtlObjRelocatable_bf24_pk23.mz', '6ffd405e32652662'),
 ('장판파_고갯길_시안_1228/게임파일/넣을파일', 'jp_jp_23pk75.rz', '4d33e0f97865853d'),
 ('역경_이릉_여울_시안_1228/게임파일_이릉/넣을파일', 'yl_BmpMapColor_s_bf13_KS.rz', '5427fe5e6c9ac006'), ('역경_이릉_여울_시안_1228/게임파일_이릉/넣을파일', 'mid_yl.g1t', 'e5f2804a70056dd3'),
 ('역경_이릉_여울_시안_1228/게임파일_이릉/넣을파일', 'yl_MiniMap_bf13_KS.rz', '2c49ffc5d2dcee88')]
EXE = [  # (파일 자리, 앞 판 값, 이 판 값, 뜻). 모두 32866304 부터의 큰 줄 안
 (32867466, '00', '01', '성문 없음 표: 계교'),
 (32868338, 'FFFFFFFF', '64006400', '박망 값 표: 더한 중립 진 둘 내구 100'),
 (32869456, '9A080000', 'F8090000', '역경 화면 아래 한계 2202 → 2552'),
 (32869476, '78080000', 'E2090000', '박망 화면 아래 한계 2168 → 2530'),
 (32869792, '00' * 26, '83C0FA83F8030F845425C1FF83F8020F87EB8BF2C8E9A58BF2C8', '부대 창 등짝 글: 목표가 중립 진일 때'),
 (32872096, '0000000000000000480000004000000000000000000000004800000040000000', '88010000280000004800000040000000B7000000E50000004800000040000000', '박망 전장 확인 아이콘: 더한 중립 진 둘')]
LINE = (535895, '83C0FA83F8027741', 'E944740D37909090')   # 부대 창 등짝 글: 새 줄
MOVE = {89: 2048, 90: 8 << 20, 104: 8 << 20}   # 뒤로 옮기는 항목과 그 자리 크기. 박망 물체표(1,232 → 1,612B)는 옛 자리에 안 들어가고, 물체 그림 묶음 둘은 조립한 크기를 PC 에서만 알 수 있어 넉넉히 잡음
sha = lambda b: hashlib.sha256(b).hexdigest()
def rd(n): b = open(f'{K}/{n}', 'rb').read(); return b.decode('utf-8-sig').replace('\r\n', '\n'), b[:3] == b'\xef\xbb\xbf', b'\r\n' in b
def wr(n, s, bom, crlf): open(f'{K}/{n}', 'wb').write((b'\xef\xbb\xbf' if bom else b'') + (s.replace('\n', '\r\n') if crlf else s).encode())
def one(s, a, b): assert s.count(a) == 1, (a[:80], s.count(a)); return s.replace(a, b)
s, *f = rd('patch.ps1'); assert '535895L' not in s, '이미 올린 폴더'
X = open(ORIG, 'rb').read(); assert sha(X)[:8].upper() == 'B1DCC19C'

# 1. 자료: 해시 확인, newmap 항목에 들어가는지 확인하고 바꿔 넣음
t, *g = rd('data/newmap.txt'); L = t.rstrip('\n').split('\n'); ent = {l.split('\t')[4 if l.split('\t')[3] == 'file' else 8 if l.split('\t')[3] == 'runz' else 7]: l.split('\t') for l in L if l.startswith('E\t')}
offs = sorted(int(l.split('\t')[2]) for l in L if l.startswith('E\t')); LEN0 = int(re.search(r'^LEN\t(\d+)$', t, re.M)[1]); nxt = lambda o: next((x for x in offs if x > o), LEN0)
fixed = []
for d, n, h in SRC:
    b = open(PF + d + '/' + n, 'rb').read(); assert sha(b)[:16] == h, (n, sha(b)[:16]); e = ent['v/' + n]; assert os.path.exists(f'{K}/data/v/{n}'), n
    if e[3] == 'runz':
        r = gzip.decompress(b); i = 0
        while i < len(r): o, k = struct.unpack_from('<II', r, i); i += 8 + k; assert o + k <= int(e[6]), (n, o, k)
        assert i == len(r); fixed.append('v/' + n)
    elif e[3] == 'mixz': assert gzip.decompress(b)[:4] == b'MIX1' and int(e[1]) in MOVE; fixed.append('v/' + n)
    else: assert int(e[1]) in MOVE or len(b) <= nxt(int(e[2])) - int(e[2]), (n, len(b))
    open(f'{K}/data/v/{n}', 'wb').write(b)
# 2. newmap.txt: 세 항목을 묶음 끝으로
pos = (LEN0 + 15) // 16 * 16; new = {}
for k in sorted(MOVE): new[k] = pos; pos += MOVE[k]
assert os.path.getsize(f'{K}/data/v/bw_BtlObjRelocatable_bf27_pk53.s12') <= MOVE[89]
for i, l in enumerate(L):
    c = l.split('\t')
    if c[0] == 'E' and int(c[1]) in new: c[2] = str(new.pop(int(c[1]))); L[i] = '\t'.join(c)
    elif c[0] == 'LEN': L[i] = f'LEN\t{pos}'
assert not new; t = '\n'.join(L) + '\n'; wr('data/newmap.txt', t, *g)
raw = open(f'{K}/data/newmap.txt', 'rb').read().decode('utf-8-sig').replace('\r', ''); s = re.sub(r"(\n\$nmSha = ')[0-9A-F]{64}", lambda m: m[1] + sha(raw.encode()).upper(), s, count=1)
q = re.search(r'static readonly string\[\] Fixed = \{ (.*?) \};', s); have = re.findall(r'"([^"]+)"', q[1]); add = [x for x in fixed if x not in have]
s = one(s, q[0], 'static readonly string[] Fixed = { ' + ', '.join(f'"{x}"' for x in add + have) + ' };')
s = one(s, '// 앞 판이 만든 파일에서 옮기지 않고 게임 원본에서 다시 만들 것: v1.1.0 에서 고친 맵 자료', '// 앞 판이 만든 파일에서 옮기지 않고 게임 원본에서 다시 만들 것: v1.1.0, v1.1.2 에서 고친 맵 자료')
# 3. 실행 파일: 큰 줄의 새 값, 앞 판 값 알아보기, 새 줄
m = re.search(r"^  @\(32866304L,'([0-9A-F]*)','([0-9A-F]*)'\)", s, re.M); b = bytearray.fromhex(m[2]); fill = []; v1 = []
for o, a, c, why in EXE:
    k = o - 32866304; n = len(a) // 2; assert bytes(b[k:k + n]).hex().upper() == a, (o, bytes(b[k:k + n]).hex()); assert m[1][2 * k:2 * k + 2 * n] == '00' * n; b[k:k + n] = bytes.fromhex(c)
    (fill if not int(a, 16) else v1).append((o, a, c, why))
s = one(s, m[0], f"  @(32866304L,'{m[1]}','{b.hex().upper()}')")
# 앞 판이 0 으로 비워 두었던 표(v1.0.0)를 채우는 값도 이 판 값으로
def refill(mm):
    o, h = int(mm[1]), bytearray.fromhex(mm[2])
    for p, a, c, _ in EXE:
        if o <= p and p + len(a) // 2 <= o + len(h): assert bytes(h[p - o:p - o + len(a) // 2]).hex().upper() == a; h[p - o:p - o + len(a) // 2] = bytes.fromhex(c)
    return f"@({o}L, '{h.hex().upper()}')"
i = s.index('\n$newFill = @('); j = s.index('\n', i + 1); s = s[:i] + re.sub(r"@\((\d+)L, '([0-9A-Fa-f]*)'\)", refill, s[i:j]) + s[j:]
s = one(s, "\n$newFill = @(", "\n$newFill = @(" + ''.join(f"@({o}L, '{c}'), " for o, _, c, _ in fill))
i = s.index('\n$v1Sites = @(\n'); j = s.index('\n)\n', i); assert s[j - 1] == ')'
s = s[:j] + ',\n' + ',\n'.join(f"  @({o}L,'{a}','{c}')" + ('' if k < len(v1) - 1 else '') for k, (o, a, c, _) in enumerate(v1)) + '   # v1.1.2: ' + ' / '.join(w for _, _, _, w in v1) + s[j:]
q = re.search(r"\n  @\(535\d+L,[^\n]*\n", s)
rows = [(int(x[1]), x[0]) for x in re.finditer(r"^  @\((\d+)L,'[0-9A-F]*','[0-9A-F]*'\),?[^\n]*\n", s[s.index('\n$patches = @('):s.index('\n$patchesJp')], re.M)]
assert X[LINE[0]:LINE[0] + 8].hex().upper() == LINE[1] and not any(a <= LINE[0] < a + 16 for a, _ in rows)
prev = max((a, l) for a, l in rows if a < LINE[0])[1]; assert prev.rstrip('\n').split('#')[0].rstrip().endswith(','), prev
s = one(s, prev, prev + f"  @({LINE[0]}L,'{LINE[1]}','{LINE[2]}'),   # 부대 창: 목표가 중립 진일 때도 목표 줄과 등짝 글을 그림 (v1.1.2)\n")
q = re.search(r"\n\$newLines = @\(([^)]*)\)", s); s = one(s, q[0], f"\n$newLines = @({q[1]}, {LINE[0]}L)")
was = re.search(r"\$arcSha = '([0-9A-F]{64})", s)[1]
if was != 'F' * 63 + 'E' and was != ARC: s = one(s, "$arcPrev = @(", f"$arcPrev = @('{was}', ")
s, n = re.subn(r"(\$arcSha = ')[0-9A-F]{64}", lambda mm: mm[1] + ARC, s, count=1); assert n == 1
DW = [x.upper() for x in sys.argv[4].split(',')] if len(sys.argv) > 4 else []   # 덕왕패치 1.2.2 가 만든 것(PC 에서 구한 뒤)
if not DWMODE:
  q = re.search(r"\$dwShas = @\(('[0-9A-F]{64}')", s); s = one(s, q[0], "$dwShas = @(" + ''.join(f"'{x}', " for x in DW) + q[1] + ", '8527AE3F1BC2335DD356B343F0E4D9BA6026A21D17C352F8DDC7CD3E91312279'")
if not DWMODE:
  s = one(s, '# 덕왕패치 v1.2.0 / v1.1.0 / v1.0.0 이 만든 것', '# 덕왕패치 (v1.2.2) / v1.2.0 예비판 / v1.2.0·v1.2.1 / v1.1.0 / v1.0.0 이 만든 것')
if not DWMODE:
  s = one(s, '전장패치 공개판 v1.1.0 (신 맵 단독판) — 적용 / 되돌리기', '전장패치 공개판 v1.1.2 (신 맵 단독판) — 적용 / 되돌리기')
  s = one(s, '#   맵은 덕왕패치 v1.2.0 에 들어갈 것과 같습니다.', '#   맵은 덕왕패치 v1.2.2 와 같습니다.')
wr('patch.ps1', s, *f)
# 4. 다른 모드 알아보기 표: 새 줄의 자리(원본에 값이 있는 자리라 해시도 다시 계산)
def cover(p):
    bb = open(p, 'rb').read(); u = bb.decode('utf-8-sig').replace('\r\n', '\n'); l = u.split('\n'); c = l[0].split('\t'); r = [tuple(map(int, z.split(':'))) for z in c[5].split(',')]
    def hz(rr):
        z = bytearray(X[:int(c[2])])
        for o, k in rr: z[o:o + k] = bytes(k)
        return sha(bytes(z)).upper()
    assert hz(r) == c[3], p
    for o, k in [(LINE[0], 8)] + [(o, len(a) // 2) for o, a, _, _ in EXE]:
        if not any(a <= o and o + k <= a + n for a, n in r): r.append((o, k))
    r.sort(); c[3] = hz(r); c[5] = ','.join('%d:%d' % z for z in r); l[0] = '\t'.join(c); open(p, 'wb').write((b'\xef\xbb\xbf' if bb[:3] == b'\xef\xbb\xbf' else b'') + ('\r\n' if b'\r\n' in bb else '\n').join(l).encode())
cover(f'{K}/data/others.txt'); rot = os.path.join(os.path.dirname(os.path.abspath(K)), '와롵특기_전용/others_rot.txt')
if os.path.exists(rot): cover(rot)
# 5. 창과 글
s, *f = rd('selector.ps1')
s = one(s, "\"성이 없는 맵입니다.`r`n병법진 1개, 강화진 2개, 중립 진 1개\" $true)", "\"성이 없는 맵입니다. 걸어서 지나가는 숲이 있습니다.`r`n병법진 1개, 강화진 2개, 중립 진 3개\" $true)")
s = one(s, "\"성문 3개 (내구 400, 400, 200)`r`n병법진 1개, 강화진 2개, 중립 진 2개\" $true)", "\"성문 3개 (내구 400, 400, 200)`r`n병법진 1개, 강화진 1개, 중립 진 3개\" $true)")
if not DWMODE: s = one(s, '# 와룡 전장패치 v1.1.0 (신 맵 단독판)', '# 와룡 전장패치 v1.1.2 (신 맵 단독판)'); s = one(s, "'와룡 전장패치 v1.1.0 - 맵 골라서 적용하기'", "'와룡 전장패치 v1.1.2 - 맵 골라서 적용하기'")
wr('selector.ps1', s, *f)
if DWMODE: print('덕왕 폴더: 맵 고침만 넣음. 자료', len(SRC), '개, newmap 길이', pos); sys.exit(0)
s, *f = rd('run.ps1'); s = one(s, '와룡 전장패치 v1.1.0 (신 맵 단독판)', '와룡 전장패치 v1.1.2 (신 맵 단독판)'); wr('run.ps1', s, *f)
s, *f = rd('읽어주세요.txt')
s = one(s, '전장패치 공개판 v1.1.0 (신 맵 단독판)', '전장패치 공개판 v1.1.2 (신 맵 단독판)')
s = one(s, '     이번에 고친 맵은 덕왕패치 v1.2.0 부터 들어갑니다. 그때까지는 덕왕패치 v1.1.0 을 그대로 쓰시면 됩니다.\n', '     이번에 고친 맵은 덕왕패치 v1.2.2 에 들어 있습니다.\n')
s = one(s, '  v1.1.0 에서 바뀐 것 (맵만 고쳤습니다)\n', '''  v1.1.2 에서 바뀐 것
    - 박망: 막혀 있던 숲을 걸어서 지나가는 숲으로 바꾸고(원래 게임의 나무 그림을 옮겨 심었습니다), 수비 본진 앞에 목책을 세웠습니다.
      들판 두 곳(오른쪽 위, 아래 왼쪽)에 중립 진을 하나씩 더 놓았습니다. 내구는 100 이고, 중립 진은 이제 셋입니다. 개울 그림도 새로 그렸습니다.
      기록(삼국지 이전전)에는 길이 좁고 초목이 깊었다는 것만 있습니다. 숲의 자리, 목책, 더한 중립 진 둘은 기록에 없는 해석입니다.
    - 장판파: 다리 서쪽의 산과 돌아가는 길을 통째로 걸어서 지나가는 숲으로 바꿨습니다(윗산은 깎아 낮췄습니다). 공격측이 성으로 가는 길이 짧아집니다.
      다리 앞 강화진은 중립 진으로 바꿨습니다. 성벽 윗면에 선 병사가 벽 그림에 가려지던 칸들의 높이도 바로잡았습니다.
      이 숲과 중립 진은 기록에 없는 해석입니다.
    - 이릉: 강의 여울 세 곳을 옅은 물과 자갈로 다시 그렸습니다. 그림만 바뀌었습니다.
    - 박망, 역경의 화면: 화면을 맨 아래로 내렸을 때 아랫길이 부대 카드에 가려 누를 수 없었습니다. 화면이 더 아래까지 내려가게 했습니다.
    - 부대 창: 부대의 목표가 중립 진일 때 부대 창의 목표 줄과 특기 글이 비던 것을 고쳤습니다. 원래 게임에도 있던 문제인데, 새 맵에는 중립 진이 많아 자주 보였습니다.
    - 계교: 성문이 없는 맵이라, 가정·유수구·박망·적벽처럼 성문돌파 판정이 나지 않게 했습니다.
    - v1.1.0 이나 v1.0.0 을 이미 넣었다면, 이 묶음을 새 폴더에 풀고 「적용.bat」을 열어 «적용하기»를 누르면 됩니다. 옛 폴더는 없어도 됩니다.
    - 이번에 고친 것은 모두 아직 게임 화면에서 보지 못했습니다.

  v1.1.0 에서 바뀐 것 (맵만 고쳤습니다)
''')
s = one(s, '    전투 중에 저장해 둔 세이브는 쓰지 말고,', '    v1.1.2 에서 고친 것(박망의 숲·목책·더한 중립 진, 장판파의 숲과 다리 앞 중립 진, 이릉 여울 그림, 박망·역경의 화면 아래 범위, 부대 창 글, 계교의 성문돌파 판정)도 아직 게임 화면에서 보지 못했습니다.\n    전투 중에 저장해 둔 세이브는 쓰지 말고,')
s = one(s, 'San12PK CostModZ.exe              67곳 수정', 'San12PK CostModZ.exe              68곳 수정')
s, n = re.subn(r'새로 만듦\(약 \d+MB\)', f'새로 만듦(약 {round(pos / 1e6)}MB)', s); assert n == 1; wr('읽어주세요.txt', s, *f)
print('v1.1.2: 자료', len(SRC), '개, 다시 만들 것', len(add), '개 더함, exe', len(EXE) + 1, '곳, newmap 길이', pos, ', 해시', '임시' if ARC[:63] == 'F' * 63 else ARC[:8])
