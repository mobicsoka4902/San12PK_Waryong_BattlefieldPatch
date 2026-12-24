# 게임 화면 확인(12-24)의 희설: 발탁 때 74·56·58·58, 가챠 전 100·56·82·95, 20 사용
import sys,io,contextlib
sys.argv=['emu.py','40']
with contextlib.redirect_stdout(io.StringIO()): exec(open('/tmp/gc4/emu.py').read())
for k in range(2000):
    st['train']=[26,0,24,37]; st['tk']=k%10; st['tnum']=None
    ab=[100,56,82,95]; c,ab2,_,_=run(750+k%50,ab,[0]*4,'run',[3]); sn=st['snap']
    assert sum(ab2)==313 and [x-y for x,y in zip(ab2,sn)]==[26,0,24,37]
print('2000번 모두: 시작 값 + 오른 양 = 실제 값, 오른 양 = +26·0·+24·+37')
print('예:',' '.join(f'{s}+{a-s}' if a-s else str(s) for s,a in zip(sn,ab2)),'-> 실제',ab2)
