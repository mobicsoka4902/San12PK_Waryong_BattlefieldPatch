# 뽑기 2판: 실제 exe 의 코스트 함수 0x37169C80 을 패치한 채로 모의 실행 (이벤트 엔진 0x5FCCF0 은 흉내)
import sys,struct,random,collections,json
sys.path.insert(0,'/tmp/ga')
from d import pe,ib,data,off
from unicorn import *
from unicorn.x86_const import *
P=json.load(open('patch.json')); cave=open('cave.bin','rb').read(); cave2=open('cave2.bin','rb').read(); hook=open('hook.bin','rb').read(); ld=open('ld.bin','rb').read()
R=lambda a:struct.unpack('<I',mu.mem_read(a,4))[0]
Wr=lambda a,v:mu.mem_write(a,struct.pack('<I',v&0xffffffff))
def mk():
    mu=Uc(UC_ARCH_X86,UC_MODE_32)
    for s in pe.sections:
        a=ib+s.VirtualAddress; n=(max(s.Misc_VirtualSize,s.SizeOfRawData)+0xfff)&~0xfff
        if s.Name.startswith(b'.data'): n=0x100000
        mu.mem_map(a,n); mu.mem_write(a,data[s.PointerToRawData:s.PointerToRawData+min(s.SizeOfRawData,n)])
    mu.mem_map(0x3b10000,0x5000); mu.mem_map(0x39f3000,0x1000)
    mu.mem_map(0x10000,0x20000); mu.mem_map(0x50000000,0x10000); mu.mem_map(0x60000000,0x1000); mu.mem_write(0x60000000,b'\xc3'*16)
    return mu
