import sys,io,contextlib
sys.argv=['emu.py','40']
buf=io.StringIO()
with contextlib.redirect_stdout(buf): exec(open('/tmp/gc4/emu.py').read())
ok=0
# 1) 지금 칸이 다른 무장의 기록 -> 손대지 않음
for k in range(300):
    st['train']=[3,3,3,3]; st['tk']=k%10; st['tnum']=700
    ab=[60,70,80,90]; c,ab2,_,_=run(760,ab,[0]*4,'run',[3]); assert sum(ab)-sum(ab2)==20 and st['snap']==st['s0']; ok+=1
# 2) 처리 중인 칸이 없음(-1)
for k in range(300):
    st['train']=[3,3,3,3]; st['tk']=-1; st['tnum']=None
    ab=[60,70,80,90]; c,ab2,_,_=run(761,ab,[0]*4,'run',[2]); assert sum(ab)-sum(ab2)==10; ok+=1
# 3) 시작 값이 1 인 능력 -> 1 아래로 안 내림
for k in range(300):
    st['train']=[40,0,0,0]; st['tk']=5; st['tnum']=None
    ab=[30,2,2,2]; c,ab2,_,_=run(762,ab,[0]*4,'run',[3]); assert min(st['snap'])>=1 and min(ab2)>=1 and st['snap'][0]==1; ok+=1
# 4) 작은 창(장면이 안 돈 경우)에서도 같음
for k in range(300):
    st['train']=[5,0,7,2]; st['tk']=k%10; st['tnum']=None
    ab=[60,70,80,90]; c,ab2,_,_=run(763,ab,[0]*4,'norun',[1]); assert [x-y for x,y in zip(ab2,st['snap'])]==[5,0,7,2]; ok+=1
print('가장자리 경우 통과',ok)
