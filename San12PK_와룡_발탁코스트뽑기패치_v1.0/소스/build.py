# 발탁 코스트 뽑기 2판 (무장 얼굴 + 배경 장면) - 코드 만들기
# 바꾸는 곳: 0x37169D79 (8B, 코스트 한계 계산으로 가는 길목) / 0x5FD2FB (5B, 이벤트 스크립트 읽기 호출)
# 쓰는 빈 자리: 0x37559800~0x37559D7F (코드) / 0x3755FC00~0x3755FFFF (장면 스크립트)
# 이벤트 파일(ECF00000.SEH/SES, S12MSG05)은 바꾸지 않는다. 장면 스크립트는 exe 안에 있고, 엔진이 읽을 때 건네준다.
import struct,json,subprocess,sys,os
HOOK=0x37169D79; BACK=0x37169DB5; CAVE=0x37559800; CAVESZ=0x580
CAVE2=0x3755FC00; CAVE2SZ=0x400
LDCALL=0x5FD2FB; LOADER=0x5FBFA0
SEC=6; SECENT=0x3B1012C+28*SEC; VARS=0x3B10248; V=0x25; MAGIC=0x7FF0
BG=0x57                      # 배경 번호 (0x57 = 궁궐 뜰, 우리 이벤트에서 게임 확인된 배경)
H={k:int(v,16) for k,v in json.load(open('/mnt/project-files/발탁_보물압수/이름한글입력/글자표/hangul2346.json')).items()}
def enc(s):
    b=b''
    for ch in s:
        b+= ch.encode() if ord(ch)<0x80 else struct.pack('>H',H[ch])
    return b
# 글 초안 (사용자 확정 전)
TXT={
 # 장면이 못 뜰 때 쓰는 작은 창(시험판 1 과 같음)
 'q20':'수행을 마쳤습니다.\n능력 20을 바쳐 코스트를 뽑을까요?\n코스트 1에서 9',
 'q10':'그러면 능력 10을 바칠까요?\n코스트 4에서 8',
 'q5':'그러면 능력 5를 바칠까요?\n코스트 5에서 10',
 'none':'능력을 바치지 않았습니다.\n코스트 7',
 'res':'능력 @@ 바침\n코스트 ##',
 # 장면
 's_intro':'무장의 총합 능력을 사용해\n코스트 가챠를 하시겠습니까?',
 's_q':'코스트 가챠를 하시겠습니까?',
 's_o5':'5 사용 (5-10)','s_o10':'10 사용 (4-8)','s_o20':'20 사용 (1-9)','s_o0':'하지 않는다',
 's_r20':'능력 20을 사용했습니다.\n코스트 ##',
 's_r10':'능력 10을 사용했습니다.\n코스트 ##',
 's_r5':'능력 5를 사용했습니다.\n코스트 ##',
 's_none':'능력을 사용하지 않았습니다.\n코스트 7',
}
TAB={20:(1,[300,500,800,1000,1200,1400,1500,1600,1700]),
     10:(4,[800,1400,2000,2700,3100]),
      5:(5,[100,500,900,2000,3000,3500])}
def tab(n):
    first,w=TAB[n]; assert sum(w)==10000
    c=0; out=[first]
    for x in w: c+=x; out.append(c)
    return ','.join(map(str,out))
def db(b): return ','.join(str(x) for x in b+b'\0')
# ---- 장면 스크립트 (명령 꼴은 게임에서 확인된 여성 무장 이벤트와 같음)
W=lambda *x: struct.pack('<%dI'%len(x),*[v&0xffffffff for v in x])
POS={}
def lit(key):
    b=enc(TXT[key]); assert b'\0' not in b
    return b+b'\0'*(4-len(b)%4)
def NARR(key): return W(0x13)+lit(key)
def RES(key,base):           # 결과 글: ## 자리(코스트 숫자 두 칸)를 적어 둠
    b=lit(key); t=TXT[key]; i=len(enc(t[:t.index('##')])); assert b[i:i+2]==b'##'
    POS[key]=base+4+i; return W(0x13)+b
