bits 32
org 0x37561800
FUNC_GROWTH equ 0x5AF0F0
; ---- entries called from 0x40A0F0 (replace "mov eax,imm32") ----
ch0: mov eax,0
     jmp ch_common
ch1: mov eax,1
     jmp ch_common
ch2: mov eax,2
     jmp ch_common
ch3: mov eax,3
     jmp ch_common
ch4: mov eax,4
     jmp ch_common
gr:  jmp gr_body          ; growth hook entry (call from 0x5AF1CD)
     times 0x40-($-$$) db 0xCC

; lb_type: esi -> 4 dwords (o44,o45,o46,o47). out eax=type 0..3, edx=hash
lb_type:
  push ecx
  push ebx
  mov eax,0x811C9DC5
  xor ecx,ecx
.l: mov ebx,[esi+ecx*4]
  cmp ebx,2
  jge .g1
  mov ebx,1
.g1: cmp ebx,99
  jle .g2
  mov ebx,100
.g2: xor eax,ebx
  imul eax,eax,0x01000193
  inc ecx
  cmp ecx,4
  jl .l
  mov ebx,eax
  shr ebx,15
  xor eax,ebx
  imul eax,eax,0x2C1B3C6D
  mov ebx,eax
  shr ebx,12
  xor eax,ebx
  mov ebx,eax
  xor edx,edx
  mov ecx,100
  div ecx
  cmp edx,30
  jae .none
  xor edx,edx
  mov ecx,3
  div ecx
  lea eax,[edx+1]
  jmp .out
.none: xor eax,eax
.out: mov edx,ebx
  pop ebx
  pop ecx
  ret

; eax = tier 0..4 ; ebp = frame of 0x40A0F0 ; returns eax = message id
ch_common:
  push ecx
  push edx
  push esi
  push edi
  push ebx
  sub esp,16
  mov edi,eax
  xor ecx,ecx
.c: mov eax,[ebp-0x28+ecx*8]
  mov edx,[ebp-0x24+ecx*8]
  and eax,3
  cmp eax,2
  jb .s
  xor eax,1               ; idx2 -> o47 slot 3, idx3 -> o46 slot 2
.s: mov [esp+eax*4],edx
  inc ecx
  cmp ecx,4
  jl .c
  mov esi,esp
  call lb_type
  test eax,eax
  jz .orig
  lea edx,[edi+edi*2]
  lea eax,[edx+eax+11567-1]
  jmp .done
.orig:
  lea eax,[edi+11115]
.done:
  add esp,16
  pop ebx
  pop edi
  pop esi
  pop edx
  pop ecx
  ret

; growth hook. ebp = frame of 0x5AF0F0, ebx = officer obj, edx = cap(AP449), edi = amount, esi = 0
; [ebp-0x46c] 모드(0 = 진정 해결 보상, 그 밖 = 경험), [ebp-0x45c] AP447(성장분 120), [ebp-0x460] AP448(기본+성장 105)
; 모드 0 에서는 상한과 오르는 양을 바꾸지 않고, 특기 각성만 본다.
gr_body:
  mov [ebp-0x458],esi
  mov [ebp-0x44c],esi
  mov eax,[ebp-0x478]
  sub eax,750                ; 발탁 무장 칸 750~785 만 (549~749 는 역사 무장을 추가하는 칸이라 건드리지 않음)
  cmp eax,strict dword 785-750
  ja .ret
  push esi
  push ebx
  sub esp,16
  mov ebx,[ebx+4]
  xor ecx,ecx
.ld:
  movsx eax,byte [ebx+ecx+0x44]
  mov [esp+ecx*4],eax
  inc ecx
  cmp ecx,4
  jl .ld
  push edx
  lea esi,[esp+4]
  call lb_type
  mov ecx,edx              ; ecx = hash
  pop edx
  test eax,eax
  jz .out
  cmp dword [ebp-0x46c],0
  je .aw
  cmp eax,2
  je .tk
  mov edx,15
  test edi,edi
  jle .out
  add edi,edi
  mov [ebp-0x468],edi
  jmp .aw
.tk:
  mov edx,10
.aw:
  cmp eax,1
  je .out
  test edi,edi
  jle .out
  cmp dword [ebp+8],3
  ja .out
  push edx                  ; [esp]=cap, stats at [esp+4]
  xor esi,esi               ; esi = 가장 높은 기본 능력(같으면 앞의 것)
  xor eax,eax
.mx:
  inc eax
  cmp eax,4
  jae .mxe
  mov edx,[esp+4+eax*4]
  cmp edx,[esp+4+esi*4]
  jle .mx
  mov esi,eax
  jmp .mx
.mxe:
  mov eax,ecx
  shr eax,16
  xor edx,edx
  mov ecx,20
  div ecx                   ; edx = k0 (이 무장의 숨은 특기)
  movsx eax,byte [ebx+esi+0xF4]   ; g
  cmp eax,8
  jl .cross
  ; 이미 +8 을 넘은 무장: 숨은 특기가 없으면 지금 준다(v1.0 에서 진정 해결로 넘겨 놓친 무장)
  cmp dword [ebx+edx*4+0x4C],0
  je .got
  jmp .awo
.cross:
  cmp esi,[ebp+8]
  jne .awo
  cmp dword [ebp-0x46c],0
  jne .exp
  mov ecx,[ebp-0x460]       ; 모드 0 의 남은 양 = min(105-기본-성장, 120-성장)
  sub ecx,[esp+4+esi*4]
  cmp ecx,[ebp-0x45c]
  jle .rm
  mov ecx,[ebp-0x45c]
  jmp .rm
.exp:
  mov ecx,[esp]
