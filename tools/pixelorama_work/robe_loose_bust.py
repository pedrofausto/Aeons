# Manto masculino com Longo Solto (busto). Tira o coque, fecha o cranio com mechas em arco puxadas para tras
# e alonga as mechas de tras sobre o ombro. Cores: so as do proprio cabelo do busto.
# Uso: python3 -I robe_loose_bust.py <saida_json> <preview_png>
import sys, json, math
from PIL import Image
SRC='core/ui/art/protagonist_v2/masculino/robe/base_bust.png'
OUTL='#0d1117'; LINE='#000000'; HL=['#8b7974','#b7a195']
RAMP=['#0b0d19','#18181f','#1f2032','#29293c','#30314f','#393a58','#48485c','#515163']
EC,ER=(88,64),(38,40)            # elipse do cranio
ZX,ZY=(80,124),(0,46)            # zona do coque
AC=(112,84)                      # centro dos arcos das mechas do topo
def inside(x,y):
    if x>=100: return y+.5>=26+(x-100)*1.4   # nuca: reta ate a silhueta original (110,40)
    return ((x+.5-EC[0])/ER[0])**2+((y+.5-EC[1])/ER[1])**2<=1
def edge_dist(x,y):              # distancia aproximada ate a borda da elipse (0 = borda)
    k=math.hypot((x+.5-EC[0])/ER[0],(y+.5-EC[1])/ER[1]); return (1-k)*min(ER)
def tone(v): return RAMP[max(0,min(7,int(v*8)))]
B=Image.open(SRC).convert('RGBA'); px=B.load(); Wd,Ht=B.size; ed={}
def crown(x,y):
    dx,dy=x+.5-AC[0],y+.5-AC[1]; r=math.hypot(dx,dy); a=math.atan2(dy,dx)
    e=edge_dist(x,y); nx,ny=dx/r,dy/r
    lit=-(nx*-0.6+ny*-0.8)*-1      # normal para fora . luz vinda de cima-esquerda
    ph=r*0.95+math.sin(a*7)*1.3
    clump=math.sin(ph)
    if clump<-0.86: return LINE
    v=0.32+0.25*lit+0.15*clump-0.18*(e<1.2)
    if e<6 and clump>0.55 and math.sin(a*45+r)>0.45 and lit>0.2: return HL[0] if clump<0.85 else HL[1]
    return tone(v)
for y in range(*ZY):
    for x in range(*ZX):
        p=(x,y)
        if not inside(x,y):
            if px[p][3] and y<44 and x<124: ed[p]='#00000000'
        elif y<44 and x>=82 and (x<100 or px[p][3]): ed[p]=crown(x,y)
# massa de cabelo solto que cai da nuca sobre o ombro (atras das mechas originais)
import json as _j
_f=_j.load(open('tools/pixelorama_work/s4_masc_robe/preto_verde_bust.json')); ORIG={(_f[i],_f[i+1]) for i in range(0,len(_f),3)}
CTRL=[(116,62),(130,84),(141,106),(147,130),(149,154),(147,174)]
WP=[(0,14),(0.25,24),(0.6,23),(0.8,18),(1,6)]; TIPS=(0.86,1.0,0.9,0.97,0.82)
def catmull(P,n=50):
    P=[P[0]]+P+[P[-1]]; out=[]
    for i in range(1,len(P)-2):
        p0,p1,p2,p3=P[i-1],P[i],P[i+1],P[i+2]
        for k in range(n):
            s_=k/n; out.append(tuple(0.5*((2*p1[j])+(-p0[j]+p2[j])*s_+(2*p0[j]-5*p1[j]+4*p2[j]-p3[j])*s_*s_+(-p0[j]+3*p1[j]-3*p2[j]+p3[j])*s_**3) for j in (0,1)))
    out.append(P[-2]); return out
CC=catmull(CTRL); LL=[0]
for p_,q_ in zip(CC,CC[1:]): LL.append(LL[-1]+math.dist(p_,q_))
def wid(t):
    for (a_,wa),(b_,wb) in zip(WP,WP[1:]):
        if a_<=t<=b_: return wa+(wb-wa)*(t-a_)/(b_-a_)
    return 6
strand={}
for y in range(60,Ht):
    for x in range(100,Wd):
        best=None
        for i in range(len(CC)-1):
            (ax,ay),(bx,by)=CC[i],CC[i+1]; dx,dy=bx-ax,by-ay; ll=dx*dx+dy*dy or 1
            t_=max(0,min(1,((x+.5-ax)*dx+(y+.5-ay)*dy)/ll)); qx,qy=ax+t_*dx,ay+t_*dy; d2=(x+.5-qx)**2+(y+.5-qy)**2
            if best is None or d2<best[0]: n_=math.hypot(dx,dy) or 1; best=(d2,(LL[i]+t_*(LL[i+1]-LL[i]))/LL[-1],((x+.5-qx)*-dy+(y+.5-qy)*dx)/n_)
        d2,t,d=best; w=wid(t)/2*(1+0.12*math.sin(t*17+(3 if d>0 else 0)))   # borda irregular
        if abs(d)>w or d2>w*w+0.5 or t<=0.0: continue
        u=d/w
        if t>0.7:   # pontas: 5 mechas que se afinam em alturas diferentes
            k=(u+1)/2*5; i=min(4,int(k)); fr_=k-i; end=TIPS[i]
            if t>end or abs(fr_-0.5)>0.5*min(1,(end-t)/(end-0.7)*1.5): continue
        if (x,y) in ORIG or (px[x,y][3] and y<96): continue   # nao pinta sobre o cabelo original nem sobre a cabeca
        lit=-u*0.6
        ph=d*0.85+math.sin(t*5+d*0.2)*2.6+0.5; clump=math.sin(ph)
        v=0.28+0.18*lit+0.14*clump-0.08*(abs(u)>0.8)
        if clump<-0.86: c=LINE
        elif clump>0.8 and math.sin(t*23+d*3)>0.7 and lit>-0.2 and t<0.8: c=HL[0]
        else: c=tone(v)
        strand[(x,y)]=c
for p,c in strand.items(): ed[p]=c
op=lambda p:(ed[p]!='#00000000') if p in ed else (0<=p[0]<Wd and 0<=p[1]<Ht and px[p][3]>0)
for y in range(ZY[0],ZY[1]+2):    # contorno do cranio novo
    for x in range(ZX[0]-1,ZX[1]+1):
        p=(x,y)
        if op(p) and any(not op(q) for q in ((x+1,y),(x-1,y),(x,y-1),(x,y+1))): ed[p]=OUTL
for (x,y) in list(strand):          # contorno das mechas: fundo -> contorno; manto -> linha preta
    for q in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
        if q in strand or not (0<=q[0]<Wd and 0<=q[1]<Ht): continue
        if not op(q): ed[q]=OUTL
        elif q not in ed and y>100: ed[q]=LINE
json.dump([v for (x,y),c in sorted(ed.items(),key=lambda e:(e[0][1],e[0][0])) for v in (x,y,c)],open(sys.argv[1],'w'))
N=B.copy(); q=N.load()
for (x,y),c in ed.items(): q[x,y]=tuple(int(c[i:i+2],16) for i in (1,3,5))+((0,) if len(c)==9 else (255,))
N.save(sys.argv[2]); print('edicoes',len(ed))
