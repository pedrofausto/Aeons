# Piloto: Marcial masculino com Rabo de Cavalo (busto). Tira a alca do coque e desenha um rabo alto que sai
# do amarrador, sobe em arco para tras e cai atras da cabeca. Cores: so a rampa do proprio cabelo do busto.
# Uso: python3 -I pony_bust.py <saida_json> <preview_png>
import sys, json, math
from PIL import Image
SRC='core/ui/art/protagonist_v2/masculino/martial/base_bust.png'
OUTL='#0d1117'; SEP='#0b0911'
RAMP=['#0b0911','#121321','#1b1d32','#22223a','#2e324f','#3b4464','#4a4e67','#51627f','#6f7b8d']
CTRL=[(104,25),(109,16),(118,11),(128,12),(136,20),(140,34),(142,54),(141,74),(143,94),(147,114)]
def W(t):  # largura ao longo do rabo
    pts=[(0,9),(0.1,14),(0.3,13.5),(0.55,11),(0.78,8),(1,2)]
    for (a,wa),(b,wb) in zip(pts,pts[1:]):
        if a<=t<=b: return wa+(wb-wa)*(t-a)/(b-a)
    return 3
def catmull(P,n=60):
    P=[P[0]]+P+[P[-1]]; out=[]
    for i in range(1,len(P)-2):
        p0,p1,p2,p3=P[i-1],P[i],P[i+1],P[i+2]
        for k in range(n):
            s=k/n; s2,s3=s*s,s*s*s
            out.append(tuple(0.5*((2*p1[j])+(-p0[j]+p2[j])*s+(2*p0[j]-5*p1[j]+4*p2[j]-p3[j])*s2+(-p0[j]+3*p1[j]-3*p2[j]+p3[j])*s3) for j in (0,1)))
    out.append(P[-2]); return out
C=catmull(CTRL); L=[0]
for a,b in zip(C,C[1:]): L.append(L[-1]+math.dist(a,b))
T=[l/L[-1] for l in L]
def nearest(x,y):
    best=None
    for i in range(len(C)-1):
        (ax,ay),(bx,by)=C[i],C[i+1]; dx,dy=bx-ax,by-ay; ll=dx*dx+dy*dy or 1
        s=max(0,min(1,((x-ax)*dx+(y-ay)*dy)/ll)); px,py=ax+s*dx,ay+s*dy; d2=(x-px)**2+(y-py)**2
        if best is None or d2<best[0]:
            n=math.hypot(dx,dy) or 1; nx,ny=-dy/n,dx/n
            best=(d2,T[i]+(T[i+1]-T[i])*s,(x-px)*nx+(y-py)*ny,(nx,ny),(dx/n,dy/n))
    return best
LIGHT=(-0.6,-0.8)
def shade(x,y):
    d2,t,d,(nx,ny),_=nearest(x+0.5,y+0.5); w=W(t)/2
    if abs(d)>w or d2>w*w+0.5: return None   # distancia real (nao deixa o rabo passar da raiz)
    u=d/w
    if t>0.74:   # pontas: 3 mechas que se afinam e acabam em alturas diferentes
        k=(u+1)/2*3; i=min(2,int(k)); f=k-i; end=(0.92,1.0,0.86)[i]
        if t>end: return None
        half=0.5*min(1,(end-t)/(end-0.74)*1.6)          # cada mecha vira ponta
        if abs(f-0.5)>half: return None
    lit=u*(nx*LIGHT[0]+ny*LIGHT[1])
    ph=d*1.25+math.sin(t*6.5)*2.2+0.7
    clump=math.sin(ph)                                       # mechas grossas
    v=0.30+0.22*lit+0.14*clump-0.15*max(0,0.1-t)/0.1-0.08*(abs(u)>0.75)
    if clump<-0.88: v=0.05                                   # linha escura entre mechas (como no cabelo original)
    elif clump>0.75 and math.sin(t*38+d)>0.35 and lit>-0.1: v+=0.30   # reflexos curtos e tracejados
    return v
def tone(v):
    TH=[0.12,0.22,0.32,0.42,0.52,0.62,0.72,0.8]
    return RAMP[sum(v>=h for h in TH)]
B=Image.open(SRC).convert('RGBA'); px=B.load(); Wd,Ht=B.size
tail={}
for y in range(0,135):
    for x in range(95,170):
        if 0<=x<Wd:
            v=shade(x,y)
            if v is not None: tail[(x,y)]=tone(v)
ed={}
# 1) apaga a alca do coque (acima da faixa do amarrador)
for y in range(0,24):
    for x in range(86,122):
        if px[x,y][3] and (x,y) not in tail: ed[(x,y)]='#00000000'
for p,c in tail.items(): ed[p]=c
op=lambda p:(p in ed and ed[p]!='#00000000') or (p not in ed and 0<=p[0]<Wd and 0<=p[1]<Ht and px[p][3]>0)
# 2) contorno do rabo: borda no fundo = #0d1117; borda sobre o cabelo antigo = sombra mais escura
for (x,y) in list(tail):
    for q in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
        if q in tail or not (0<=q[0]<Wd and 0<=q[1]<Ht): continue
        if not op(q): ed[q]=OUTL
        elif q not in ed: ed[q]=SEP
# 3) o que sobrou do coque e encosta no fundo vira contorno
for y in range(0,28):
    for x in range(86,122):
        p=(x,y)
        if op(p) and p not in tail and ed.get(p)!=OUTL and any(not op(q) for q in ((x+1,y),(x-1,y),(x,y-1))): ed[p]=OUTL
# limpa contornos soltos (sem vizinho opaco que nao seja contorno)
json.dump([v for (x,y),c in sorted(ed.items(),key=lambda e:(e[0][1],e[0][0])) for v in (x,y,c)],open(sys.argv[1],'w'))
N=B.copy(); q=N.load()
for (x,y),c in ed.items(): q[x,y]=tuple(int(c[i:i+2],16) for i in (1,3,5))+((0,) if len(c)==9 else (255,))
N.save(sys.argv[2]); print('edicoes',len(ed),'rabo',len(tail))
