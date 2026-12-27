# 저장소의 일반판 폴더와 다른 파일만 모은 PC 시험용 묶음: python3 -I mkdelta_br.py <일반판 폴더> <만든 전용판 폴더> <나올 zip>
import hashlib, os, sys, zipfile
G, R, Z = sys.argv[1:4]; L = []; D = []
for d, _, fs in os.walk(R):
    for f in fs:
        p = os.path.join(d, f); r = os.path.relpath(p, R); b = open(p, 'rb').read(); g = os.path.join(G, r)
        L.append(hashlib.sha256(b).hexdigest().upper() + ' ' + r.replace('/', '\\'))
        if not os.path.exists(g) or open(g, 'rb').read() != b: D.append(r)
with zipfile.ZipFile(Z, 'w', zipfile.ZIP_DEFLATED) as z:
    for r in sorted(D): z.write(os.path.join(R, r), r)
    z.writestr('_list.txt', '\r\n'.join(sorted(L)))
print(len(D), len(L), hashlib.sha256(open(Z, 'rb').read()).hexdigest()); print(sorted(D))
