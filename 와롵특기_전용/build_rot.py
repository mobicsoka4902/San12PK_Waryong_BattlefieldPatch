# 와롵특기 전용 전장패치 묶음을 만든다: 공개판 v1.1.0 폴더(맵 자료 그대로) + 자리 확인 방식과 글만 바꾼 스크립트
#   python3 build_rot.py <나올 폴더>      others_rot.txt = 와롵특기 한방패치(2026.12.21) 파일의 크기·해시
import os,re,shutil,subprocess,sys
H=os.path.dirname(os.path.abspath(__file__)); G=os.path.dirname(H); B='San12PK_와룡_전장패치_공개판_v1.1.0'; T='San12PK_와롵특기_전장패치_v1.1.1'
out=os.path.join(sys.argv[1],T); os.makedirs(sys.argv[1],exist_ok=True); assert not os.path.exists(out),out
for f in subprocess.run(['git','-C',G,'ls-files','-z',B],capture_output=True,check=True).stdout.decode().strip('\0').split('\0'):
    d=os.path.join(out,f[len(B)+1:]); os.makedirs(os.path.dirname(d),exist_ok=True); shutil.copy(os.path.join(G,f),d)
def edit(name,reps):
    p=os.path.join(out,name); b=open(p,'rb').read(); bom=b[:3]==b'\xef\xbb\xbf'; crlf=b'\r\n' in b
    s=b.decode('utf-8-sig').replace('\r\n','\n')
    for a,c,*n in reps:
        n=n[0] if n else 1; assert s.count(a)==n,(name,a,s.count(a)); s=s.replace(a,c)
    if crlf: s=s.replace('\n','\r\n')
    open(p,'wb').write((b'\xef\xbb\xbf' if bom else b'')+s.encode())
edit('patch.ps1',[
 ('# 삼국지12 PK 와룡패치(CostModZ) 전장패치 공개판 v1.1.0 (신 맵 단독판)','# 삼국지12 PK 와롵특기 한방패치 전용 전장패치 v1.1.1'),
 # 와롵특기의 resfiles_05_pk 는 항목이 1,552바이트 뒤로 밀려 있다 → 자리는 목차를 믿고 크기와 내용으로만 확인
 ("  $offOk = ($it.off -lt 0) -or ($t[0] -eq $it.off)\n","  # 묶음 안의 자리는 합본마다 다르다(와롵특기의 resfiles_05_pk 는 1,552바이트 뒤). 목차가 가리키는 곳의 크기와 내용으로만 본다\n"),
 ("if ($offOk -and $t[1]","if ($t[1]"),(" -and $offOk -and "," -and ",2),
 ("$ob0 = ReadAt $p $it.off $it.size","$ob0 = ReadAt $p $t[0] $it.size"),
 ("if ($t[0] -ne $m.off -or $t[1] -ne $m.size","if ($t[1] -ne $m.size"),
 ('와룡패치 기준 원본','와롵특기 기준 원본',2),('와룡패치의 판이 다르면','와롵특기의 판이 다르면'),('파워업키트·와룡패치가','파워업키트·와롵특기 한방패치가')])
edit('run.ps1',[('와룡 전장패치 v1.1.0 (신 맵 단독판)','와롵특기 전용 전장패치 v1.1.1'),
 ("if ($n -ne 'Logic00.cls')","if (@('Logic00.cls', '30sang.cls', 'bomul5.cls', 'gakbal.cls', 'rotk.cls', '적공속저하정상화.cls', '0단계적장강화.cls', '1단계적장강화.cls', '2단계적장강화.cls', '재야강화.cls') -notcontains $n)")])
edit('selector.ps1',[('# 와룡 전장패치 v1.1.0 (신 맵 단독판)','# 와롵특기 전용 전장패치 v1.1.1'),("'와룡 전장패치 v1.1.0 - 맵 골라서 적용하기'","'와롵특기 전용 전장패치 v1.1.1 - 맵 골라서 적용하기'"),
 ('와룡패치 실행 파일이 없음','와롵특기 실행 파일이 없음'),
 ('이 게임에는 와룡패치가 없습니다. 이 맵들은 와룡패치 위에 들어가므로 와룡패치를 먼저 깔아 주세요.`n`n와룡패치를 깐 뒤','이 게임에는 와롵특기 한방패치가 없습니다. 이 맵들은 와롵특기 위에 들어가므로 와롵특기 한방패치를 먼저 깔아 주세요.`n`n와롵특기를 깐 뒤')])
