import pefile,struct
class X:
    def __init__(s,f='/tmp/w/g.exe'):
        s.d=open(f,'rb').read(); p=pefile.PE(data=s.d,fast_load=True); s.b=p.OPTIONAL_HEADER.ImageBase
        s.S=[(s.b+x.VirtualAddress,x.Misc_VirtualSize,x.PointerToRawData,x.SizeOfRawData,x.Name) for x in p.sections]
    def o(s,va):
        for a,v,r,z,n in s.S:
            if a<=va<a+z: return va-a+r
    def rd(s,va,n): o=s.o(va); return s.d[o:o+n]
