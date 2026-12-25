import subprocess,shutil,os,hashlib,sys
K=sys.argv[1] if len(sys.argv)>1 else '/mnt/project-files/발탁_보물압수/코스트뽑기/시험판3/BaltakGacha_test3'; SRC='/mnt/project-files/일기토등용_시험/출진버그_확인/'
K1='/mnt/project-files/발탁_보물압수/코스트뽑기/시험판1/BaltakGacha_test1'
def sha(p): return hashlib.sha256(open(p,'rb').read()).hexdigest()
ok=0;bad=0
def chk(n,c):
    global ok,bad
    if c: ok+=1
    else: bad+=1; print('FAIL',n)
def run(kit,mode,game):
    r=subprocess.run(['pwsh','-NoProfile','-File',kit+'/gacha.ps1','-Mode',mode,'-Game',game],capture_output=True,text=True,stdin=subprocess.DEVNULL)
    return r.returncode,r.stdout
G=lambda f:open('/tmp/gc4/'+f,'rb').read()
S=[(0x1B67D79,G('hook.bin')),(0x1FC6FB,G('ld.bin')),(0x1F57800,G('cave.bin')),(0x1F5DC00,G('cave2.bin'))]
assert open(K+'/data/cave.bin','rb').read()==S[2][1] and open(K+'/data/scene.bin','rb').read()==S[3][1]
def put(o,idx):
    b=bytearray(o)
    for i in idx: a,x=S[i]; b[a:a+len(x)]=x
    return bytes(b)
