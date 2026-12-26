from emu import *
import struct
dc=open('/tmp/w/s0.dc','rb').read()
def slot(n): q=0x3736C500-0x37366000+n*0x300; return dc[q:q+0x100]
K=[]
for n in range(1536):
    s=slot(n);c=struct.unpack_from('<H',s,0x98)[0]
    K.append('C' if s[0]==2 and s[5]<=2 and 798<=c<=855 else 'B' if s[0]==2 and s[5]<=2 and 700<=c<=706 else None)
special=[n for n in range(1536) if K[n]]; print('대상',K.count('C'),K.count('B'))
def judge(n,ab,pos,typ):
    U=H+0x330000; W(U+8,U+0x100); W(U+0x14,pos)
    for k in range(3): W(U+0x100+0x48+4*k,ab[k])
    sp=0x700e0000; W(sp,STOP)
    for r,v in((UC_X86_REG_ESP,sp),(UC_X86_REG_ECX,U),(UC_X86_REG_EDX,typ),(UC_X86_REG_EDI,0x3736C500+n*0x300)): u.reg_write(r,v)
    u.emu_start(0x37169220,STOP); return u.reg_read(UC_X86_REG_EDX)
import subprocess
TIP=[int(l.split()[0],16) for l in subprocess.check_output(['nm','sm.elf']).decode().split('\n') if l.endswith(' tip')][0]
tst={'뜸':0,'안 뜸':0}
random.seed(int(sys.argv[-1]) if sys.argv[-1].isdigit() else 1)
A={'C':(0xe9,0xa0),'B':(0xf2,0xff)}
def px(x,y): return struct.unpack('<I',u.mem_read(PX+4*((OY+y)*IW+OX+x),4))[0]&0xffffff
stat={'lit':0,'dark':0,'none':0}; fail=0; mis=0; T0=time.time()
order=special[:]; random.shuffle(order); qi=0
while time.time()-T0<12 or qi<len(order):
    cells=[];info=[]
    aj=random.choice([-1,20]); 
    if aj==20: ao=officer(20,549,(50,50,random.choice([60,70,79,80,90,95,99,100])));
    for i in range(6):
        if random.random()<.15: cells.append((0,random.choice([0,0,3000])));info.append(None);continue
        if random.random()<.12: n=random.choice([549,760,1000,300,1535])
        else: n=order[qi%len(order)];qi+=1
        g=struct.unpack_from('<3i',slot(n),6) if K[n] else (70,70,70)
        ab=[min(127,max(1,x+random.choice([-6,-2,-1,0,0,1,4,8]))) if x else random.randint(1,100) for x in g]
        if random.random()<.45: ab=[min(127,x+3) for x in g]
        o=officer(i,n,ab); tr=0 if random.random()<.1 else random.randint(1,20000); cells.append((o,tr));info.append((n,o,tr))
    kind=random.randint(0,1); setup(cells,aj,kind); now[0]=random.randrange(2**32)
    if aj==20: extra=adj(ao)
    else: extra=0
    hv=random.randint(0,5); hx,hy=random.choice([(60,70),(4,0),(135,143),(3,70),(136,70),(60,144),(60,-1),(60,180),(120,10)])
    if random.random()<.4: hv=None; mouse[:]=[-1,-1]
    else: mouse[:]=[OX+140*hv+hx,OY+hy]
    uk=random.choice(['칸','단추','창','다른 창','다른 칸','없음'])
    B1=H+0x350000; W(B1+0x1c,WG+0x100*(hv or 0)); W(B1+0x100+0x1c,B1+0x200); W(B1+0x21c,0)
    under[0]={'칸':WG+0x100*(hv or 0),'단추':B1,'창':WIN,'다른 창':B1+0x100,'다른 칸':WG+0x100*(((hv or 0)+1)%6),'없음':0}[uk]
    draw(); pos=0; T=struct.unpack('<11I',u.mem_read(TIP,44))
    wt=hv is not None and 4<=hx<136 and 0<=hy<144 and uk in('칸','단추','창') and info[hv] and K[info[hv][0]] is not None
    if bool(T[0])!=bool(wt): fail+=1; print('능력 창',wt,T,hv,hx,hy,uk)
    if wt:
        n,o,tr=info[hv]; ab=list(ability(o)); ab[0]+=extra; p=sum(1 for c in info[:hv] if c and c[2]>0)
        w8=(1,*ab,*struct.unpack_from('<3I',slot(n),6),mouse[0],mouse[1],int(K[n]=='C'),p)
        if T!=w8: fail+=1; print('값',T,w8)
    tst['뜸' if T[0] else '안 뜸']+=1
    for i,c in enumerate(info):
        base=px_bg=struct.unpack('<I',bg[4*((OY+60)*IW+OX+140*i+8):][:4])[0]&0xffffff
        got=px(140*i+8,60)
        badge=px(140*i+10,20); lit=badge in(0xe0a020,0x4aa6e0)
        if c is None: want='none'
        else:
            n,o,tr=c; ab=list(ability(o)); ab[0]+=extra
            if K[n] is None: want='none'
            else: want='lit' if tr>0 and judge(n,ab,pos,random.randint(0,17)) else 'dark'
        if c and c[2]>0: pos+=1
        g='lit' if lit else ('dark' if badge==0x666666 else '가림' if wt and i>hv and hy<30 else 'none' if got==base else '?')
        if want=='lit' and g!='가림' and not(wt and i>hv and hy<30) and badge!=(0xe0a020 if K[c[0]]=='C' else 0x4aa6e0): g='색'
        stat[want]+=1
        if g!=want and g!='가림': fail+=1; print('어긋남',i,c,want,g,hex(got),hex(badge))
    if wt: continue
    # 카드 밖을 건드렸는지: 위 y<-7, 아래 y>152
    im=u.mem_read(PX,IW*IH*4)
    if im[:4*IW*(OY-14)]!=bg[:4*IW*(OY-14)] or im[4*IW*(OY+152):]!=bg[4*IW*(OY+152):]: fail+=1;print('밖')
