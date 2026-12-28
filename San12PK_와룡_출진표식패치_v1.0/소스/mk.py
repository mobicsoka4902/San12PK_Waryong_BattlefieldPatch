# 출진 표식 배포판 묶음 만들기: python3 mk.py <나갈 폴더>   (sm.c → build.py 가 만든 patch.json 을 읽음)
import json,hashlib,os,sys,shutil
here=os.path.dirname(os.path.abspath(__file__)); P=json.load(open(here+'/patch.json')); K=sys.argv[1].rstrip('/')+'/'; os.makedirs(K+'data',exist_ok=True)
C=sorted([p for p in P if len(p['new'])>100],key=lambda p:-len(p['new'])); H=[p for p in P if len(p['new'])<=100]; assert len(C)==2 and len(H)==2
for i,p in enumerate(C): open(K+f'data/code{i+1}.bin','wb').write(bytes.fromhex(p['new']))
sha=lambda p:hashlib.sha256(bytes.fromhex(p['new'])).hexdigest().upper(); B=lambda x:','.join('0x%02X'%b for b in bytes.fromhex(x))
s=open(here+'/sortie_mark.tpl.ps1',encoding='utf-8').read()
for a,b in {'@O1@':'0x%X'%C[0]['off'],'@N1@':str(len(C[0]['new'])//2),'@S1@':sha(C[0]),'@O2@':'0x%X'%C[1]['off'],'@N2@':str(len(C[1]['new'])//2),'@S2@':sha(C[1]),
  '@H1@':'0x%X'%H[0]['off'],'@H1A@':B(H[0]['old']),'@H1B@':B(H[0]['new']),'@H2@':'0x%X'%H[1]['off'],'@H2A@':B(H[1]['old']),'@H2B@':B(H[1]['new'])}.items(): assert a in s,a; s=s.replace(a,b)
assert '@O' not in s and '@H' not in s
open(K+'sortie_mark.ps1','w',encoding='utf-8-sig',newline='').write(s.replace('\n','\r\n'))
for m in('On','Off'): open(K+f'SortieMark_{m}.bat','w',newline='').write(f'@echo off\r\ncd /d "%~dp0"\r\npowershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sortie_mark.ps1" -Mode {m} %*\r\npause\r\n')
open(K+'읽어주세요.txt','w',encoding='utf-8-sig',newline='').write(open(here+'/읽어주세요_글.txt',encoding='utf-8').read().replace('\n','\r\n'))
