# Piloto: Marcial masculino com Rabo de Cavalo (7 poses). Por quadro: corta a parte de cima do coque (CUT),
# poe o amarrador (TIE) e desenha o rabo (TAIL) saindo para tras, na resolucao nativa (blocos 2x2 na grade do
# quadro). Cores: tons do proprio cabelo dos sprites. Uso: python3 -I pony_sprites.py <saida_json> <preview_png>
import sys, json, math, colorsys
from PIL import Image
SRC='core/ui/art/protagonist_v2/masculino/martial/base_poses.png'
G={0:(1,0),1:(0,0),2:(0,0),3:(1,0),4:(0,0),5:(1,0),6:(1,0)}
OUT='#000002'; TIEC='#9b5a52'
RAMP=['#0b0911','#121321','#1b1d32','#2e3650','#4a5b7f']
# coordenadas do quadro (256x256). CUT: caixa + reta (a->b); apaga o que fica acima da reta.
F={
0:dict(CUT=((115,16,138,36),(115,37),(138,31)),TIE=(127,33),TAIL=[(128,33),(121,31),(116,37),(114,50),(115,64),(117,78)],W=(7,3)),
1:dict(CUT=((88,34,112,54),(88,56),(112,46)),TIE=(101,49),TAIL=[(102,49),(95,47),(90,53),(87,64),(85,76),(83,88)],W=(7,3)),
2:dict(CUT=((114,56,140,76),(114,78),(140,68)),TIE=(127,72),TAIL=[(128,72),(121,71),(113,76),(105,82),(98,88),(92,92)],W=(7,3)),
3:dict(CUT=((152,22,177,40),(152,44),(177,35)),TIE=(163,39),TAIL=[(164,39),(157,37),(149,40),(141,44),(133,47),(125,50)],W=(7,3)),
4:dict(CUT=((144,24,166,40),(144,44),(166,35)),TIE=(155,38),TAIL=[(156,38),(149,36),(142,40),(136,48),(132,58),(129,68)],W=(7,3)),
5:dict(CUT=((144,84,166,100),(144,102),(166,93)),TIE=(154,97),TAIL=[(155,97),(148,95),(141,98),(134,102),(127,106),(120,110)],W=(7,3)),
6:dict(CUT=((116,130,142,146),(116,149),(142,141)),TIE=(128,144),TAIL=[(129,144),(122,143),(115,147),(110,153),(105,160),(101,167)],W=(7,3)),
}
def catmull(P,n=40):
    P=[P[0]]+P+[P[-1]]; out=[]
    for i in range(1,len(P)-2):
        p0,p1,p2,p3=P[i-1],P[i],P[i+1],P[i+2]
        for k in range(n):
            s=k/n; s2,s3=s*s,s*s*s
            out.append(tuple(0.5*((2*p1[j])+(-p0[j]+p2[j])*s+(2*p0[j]-5*p1[j]+4*p2[j]-p3[j])*s2+(-p0[j]+3*p1[j]-3*p2[j]+p3[j])*s3) for j in (0,1)))
    out.append(P[-2]); return out
def nearest(C,T,x,y):
    best=None
    for i in range(len(C)-1):
        (ax,ay),(bx,by)=C[i],C[i+1]; dx,dy=bx-ax,by-ay; ll=dx*dx+dy*dy or 1
        s=max(0,min(1,((x-ax)*dx+(y-ay)*dy)/ll)); px,py=ax+s*dx,ay+s*dy; d2=(x-px)**2+(y-py)**2
        if best is None or d2<best[0]:
            n=math.hypot(dx,dy) or 1
            best=(d2,T[i]+(T[i+1]-T[i])*s,(x-px)*(-dy/n)+(y-py)*(dx/n),(-dy/n,dx/n))
    return best