mu=mk()
assert mu.mem_read(P['hook_va'],8).hex()==P['hook_orig'] and mu.mem_read(P['ld_va'],5).hex()==P['ld_orig']
assert bytes(mu.mem_read(P['cave_va'],0x580))==bytes(0x580) and bytes(mu.mem_read(P['cave2_va'],0x400))==bytes(0x400)
mu.mem_write(P['hook_va'],hook); mu.mem_write(P['cave_va'],cave); mu.mem_write(P['cave2_va'],cave2); mu.mem_write(P['ld_va'],ld)
mu.mem_write(0x1e05460,struct.pack('<I',0x60000000))
mu.mem_write(0x374ac558,struct.pack('<4i',40000,40000,40000,40000)); mu.mem_write(0x374ac5c0,struct.pack('<3i',-7000000,3,7))
TR=0x50004000; REC=0x50000000; OBJ=0x50001000; RET=0x50002000; SOBJ=0x50003000
SE=P['secent']; VARS=0x3b10248; SEC0=[0x1e5ee1c,0,0,0,0,0,0]
st={}
def script_run(choices):
    # 우리 스크립트를 읽어 고른 대로 따라감 (명령 꼴 검사 겸)
    b=bytes(mu.mem_read(P['cave2_va'],P['scr_len'])); i=0; last=0; v={}; shown=[]; ops=[]
    def s(i):
        t=b[i:].split(b'\0')[0]; return t,i+(len(t)//4+1)*4
    while True:
        w=struct.unpack_from('<I',b,i)[0]; op=w&255; ops.append(op)
        if w==0x100: break
        if op in (0x1e,0x4b,0x27,0x28,0x29,0x2b,0): i+=4
        elif op==0x0b:
            w2=struct.unpack_from('<I',b,i+4)[0]; var=(w>>8)&255
            v[var]=('var',w2>>20) if w2&1 else w2>>8; i+=8
        elif op==0x13: t,i=s(i+4); shown.append(t)
        elif op==0x14:
            n=(w>>8)&255; i+=4; ts=[]
            for _ in range(n): t,i=s(i); ts.append(t)
            shown.append(ts[0]); assert n==5; last=choices.pop(0)
        elif op==0x04:
            c=(w>>8)&0x7ff; L=w>>19
            if last==c: i+=4
            else: i+=4*L
        else: raise Exception('op %x'%op)
    assert i==len(b)-4 and not choices
    return v,shown,ops
def hk(mu,addr,size,u):
    if addr==0x60000000: mu.reg_write(UC_X86_REG_EAX,random.getrandbits(32)); return
    esp=mu.reg_read(UC_X86_REG_ESP)
    def ret(v,n=0):
        r=R(esp); mu.reg_write(UC_X86_REG_EAX,v); mu.reg_write(UC_X86_REG_ESP,esp+4+n); mu.reg_write(UC_X86_REG_EIP,r)
    if addr==0x3716c080: ret(0)
    elif addr==0x5fccf0:
        e=mu.reg_read(UC_X86_REG_EAX); se=[R(SE+4*k) for k in range(7)]
        ok=R(e)==6 and R(e+4)==st['num'] and R(e+0x10)==0xffffffff and se==[SEC0[0],1,SEC0[2],P['rec'],P['arr'],SEC0[5],SEC0[6]] and R(VARS+4*0x25)==0 and R(P['cave_va']+st['act_off'])==1
        ok=ok and R(P['arr'])==0xf00000 and bytes(mu.mem_read(P['rec'],12))==struct.pack('<3I',0x10007,P['magic'],0xffffff)
        st['eng'].append(ok)
        if st['mode']=='run':
            v,shown,ops=script_run(list(st['ans'])); st['shown']+=shown; Wr(VARS+4*0x25,v[0x25]); st['v40']=v.get(0x40)
        for r in (UC_X86_REG_ECX,UC_X86_REG_EDX,UC_X86_REG_EBX,UC_X86_REG_ESI,UC_X86_REG_EDI,UC_X86_REG_EBP): mu.reg_write(r,0xdeadbeef)   # 일부러 더럽힘(실제 함수는 ebx·esi·edi·ebp 를 지키지만 더 세게)
        ret(1)
    elif addr==0x530cf0:
        o,t=struct.unpack('<II',mu.mem_read(esp+4,8)); assert o==OBJ
        st['asked'].append(bytes(mu.mem_read(t,200)).split(b'\0')[0])
        mu.reg_write(UC_X86_REG_ECX,0xdeadbeef); mu.reg_write(UC_X86_REG_EDX,0xdeadbeef); ret(st['ans2'].pop(0))
    elif addr==0x530d30:
        t,a,b=struct.unpack('<III',mu.mem_read(esp+4,12)); assert (a,b)==(1,0)
        st['shown'].append(bytes(mu.mem_read(t,200)).split(b'\0')[0])
        mu.reg_write(UC_X86_REG_ECX,0xdeadbeef); mu.reg_write(UC_X86_REG_EDX,0xdeadbeef); ret(0)
for a in (0x60000000,0x3716c080,0x530cf0,0x530d30,0x5fccf0): mu.hook_add(UC_HOOK_CODE,hk,begin=a,end=a)
import re
lst=open('cave.lst').read().split('\n')
def lab(n):
    i=[k for k,l in enumerate(lst) if re.search(r'\b%s:'%n,l)][0]
    for l in lst[i:i+3]:
        m=re.match(r'\s*\d+\s+([0-9A-F]{8})\s',l)
        if m: return int(m.group(1),16)
st['act_off']=lab('act')
def run(num,ab,grow,mode,ans,sobj=SOBJ):
    if st.get('tnum') is None: st['tnum']=num
    rec=bytearray(0x200); struct.pack_into('<I',rec,0,num|0x5a5a5800 if False else num); rec[0x44:0x48]=bytes(ab); rec[0xf4:0xf8]=bytes(grow)
    mu.mem_write(REC,bytes(rec)); mu.mem_write(OBJ,struct.pack('<II',0,REC))
    # 수행 관리 자리: 칸 10개, 지금 처리 중인 칸(깃발 0x20)에 이 무장의 수행 기록
    tk=st.get('tk',3); tn=st.get('tnum',num); tr=st.get('train',[0,0,0,0])
    s0=[max(1,a-t) for a,t in zip(ab,tr)]; st['s0']=s0
    for k in range(10):
        tb=bytearray(0x100)
        if k==tk: struct.pack_into('<I',tb,0,0x20|((tn&0xfff)<<6)|((s0[0]&0xff)<<18)|(1<<27)); tb[4:7]=bytes(s0[1:]); tb[7]=0x5a
        else: struct.pack_into('<I',tb,0,((700+k)<<6)|(50<<18)); tb[4:7]=bytes([50,50,50])
        mu.mem_write(TR+0x100*k,bytes(tb)); Wr(0x39f3ac8+8+8*k,TR+0x100*k)
    st['tb0']=bytes(mu.mem_read(TR,0xa00))
    for k,x in enumerate(SEC0): Wr(SE+4*k,x)
    Wr(0x3b12e20,sobj); Wr(VARS+4*0x25,0x7777)
    st.update(asked=[],shown=[],ans=list(ans),ans2=list(ans),eng=[],mode=mode,num=num,v40=None)
    esp=0x28000; mu.mem_write(esp,struct.pack('<I',RET))
    regs={UC_X86_REG_EAX:REC,UC_X86_REG_ECX:0x1800,UC_X86_REG_EDX:0x111,UC_X86_REG_EBX:0x222,UC_X86_REG_ESI:OBJ,UC_X86_REG_EDI:0x333,UC_X86_REG_EBP:0x444,UC_X86_REG_ESP:esp}
    for r,v in regs.items(): mu.reg_write(r,v)
    mu.emu_start(0x37169c80,RET,count=400000)
    assert mu.reg_read(UC_X86_REG_EIP)==RET and mu.reg_read(UC_X86_REG_ESP)==esp+4
    for r,v in regs.items():
        if r!=UC_X86_REG_ESP: assert mu.reg_read(r)==v,(r,)
    out=bytes(mu.mem_read(REC,0x200))
    assert out[0x0e:0x13]==b'cost ' and struct.unpack_from('<I',out,0x9c)[0]==0x1800
    cost=int(out[0x13:0x16].split(b'\0')[0])
    for i in range(0x200):
        if out[i]!=rec[i]: assert 0x0e<=i<0x16 or 0x44<=i<0x48 or 0x9c<=i<0xa0,hex(i)
    assert [R(SE+4*k) for k in range(7)]==SEC0 and R(P['cave_va']+st['act_off'])==0      # 구간 표·깃발 되돌림
    tb1=bytes(mu.mem_read(TR,0xa00)); tb0=st['tb0']; snap=None
    for i in range(0xa00):
        if tb0[i]!=tb1[i]: assert 0<=tk<10 and tn==num and TR+0x100*tk<=TR+i<TR+0x100*tk+7,hex(i)
    if 0<=tk<10:
        d0=struct.unpack_from('<I',tb1,0x100*tk)[0]; e0=struct.unpack_from('<I',tb0,0x100*tk)[0]
        assert d0&~(0xff<<18)==e0&~(0xff<<18) and tb1[0x100*tk+7]==0x5a
        snap=[(d0>>18)&0xff]+list(tb1[0x100*tk+4:0x100*tk+7])
    st['snap']=snap
    return cost,list(out[0x44:0x48]),list(st['asked']),list(st['shown'])
bad=0; N=int(sys.argv[1]) if len(sys.argv)>1 else 20000
TAB={20:(1,[300,500,800,1000,1200,1400,1500,1600,1700]),10:(4,[800,1400,2000,2700,3100]),5:(5,[100,500,900,2000,3000,3500])}
CH={20:[3],10:[2],5:[1],0:[4]}; YN={20:[1],10:[0,1],5:[0,0,1],0:[0,0,0]}
for mode in ('run','norun','noobj'):
  for amt in (20,10,5,0):
    cnt=collections.Counter(); stat=collections.Counter()
    n_=N if (amt and mode=='run') else max(300,N//10)
    for k in range(n_):
        ab=[random.randint(30,100) for _ in range(4)]; gr=[random.randint(0,10) for _ in range(4)]
        st['train']=[random.randint(0,12) for _ in range(4)]; st['tk']=random.randint(0,9); st['tnum']=None
        ans=CH[amt] if mode=='run' else YN[amt]
        cost,ab2,asked,shown=run(random.randint(750,799),ab,gr,mode,ans,0 if mode=='noobj' else SOBJ)
        d=[a-b for a,b in zip(ab,ab2)]
        if [x-y for x,y in zip(ab2,st['snap'])]!=[x-y for x,y in zip(ab,st['s0'])]: bad+=1; print('오른 양 어긋남',ab,ab2,st['s0'],st['snap'])
        if sum(d)!=amt or min(d)<0: bad+=1
        if amt==0 and cost!=7: bad+=1
        if mode=='run':
            if st['eng']!=[True] or asked or st['v40']!=('var',10): bad+=1
            if len(shown)!=1+len(ans)+1: bad+=1
            last=shown[-1]
        else:
            if (st['eng']!=([True] if mode=='norun' else [])) or len(asked)!=len(ans) or len(shown)!=1: bad+=1
            last=shown[-1] if shown else b''
        if amt:
            f,w=TAB[amt]
            if not f<=cost<f+len(w): bad+=1
            if not last.endswith(b'%2d'%cost) or (b'%d'%amt) not in last: bad+=1
            for i,x in enumerate(d): stat[i]+=x
        elif not last.endswith(b' 7'): bad+=1
        cnt[cost]+=1
    print(mode,'바침',amt,'어긋남 누적',bad)
    if amt and mode=='run':
        f,w=TAB[amt]; n=sum(cnt.values())
        print('  코스트:',' '.join(f'{c}={cnt[c]*100/n:.1f}%(표 {w[c-f]/100:g}%)' for c in range(f,f+len(w))))
        print('  능력별 깎인 몫:',[round(stat[i]/sum(stat.values()),3) for i in range(4)])
# 엔진이 이상한 값을 남긴 경우 -> 작은 창으로
def hk2(mu,addr,size,u): pass
for num in (749,800,10):
    rec=bytearray(0x200); struct.pack_into('<I',rec,0,num); rec[0x44:0x48]=b'PPPP'
    mu.mem_write(REC,bytes(rec)); mu.mem_write(0x28000,struct.pack('<I',RET))
    mu.reg_write(UC_X86_REG_EAX,REC); mu.reg_write(UC_X86_REG_ECX,5); mu.reg_write(UC_X86_REG_ESP,0x28000); st.update(asked=[],shown=[],ans=[],ans2=[],eng=[])
    mu.emu_start(0x37169c80,RET); o=bytes(mu.mem_read(REC,0x200))
    if o[0x0e:0x16]!=bytes(8) or st['asked'] or st['eng']: bad+=1
for ab in ([1,1,1,1],[3,1,1,1],[2,2,2,2],[1,1,1,30]):
    cost,ab2,_,_=run(760,ab,[0]*4,'run',[3])
    if min(ab2)<1 or sum(ab)-sum(ab2)!=min(20,sum(ab)-4): bad+=1
    print('  낮은 능력',ab,'->',ab2,'코스트',cost)
# ---- 스크립트 읽기 덧댐
STUB=P['stub']; A=0x50004000; B=0x50004100; VT=0x50004200; BUF=0x50005000; FAL=0x60000004; FFR=0x60000008; FLD=0x5fbfa0
Wr(0x1f55be8,A); Wr(A+0x18,B); Wr(B,VT); Wr(VT+0x14,FAL); Wr(VT+0x2c,FFR)
ev=[]
def hk3(mu,addr,size,u):
    esp=mu.reg_read(UC_X86_REG_ESP)
    def ret(v,n):
        r=R(esp); mu.reg_write(UC_X86_REG_EAX,v); mu.reg_write(UC_X86_REG_ESP,esp+4+n); mu.reg_write(UC_X86_REG_EIP,r)
        mu.reg_write(UC_X86_REG_ECX,0xdeadbeef); mu.reg_write(UC_X86_REG_EDX,0xdeadbeef)
    if addr==FAL:
        sz,tag=R(esp+4),R(esp+8); ev.append(('alloc',sz,mu.reg_read(UC_X86_REG_ECX)==B,bytes(mu.mem_read(tag,8)).hex())); ret(st['albuf'],8)
    elif addr==FFR: ev.append(('free',R(esp+4),mu.reg_read(UC_X86_REG_ECX)==B)); ret(0,4)
    elif addr==FLD: ev.append(('orig',R(esp+4),R(esp+8),R(esp+12))); ret(0x55,12)
for a in (FAL,FFR,FLD): mu.hook_add(UC_HOOK_CODE,hk3,begin=a,end=a)
scr=bytes(mu.mem_read(P['cave2_va'],P['scr_len'])); assert scr!=cave2[:len(scr)] and len([1 for a,b in zip(scr,cave2) if a!=b])<=6; CAP=(len(scr)+0x3ff)&~0x3ff
def stub(act,idx,buf,cap,albuf=BUF):
    ev.clear(); st['albuf']=albuf; Wr(P['cave_va']+st['act_off'],act); mu.mem_write(SOBJ,bytes(0x40)); Wr(SOBJ+0x2c,buf); Wr(SOBJ+0x30,cap); Wr(SOBJ+0x10,0xffffffff)
    mu.mem_write(BUF,b'\xee'*0x1000)
    esp=0x28000; mu.mem_write(esp,struct.pack('<4I',RET,SOBJ,3,idx))
    regs={UC_X86_REG_EBX:0x222,UC_X86_REG_ESI:0x333,UC_X86_REG_EDI:0x444,UC_X86_REG_EBP:0x555}
    for r,v in regs.items(): mu.reg_write(r,v)
    mu.reg_write(UC_X86_REG_ESP,esp); mu.emu_start(P['ld_va'] and STUB,RET,count=100000)
    assert mu.reg_read(UC_X86_REG_EIP)==RET and mu.reg_read(UC_X86_REG_ESP)==esp+16
    for r,v in regs.items(): assert mu.reg_read(r)==v
    return mu.reg_read(UC_X86_REG_EAX),list(ev),R(SOBJ+0x2c),R(SOBJ+0x30)
t=[]
r=stub(0,P['magic'],0,0); t.append(r==(0x55,[('orig',SOBJ,3,P['magic'])],0,0))                      # 우리 차례가 아님 -> 원래 읽기
r=stub(1,79,0,0); t.append(r==(0x55,[('orig',SOBJ,3,79)],0,0))                                       # 다른 스크립트 -> 원래 읽기
r=stub(1,P['magic'],0,0); t.append(r==(1,[('alloc',CAP,True,'2500000000000000')],BUF,CAP) and bytes(mu.mem_read(BUF,len(scr)))==scr and mu.mem_read(BUF+len(scr),1)==b'\xee')
r=stub(1,P['magic'],BUF+0x800,0x800); t.append(r==(1,[],BUF+0x800,0x800) and bytes(mu.mem_read(BUF+0x800,len(scr)))==scr)   # 넉넉한 버퍼는 그대로 씀
r=stub(1,P['magic'],BUF+0x800,0x100); t.append(r==(1,[('free',BUF+0x800,True),('alloc',CAP,True,'2500000000000000')],BUF,CAP) and bytes(mu.mem_read(BUF,len(scr)))==scr)
r=stub(1,P['magic'],0,0,albuf=0); t.append(r==(0,[('alloc',CAP,True,'2500000000000000')],0,0))        # 버퍼를 못 받음 -> 0 (장면 안 돎 -> 작은 창)
Wr(P['cave_va']+st['act_off'],0)
print('읽기 덧댐',t); bad+=t.count(False)
# 원래 호출 자리에서 덧댐으로 가는지
assert mu.mem_read(P['ld_va'],1)==b'\xe8' and P['ld_va']+5+struct.unpack('<i',mu.mem_read(P['ld_va']+1,4))[0]==STUB
print('끝, 어긋남',bad)
