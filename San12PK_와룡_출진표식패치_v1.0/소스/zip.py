# 배포 zip 묶기: python3 zip.py <폴더> <나갈 zip>   (같은 내용이면 늘 같은 zip, 한글 이름은 UTF-8)
import zipfile,os,sys
d=sys.argv[1].rstrip('/'); top=os.path.basename(d); L=sorted(os.path.relpath(os.path.join(a,f),d) for a,_,fs in os.walk(d) for f in fs if 'backup' not in a and '__pycache__' not in a)
with zipfile.ZipFile(sys.argv[2],'w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    for f in L:
        i=zipfile.ZipInfo(top+'/'+f,(2026,12,26,0,0,0)); i.compress_type=zipfile.ZIP_DEFLATED; i.external_attr=0o644<<16; z.writestr(i,open(d+'/'+f,'rb').read(),compresslevel=9)