edit('읽어주세요.txt',[
 ('삼국지12 PK 와룡패치(CostModZ) — 전장패치 공개판 v1.1.0 (신 맵 단독판)','삼국지12 PK 와롵특기 한방패치 전용 — 전장패치 v1.1.1'),
 ('  다른 모드를 많이 쓰고 있어서 맵만 필요한 분을 위해 덕왕패치에서 맵만 떼어 냈습니다.\n',
  '  롵장군님의 「와롵특기 한방패치」(2026.12.21판) 위에 넣도록 맞춘 묶음입니다. 와롵특기의 특기·규칙·시나리오 파일은 건드리지 않습니다.\n  맵은 와룡패치용 전장패치 v1.1.0 의 것과 같습니다.\n\n  ★ 와룡패치(와롵특기가 아닌 것)를 쓰는 분은 와룡패치용 전장패치 v1.1.0 을 쓰시면 됩니다.\n'),
 ('\n        한방패치로 묶어 주신 롵장군님. 감사합니다!','\n        와룡특기와 와롵특기 한방패치의 롵장군님. 감사합니다!'),
 ('  - 스팀판 삼국지12 파워업키트 + 와룡패치. 실행 파일은','  - 스팀판 삼국지12 파워업키트 + 와롵특기 한방패치(2026.12.21판에 맞춤). 실행 파일은'),
 ('  v1.1.0 에서 바뀐 것 (맵만 고쳤습니다)\n','''  v1.1.1 에서 바뀐 것
    - 이릉: v1.1.0 에서 공격측 것이던 강 위쪽 진도 중립으로 바꿨습니다. 이제 성문 앞 병법진만 수비측이고 나머지 다섯은 모두 중립입니다.
      수비 부대가 중립 진에서 시작하지 않게 했습니다. 
    - 유수구: 강화진 둘을 중립 진으로 바꾸고, 강과 여울 세 곳과 전장 테두리 그림을 잘 보이게 다시 칠했습니다.
    - 역경: 성 남쪽 들판(해자를 메운 자리)에서 부대가 돌아가던 것을 고쳤습니다.
    - 전장 확인 그림과 작은 지도: 새 맵 열 곳에 원래 맵의 성벽 자국이 남던 것을 지웠습니다. 이릉에서는 강 위에 성문 자국이 보였습니다.
    - 옛 판 되돌리기: 옛 판을 넣은 폴더나 그 안의 backup 이 없어도, 이 묶음을 어느 폴더에 풀든 «적용하기»와
      「되돌리기.bat」이 됩니다. 파일을 복사해서 되돌리다가 옛것과 새것이 섞인 게임도 이 묶음으로 맞추거나 되돌릴 수 있습니다.
    - 와롵특기 전용 전장패치 v1.0.0 이나 v1.1.0 을 이미 넣었다면, 이 묶음을 새 폴더에 풀고 「적용.bat」을 열어 «적용하기»를 누르면 됩니다.

  v1.0.0 과 견주어 바뀐 것 (v1.1.0 과 v1.1.1 을 합친 것)
'''),
 ('''    - 옛 판 되돌리기: 옛 판을 넣은 폴더나 그 안의 backup 이 없어도, 이 묶음을 어느 폴더에 풀든 «적용하기»와
      「되돌리기.bat」이 됩니다. 파일을 복사해서 되돌리다가 옛것과 새것이 섞인 게임도 이 묶음으로 맞추거나 되돌릴 수 있습니다.
    - 전장패치 v1.0.0 을 이미 넣었다면, 이 묶음을 새 폴더에 풀고 「적용.bat」을 열어 «적용하기»를 누르면 됩니다.
''',''),
 ('  - 와룡패치는 이 묶음에 들어 있지 않습니다.','  - 와롵특기 한방패치는 이 묶음에 들어 있지 않습니다.'),
 ('  - 13개 맵 모두 v1.0.0 때 게임에서 열어 확인했습니다. 다만','  - 13개 맵 모두 v1.0.0 때 와룡패치 게임에서 열어 확인했습니다. 와롵특기 위에서는 백마와 관도를 게임에서 열어 싸워 봤고, 나머지 11개는 파일이 똑같이 들어가는 것까지만 확인했습니다. 또'),
 ('    무장패치, 대기만성, 이름 한글 입력, 일기토 등용, 발탁랜덤패치 v1.6.9 는 겹치지 않으니 켜 둔 채로 넣으면 됩니다.','    와롵특기의 특기 파일이나 규칙(rules)을 바꿔 쓰고 있어도 괜찮습니다.\n  - 와롵특기를 새 판으로 바꿀 때는 이 묶음을 먼저 되돌린 뒤, 새 판을 깔고 다시 넣으세요.')])
X=open(os.path.join(out,'data/others.txt'),encoding='utf-8').read().split('\n')[0].rstrip('\r'); assert X.startswith('X\t') and open(os.path.join(H,'others_rot.txt'),encoding='utf-8').read().startswith(X)   # 실행 파일에서 우리가 쓰는 자리는 공개판과 같다
shutil.copy(os.path.join(H,'others_rot.txt'),os.path.join(out,'data/others.txt'))
print(out)
