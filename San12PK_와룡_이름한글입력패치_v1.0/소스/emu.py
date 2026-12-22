# Runs the real key handler of the exe (0x732bc0) with the patch. usage: emu.py <San12PK CostModZ.exe>
import sys,struct,pickle,os
from unicorn import *; from unicorn.x86_const import *
here=os.path.dirname(os.path.abspath(__file__)); d=bytearray(open(sys.argv[1],'rb').read())
cave=open(os.path.join(here,'..','data','hangul_cave.bin'),'rb').read()
S=[(0x401000,0x400,0x1a03e00),(0x1e05000,0x1a04200,0x7f600),(0x1e85000,0x1a83800,0xd0800),(0x37156000,0x1b54000,0x10000),(0x37166000,0x1b64000,0x400000)]
def off(v):
    for a,o,n in S:
        if a<=v<a+n: return v-a+o
def make(patched,acp=949):
    e=bytearray(d)
    if patched:
        o=off(0x37558400); assert not any(e[o:o+len(cave)]); e[o:o+len(cave)]=cave
        o=off(0x732be0); assert e[o:o+5]==bytes.fromhex('6685c97418'); e[o:o+5]=b'\xe9'+struct.pack('<i',0x37558400-0x732be5)
    u=Uc(UC_ARCH_X86,UC_MODE_32); u.mem_map(0x400000,0x37200000)
    for a,o,n in S: u.mem_write(a,bytes(e[o:o+n]))
    u.mem_map(0x10000,0x20000); u.mem_map(0x50000000,0x400000)
    u.mem_write(0x1e05118,struct.pack('<I',0x20000)); u.mem_write(0x20000,b'\xb8'+struct.pack('<I',acp)+b'\xc3')
    for f,r in ((0x732f10,b'\xc3'),(0x733160,b'\xc3')): u.mem_write(f,r)   # drawing only
    return u
BOX,BUF,EV=0x50001000,0x50002000,0x50003000
def typ(u,bs,size=4,init=b''):
    u.mem_write(BOX,b'\0'*0x100); u.mem_write(BUF,b'\0'*64); u.mem_write(BUF,init)
    w=lambda o,v:u.mem_write(BOX+o,struct.pack('<I',v))
    w(0x40,size);w(0x58,len(init));w(0x60,BUF);w(0x64,size);w(0x68,len(init));w(0x6c,size)
    u.mem_write(0x3b4f4ec,struct.pack('<I',0x50010000)); u.mem_write(0x50010000+0x2d05a4,struct.pack('<I',BOX))
    for b in bs:
        u.mem_write(EV,b'\0'*64); u.mem_write(EV+0x1c,struct.pack('<I',b))
        sp=0x2f000; u.mem_write(sp,struct.pack('<II',0x28000,EV)); regs=(0x11,0x22,0x33)
        u.reg_write(UC_X86_REG_ESP,sp); u.reg_write(UC_X86_REG_ECX,BOX)
        for r,v in zip((UC_X86_REG_EBX,UC_X86_REG_ESI,UC_X86_REG_EDI),regs): u.reg_write(r,v)
        u.emu_start(0x732bc0,0x28000,count=20000)
        assert u.reg_read(UC_X86_REG_EIP)==0x28000 and u.reg_read(UC_X86_REG_ESP)==sp+8
        assert tuple(u.reg_read(r) for r in (UC_X86_REG_EBX,UC_X86_REG_ESI,UC_X86_REG_EDI))==regs
        # 0x68 (current length) is refreshed by 0x733d90 while drawing; do it here
        s=bytes(u.mem_read(BUF,64)).split(b'\0')[0]; w(0x68,len(s))
    assert bytes(u.mem_read(BOX+0x70,2))==b'\0\0' or bs and (0x81<=bs[-1]), 'pending left'
    return s
N=pickle.load(open(os.path.join(here,'ks_table.pkl'),'rb')); g=lambda s:b''.join(struct.pack('>H',N[c]) for c in s)
o=make(False); p=make(True); bad=0
KS=[bytes([a,b]).decode('euc-kr') for a in range(0xb0,0xc9) for b in range(0xa1,0xff)]
for ch in KS:
    r=typ(p,ch.encode('cp949')); e=g(ch) if ch in N else b''
    if r!=e: bad+=1; print('BAD',ch,r.hex(),e.hex())
print('2350 syllables, bad',bad)
for w in ('관우','제갈','시벽','홍길','빛뵈'): assert typ(p,w.encode('cp949'))==g(w),w
assert typ(p,'관우장'.encode('cp949'))==g('관우'); print('third syllable refused in a 4-byte box: ok')
assert typ(p,'우'.encode('cp949'),init=g('관'))==g('관우')
print('before the patch, 관우 gave',typ(o,'관우'.encode('cp949')).hex(),'(half-width kana), now',typ(p,'관우'.encode('cp949')).hex())
n=0
for a in list(range(0x81,0xa0))+list(range(0xe0,0xfd)):       # old 뷁어 way must be byte-identical
    for b in range(0x40,0xff):
        if b==0x7f: continue
        assert typ(p,bytes([a,b]))==typ(o,bytes([a,b])),(a,b); n+=1
for b in range(0x20,0x7f): assert typ(p,bytes([b]))==typ(o,bytes([b])); n+=1
print('old typing unchanged:',n)
q=make(True,932)
for w in (b'\xb1\xb2',b'\x8a\xd6\x89\x46',b'\xca\xdf'): assert typ(q,w)==typ(o,w)
print('non-Korean Windows unchanged: ok')
assert typ(p,'１Ａ'.encode('cp949'))==b'1A' and typ(p,b'\xa1\xa1')==b' ' and typ(p,'ㄱㅏ'.encode('cp949'))==b'' and typ(p,b'\xb0\x41')==b''
# every first/second byte pair, then normal typing still works
for a in range(0xa1,0xe0):
    for b in (1,8,0x20,0x41,0x80,0xa0,0xa1,0xc0,0xfe,0xff): typ(p,bytes([a,b])); assert typ(p,'관우'.encode('cp949'))==g('관우')
print('ALL OK')
