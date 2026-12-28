import sys,struct
import os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from patchdef import edits
from unicorn import *; from unicorn.x86_const import *
exe=open(sys.argv[1],'rb').read(); dc=bytearray(open(sys.argv[2],'rb').read())
for o,b in edits(): dc[o:o+len(b)]=b
Y=0x37166000
mu=Uc(UC_ARCH_X86,UC_MODE_32)
mu.mem_map(Y,0x200000); mu.mem_write(Y,exe[0x1b64000:0x1b64000+0x200000])
mu.mem_write(0x37169ca3,b'\x90'*5)  # skip letter helper
mu.mem_map(0x37366000,0x1BA000); mu.mem_write(0x37366000,bytes(dc))
mu.mem_map(0x10000000,0x10000); mu.mem_map(0x20000000,0x10000)
def run(num,ab,gr=(0,0,0,0)):
    rec=bytearray(0x124); struct.pack_into('<I',rec,0,num)
    rec[0x44:0x48]=bytes(ab); rec[0xF4:0xF8]=bytes(x&0xff for x in gr)
    mu.mem_write(0x10000000,bytes(rec))
    mu.reg_write(UC_X86_REG_EAX,0x10000000); mu.reg_write(UC_X86_REG_ECX,0)
    sp=0x2000f000; mu.mem_write(sp,struct.pack('<I',0x30000000)); mu.reg_write(UC_X86_REG_ESP,sp)
    try: mu.emu_start(0x37169c86,0x30000000,count=100000)
    except UcError as e: pass
    r=bytes(mu.mem_read(0x10000000+0xE,8)); return r
import itertools
bad=0
for s in range(40,401):
    a=[min(100,s//4)]*4; rem=s-sum(a)
    i=0
    while rem>0:
        if a[i]<100: a[i]+=1; rem-=1
        i=(i+1)%4
    if sum(a)!=s: continue
    r=run(750,a)
    exp=max(3,min(7,(s*40000-7000000)//1000000 if s*40000-7000000>=0 else 0))
    got=r.split(b'\0')[0]
    if got!=b'cost %d'%exp: bad+=1; print('X',s,got,exp)
print('sums checked, bad',bad)
for s in (129,130,229,230,239,249,250,315,330,400):
    pass
print(run(749,[60,60,60,60]), run(800,[60,60,60,60]), run(799,[60,60,60,60]))
print('growth', run(760,[50,50,50,50],(5,5,0,0)), run(760,[50,50,50,59]))
