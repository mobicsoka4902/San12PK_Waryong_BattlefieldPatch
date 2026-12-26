import sys,struct,random,time
sys.path.insert(0,'/tmp/w')
from pe import X as PE
from unicorn import *; from unicorn.x86_const import *
from PIL import Image
EXE=sys.argv[1] if len(sys.argv)>1 and sys.argv[1].endswith('.exe') else '/tmp/w/sm2/g_new.exe'
pe=PE(EXE); u=Uc(UC_ARCH_X86,UC_MODE_32)
for a,v,r,z,n in pe.S:
    u.mem_map(a&~0xfff,((v+(a&0xfff)+0xfff)&~0xfff))
    u.mem_write(a,pe.d[r:r+min(z,v+0xfff&~0xfff)])
u.mem_write(0x37366000,open('/tmp/w/s0.dc','rb').read())
H=0x60000000; u.mem_map(H,0x2000000); u.mem_map(0x70000000,0x100000)
u.mem_map(0,0x10000)   # 모의 자료가 없는 게임 표를 읽을 때만 0 을 돌려줌(우리 코드가 읽으면 오류)
bad=[]
def nul(uc,acc,a,s,v,d):
    ip=uc.reg_read(UC_X86_REG_EIP)
    if 0x37557180<=ip<0x37558180 or 0x37561400<=ip<0x37561800 or acc==UC_MEM_WRITE: bad.append((hex(ip),hex(a)))
u.hook_add(UC_HOOK_MEM_READ|UC_HOOK_MEM_WRITE,nul,begin=0,end=0xffff)
W=lambda a,v:u.mem_write(a,struct.pack('<I',v&0xffffffff)); R=lambda a:struct.unpack('<I',u.mem_read(a,4))[0]
STOP=0x70000ff0; TGT=0x70000100
W(0x1e05460,TGT); now=[0]
u.mem_write(TGT,b'\xc3')
u.hook_add(UC_HOOK_CODE,lambda uc,a,s,d:uc.reg_write(UC_X86_REG_EAX,now[0]),begin=TGT,end=TGT)
def call(f,ecx=0,eax=0,stk=(),cnt=0):
    sp=0x700f0000
    for v in reversed(stk): sp-=4; W(sp,v)
    sp-=4; W(sp,STOP)
    u.reg_write(UC_X86_REG_ESP,sp);u.reg_write(UC_X86_REG_ECX,ecx);u.reg_write(UC_X86_REG_EAX,eax)
    for r,v in((UC_X86_REG_EBX,0x1111),(UC_X86_REG_ESI,0x2222),(UC_X86_REG_EDI,0x3333),(UC_X86_REG_EBP,0x4444)): u.reg_write(r,v)
    try: u.emu_start(f,STOP,count=cnt)
    except UcError as e: print("ERR",e,"eip",hex(u.reg_read(UC_X86_REG_EIP)),{n:hex(u.reg_read(r)) for n,r in dict(a=UC_X86_REG_EAX,c=UC_X86_REG_ECX,d=UC_X86_REG_EDX,b=UC_X86_REG_EBX,si=UC_X86_REG_ESI,di=UC_X86_REG_EDI).items()}); raise
    assert u.reg_read(UC_X86_REG_ESP)==sp+4+4*len(stk),'esp'
    assert [u.reg_read(r) for r in(UC_X86_REG_EBX,UC_X86_REG_ESI,UC_X86_REG_EDI,UC_X86_REG_EBP)]==[0x1111,0x2222,0x3333,0x4444],'regs'
    return u.reg_read(UC_X86_REG_EAX)
mouse=[-1,-1]; under=[0]
def gcp(uc,a,s,d):
    sp=uc.reg_read(UC_X86_REG_ESP); p=R(sp+4); W(p,mouse[0]+100); W(p+4,mouse[1]+50); W(sp+4,R(sp)); uc.reg_write(UC_X86_REG_ESP,sp+4); uc.reg_write(UC_X86_REG_EAX,1)
