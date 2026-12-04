# Secao 4, folhas com semente (4x4/combate do Marcial feminino): semente da correcao B + expansao (hairgrow),
# rampa por faixas de luminosidade, olho (bloco 2x2) achado por celula. Uso: gen_s4_seeded.py <config.py>
import sys, json, os, runpy, colorsys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from PIL import Image
from hairgrow import grow
from eyefind import find_eye
from gen_s4_common import HAIR, tone, EYES
C=runpy.run_path(sys.argv[1]); os.makedirs(C['WORK'],exist_ok=True)
for piece,seedf in C['SEEDED'].items():
    im=Image.open(f"{C['SRC']}_{piece}.png").convert('RGBA')
    fl=json.load(open(seedf)); seed={(fl[i],fl[i+1]) for i in range(0,len(fl),3)}
    hair=seed|grow(im,seed)
    W,H=im.size; eyes=[]
    for cy in range(0,H,256):
        for cx in range(0,W,256):
            hs=[p for p in hair if cx<=p[0]<cx+256 and cy<=p[1]<cy+256]
            if len(hs)<20: continue
            cell=im.crop((cx,cy,cx+256,cy+256)); xs=[p[0]-cx for p in hs]; ys=[p[1]-cy for p in hs]
            box=(max(0,min(xs)-4),max(0,min(ys)),min(256,max(xs)+6),min(256,max(ys)+4))
            e=find_eye(cell,box,(0,0))
            if e: eyes.append((e[0]+cx,e[1]+cy))
    for hn,ramp in HAIR.items():
        he=[(x,y,ramp[tone(im.getpixel((x,y)))]) for x,y in sorted(hair)]
        for eye in EYES:
            ed=he+[(ex+a,ey+b,EYES[eye][1]) for ex,ey in eyes for a in (0,1) for b in (0,1)]
            json.dump([v for e in ed for v in e],open(f"{C['WORK']}/{hn}_{eye}_{piece}.json",'w'))
    print(piece,'semente',len(seed),'total cabelo',len(hair),'olhos',len(eyes))