.rm:
  cmp ecx,8                 ; 상한이 8 보다 낮으면 닿을 수 없다
  jl .awo
  add eax,edi
  cmp eax,8
  jl .awo
  mov eax,20
.p:
  cmp dword [ebx+edx*4+0x4C],0
  je .got
  inc edx
  cmp edx,20
  jb .p2
  xor edx,edx
.p2:
  dec eax
  jnz .p
  jmp .awo
.got:
  push edi
  push 1
  push 0
  push edx
  push -1
  push dword [ebp+8]
  mov ecx,[ebp-0x478]
  xor edx,edx
  call FUNC_GROWTH
  add esp,20
  pop edi
.awo:
  pop edx
.out:
  add esp,16
  pop ebx
  pop esi
.ret:
  ret

; ==== v1.1 표식 ====
ORG_BIO equ 0x573A50          ; 열전 글을 돌려주는 원래 함수(cdecl, 무장)
HDR_RET equ 0x72D8B9          ; 무장정보 이름 줄을 만든 뒤 돌아갈 곳
BUF     equ 0x37561F00        ; 열전 글을 짓는 칸(0x100 바이트, 파일에는 0)

; officer_type: esi = 무장 → eax = 종류 0..3, edx = hash, ebx = 기록. 나머지 레지스터 보존
officer_type:
  xor eax,eax
  test esi,esi
  jz .r
  mov ebx,[esi+4]
  test ebx,ebx
  jz .r
  mov eax,[ebx]               ; 기록 앞 12비트(부호 있음) = 무장 칸 번호
  shl eax,20
  sar eax,20
  sub eax,750
  cmp eax,strict dword 785-750
  jbe .in
  xor eax,eax
.r: ret
.in:
  push esi
  push ecx
  sub esp,16
  xor ecx,ecx
.ld:
  movsx eax,byte [ebx+ecx+0x44]
  mov [esp+ecx*4],eax
  inc ecx
  cmp ecx,4
  jl .ld
  mov esi,esp
  call lb_type
  add esp,16
  pop ecx
  pop esi
  ret

; 이름 줄: 0x37168B96 의 push 0x72D8B9 / ret 가 여기로 온다. eax = "이름 cost N", [esp] = 무장
hdr:
  pushad                      ; [esp+28] = eax, [esp+32] = 무장
  mov esi,[esp+32]
  call officer_type
  test eax,eax
  jz .x
  mov esi,[mtab-4+eax*4]
  mov edi,[esp+28]
  mov ecx,0xE0                ; 글 칸은 0x100 바이트. 그 안에서만 붙인다
.e: cmp byte [edi],0
  je .c
  inc edi
  loop .e
  jmp .x
.c: call copy
.x: popad
  push HDR_RET
  ret

; copy: esi 의 글(0 끝)을 edi 로. edi 는 끝의 0 자리에 남는다
copy:
  lodsb
  stosb
  test al,al
  jnz copy
  dec edi
  ret

; 열전 글: 0x628BF4 의 call 0x573A50 자리에서 불린다. [esp+4] = 무장
bio:
  push dword [esp+4]
  call ORG_BIO
  add esp,4
  push ebx
  push esi
  push edi
  push ebp
  mov ebp,eax                 ; 원래 글
  test eax,eax
  jz .mine
.b: cmp byte [eax],0
  je .mine
  cmp byte [eax],0x20
  ja .orig                    ; 원래 글이 있으면 그대로 둔다
  inc eax
  jmp .b
.mine:
  mov esi,[esp+20]
  call officer_type
  test eax,eax
  jz .orig
  mov ebp,eax                 ; ebp = 종류, ebx = 기록
  push edx                    ; hash
  cld
  mov edi,BUF
  mov esi,[ttab-4+ebp*4]
  call copy
  mov esi,c15
  cmp ebp,2
  jne .cp
  mov esi,c10
.cp:
  call copy
  pop eax                     ; hash
  cmp ebp,1
  je .nosk
  shr eax,16                  ; 숨은 특기 k0 = (hash>>16) % 20
  xor edx,edx
  mov ecx,20
  div ecx
  push edx
  xor edx,edx                 ; 가장 높은 기본 능력(같으면 앞의 것)
  xor ecx,ecx
.mx:
  inc ecx
  cmp ecx,4
  jae .mxe
  mov al,[ebx+ecx+0x44]
  cmp al,[ebx+edx+0x44]
  jle .mx
  mov edx,ecx
  jmp .mx
.mxe:
  pop ecx
  mov esi,sk0
  cmp byte [ebx+edx+0xF4],8
  jl .sk
  cmp dword [ebx+ecx*4+0x4C],0
  je .sk
  mov esi,sk1
.sk:
  call copy
.nosk:
  mov esi,now
  call copy
  xor ebp,ebp
.st:
  mov esi,[stab+ebp*4]
  call copy
  movsx eax,byte [ebx+ebp+0xF4]
  mov byte [edi],'+'
  test eax,eax
  jns .pos
  mov byte [edi],'-'
  neg eax
.pos:
  inc edi
  mov ecx,10
  xor esi,esi
.dv:
  xor edx,edx
  div ecx
  push edx
  inc esi
  test eax,eax
  jnz .dv
.dw:
  pop eax
  add al,'0'
  stosb
  dec esi
  jnz .dw
  mov byte [edi],0
  inc ebp
  cmp ebp,4
  jl .st
  mov ebp,BUF
.orig:
  mov eax,ebp
  pop ebp
  pop edi
  pop esi
  pop ebx
  ret

align 4, db 0
mtab: dd m1,m2,m3
ttab: dd t1,t2,t3
stab: dd s0,s1,s2,s3
%include "marker_text.inc"
     times (0x700-($-$$)) db 0   ; 0x700 을 넘으면 여기서 조립이 멈춘다(글 짓는 칸 보호)
