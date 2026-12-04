"""3.3-B: cabelo azul do rabo de cavalo (Marcial feminino) -> rampa preta, por região conectada."""
import sys, json, colorsys
from collections import deque
from PIL import Image
SRC='core/ui/art/protagonist/martial/hair_rabo_de_cavalo'
RAMP=['#0d0c10','#1c1a1f','#2b2a33','#3d3f4d','#5a6070']
Q=[0.12,0.40,0.75,0.95]            # quantis de luminosidade -> degrau da rampa
def hls(c): return colorsys.rgb_to_hls(c[0]/255,c[1]/255,c[2]/255)
def lum(c): return (0.299*c[0]+0.587*c[1]+0.114*c[2])/255
def cand(c):
    if not c[3] or c[:3]==(13,17,23): return False
    h,l,s=hls(c); return 200<=h*360<=270 and s>=0.17 and 0.08<=l<=0.70
def cells(pc,img):
    W,H=img.size
    if pc=='bust': return [(0,0,W,H)]
    if pc=='poses': return [(f*256,0,f*256+256,256) for f in range(7)]
    if pc=='4x4': return [(c*256,r*256,c*256+256,r*256+256) for r in range(4) for c in range(4)]
    j=json.load(open(SRC+'_combat.json'))['anims']
    return [(c*256,a['row']*256,c*256+256,a['row']*256+256) for a in j.values() for c in range(a['frames'])]
def hair_region(p,box):
    """Maior componente 8-conexo de pixels com cara de cabelo: o tabardo e as lascas do rastro
    formam manchas menores e separadas."""
    x0,y0,x1,y1=box; seen=set(); best=[]
    for y in range(y0,y1):
        for x in range(x0,x1):
            if (x,y) in seen or not cand(p[x,y]): continue
            comp=[(x,y)]; seen.add((x,y)); dq=deque([(x,y)])
            while dq:
                cx,cy=dq.popleft()
                for dx in(-1,0,1):
                    for dy in(-1,0,1):
                        n=(cx+dx,cy+dy)
                        if n in seen or not(x0<=n[0]<x1 and y0<=n[1]<y1) or not cand(p[n]): continue
                        seen.add(n); comp.append(n); dq.append(n)
            if len(comp)>len(best): best=comp
    if best and sum(hls(p[q])[2] for q in best)/len(best)<0.25:
        print('  ALERTA: maior mancha com perfil de tabardo em',box)
    return set(best)
out={}
for pc in ['4x4','combat']:   # busto e poses: cabelo já escuro, ficam como cópia
    img=Image.open(f'{SRC}_{pc}.png').convert('RGBA'); p=img.load()
    regs=[hair_region(p,b) for b in cells(pc,img)]
    allpx=[q for r in regs for q in r]
    if not allpx: out[pc]=[]; print(pc,'0'); continue
    ls=sorted(lum(p[q]) for q in allpx)
    th=[ls[int(f*(len(ls)-1))] for f in Q]
    flat=[]
    for q in allpx:
        L=lum(p[q]); k=sum(1 for t in th if L>t)
        flat+= [q[0],q[1],RAMP[k]]
    out[pc]=flat
    print(pc,img.size,'cells',len(regs),'hair px',len(allpx),'per cell min/max',min(map(len,regs)),max(map(len,regs)),'thresholds',[round(t,3) for t in th])
    json.dump(flat,open(f'tools/pixelorama_work/flatB_{pc}.json','w'))
