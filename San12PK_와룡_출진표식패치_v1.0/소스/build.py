import subprocess,struct,sys
from mkbmp import *
BASE=0x37557180; LIM=0x37558180; B2=0x37561400; LIM2=0x37561800
ims=[mk(s,z) for s,z in S]; xs=[0]
for i in ims: xs.append(xs[-1]+i.size[0])
W=(xs[-1]+3)//4*4; BP=W//4; bm=bytearray(BP*16)
for i,x0 in zip(ims,xs):
    for y in range(16):
        for x in range(i.size[0]):
            q=min(3,(i.getpixel((x,y))+42)//85); X=x0+x; bm[y*BP+X//4]|=q<<((X&3)*2)
open('bmp.h','w').write(f'#define BP {BP}\n#define N0 12\nstatic const u16 bx[]={{{",".join(map(str,xs))}}};\nstatic const u8 bm[]={{{",".join(map(str,bm))}}};\n')
open('l.ld','w').write('SECTIONS{ . = 0x%x; .a : { *(.entry) *(.text*) *(.rodata*) *(.data*) *(.bss*) } . = 0x%x; .b : { *(.tipc) } /DISCARD/ : { *(.eh_frame*) *(.comment*) *(.note*) } }'%(BASE,B2))
subprocess.check_call('gcc -m32 -march=i686 -Os -fno-pic -no-pie -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -mgeneral-regs-only -mno-red-zone -fomit-frame-pointer -Wall -fno-toplevel-reorder -nostdlib -static -Wl,--build-id=none -Wl,-T,l.ld -Wl,-e,draw -o sm.elf sm.c && objcopy -O binary -j .a sm.elf sm.bin && objcopy -O binary -j .b sm.elf sm2.bin',shell=True)
b=bytearray(open('sm.bin','rb').read())
while len(b)%4: b+=b'\0'
def u(v): return struct.pack('<I',v)
import os
EXE=os.environ.get('EXE','/tmp/w/g.exe')
sys.path.insert(0,'/tmp/w')
from pe import X as PE
pe=PE(EXE)
OLDVT=0x1e3d7e8
vt=bytearray(pe.rd(OLDVT-4,0x34)); assert struct.unpack_from('<I',vt,4+0x2c)[0]==0x1d8c890
VT=BASE+len(b)+4; vt[4+0x2c:4+0x30]=u(BASE); b+=vt
# 만들 때(0x50908e call 0x5477a0) 대신 부를 곳: 원래 만들기 뒤 그리기 표만 바꿈
CT=BASE+len(b); HOOK=0x50908e
b+=b'\xe8'+struct.pack('<i',0x5477a0-(CT+5))+b'\xc7\x00'+u(VT)+b'\xc3'
old=pe.rd(HOOK,5); assert old==b'\xe8'+struct.pack('<i',0x5477a0-(HOOK+5))
new=b'\xe8'+struct.pack('<i',CT-(HOOK+5))
print('bytes',len(b),'room',LIM-BASE); assert len(b)<=LIM-BASE and not any(pe.rd(BASE,LIM-BASE))
c2=open('sm2.bin','rb').read(); print('둘째',len(c2),'room',LIM2-B2); assert len(c2)<=LIM2-B2 and not any(pe.rd(B2,LIM2-B2))
import json
H2=0x1d8d4d0; SCN=int([l.split()[0] for l in subprocess.check_output('nm sm.elf',shell=True).decode().split('\n') if l.endswith(' scene')][0],16)
old2=pe.rd(H2,6); assert old2==bytes.fromhex('8b40048b4808'); new2=b'\xe9'+struct.pack('<i',SCN-(H2+5))+b'\x90'
json.dump([dict(va=hex(B2),off=pe.o(B2),old='00'*len(c2),new=c2.hex()),dict(va=hex(BASE),off=pe.o(BASE),old='00'*len(b),new=b.hex()),dict(va=hex(HOOK),off=pe.o(HOOK),old=old.hex(),new=new.hex()),dict(va=hex(H2),off=pe.o(H2),old=old2.hex(),new=new2.hex())],open('patch.json','w'))
d=bytearray(pe.d); 
for v,n in((BASE,bytes(b)),(HOOK,new),(H2,new2),(B2,c2)): d[pe.o(v):pe.o(v)+len(n)]=n
open('g_new.exe','wb').write(d)
