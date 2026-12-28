import sys,os
from fontTools.ttLib import TTFont
from PIL import Image,ImageDraw,ImageFont
F='/tmp/w/font/package/files/'
for n in('korean','latin'):
    f=TTFont(F+f'nanum-myeongjo-{n}-700-normal.woff2');f.flavor=None;f.save(f'/tmp/w/nm_{n}.ttf')
def mk(parts,sz,H=16,base=13):
    fk=ImageFont.truetype('/tmp/w/nm_korean.ttf',sz);fl=ImageFont.truetype('/tmp/w/ng_latin.ttf',sz-1)
    im=Image.new('L',(200,H),0);d=ImageDraw.Draw(im);x=0.0
    for ch in parts:
        f=fk if ord(ch)>=0x1100 else fl
        d.text((round(x),base),ch,font=f,fill=255,anchor='ls'); x+=f.getlength(ch)
    b=im.getbbox(); return im.crop((0,0,int(x+.5)+0,H))
_mk=mk
def mk(p,sz,H=16,base=13):
    if p!='○': return _mk(p,sz,H,base)
    im=Image.new('L',(48,64),0); ImageDraw.Draw(im).ellipse((4,16,40,52),outline=255,width=6); return im.resize((12,16),Image.LANCZOS)
S=[('총',13),('부',13),('대장',13),('통솔',14),('무력',14),('지력',14),('자리',14),('능력 조건',14),('없음',14),('번',14),('·2',14),('~3',14)]+[(c,14) for c in '0123456789/']+[('만',14),('○',14)]