def CH(q,opts): return W(0x14|((1+len(opts))<<8))+lit(q)+b''.join(lit(o) for o in opts)
def IF(c,body): return W(0x04|(c<<8)|((len(body)//4+2)<<19))+body+W(0)
def SETV(v,x): return W(0x002f000b|(v<<8),x<<8)
WHO=0x5dc                    # 무장 변수 0x40 을 가리키는 번호
def build_script():
    POS.clear()
    head =W(0x1e|((0x20000|BG)<<8),0x4b,0x27|(1<<8))          # 배경, 인물 한 명 배치
    head+=W(0x002f400b,0x00a97e01)                             # 무장 변수 0x40 = 변수 10(돌아오는 무장), 원본 수행 장면과 같은 꼴
    head+=W(0x28|(WHO<<8),0x29|(0x10000<<8)|(WHO<<8),0x4b)     # 무장 세우기
    head+=SETV(V,100)+NARR('s_intro')
    body=CH('s_q',['s_o5','s_o10','s_o20','s_o0'])              # 물음 한 번, 보기 4개
    for c,n in ((1,5),(2,10),(3,20)):
        base=len(head)+len(body)
        body+=IF(c,SETV(V,n)+RES('s_r%d'%n,base+4+8))
    body+=IF(4,NARR('s_none'))
    tail=W(0x2b|(WHO<<8),0x4b)+W(0x4b,0x100)
    return head+body+tail
scr=build_script()
rec=W(7|(1<<16),MAGIC,0xffffff,0,0,0,0)                       # 조건 없는 기록 하나(id 0xFFFFFF = 번호표·깃발 검사 없음)
SCR_A=CAVE2; REC_A=CAVE2+len(scr); ARR_A=REC_A+len(rec)
cave2=scr+rec+W(0xf00000)
print('script',len(scr),'cave2',len(cave2)); assert len(cave2)<=CAVE2SZ
CAP=(len(scr)+0x3ff)&~0x3ff
res=enc(TXT['res']); pa=res.index(b'@@'); pc=res.index(b'##')
asm=f"""
bits 32
org {CAVE}
start:
 cld
 mov ebp,[esp+4]            ; 무장 객체 (pushal 로 저장된 esi)
 ; ---- 세 단계의 코스트를 미리 뽑아 장면 글에 숫자를 적어 둔다
 mov edi,tab20
 call draw
 mov [c20],eax
 mov edx,{SCR_A+POS['s_r20']}
 call putc
 mov edi,tab10
 call draw
 mov [c10],eax
 mov edx,{SCR_A+POS['s_r10']}
 call putc
 mov edi,tab5
 call draw
 mov [c5],eax
 mov edx,{SCR_A+POS['s_r5']}
 call putc
 call scene                  ; eax = 20/10/5 바침, 100 안 바침, 0 장면이 안 돎
 test eax,eax
 jz old
 cmp eax,100
 jne s1
 mov eax,7
 jmp {BACK}
s1:
 mov ebx,eax
 call deduct
 mov eax,[c20]
 cmp ebx,20
 je s2
 mov eax,[c10]
 cmp ebx,10
 je s2
 mov eax,[c5]
s2:
 jmp {BACK}
; ---- 장면: 빈 구간 {SEC} 에 우리 기록 하나를 잠깐 걸고 이벤트 엔진을 부른다
scene:
 pushad
 xor eax,eax
 cmp [0x3B12E20],eax         ; 스크립트 읽는 물체가 없으면 장면 없음
 je sc9
 sub esp,0x50
 mov eax,esp
 mov edx,0x60CD20
 call edx                    ; 엔진 인자 묶음 초기화
 mov dword [esp],{SEC}
 mov ecx,[esi]
 and ecx,0x7ff
 mov [esp+4],ecx             ; 변수 10 = 돌아오는 무장 번호
 mov edi,{SECENT}
 push dword [edi+4]
 push dword [edi+0xc]
 push dword [edi+0x10]
 mov dword [edi+4],1
 mov dword [edi+0xc],{REC_A}
 mov dword [edi+0x10],{ARR_A}
 mov dword [{VARS+4*V}],0
 mov dword [act],1
 lea eax,[esp+12]
 mov edx,0x5FCCF0
 call edx
 mov dword [act],0
 mov edi,{SECENT}
 pop dword [edi+0x10]
 pop dword [edi+0xc]
 pop dword [edi+4]
 add esp,0x50
 mov eax,[{VARS+4*V}]
 cmp eax,100
 je sc9
 cmp eax,20
 je sc9
 cmp eax,10
 je sc9
 cmp eax,5
 je sc9
 xor eax,eax
sc9:
 mov [esp+28],eax
 popad
 ret
; ---- 스크립트 읽기 덧댐: 우리 차례에만 우리 스크립트를 엔진 버퍼에 건네줌. (물체, 파일 번호, 스크립트 번호) ret 12
ldstub:
 cmp dword [act],0
 je ld_orig
 cmp dword [esp+12],{MAGIC}
 jne ld_orig
 push ebx
 push esi
 push edi
 mov ebx,[esp+16]
 mov eax,[ebx+0x2c]
 test eax,eax
 jz ld_alloc
 cmp dword [ebx+0x30],{len(scr)}
 jae ld_copy
 mov ecx,[0x1F55BE8]
 mov ecx,[ecx+0x18]
 mov edx,[ecx]
 push eax
 call [edx+0x2c]             ; 작은 버퍼는 게임 방식대로 놓아 줌
 xor eax,eax
 mov [ebx+0x2c],eax
 mov [ebx+0x30],eax
ld_alloc:
 push 0
 push 0x25
 mov eax,esp
 mov ecx,[0x1F55BE8]
 mov ecx,[ecx+0x18]
 mov edx,[ecx]
 push eax
 push {CAP}
 call [edx+0x14]             ; 게임 방식대로 버퍼를 받음(엔진이 끝날 때 스스로 놓아 줌)
 add esp,8
 test eax,eax
 jz ld_fail
 mov [ebx+0x2c],eax
 mov dword [ebx+0x30],{CAP}
ld_copy:
 mov edi,eax
 mov esi,{SCR_A}
 mov ecx,{len(scr)}
 cld
 rep movsb
 mov eax,1
ld_fail:
 pop edi
 pop esi
 pop ebx
 ret 12
ld_orig:
 jmp {LOADER}
; ---- 장면이 안 돌았을 때: 시험판 1 과 같은 작은 창
old:
 push dword t_q20
 push ebp
 call ask
 mov ebx,20
 mov eax,[c20]
 jnz go
 push dword t_q10
 push ebp
 call ask
 mov ebx,10
 mov eax,[c10]
 jnz go
 push dword t_q5
 push ebp
 call ask
 mov ebx,5
 mov eax,[c5]
 jnz go
 mov edx,t_none
 call narr
 mov eax,7
 jmp {BACK}
ask:                         ; (객체, 글) -> ZF=0 이면 예
 push dword [esp+8]
 push dword [esp+8]
 mov eax,0x530cf0
 call eax
 add esp,8
 test eax,eax
 ret 8
go:
 push eax
 call deduct
 mov eax,[esp]
 mov edx,t_res+{pc}
 call putc
 mov eax,ebx
 xor edx,edx
 mov ecx,10
 div ecx
 add dl,0x30
 mov [t_res+{pa}+1],dl
 mov byte [t_res+{pa}],0x20
 test eax,eax
 jz c3
 add al,0x30
 mov [t_res+{pa}],al
c3:
 mov edx,t_res
 call narr
 pop eax
 jmp {BACK}
putc:                        ; edx 자리 두 칸에 코스트 eax 를 적음
 mov word [edx],0x2020
 cmp eax,10
 jb p1
 mov word [edx],0x3031
 ret
p1:
 add al,0x30
 mov [edx+1],al
 sub al,0x30
 ret
deduct:                      ; 기본 능력(기록 +0x44~47)에서 ebx 점을 무작위로 1점씩 깎음, 1 아래로는 안 감
 mov ecx,ebx
ded:
 push ecx
 call rnd
 pop ecx
 shr eax,16
 and eax,3
 mov edx,4
try:
 cmp byte [esi+eax+0x44],1
 jg hit
 inc eax
 and eax,3
 dec edx
 jnz try
 ret
hit:
 dec byte [esi+eax+0x44]
 call snap
 dec ecx
 jnz ded
 ret
draw:                        ; edi = 확률표 -> eax = 코스트
 call rnd
 xor edx,edx
 mov ecx,10000
 div ecx
 mov eax,[edi]
 add edi,4
nx:
 cmp edx,[edi]
 jb got
 add edi,4
 inc eax
 jmp nx
got:
 ret
snap:                        ; 육성 결과 화면의 "오른 양"(지금 값 - 수행 시작 값)에 깎인 몫이 섞이지 않게,
 pushad                      ; 수행 기록에 적힌 시작 값도 같은 능력에서 1 내림 (eax = 능력 0~3, esi = 무장 기록)
 mov edi,eax
 mov ecx,0x39f3ac8           ; 수행 관리 자리 (0x592420 이 돌려주는 값)
 mov eax,0x5851e0            ; 지금 처리 중인 수행 칸 번호 (코스트 계산을 부른 0x403387 과 같은 방법)
 call eax
 cmp eax,9
 ja snx
 mov edx,[0x39f3ac8+eax*8+8] ; 그 칸의 수행 기록
 test edx,edx
 jz snx
 mov eax,[edx]
 shl eax,14
 sar eax,20                  ; 수행 기록의 무장 번호
 mov ecx,[esi]
 and ecx,0x7ff
 cmp eax,ecx                 ; 이 무장의 기록이 아니면 손대지 않음
 jne snx
 test edi,edi
 jnz snb
 mov eax,[edx]               ; 통솔 시작 값 = 첫 dword 의 18~25 비트
 shl eax,6
 sar eax,24
 cmp eax,1
 jle snx
 sub dword [edx],0x40000
 jmp snx
snb:
 cmp byte [edx+edi+3],1      ; 무력 +4, 지력 +5, 정치 +6
 jle snx
 dec byte [edx+edi+3]
snx:
 popad
 ret
narr:
 push 0
 push 1
 push edx
 mov eax,0x530d30
 call eax
 add esp,12
 ret
rnd:                         ; eax = 32비트 난수 (ecx, edx 바뀜)
 call [0x1e05460]            ; timeGetTime
 mov ecx,eax
 rdtsc
 add eax,ecx
 imul ecx,[seed],1664525
 lea eax,[eax+ecx+1013904223]
 mov [seed],eax
 mov ecx,eax
 shr ecx,15
 xor eax,ecx
 imul eax,eax,0x2C1B3C6D
 mov ecx,eax
 shr ecx,12
 xor eax,ecx
 ret
align 4
seed: dd 0x1234567
act: dd 0
c20: dd 0
c10: dd 0
c5: dd 0
tab20: dd {tab(20)}
tab10: dd {tab(10)}
tab5: dd {tab(5)}
t_q20: db {db(enc(TXT['q20']))}
t_q10: db {db(enc(TXT['q10']))}
t_q5: db {db(enc(TXT['q5']))}
t_none: db {db(enc(TXT['none']))}
t_res: db {db(res)}
"""
open('cave.asm','w').write(asm)
subprocess.check_call(['nasm','-f','bin','-o','cave.bin','-l','cave.lst','cave.asm'])
c=open('cave.bin','rb').read(); print('cave',len(c)); assert len(c)<=CAVESZ
c=c+b'\0'*(CAVESZ-len(c)); open('cave.bin','wb').write(c)
open('cave2.bin','wb').write(cave2+b'\0'*(CAVE2SZ-len(cave2)))
import re
lst=open('cave.lst').read(); m=re.search(r'^\s*\d+\s+([0-9A-F]{8})\s+\S+\s+ldstub:',lst,re.M)
if not m:
    ls=lst.split('\n'); i=[k for k,l in enumerate(ls) if l.rstrip().endswith('ldstub:')][0]
    m=re.match(r'\s*\d+\s+([0-9A-F]{8})',ls[i+1])
STUB=CAVE+int(m.group(1),16)
hook=b'\xE9'+struct.pack('<i',CAVE-(HOOK+5))+b'\x90\x90\x90'
ld=b'\xE8'+struct.pack('<i',STUB-(LDCALL+5))
open('hook.bin','wb').write(hook); open('ld.bin','wb').write(ld)
json.dump({'hook_va':HOOK,'cave_va':CAVE,'cave2_va':CAVE2,'hook_orig':'8bc70305c0c54a37','hook_new':hook.hex(),'ld_va':LDCALL,'ld_orig':'e8a0ecffff','ld_new':ld.hex(),'stub':STUB,
           'back':BACK,'scr_len':len(scr),'rec':REC_A,'arr':ARR_A,'pos':POS,'secent':SECENT,'magic':MAGIC},open('patch.json','w'),indent=1)
print('stub',hex(STUB),'ld',ld.hex(),'pos',POS)
