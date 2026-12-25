
bits 32
org 928356352
start:
 cld
 mov ebp,[esp+4]            ; 무장 객체 (pushal 로 저장된 esi)
 ; ---- 세 단계의 코스트를 미리 뽑아 장면 글에 숫자를 적어 둔다
 mov edi,tab20
 call draw
 mov [c20],eax
 mov edx,928382303
 call putc
 mov edi,tab10
 call draw
 mov [c10],eax
 mov edx,928382247
 call putc
 mov edi,tab5
 call draw
 mov [c5],eax
 mov edx,928382190
 call putc
 call scene                  ; eax = 20/10/5 바침, 100 안 바침, 0 장면이 안 돎
 test eax,eax
 jz old
 cmp eax,100
 jne s1
 mov eax,7
 jmp 924229045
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
 jmp 924229045
; ---- 장면: 빈 구간 6 에 우리 기록 하나를 잠깐 걸고 이벤트 엔진을 부른다
scene:
 pushad
 xor eax,eax
 cmp [0x3B12E20],eax         ; 스크립트 읽는 물체가 없으면 장면 없음
 je sc9
 sub esp,0x50
 mov eax,esp
 mov edx,0x60CD20
 call edx                    ; 엔진 인자 묶음 초기화
 mov dword [esp],6
 mov ecx,[esi]
 and ecx,0x7ff
 mov [esp+4],ecx             ; 변수 10 = 돌아오는 무장 번호
 mov edi,61931988
 push dword [edi+4]
 push dword [edi+0xc]
 push dword [edi+0x10]
 mov dword [edi+4],1
 mov dword [edi+0xc],928382380
 mov dword [edi+0x10],928382408
 mov dword [61932252],0
 mov dword [act],1
 lea eax,[esp+12]
 mov edx,0x5FCCF0
 call edx
 mov dword [act],0
 mov edi,61931988
 pop dword [edi+0x10]
 pop dword [edi+0xc]
 pop dword [edi+4]
 add esp,0x50
 mov eax,[61932252]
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
 cmp dword [esp+12],32752
 jne ld_orig
 push ebx
 push esi
 push edi
 mov ebx,[esp+16]
 mov eax,[ebx+0x2c]
 test eax,eax
 jz ld_alloc
 cmp dword [ebx+0x30],428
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
 push 1024
 call [edx+0x14]             ; 게임 방식대로 버퍼를 받음(엔진이 끝날 때 스스로 놓아 줌)
 add esp,8
 test eax,eax
 jz ld_fail
 mov [ebx+0x2c],eax
 mov dword [ebx+0x30],1024
ld_copy:
 mov edi,eax
 mov esi,928381952
 mov ecx,428
 cld
 rep movsb
 mov eax,1
ld_fail:
 pop edi
 pop esi
 pop ebx
 ret 12
ld_orig:
 jmp 6274976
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
 jmp 924229045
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
 mov edx,t_res+20
 call putc
 mov eax,ebx
 xor edx,edx
 mov ecx,10
 div ecx
 add dl,0x30
 mov [t_res+5+1],dl
 mov byte [t_res+5],0x20
 test eax,eax
 jz c3
 add al,0x30
 mov [t_res+5],al
c3:
 mov edx,t_res
 call narr
 pop eax
 jmp 924229045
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
tab20: dd 1,300,800,1600,2600,3800,5200,6700,8300,10000
tab10: dd 4,800,2200,4200,6900,10000
tab5: dd 5,100,600,1500,3500,6500,10000
t_q20: db 144,133,141,115,137,179,32,148,110,158,201,143,80,147,68,145,189,46,10,148,92,151,205,32,50,48,137,179,32,153,107,158,199,32,159,157,155,121,224,181,151,197,32,154,107,137,179,139,156,141,152,63,10,159,157,155,121,224,181,32,49,156,139,144,188,32,57,0
t_q10: db 138,251,150,99,150,202,32,148,92,151,205,32,49,48,137,179,32,153,107,142,181,139,156,141,152,63,10,159,157,155,121,224,181,32,52,156,139,144,188,32,56,0
t_q5: db 138,251,150,99,150,202,32,148,92,151,205,32,53,151,197,32,153,107,142,181,139,156,141,152,63,10,159,157,155,121,224,181,32,53,156,139,144,188,32,49,48,0
t_none: db 148,92,151,205,137,179,32,153,107,142,161,146,110,32,156,83,156,90,143,80,147,68,145,189,46,10,159,157,155,121,224,181,32,55,0
t_res: db 148,92,151,205,32,64,64,32,153,107,144,78,10,159,157,155,121,224,181,32,35,35,0