for nm in ('game_now_sortiefix_F3C2E98B.exe','waryong_original_B1DCC19C.exe','game_now_C1E263F5.exe','game_before_intercept_3DEAD851.exe'):
    w='/tmp/gc4/t/w'; shutil.rmtree(w,ignore_errors=True); os.makedirs(w+'/game'); shutil.copytree(K,w+'/kit'); shutil.copytree(K1,w+'/kit1')
    e=w+'/game/San12PK CostModZ.exe'; shutil.copy(SRC+nm,e); h0=sha(e); o=open(e,'rb').read()
    c,out=run(w+'/kit','On',w+'/game'); n=open(e,'rb').read()
    chk(nm+' on',c==0 and n==put(o,[0,1,2,3]))
    chk(nm+' backup',sha(w+'/kit/backup/San12PK CostModZ.exe.before_on')==h0)
    h1=sha(e); c,out=run(w+'/kit','On',w+'/game'); chk(nm+' on again',c==0 and sha(e)==h1 and '이미' in out)
    c,out=run(w+'/kit1','On',w+'/game'); chk(nm+' old kit refuses on v2',c==3 and sha(e)==h1)
    c,out=run(w+'/kit1','Off',w+'/game'); chk(nm+' old kit refuses off v2',c==3 and sha(e)==h1)
    c,out=run(w+'/kit','Off',w+'/game'); chk(nm+' off',c==0 and sha(e)==h0)
    c,out=run(w+'/kit','Off',w+'/game'); chk(nm+' off again',c==0 and sha(e)==h0 and '이미' in out)
    # 반쯤 들어간 모든 조합
    for m in range(1,15):
        idx=[i for i in range(4) if m>>i&1]
        open(e,'wb').write(put(o,idx)); c,out=run(w+'/kit','On',w+'/game'); chk(nm+' part->on %d'%m,c==0 and sha(e)==h1 and '반쯤' in out)
        open(e,'wb').write(put(o,idx)); c,out=run(w+'/kit','Off',w+'/game'); chk(nm+' part->off %d'%m,c==0 and sha(e)==h0)
    # 앞 판(시험판 1)이 켜진 상태 -> 2판 On 은 올려 줌, Off 는 원래대로
    open(e,'wb').write(o); c,out=run(w+'/kit1','On',w+'/game'); hv1=sha(e); chk(nm+' v1 on',c==0 and hv1!=h0)
    c,out=run(w+'/kit','On',w+'/game'); chk(nm+' v1->v2',c==0 and sha(e)==h1 and '앞 판' in out)
    open(e,'wb').write(o); run(w+'/kit1','On',w+'/game'); c,out=run(w+'/kit','Off',w+'/game'); chk(nm+' v1->off',c==0 and sha(e)==h0)
    # 시험판 2(보기 4개, 결과 화면 고치기 전)가 켜진 상태 -> 이 판 On 은 올려 줌, Off 는 원래대로, 옛 키트는 이 판을 거절
    K2='/mnt/project-files/발탁_보물압수/코스트뽑기/시험판2/BaltakGacha_test2'; shutil.copytree(K2,w+'/kit2')
    open(e,'wb').write(o); c,out=run(w+'/kit2','On',w+'/game'); hv2=sha(e); chk(nm+' t2 on',c==0 and hv2 not in (h0,h1))
    c,out=run(w+'/kit','On',w+'/game'); chk(nm+' t2->t3',c==0 and sha(e)==h1 and '고치기 전' in out)
    c,out=run(w+'/kit2','On',w+'/game'); chk(nm+' t2 kit refuses t3 on',c==3 and sha(e)==h1)
    c,out=run(w+'/kit2','Off',w+'/game'); chk(nm+' t2 kit refuses t3 off',c==3 and sha(e)==h1)
    open(e,'wb').write(o); run(w+'/kit2','On',w+'/game'); c,out=run(w+'/kit','Off',w+'/game'); chk(nm+' t2->off',c==0 and sha(e)==h0)
    v2=open(K2+'/data/cave.bin','rb').read(); b=bytearray(put(o,[0,3])); b[0x1F57800:0x1F57800+0x580]=v2; open(e,'wb').write(b); hh=sha(e)
    c,out=run(w+'/kit','On',w+'/game'); chk(nm+' t2 mixed refuse',c==3 and sha(e)==hh)
    # 앞 판 + 우리 다른 자리가 섞인 이상한 상태는 거절
    v1=open(w+'/kit1/data/cave.bin','rb').read(); b=bytearray(put(o,[0,1])); b[0x1F57800:0x1F57800+0x580]=v1; open(e,'wb').write(b); hh=sha(e)
    c,out=run(w+'/kit','On',w+'/game'); chk(nm+' v1 mixed refuse',c==3 and sha(e)==hh)
    # 거절
    for name,off in (('other hook',0x1B67D7A),('other ld',0x1FC6FC),('other cave',0x1F57800+0x300),('other cave2',0x1F5DC00+0x3f0),('not costmod',0x1B67C80)):
        b=bytearray(o); b[off]^=0x55; open(e,'wb').write(b); hh=sha(e)
        for m in('On','Off'):
            c,out=run(w+'/kit',m,w+'/game'); chk(nm+' refuse '+name+m,c==3 and sha(e)==hh)
        b=bytearray(n); b[off]^=0x55; open(e,'wb').write(b); hh=sha(e)
        for m in('On','Off'):
            c,out=run(w+'/kit',m,w+'/game'); chk(nm+' refuse(on) '+name+m,c==3 and sha(e)==hh)
    open(e,'wb').write(o[:0x1F5DC00+0x100]); hh=sha(e); c,out=run(w+'/kit','On',w+'/game'); chk(nm+' short',c==3 and sha(e)==hh)
    open(e,'wb').write(o); os.chmod(e,0o444); c,out=run(w+'/kit','On',w+'/game'); chk(nm+' readonly',c==8 and sha(e)==h0); os.chmod(e,0o644)
    c,out=run(w+'/kit','On',w+'/nogame'); chk(nm+' bad game',c==2)
    for f in ('cave.bin','scene.bin'):
        shutil.copy(K+'/data/'+f,w+'/kit/data/'+f); open(w+'/kit/data/'+f,'ab').write(b'x'); c,out=run(w+'/kit','On',w+'/game'); chk(nm+' bad '+f,c==6 and sha(e)==h0); shutil.copy(K+'/data/'+f,w+'/kit/data/'+f)
    os.remove(w+'/kit/data/scene.bin'); c,out=run(w+'/kit','On',w+'/game'); chk(nm+' missing scene',c==6 and sha(e)==h0)
    print(nm,'on sha',h1[:8])
print('ok',ok,'bad',bad)