print(tst,stat,'어긋남',fail,'빈 주소',bad[:3])
# 가장자리: 화면 밖·아주 작은 화면·숨김·칸 자료 없음
o=officer(0,224,(120,120,120))
def tryit(f):
    setup([(o,1)]*1); f(); b0=bytes(u.mem_read(PX,IW*IH*4)); draw(1); return bytes(u.mem_read(PX,IW*IH*4))!=b0
w=WG;s=SPR
print('보통',tryit(lambda:0),'칸 숨김',tryit(lambda:W(w+0x18,2)),'장면 밖',tryit(lambda:W(s+0x30,0)),'자료 없음',tryit(lambda:W(w+0x70,0)),'창 없음',tryit(lambda:W(w+0x74,0)),'다른 창',tryit(lambda:W(WIN,0x1234)),'화면 그림 없음',tryit(lambda:W(SC+0x38,0)))
W(SC+0x38,PX)
G1=PX-0x1000;u.mem_write(G1,b'\xaa'*0x1000)
for p in((-70,-70),(IW-60,IH-60),(-5000,3),(0,IH+9),(0x7fffff00,5)):
    tryit(lambda:(W(w+4,p[0]),W(w+8,p[1])))
print('화면 앞 자리 그대로',bytes(u.mem_read(G1,0x1000))==b'\xaa'*0x1000, '빈 주소',bad[:3])
# 능력 창이 화면 가장자리에 걸릴 때
for i,mx,my in((0,IW-5,IH-5),(0,IW-100,300),(0,3,3)):
    setup([(o,1)]); W(WG+4,mx-60);W(WG+8,my-70); mouse[:]=[mx,my];under[0]=WG;draw(1)
    z=bytes(u.mem_read(PX,IW*IH*4)); ys=[k for k in range(IH) for x in(0,) if struct.pack('<I',0xb08a4a)*100 in z[4*IW*k:4*IW*(k+1)]]
    print('가장자리',mx,my,'테두리 줄',ys)
print('화면 앞 그대로',bytes(u.mem_read(G1,0x1000))==b'\xaa'*0x1000,bytes(u.mem_read(PX+IW*IH*4,0x400))==b'\0'*0x400,bad[:3])
# 빈 화면 목록(그림 하나도 없음)
W(LST+4,LST+0x100);W(LST+0x108,LST+0x100);call(0x1d8d4d0,eax=LST);print('빈 목록 정상')
