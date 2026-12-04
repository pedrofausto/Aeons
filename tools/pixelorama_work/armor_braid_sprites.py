# Armadura masculina com Tranca (7 poses). Por quadro: corta o calombo do coque (CUT: x0,x1,y de corte), limpa
# fiapos e contorna o topo exposto; depois desenha a tranca (TAIL) saindo da nuca para tras, na resolucao nativa
# (blocos 2x2 na grade do quadro), com gomos alternados e amarrador perto da ponta.
# Uso: python3 -I armor_braid_sprites.py <saida_json> <preview_png>
import sys, json, math, colorsys
from PIL import Image
SRC='core/ui/art/protagonist_v2/masculino/armor/base_poses.png'
OUT='#000002'; TIEC='#a87268'
RAMP=['#0b0911','#12111f','#2b2b43','#4e4e75']
F={0:dict(CUT=(126,138,48),TAIL=[(128,50),(121,56),(117,66),(116,78),(117,90)]),
   1:dict(CUT=(102,116,62),TAIL=[(104,62),(97,66),(92,74),(89,84),(87,94)]),
   2:dict(CUT=(114,128,70),TAIL=[(116,70),(109,74),(103,82),(98,90),(94,98)]),
   3:dict(CUT=(160,178,20),TAIL=[(162,22),(154,24),(146,28),(138,32),(130,36),(122,38)]),
   4:dict(CUT=(164,182,36),TAIL=[(166,36),(158,38),(150,42),(143,48),(137,54),(132,60)]),
   5:dict(CUT=(150,166,110),TAIL=[(152,110),(144,112),(137,116),(130,121),(124,126)]),
   6:dict(CUT=None,TAIL=[(102,170),(96,174),(91,180),(88,188)])}
def grid(fr):
    best=None
    for ox in (0,1):
        for oy in (0,1):
            n=sum(1 for y in range(oy,255,2) for x in range(ox,255,2) if len({fr.getpixel((x+a,y+b)) for a in (0,1) for b in (0,1)})>1)
            if best is None or n<best[0]: best=(n,(ox,oy))
    return best[1]
def catmull(P,n=40):
    P=[P[0]]+P+[P[-1]]; out=[]
    for i in range(1,len(P)-2):
        p0,p1,p2,p3=P[i-1],P[i],P[i+1],P[i+2]
        for k in range(n):
            s=k/n; out.append(tuple(0.5*((2*p1[j])+(-p0[j]+p2[j])*s+(2*p0[j]-5*p1[j]+4*p2[j]-p3[j])*s*s+(-p0[j]+3*p1[j]-3*p2[j]+p3[j])*s**3) for j in (0,1)))
    out.append(P[-2]); return out
P=Image.open(SRC).convert('RGBA'); px=P.load(); ed={}
for f,cfg in F.items():
    gx,gy=grid(P.crop((f*256,0,f*256+256,256)))
    def get(i,j):
        p=(f*256+gx+2*i,gy+2*j)
        if not (0<=gx+2*i<255 and 0<=gy+2*j<255): return (0,0,0,0)
        if p in ed: c=ed[p]; return (0,0,0,0) if len(c)==9 else tuple(int(c[k:k+2],16) for k in (1,3,5))+(255,)
        return px[p]
    def setb(i,j,c):
        for a in (0,1):
            for b in (0,1): ed[(f*256+gx+2*i+a,gy+2*j+b)]=c
    if cfg['CUT']:   # 1) calombo do coque sai; fiapos perto do corte tambem
        x0,x1,yc=cfg['CUT']; cut=set()
        for j in range((yc-16-gy)//2,(yc-gy)//2):
            for i in range((x0-gx)//2,(x1-gx)//2+1):
                if get(i,j)[3]: cut.add((i,j))
        for i,j in cut: setb(i,j,'#00000000')
        rng=[(i,j) for j in range((yc-18-gy)//2,(yc+4-gy)//2) for i in range((x0-8-gx)//2,(x1+8-gx)//2)]
        for _ in range(3):
            for i,j in rng:
                if get(i,j)[3] and sum(1 for q in ((i+1,j),(i-1,j),(i,j+1),(i,j-1)) if get(*q)[3])<=1: setb(i,j,'#00000000')
        for i,j in rng:   # topo exposto: claro vira contorno
            c=get(i,j)
            if c[3] and not get(i,j-1)[3] and colorsys.rgb_to_hls(*[v/255 for v in c[:3]])[1]>0.08: setb(i,j,OUT)
    # 2) tranca na resolucao nativa
    C=catmull([((x-gx)/2,(y-gy)/2) for x,y in cfg['TAIL']]); L=[0]
    for a,b in zip(C,C[1:]): L.append(L[-1]+math.dist(a,b))
    xs=[p[0] for p in C]; ys=[p[1] for p in C]; braid={}
    for j in range(int(min(ys))-4,int(max(ys))+5):
        for i in range(int(min(xs))-4,int(max(xs))+5):
            best=None
            for k in range(len(C)-1):
                (ax,ay),(bx,by)=C[k],C[k+1]; dx,dy=bx-ax,by-ay; ll=dx*dx+dy*dy or 1
                t=max(0,min(1,((i+.5-ax)*dx+(j+.5-ay)*dy)/ll)); qx,qy=ax+t*dx,ay+t*dy; d2=(i+.5-qx)**2+(j+.5-qy)**2
                if best is None or d2<best[0]: n=math.hypot(dx,dy) or 1; best=(d2,L[k]+t*(L[k+1]-L[k]),((i+.5-qx)*-dy+(j+.5-qy)*dx)/n)
            d2,s,d=best; T=s/L[-1]; w=1.3 if T<0.86 else 1.0
            if d2>w*w+0.15: continue
            if 0.86<=T<0.93: braid[(i,j)]=TIEC; continue
            ph=s/2.2+(0.5 if d>0 else 0); fr=ph-math.floor(ph)
            braid[(i,j)]=RAMP[0] if fr<0.25 else RAMP[3] if (fr<0.6 and d<0.3) else RAMP[2] if fr<0.75 else RAMP[1]
    for (i,j),c in braid.items(): setb(i,j,c)
    for (i,j) in list(braid):   # 3) contorno da tranca
        for q in ((i+1,j),(i-1,j),(i,j+1),(i,j-1)):
            if q not in braid and not get(*q)[3]: setb(*q,OUT)
json.dump([v for (x,y),c in sorted(ed.items(),key=lambda e:(e[0][1],e[0][0])) for v in (x,y,c)],open(sys.argv[1],'w'))
N=P.copy(); q=N.load()
for (x,y),c in ed.items(): q[x,y]=tuple(int(c[k:k+2],16) for k in (1,3,5))+((0,) if len(c)==9 else (255,))
N.save(sys.argv[2]); print('edicoes',len(ed))
