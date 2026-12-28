# 일기토 등용 이벤트 패치: 덧붙이는 구역(data/section.bin)과 주소 옮기기 표(data/reloc.bin)를 만든다.
# 쓰는 법: pip install keystone-engine 뒤 python build.py <출력 폴더>
# 게임 실행 파일은 필요 없다. 바꾸는 두 자리(0x708cc9, 0x443240)는 duel_recruit.ps1 에 있다.
import sys,struct,pathlib
from keystone import *
HERE=pathlib.Path(__file__).resolve().parent
CODE=r'''
ks=Ks(KS_ARCH_X86,KS_MODE_32)
DATA=VA+0x1400; BSS=VA+0x3000
D={}
def dd(n,off): D[n]=DATA+off
for k,n in enumerate(['busy','keyprev','sp','hlog','written','pool_base','psize','result','v43a4','desc0','desc1']): dd(n,k*4)
dd('mroot',0x30); dd('mact',0x34); dd('bgm',0x38); dd('pool',0x40); dd('save',0x80); dd('units',0xb0); dd('res',0xc0); dd('A5',0xd0); dd('B5',0xe4); dd('buf',0x100)
for k,n in enumerate(['cfg_magic','cfg_on','cfg_chance','cfg_might','cfg_loyal','cfg_hidden','cfg_log','ev','seq','fid','ruler','idA','idB','objA','objB','city','corps','nA','nB','ok']): dd(n,0x1100+k*4)
LST={'listA':0xb200,'listB':0xca00,'cnt':0xe200,'adj':0xe2c0,'txt':0xe300}
for k,v in LST.items(): D[k]=BSS+v
B={'recA':0,'recB':0x100,'uA':0x200,'uB':0xa00,'ui1':0x1200,'ui2':0x6200}; 
for k,v in B.items(): D[k]=BSS+v
BSSLEN=0xb200
MSG=['start','rec ok','unit ok','pool ok','ui1 ctor','ui1 open','ui1 played','ui1 closed','playback begin','playback end','cleaned','NO MEMORY','ABNORMAL']
STR=DATA+0x180; strs=b''; S=[]
for m in MSG:
    b=(m+'\r\n').encode(); S.append((STR+len(strs),len(b))); strs+=b+b'\0'
LOGN=STR+len(strs); strs+=b'DuelRecruit_log.txt\0'
FMT=LOGN+20
def log(i): return f"push {S[i][1]}; push {S[i][0]}; call wlog;"
ID_A,ID_B=67,437
def E(n): return hex(D[n])
SAVE=[0x88,0x8c,0x388,0x394,0x398,0x3ac,0x3b0]
SET ={0x88:0,0x388:1,0x394:0,0x398:0,0x3ac:0,0x3b0:0}
ofs=0x38d0f84+4
unit=lambda u,rec,side,idx:f"""
 mov eax,{E(u)}; call 0x486fa0
 mov esi,{E(u)}; mov edx,{E(rec)}
 mov dword ptr [esi+4],{side}; mov dword ptr [esi+8],edx
 mov eax,[edx+0x3c]; mov [esi+0xc],eax; mov [esi+0x2d4],eax; mov [esi+0x2d8],eax; mov [esi+0x32c],eax
 mov eax,[edx+0x40]; mov [esi+0x10],eax
 mov dword ptr [esi+0x14],{idx}
 mov eax,[edx+0x38]; mov [esi+0x18],eax
 mov eax,[edx+0x58]; mov [esi+0x20],eax
 mov dword ptr [esi+0x2d0],{side}
 mov dword ptr [esi+0x304],1000
 call 0x592270; mov ecx,eax; mov eax,[esi+0x18]; call 0x595dc0
 test eax,eax; je {u}_x
 mov eax,[eax+4]; mov eax,[eax+0x20]; shl eax,0x19; sar eax,0x19; mov [esi+0x1c],eax
{u}_x:
 mov esp,[{E('sp')}]
"""
rec=lambda r,i:f"""
 mov ecx,{E(r)}; call 0x486980
 mov esi,{E(r)}; mov edx,[{i}]; push 5000; push 0; call 0x486d70
 mov dword ptr [{E(r)}],1
 mov esp,[{E('sp')}]
"""
import json as _j
# eye-checked table (13 wrong letters of the old encmap/glyphmap are fixed here)
_h={k:int(v,16) for k,v in _j.load(open(HERE/'hangul2346.json')).items()}
def enc(s):
    b=b''
    for ch in s:
        if ord(ch)<0x80: b+=ch.encode()
        else: b+=struct.pack('>H',_h[ch])
    return b
# {A} = our officer, {B} = the wandering officer. confirmed by the user 2026-12-22.
LINES={
 't_meet':'성 안을 돌아보던 {A}의 앞을\n한 사람이 막아섰다.',
 't_chal':'내 이름은 {B}.\n그대의 무예가 뛰어나다 들었소.\n나와 한번 겨루어 봅시다.',
 't_ask':'{B}의 도전입니다. 제가 이기면\n우리 군에 들어오겠다고 합니다.\n일기토를 받아들일까요?',
 't_no':'알겠습니다. 이번에는 그냥 보내겠습니다.',
 't_win':'내가 졌소. 약속대로 오늘부터\n이 힘을 보태겠소.',
 't_win2':'{B}, 우리 군에 들어오다.',
 't_lose':'면목 없습니다. 제가 졌습니다.',
 't_draw':'승부를 내지 못했습니다.',
 't_gone':'{B}, 다른 도시로 떠나다.',
 't_stay':'{B}, 자취를 감추다.'}
TXT=b''
for k,v in LINES.items():
    D[k]=DATA+0x400+len(TXT); TXT+=enc(v).replace(b'{A}',b'\1').replace(b'{B}',b'\2')+b'\0'

def G(n): return '['+E(n)+']'
OBJ="call 0x5922d0; mov ecx,eax; mov eax,{}; call 0x59dab0;"   # officer id -> object (eax)
def show(t): return f"mov edx,{D[t]}; call fmt;"
FEATURE=f"""
monthly:
 pushfd; pushad; cld
 cmp dword ptr {G('cfg_on')},0; je mout
 cmp dword ptr {G('ev')},0; jne mout
 mov ebx,[esp+0x28]; test ebx,ebx; je mout
 mov dword ptr {G('ev')},1
 call event
 mov dword ptr {G('ev')},0
mout:
 popad; popfd; jmp 0x71fcc0

rnd:
 inc dword ptr {G('seq')}
 push 0; push 0x37; push dword ptr {G('idA')}; push dword ptr {G('seq')}
 call 0x5b4f90; add esp,0x10; ret

event:
 push ebp; mov ebp,esp
 mov eax,[0x33d9100]; test eax,eax; je evx
 test dword ptr [eax+0x18],0x10000; jne evx
 cmp dword ptr [0x3a54c24],0; je evx
 mov dword ptr {G('seq')},0
 mov eax,[ebx+4]; test eax,eax; je evx
 mov eax,[eax]; mov ecx,eax
 shl ecx,13; sar ecx,20; mov {G('ruler')},ecx
 shl eax,25; sar eax,25; mov {G('fid')},eax
 mov {G('idA')},eax
 mov eax,99; call rnd
 cmp eax,{G('cfg_chance')}; jge evx
 xor eax,eax; mov edi,{E('cnt')}; mov ecx,40; rep stosd
 xor esi,esi
cb:
 {OBJ.format('esi')} call wander; js cbn
 inc dword ptr [eax*4+{E('cnt')}]
cbn:
 inc esi; cmp esi,0x514; jb cb
 mov dword ptr {G('nA')},0
 xor esi,esi
ca:
 cmp esi,{G('ruler')}; je can
 {OBJ.format('esi')} mov ebx,eax; call ours; js can
 cmp dword ptr [eax*4+{E('cnt')}],0; je can
 mov eax,{G('nA')}; mov [eax*4+{E('listA')}],esi; inc dword ptr {G('nA')}
can:
 inc esi; cmp esi,0x5dc; jb ca
 mov eax,{G('nA')}; dec eax; js evx
 call rnd; mov esi,[eax*4+{E('listA')}]; mov {G('idA')},esi
 {OBJ.format('esi')} mov {G('objA')},eax
 mov ecx,[eax+4]; mov ecx,[ecx+0xe8]
 mov edx,ecx; shl edx,2; sar edx,19; mov {G('city')},edx
 shl ecx,15; sar ecx,25; mov {G('corps')},ecx
 mov dword ptr {G('nB')},0
 xor esi,esi
cc:
 {OBJ.format('esi')} call wander; js ccn
 cmp eax,{G('city')}; jne ccn
 mov eax,{G('nB')}; mov [eax*4+{E('listB')}],esi; inc dword ptr {G('nB')}
ccn:
 inc esi; cmp esi,0x514; jb cc
 mov eax,{G('nB')}; dec eax; js evx
 call rnd; mov esi,[eax*4+{E('listB')}]; mov {G('idB')},esi
 {OBJ.format('esi')} mov {G('objB')},eax
 {show('t_meet')} call narr
 {show('t_chal')} mov eax,{G('objB')}; call say
 {show('t_ask')} push {E('txt')}; push {G('objA')}; call 0x530cf0; add esp,8
 test eax,eax; jne accept
 {show('t_no')} mov eax,{G('objA')}; call say
 jmp evx
accept:
 mov dword ptr {G('ok')},0
 mov dword ptr {G('busy')},1
 call duel
 mov dword ptr {G('busy')},0
 cmp dword ptr {G('ok')},0; je evx
 mov eax,{G('res')}; test eax,eax; je win
 cmp eax,1; je lose
 {show('t_draw')} jmp lose2
lose:
 {show('t_lose')}
lose2:
 mov eax,{G('objA')}; call say
 mov eax,{G('objB')}; call 0x59b930
 test eax,eax; je stay
 mov esi,[eax+4]; test esi,esi; je stay
 xor edi,edi; xor ebx,ebx
ad:
 mov eax,[esi+ebx*4+0x1c]; cmp eax,39; ja adn
 call 0x592220; mov ecx,eax; mov eax,[esi+ebx*4+0x1c]; call 0x58a260
 test eax,eax; je adn
 mov eax,[esi+ebx*4+0x1c]; mov [edi*4+{E('adj')}],eax; inc edi
adn:
 inc ebx; cmp ebx,6; jb ad
 mov eax,edi; dec eax; js stay
 call rnd; mov eax,[eax*4+{E('adj')}]
 push 0; push eax; push 2; push {G('idB')}; call 0x5a1f80; add esp,0x10
 {show('t_gone')} call narr
 jmp evx
stay:
 {show('t_stay')} call narr
 jmp evx
win:
 {show('t_win')} mov eax,{G('objB')}; call say
 push -1; push 1; push 1; push 0; push {G('city')}; push {G('corps')}; push {G('idB')}
 mov eax,3; call 0x5a6360; add esp,0x1c
 {show('t_win2')} call narr
evx:
 mov esp,ebp; pop ebp; ret

live:
 test eax,eax; je lv0
 mov ecx,[eax+4]; test ecx,ecx; je lv0
 cmp byte ptr [ecx+9],0; jne lv1
 cmp byte ptr [ecx+4],0; je lv0
lv1:
 mov edx,[ecx+0x9c]; shl edx,17; shr edx,28
 mov eax,[ecx+0xe8]; shl eax,2; sar eax,19
 cmp eax,39; ja lv0
 or edx,edx; ret
lv0:
 or edx,-1; ret

wander:
 call live; js wx
 cmp edx,2; je wok
 cmp edx,1; jne wno
 cmp dword ptr {G('cfg_hidden')},0; je wno
wok:
 test eax,eax; ret
wno:
 or edx,-1
wx:
 ret

ours:
 call live; js wx
 cmp edx,3; jne wno
 push esi; push edi; mov edi,eax; mov esi,ecx
 mov ecx,[esi+0xe4]; shl ecx,23; sar ecx,23
 cmp ecx,{G('cfg_loyal')}; jl ono
 mov ecx,[esi+0xe8]; shl ecx,15; sar ecx,25; js ono
 push ecx; call 0x592240; mov ecx,eax; pop eax; call 0x58c810
 test eax,eax; je ono
 mov eax,[eax+4]; test eax,eax; je ono
 mov eax,[eax]; shl eax,18; sar eax,25
 cmp eax,{G('fid')}; jne ono
 push ebx; call 0x59ae20
 cmp eax,{G('cfg_might')}; jl ono
 mov eax,edi; pop edi; pop esi; test eax,eax; ret
ono:
 pop edi; pop esi; or edx,-1; ret

fmt:
 pushad; mov esi,edx; mov edi,{E('txt')}
f1:
 mov al,[esi]; inc esi
 cmp al,1; je fa
 cmp al,2; je fb
 mov [edi],al; inc edi; test al,al; jne f1
 popad; ret
fa:
 mov ebx,{G('objA')}; jmp f2
fb:
 mov ebx,{G('objB')}
f2:
 mov ebx,[ebx+4]; lea edx,[ebx+9]; call cpy; lea edx,[ebx+4]; call cpy; jmp f1
cpy:
 mov ecx,5
c1:
 mov al,[edx]; test al,al; je c2
 mov [edi],al; inc edi; inc edx; dec ecx; jne c1
c2:
 ret

say:
 push esi; mov esi,{E('txt')}; push eax; call 0x530db0; add esp,4; pop esi; ret
narr:
 push 0; push 1; push {E('txt')}; call 0x530d30; add esp,0xc; ret
"""

asm=FEATURE+f"""
nohide:
 cmp dword ptr [{E('busy')}],0; je nh1
 ret 8
nh1:
 push ebp; mov ebp,esp; push ebx; mov ebx,[ebp+0xc]; jmp 0x443247
 
wlog:
 pushad
 cmp dword ptr [{E('hlog')}],-1; je wl1
 push 0; push {E('written')}; push [esp+0x30]; push [esp+0x30]; push [{E('hlog')}]
 call dword ptr [0x1e05198]
wl1:
 popad; ret 8

inon:
 call 0x54c280; mov [{E('bgm')}],eax
 mov ecx,[0x3b4f4ec]; test ecx,ecx; je in1
 mov eax,[ecx+0x2d059c]; mov [{E('mroot')}],eax
 mov eax,[ecx+0x2d0598]; mov [{E('mact')}],eax
 mov dword ptr [ecx+0x2d05a4],0
 mov dword ptr [ecx+0x2d059c],{E('ui1')}
in1:
 ret

inoff:
 mov ecx,0x91; call 0x54c2f0
 mov ecx,[{E('bgm')}]; call 0x54c2a0
 mov esi,[0x3b4f4ec]; test esi,esi; je io9
 mov eax,[{E('mroot')}]; mov [esi+0x2d059c],eax
 mov ecx,3
io1:
 mov eax,[esi+ecx*4+0x2d059c]; sub eax,{BSS}; cmp eax,{BSSLEN}; jae io2
 mov dword ptr [esi+ecx*4+0x2d059c],0
io2:
 dec ecx; jne io1
 mov eax,[{E('mact')}]; test eax,eax; je io9
 cmp eax,[esi+0x2d0598]; je io9
 mov ecx,8
io3:
 cmp [esi+ecx*4+0x2d05c0],eax; je io4
 dec ecx; jne io3
 ret
io4:
 push eax; call 0x1d8eba0
io9:
 ret

duel:
 push ebp
 mov [{E('sp')}],esp
 xor eax,eax; mov edi,{BSS}; mov ecx,{BSSLEN//4}; rep stosd
 or eax,-1; cmp dword ptr [{E('cfg_log')}],0; je nolog
 push 0; push 0x80; push 2; push 0; push 1; push 0x40000000; push {LOGN}; call dword ptr [0x1e0518c]
nolog:
 mov [{E('hlog')}],eax
 {log(0)}
 mov ebx,[0x33d9100]
""" + ''.join(f" mov eax,[ebx+{o}]; mov [{D['save']+4*k}],eax\n" for k,o in enumerate(SAVE)) + ''.join(f" mov dword ptr [ebx+{o}],{v}\n" for o,v in SET.items()) + rec('recA',D['idA'])+rec('recB',D['idB'])+log(1)+unit('uA','recA',0,0)+unit('uB','recB',1,1)+f"""
 mov dword ptr [{E('units')}],{E('uA')}; mov dword ptr [{D['units']+4}],{E('uB')}
 {log(2)}
 mov dword ptr [{E('psize')}],0x4600000
palloc:
 mov dword ptr [{E('desc0')}],0x25; mov dword ptr [{E('desc1')}],0
 push {E('desc0')}; push [{E('psize')}]; mov ecx,0x3b3ab2c; call 0x1da3240
 mov esp,[{E('sp')}]
 mov [{E('pool_base')}],eax
 test eax,eax; jne pok
 shr dword ptr [{E('psize')}],1
 cmp dword ptr [{E('psize')}],0x1000000; jae palloc
 {log(11)}
 jmp restore
pok:
 mov ecx,{E('pool')}; call 0x1da1d90
 push 0x10; push 4; push 4; push [{E('psize')}]; push [{E('pool_base')}]; mov ecx,{E('pool')}; call 0x1da2800
 mov esp,[{E('sp')}]
 {log(3)}
 mov eax,{E('ui1')}; call 0x440660
 call inon
 {log(4)}
 push {E('uB')}; push {E('uA')}; push 0; push 0; push 0; push {E('pool')}; push {E('recB')}; push {E('recA')}
 mov esi,{E('ui1')}; xor eax,eax; call 0x46a930
 mov esp,[{E('sp')}]
 {log(5)}
 push {E('recB')}; mov ecx,{E('recA')}; mov edi,{E('ui1')}; call 0x46acf0
 mov esp,[{E('sp')}]
 mov [{E('result')}],eax
 {log(6)}
 cld; mov esi,{D['ui1']+0x43c0}; mov edi,{E('A5')}; mov ecx,10; .byte 0xf3,0xa5
 mov eax,[{D['ui1']+0x43a4}]; mov [{E('v43a4')}],eax
 mov ecx,{E('ui1')}; call 0x46abf0
 mov ecx,{E('res')}; mov eax,{E('ui1')}; call 0x46ac10
 push {E('ui1')}; call 0x440110
 mov esp,[{E('sp')}]
 mov ecx,1; call 0x44bcf0
 mov ebx,[0x33d9100]; mov dword ptr [ebx+0x388],0
 {log(7)}
 cmp dword ptr [{E('result')}],2; ja norm
 {log(12)}
 jmp freepool
norm:
 mov esi,{E('ui2')}; call 0x46bf70
 mov ecx,[0x3b4f4ec]; test ecx,ecx; je nor2; mov dword ptr [ecx+0x2d059c],{E('ui2')}
nor2:
 {log(8)}
 push [{D['res']+12}]; push [{D['res']+8}]; push [{D['res']+4}]; push [{D['res']}]
 push {E('B5')}; push {E('A5')}; push [{E('v43a4')}]; push {E('pool')}; push 1; push {E('ui2')}
 mov ecx,{E('units')}; xor edx,edx; call 0x473700
 mov dword ptr [{E('ok')}],1
 mov esp,[{E('sp')}]
 push {E('ui2')}; call 0x440110
 mov esp,[{E('sp')}]
 {log(9)}
freepool:
 call inoff
 mov esp,[{E('sp')}]
 mov ecx,{E('pool')}; mov eax,[ecx]; call dword ptr [eax+0x30]
 mov ecx,{E('pool')}; mov eax,[ecx]; call dword ptr [eax+0x34]
 mov ecx,{E('pool')}; call 0x1da1db0
 push [{E('pool_base')}]; mov ecx,0x3b3ab2c; call 0x1da3400
 mov esp,[{E('sp')}]
 mov ecx,0x3b3ab2c; call 0x1da3440
 mov esp,[{E('sp')}]
restore:
 mov ebx,[0x33d9100]
""" + ''.join(f" mov eax,[{D['save']+4*k}]; mov [ebx+{o}],eax\n" for k,o in enumerate(SAVE)) + f"""
 mov eax,[{D['res']}]; add eax,0x30; mov [{FMT}+7],al
 push 10; push {FMT}; call wlog
 {log(10)}
 cmp dword ptr [{E('hlog')}],-1; je dend
 push [{E('hlog')}]; call dword ptr [0x1e05194]
dend:
 mov esp,[{E('sp')}]
 pop ebp; ret
"""
asm=asm.replace('\n',';')
import re
asm=re.sub(r'(;\s*)+','; ',asm).strip('; ')
asm=re.sub(r'(\w+):;',r'\1: ;',asm)
# numeric normalise: decimals -> keystone treats plain ints as decimal
asm=re.sub(r'\bpush \[',r'push dword ptr [',asm)

for t in asm.split(';'):
    t=t.strip()
    if not t or t.endswith(':') or re.match(r'j\w+ [a-z]|call [a-z]+$',t): continue
    try: ks.asm(t,VA)
    except Exception as e: print('BAD',repr(t),e)
code,_=ks.asm(asm,VA); code=bytes(code)
assert len(code)<0x1400,hex(len(code))
strs+=b'winner=?\r\n'
assert 0x180+len(strs)<0x400
assert 0x400+len(TXT)<0x1100
sec=bytearray(0x3000); sec[:len(code)]=code; sec[0x1580:0x1580+len(strs)]=strs; sec[0x1800:0x1800+len(TXT)]=TXT
struct.pack_into('<i',sec,0x1400+12,-1)
struct.pack_into('<4s6I',sec,0x2500,b'DRCF',1,8,75,90,1,0)
'''
def build(va):
    g=dict(VA=va,ks=None,struct=struct,HERE=HERE,Ks=Ks,KS_ARCH_X86=KS_ARCH_X86,KS_MODE_32=KS_MODE_32); exec(CODE,g); return bytes(g['sec'])
if __name__=='__main__':
    V=0x3756d000; D=0x01011000; a=build(V); b=build(V+D); u=lambda x,o:struct.unpack_from('<I',x,o)[0]
    # 서로 다른 두 주소로 만들어 달라지는 낱말이 옮겨야 할 자리: 양수 = 주소, 음수 = 구역 밖을 부르는 상대 주소
    rel=[]; i=0
    while i<len(a):
        if a[i]==b[i]: i+=1; continue
        o=i-1; df=(u(b,o)-u(a,o))&0xffffffff
        assert df in(D,-D&0xffffffff); rel.append(o if df==D else -o); i=o+4
    out=pathlib.Path(sys.argv[1]); out.mkdir(parents=True,exist_ok=True)
    (out/'section.bin').write_bytes(a); (out/'reloc.bin').write_bytes(struct.pack(f'<{len(rel)}i',*rel))