def stc(uc,a,s,d):
    sp=uc.reg_read(UC_X86_REG_ESP); p=R(sp+8); W(p,R(p)-100); W(p+4,R(p+4)-50); W(sp+8,R(sp)); uc.reg_write(UC_X86_REG_ESP,sp+8); uc.reg_write(UC_X86_REG_EAX,1)
for t,f,i in((0x70000200,gcp,0x1e05330),(0x70000300,stc,0x1e0533c)):
    W(i,t); u.mem_write(t,b'\x90\xc3'); u.hook_add(UC_HOOK_CODE,f,begin=t,end=t)
SC=H; PX=H+0x400000; REC=H+0x1000000; WIN=H+0x300000; WG=H+0x310000; SPR=H+0x320000
W(0x3b4f4ec,SC)
img=Image.open('/tmp/w/sortie.png').convert('RGB'); IW,IH=img.size
bg=img.tobytes('raw','BGRX')
OX,OY=356,538
W(SC+0xc+0x2c,PX);W(SC+0xc+0x38,IW);W(SC+0xc+0x3c,IH);W(SC+0xc+0x40,IW)
def officer(slot,num,ab):
    o=0x38d0f84+4+12*slot; r=REC+0x200*slot
    u.mem_write(r,b'\0'*0x200); W(o+4,r); W(r,num)
    u.mem_write(r+0x44,struct.pack('<4b',*ab,50)); return o
def ability(o): return (call(0x59ad10,eax=o),call(0x59ae20,stk=(o,)),call(0x59aec0,stk=(o,)))
def adj(o):
    u.reg_write(UC_X86_REG_EDI,o); sp=0x700e0000; W(sp,STOP);u.reg_write(UC_X86_REG_ESP,sp); u.emu_start(0x59ab70,STOP); return u.reg_read(UC_X86_REG_EAX)
def setup(cells,adjn=-1,kind=0):
    """cells: [(officer obj,troops)]*6"""
    u.mem_write(PX,bg); u.mem_write(WIN,b'\0'*0x6000)
    vt,b,a=((0x1e3ae9c,0x24c,0x2dc),(0x1e3b2bc,0x200,0x28c))[kind]
    W(WIN,vt); W(WIN+a,adjn)
    for i in range(6):
        o,t=cells[i] if i<len(cells) else (0,0)
        W(WIN+b+16*i,o);W(WIN+b+16*i+8,t)
        w=WG+0x100*i; u.mem_write(w,b'\0'*0x90); W(w,0x1e3b13c);W(w+0x18,3);W(w+4,OX+140*i);W(w+8,OY);W(w+0x70,WIN+b+16*i);W(w+0x74,WIN)
        s=SPR+0x100*i; u.mem_write(s,b'\0'*0x100); assert call(HOOKCT,ecx=s)==s
        W(s+4,62);W(s+8,2);W(s+0x1c,w);W(s+0x30,SC+0x100000);W(s+0x18,0)
Z=H+0x1800000
for k in range(0x52): W(0x39404c8+4+8*k+4,Z+0x100*k)
def setmgr():
    a=call(0x585070)
    for k in range(0x4b6): W(a+4+8*k+4,Z+0x10000+0x40*k)
    W(Z+0x10000+0x40*0x47b+4,70)
HOOKCT=0x50908e+5+struct.unpack('<i',pe.rd(0x50908f,4))[0]
setmgr()
LST=H+0x340000
def draw(n=6):
    W(SC+0x2d05a0,under[0])
    # 게임의 이은 목록: 목록+4 = 끝 표시, 각 그림 +0x28 = 다음(그림+0x20 을 가리킴)
    end=LST+0x100; ss=[SPR+0x100*i for i in range(n)]
    for a,b in zip(ss,ss[1:]+[end-0x20]): W(a+0x28,b+0x20)
    W(LST+4,end); W(end+8,ss[0]+0x20)
    call(0x1d8d4d0,eax=LST)
def shot(): return Image.frombytes('RGB',(IW,IH),bytes(u.mem_read(PX,IW*IH*4)),'raw','BGRX')
