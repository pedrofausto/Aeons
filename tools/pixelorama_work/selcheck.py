# Mostra a selecao de cabelo (vermelho) e o olho (verde) das 7 poses + busto de um config.
import sys, runpy, json
from PIL import Image, ImageDraw
C=runpy.run_path(sys.argv[1]); out=sys.argv[2]
P=Image.open(C['SRC']+'_poses.png').convert('RGBA'); B=Image.open(C['SRC']+'_bust.png').convert('RGBA')
fp=json.load(open(C['WORK']+'/preto_verde_poses.json')); fb=json.load(open(C['WORK']+'/preto_verde_bust.json'))
def mark(im,fl):
    im=im.copy()
    for i in range(0,len(fl),3): im.putpixel((fl[i],fl[i+1]),(0,255,0,255) if fl[i+2]=='#339e4d' else (255,40,40,255))
    return im
P2=mark(P,fp); B2=mark(B,fb)
c=Image.new('RGBA',(384+7*240,384),(40,40,48,255)); c.alpha_composite(B2.resize((384,384),Image.NEAREST),(0,0))
for f in range(7):
    pl=C['POLY'][f]; x0=min(p[0] for p in pl)-6; y0=min(p[1] for p in pl)-6; x1=max(p[0] for p in pl)+6; y1=max(p[1] for p in pl)+20
    s=max(x1-x0,y1-y0); cr=P2.crop((f*256+x0,y0,f*256+x0+s,y0+s)); bg=Image.new('RGBA',cr.size,(60,60,70,255)); bg.alpha_composite(cr)
    big=bg.resize((240,240),Image.NEAREST); d=ImageDraw.Draw(big); k=240/s
    d.line([((p[0]-x0)*k,(p[1]-y0)*k) for p in pl+[pl[0]]],fill=(255,255,0))
    c.paste(big,(384+f*240,0))
c.save(out)
