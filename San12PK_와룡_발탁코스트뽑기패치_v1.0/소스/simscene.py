import sys,struct,json,re
SRC='/mnt/project-files/여성무장_이벤트/시험판_v1/소스/'
sys.path.insert(0,SRC); sys.path.insert(0,'/mnt/project-files/제갈량_이벤트/본편_v1/')
sys.argv=['x','/tmp/g4p.exe','/mnt/project-files/제갈량_이벤트/분석','/mnt/project-files/동오멸망전_시나리오/Scenario27.dat']
import sim_all as S
from sim_all import *
P=json.load(open('/tmp/gc4/patch.json')); MAGIC=P['magic']
lst=open('/tmp/gc4/cave.lst').read().split('\n')
def lab(n):
    i=[k for k,l in enumerate(lst) if re.search(r'\b%s:'%n,l)][0]
    for l in lst[i:i+3]:
        m=re.match(r'\s*\d+\s+([0-9A-F]{8})\s',l)
        if m: return P['cave_va']+int(m.group(1),16)
class Wd(S.World):
    def h_script(s,u,*a):
        num=u.reg_read(UC_X86_REG_ECX)
        if num==MAGIC:
            scr=bytes(u.mem_read(P['cave2_va'],P['scr_len'])); s.act=s.R(lab('act')); s.sec=[s.R(P['secent']+4*i) for i in range(7)]
            p=0x50400000; u.mem_write(p,scr+bytes(16))
            ctx=0x50480000; u.mem_write(ctx,bytes(0x30)); s.W(ctx,0x1e5ef74); s.W(ctx+4,0)
            code=b'\x56\x57\x53\xbe'+struct.pack('<I',ctx)+b'\x68'+struct.pack('<I',p)+b'\xb8'+struct.pack('<I',0x608a80)+b'\xff\xd0\x5b\x5f\x5e\xb8\1\0\0\0\xc3'
            s.nt=getattr(s,'nt',0)+1; t=0x50490000+s.nt*64; u.mem_write(t,code); u.reg_write(UC_X86_REG_EIP,t); s.ran.append(num); return
        super().h_script(u,*a)
    def h_op(s,u,*a):
        sp=u.reg_read(UC_X86_REG_ESP); p=s.R(sp+4); w=s.R(p); op=w&255; ctx=u.reg_read(UC_X86_REG_ECX)
        if op not in s.UI: return
        q=p+4; out=[]
        for _ in range((w>>8)&255 if op==0x14 else 1 if op in (0x11,0x13) else 0):
            t=bytes(u.mem_read(q,200)).split(b'\0')[0]; q+=(len(t)//4+1)*4; out.append(t)
        if s.R(ctx+0x1c)==0:
            who=None
            if op in (0x28,0x29,0x2b):
                code=(w>>8)&0x7ff; who=(code, s.R(0x3b10248+4*(code-0x59c)) if code>=0x5dc else code)
            s.log.append((op,w,out,who))
            if op==0x14: s.W(ctx+8,s.choice.pop(0))
        s.ret(4,q-p)
import evbuild as E
T={}
bad=0
for want,ch in ((20,[3]),(10,[2]),(5,[1]),(100,[4])):
    w=Wd(list(ch),elapsed=1); assert w.load()
    se=P['secent']; sec0=[w.R(se+4*i) for i in range(7)]
    num=771; R_=0x50720000; w.u.mem_write(R_,struct.pack('<I',num|0x12345800)+bytes(0x200))
    # 숫자 적기 흉내: 실제로는 start 가 적음 (emu.py 에서 확인). 여기서는 장면만 부름
    w.ran=[]; w.checked=[]; n0=len(w.log)
    w.call(lab('scene'),{UC_X86_REG_ESI:R_})
    eax=w.u.reg_read(UC_X86_REG_EAX); log=w.log[n0:]
    ops=[x[0] for x in log if isinstance(x,tuple)]
    texts=[t for x in log if isinstance(x,tuple) for t in x[2]]
    who={x[3] for x in log if isinstance(x,tuple) and x[3]}
    ok=eax==want and w.ran==[MAGIC] and [w.R(se+4*i) for i in range(7)]==sec0 and w.R(lab('act'))==0 and w.act==1 and w.sec[1:5:1]==[1,sec0[2],P['rec'],P['arr']] and who=={(0x5dc,num)} and not w.err
    exp_ops=[0x1e,0x4b,0x27,0x28,0x29,0x4b,0x13]+[0x14]*len(ch)+[0x13,0x2b,0x4b,0x4b]
    ok=ok and ops==exp_ops
    print(want,ch,'->',eax,'ok' if ok else 'BAD',[hex(o) for o in ops] if not ok else '', w.err, len(texts))
    bad+=not ok
    T[want]=texts
# 글이 초안과 같은지 (##는 그대로: 여기서는 start 를 안 거침)
sys.path.insert(0,'/tmp/gc4')
src=open('/tmp/gc4/build.py').read(); TXT=eval(src[src.index('TXT={'):src.index('TAB=')].split('=',1)[1])
enc=E.enc
O=['s_intro','s_q','s_o5','s_o10','s_o20','s_o0']; exp={20:O+['s_r20'],10:O+['s_r10'],5:O+['s_r5'],100:O+['s_none']}
for k in exp:
    g=T[k]==[enc(TXT[x]) for x in exp[k]]; print('글',k,g); bad+=not g
# 글이 형식 함수를 그대로 지나가는지 + 줄 너비
for k,t in TXT.items():
    if not k.startswith('s_'): continue
    b=enc(t.replace('##','10'))+b'\0'; w.u.mem_write(0x50730000,b); w.call(0x5fb0e0,{UC_X86_REG_ECX:0x3b10244},(0x50730000,))
    o=bytes(w.u.mem_read(0x37153140,200)).split(b'\0')[0]; wd=max(E.width(l) for l in t.split('\n'))
    g=o==b[:-1] and wd<=20 and len(t.split('\n'))<=3; print(' ',k,g,wd); bad+=not g
print('끝, 어긋남',bad)
