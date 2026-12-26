# build_rot.py 로 만든 폴더를 zip 으로 묶는다: python3 zip_rot.py <만든 폴더의 위> <나올 zip>
import zipfile,os,sys,hashlib
R,Z=sys.argv[1:3]; F=sorted(os.path.relpath(os.path.join(d,f),R) for d,_,fs in os.walk(R) for f in fs)
with zipfile.ZipFile(Z,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
    for f in F:
        i=zipfile.ZipInfo(f,(2026,12,26,12,0,0)); i.compress_type=zipfile.ZIP_DEFLATED; z.writestr(i,open(os.path.join(R,f),'rb').read())
z=zipfile.ZipFile(Z); assert z.testzip() is None; print(len(F),os.path.getsize(Z),hashlib.sha256(open(Z,'rb').read()).hexdigest())
