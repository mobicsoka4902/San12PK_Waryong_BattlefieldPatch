# Hangul typing for the name boxes (CIMEInput 0x732bc0). Makes data/*.bin.
import pickle,struct,os,hashlib
from keystone import Ks,KS_ARCH_X86,KS_MODE_32
here=os.path.dirname(os.path.abspath(__file__)); out=os.path.join(here,'..','data')
N=pickle.load(open(os.path.join(here,'ks_table.pkl'),'rb'))   # Hangul -> game code (SJIS slot that shows it)
t=b''
for a in range(0xb0,0xc9):
    for b in range(0xa1,0xff):
        c=N.get(bytes([a,b]).decode('euc-kr'),0)
        if c:
            l,r=c>>8,c&255
            assert (0x81<=l<=0x9f or 0xe0<=l<=0xfc) and 0x40<=r<=0xfc and r!=0x7f,hex(c)
        t+=struct.pack('>H',c)      # memory order = lead, trail
assert len(t)==4700
# eax = box, cx = waiting first byte ([eax+0x70]), dl = [ebp+8] = typed byte
def asm(TABLE,D,ACP): return f'''
 test cx,cx
 jne second
 cmp dl,0xA1
 jb first_old
 cmp dl,0xDF
 ja first_old
 push eax
 push edx
 call dword ptr [{ACP}]
 cmp eax,949
 pop edx
 pop eax
 jne first_old
 movzx ecx,dl
 mov word ptr [eax+0x70],cx
 pop ebp
 ret 4
first_old:
 jmp {0x732bfd+D}
second:
 cmp cl,0xA1
 jb second_old
 cmp cl,0xDF
 ja second_old
 mov word ptr [eax+0x70],0
 movzx edx,dl
 sub edx,0xA1
 cmp edx,93
 ja drop
 cmp cl,0xA3
 je wide
 cmp cl,0xA1
 je space
 movzx ecx,cl
 sub ecx,0xB0
 cmp ecx,24
 ja drop
 imul ecx,ecx,94
 add ecx,edx
 movzx edx,word ptr [ecx*2+{TABLE}]
 test edx,edx
 je drop
 jmp {0x732bef+D}
space:
 test edx,edx
 jne drop
 dec edx
wide:
 add edx,0x21
 mov byte ptr [ebp+8],dl
 jmp {0x732c41+D}
drop:
 pop ebp
 ret 4
second_old:
 jmp {0x732be5+D}
'''
# file, code address, code shift, GetACP import. The San12PK.exe files are a new section at the end of the exe:
#   jp_a = untouched San12PK.exe, jp_b = San12PK.exe that already has the battlefield patch section (.s12bf)
TARGETS=(('hangul_cave.bin',0x37558400,0,0x1e05118),('hangul_jp_a.bin',0x37160000,0x310,0x1e06118),('hangul_jp_b.bin',0x3716a000,0x310,0x1e06118))
ks=Ks(KS_ARCH_X86,KS_MODE_32); os.makedirs(out,exist_ok=True)
for name,CODE,D,ACP in TARGETS:
    code=bytes(ks.asm(asm(CODE+0x100,D,ACP),CODE)[0]); assert len(code)<=0x100,len(code)
    hook=bytes(ks.asm(f'jmp {CODE}',0x732be0+D)[0]); assert len(hook)==5
    b=code.ljust(0x100,b'\0')+t
    if D: b=b.ljust(0x1400,b'\0')      # section size in the file
    open(os.path.join(out,name),'wb').write(b)
    print(name,len(b),'hook',hook.hex(),hashlib.sha256(b).hexdigest().upper())