P=Image.open(SRC).convert('RGBA'); px=P.load(); ed={}
def setblk(f,i,j,c):   # bloco nativo (i,j) do quadro f -> 4 pixels
    gx,gy=G[f]
    for a in (0,1):
        for b in (0,1): ed[(f*256+gx+2*i+a,gy+2*j+b)]=c
def getn(f,i,j):
    gx,gy=G[f]; x,y=gx+2*i,gy+2*j
    if not (0<=x<256 and 0<=y<256): return (0,0,0,0)
    p=(f*256+x,y)
    if p in ed: c=ed[p]; return (0,0,0,0) if len(c)==9 else tuple(int(c[k:k+2],16) for k in (1,3,5))+(255,)
    return px[p]
for f,cfg in F.items():
    gx,gy=G[f]; nat=lambda X,Y:((X-gx)//2,(Y-gy)//2)
    (bx0,by0,bx1,by1),(ax,ay),(bx,by)=cfg['CUT']
    # 1) apaga o coque acima da reta de corte
    for j in range(nat(0,by0)[1],nat(0,by1)[1]+1):
        for i in range(nat(bx0,0)[0],nat(bx1,0)[0]+1):
            X,Y=gx+2*i+1,gy+2*j+1
            if (bx-ax)*(Y-ay)-(by-ay)*(X-ax)<0 and getn(f,i,j)[3]: setblk(f,i,j,'#00000000')
    # 2) rabo
    C=catmull(cfg['TAIL']); L=[0]
    for a,b in zip(C,C[1:]): L.append(L[-1]+math.dist(a,b))
    T=[l/L[-1] for l in L]; w0,w1=cfg['W']; tail={}
    xs=[p[0] for p in cfg['TAIL']]; ys=[p[1] for p in cfg['TAIL']]
    for j in range(nat(0,min(ys)-8)[1],nat(0,max(ys)+8)[1]+1):
        for i in range(nat(min(xs)-8,0)[0],nat(max(xs)+8,0)[0]+1):
            X,Y=gx+2*i+1,gy+2*j+1; d2,t,d,(nx,ny)=nearest(C,T,X,Y); w=(w0+(w1-w0)*t)/2
            if abs(d)>w or d2>w*w+1: continue
            u=d/w; lit=u*(nx*-0.6+ny*-0.8)
            v=1.6+1.4*lit-1.2*(abs(u)>0.7)+(0.9 if (lit>0.25 and 0.15<t<0.7 and int(t*12)%3!=2) else 0)
            tail[(i,j)]=RAMP[max(0,min(4,int(round(v))))]
    for (i,j),c in tail.items(): setblk(f,i,j,c)
    # 3) contorno: vizinho transparente do rabo ou do corte vira contorno escuro
    zone=set(tail)|{(i,j) for j in range(nat(0,by0)[1]-1,nat(0,by1)[1]+2) for i in range(nat(bx0,0)[0]-1,nat(bx1,0)[0]+2)}
    for (i,j) in list(zone):
        for q in ((i+1,j),(i-1,j),(i,j+1),(i,j-1)):
            if (i,j) in tail and not getn(f,*q)[3]: setblk(f,*q,OUT)
    for (i,j) in list(zone):
        c=getn(f,i,j)
        if c[3] and (i,j) not in tail and colorsys.rgb_to_hls(*[v/255 for v in c[:3]])[1]>0.1 and not getn(f,i,j-1)[3]:
            setblk(f,i,j,OUT)   # topo da cabeca exposto pelo corte
    # 4) amarrador
    ti,tj=nat(*cfg['TIE']); setblk(f,ti,tj,TIEC)
json.dump([v for (x,y),c in sorted(ed.items(),key=lambda e:(e[0][1],e[0][0])) for v in (x,y,c)],open(sys.argv[1],'w'))
N=P.copy(); q=N.load()
for (x,y),c in ed.items(): q[x,y]=tuple(int(c[k:k+2],16) for k in (1,3,5))+((0,) if len(c)==9 else (255,))
N.save(sys.argv[2]); print('edicoes',len(ed))
