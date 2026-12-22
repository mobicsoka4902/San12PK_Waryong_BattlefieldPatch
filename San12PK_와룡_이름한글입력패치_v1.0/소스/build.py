# Hangul typing for the name boxes (CIMEInput 0x732bc0). Makes data/hangul_cave.bin.
import pickle,struct,os
from keystone import Ks,KS_ARCH_X86,KS_MODE_32
here=os.path.dirname(os.path.abspath(__file__)); out=os.path.join(here,'..','data')
CODE,TABLE,HOOK=0x37558400,0x37558500,0x732be0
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
asm=f'''
 test cx,cx
 jne second
 cmp dl,0xA1
 jb first_old
 cmp dl,0xDF
 ja first_old
 push eax
 push edx
 call dword ptr [0x1e05118]
 cmp eax,949
 pop edx
 pop eax
 jne first_old
 movzx ecx,dl
 mov word ptr [eax+0x70],cx
 pop ebp
 ret 4
first_old:
 jmp 0x732bfd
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
 jmp 0x732bef
space:
 test edx,edx
 jne drop
 dec edx
wide:
 add edx,0x21
 mov byte ptr [ebp+8],dl
 jmp 0x732c41
drop:
 pop ebp
 ret 4
second_old:
 jmp 0x732be5
'''
ks=Ks(KS_ARCH_X86,KS_MODE_32); code=bytes(ks.asm(asm,CODE)[0]); assert len(code)<=0x100,len(code)
hook=bytes(ks.asm(f'jmp {CODE}',HOOK)[0]); assert len(hook)==5
os.makedirs(out,exist_ok=True)
open(os.path.join(out,'hangul_cave.bin'),'wb').write(code.ljust(0x100,b'\0')+t)
print('code',len(code),'hook',hook.hex(),'cave size',0x100+len(t))
