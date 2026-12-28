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
