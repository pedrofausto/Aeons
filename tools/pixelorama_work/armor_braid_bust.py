# Armadura masculina com Tranca (busto). Tira o coque (mesmo metodo do Longo Solto), fecha o cranio com mechas
# puxadas para tras e desenha uma tranca que sai da nuca, por tras das mechas, e cai sobre a capa, com amarrador
# e tufo na ponta. Cores: so as do proprio busto. Uso: python3 -I armor_braid_bust.py <saida_json> <preview_png>
import sys, json, math
from PIL import Image
SRC='core/ui/art/protagonist_v2/masculino/armor/base_bust.png'
OUTL='#0d1117'; LINE='#000000'; HL='#a0a0b2'
RAMP=['#0f0b14','#181821','#1a1a34','#21222f','#2b2b43','#323355','#41425d','#4e4e75','#5c5d78','#77778d']
TIE=['#533133','#a87268','#d0c6c4']
EC,ER=(90,66),(38,40); AC=(114,86)
def tone(v): return RAMP[max(0,min(len(RAMP)-1,int(v*len(RAMP))))]
def inside(x,y):
    if x>=100: return y+.5>=27+(x-100)*1.0     # nuca: reta ate a silhueta original
    return ((x+.5-EC[0])/ER[0])**2+((y+.5-EC[1])/ER[1])**2<=1
def edge_dist(x,y): return (1-math.hypot((x+.5-EC[0])/ER[0],(y+.5-EC[1])/ER[1]))*min(ER)
B=Image.open(SRC).convert('RGBA'); px=B.load(); Wd,Ht=B.size; ed={}
def crown(x,y):
    dx,dy=x+.5-AC[0],y+.5-AC[1]; r=math.hypot(dx,dy); a=math.atan2(dy,dx); e=edge_dist(x,y)
    lit=(dx/r)*-0.6+(dy/r)*-0.8; clump=math.sin(r*0.95+math.sin(a*7)*1.3)
    if clump<-0.86: return LINE
    if e<6 and clump>0.55 and math.sin(a*45+r)>0.45 and lit>0.2: return HL
    return tone(0.32+0.25*lit+0.15*clump-0.18*(e<1.2))
for y in range(0,46):                      # 1) coque sai, cranio novo
    for x in range(80,124):
        if not inside(x,y):
            if px[x,y][3] and y<44: ed[(x,y)]='#00000000'
        elif y<44 and x>=82 and (x<100 or px[x,y][3]): ed[(x,y)]=crown(x,y)
# 2) tranca
_f=json.load(open('tools/pixelorama_work/s4_masc_armor/preto_verde_bust.json')); ORIG={(_f[i],_f[i+1]) for i in range(0,len(_f),3)}
CTRL=[(114,44),(128,58),(142,76),(152,98),(158,120),(161,138)]
def catmull(P,n=60):
    P=[P[0]]+P+[P[-1]]; out=[]
    for i in range(1,len(P)-2):
        p0,p1,p2,p3=P[i-1],P[i],P[i+1],P[i+2]
        for k in range(n):
            s=k/n; out.append(tuple(0.5*((2*p1[j])+(-p0[j]+p2[j])*s+(2*p0[j]-5*p1[j]+4*p2[j]-p3[j])*s*s+(-p0[j]+3*p1[j]-3*p2[j]+p3[j])*s**3) for j in (0,1)))
    out.append(P[-2]); return out
C=catmull(CTRL); L=[0]
for a,b in zip(C,C[1:]): L.append(L[-1]+math.dist(a,b))
LEN=L[-1]; TIE_S=LEN-2; TUFT=17; PER=9.0
def near(x,y):
    best=None
    for i in range(len(C)-1):
        (ax,ay),(bx,by)=C[i],C[i+1]; dx,dy=bx-ax,by-ay; ll=dx*dx+dy*dy or 1
        t=((x-ax)*dx+(y-ay)*dy)/ll; tc=max(0,min(1,t)); qx,qy=ax+tc*dx,ay+tc*dy
        n=math.hypot(dx,dy) or 1; s=L[i]+t*(L[i+1]-L[i]) if (i==len(C)-2 and t>1) else L[i]+tc*(L[i+1]-L[i])
        d=((x-qx)*-dy+(y-qy)*dx)/n; d2=(x-qx)**2+(y-qy)**2 if not (i==len(C)-2 and t>1) else d*d
        if best is None or d2<best[0]: best=(d2,s,d)
    return best
braid={}
for y in range(36,Ht):
    for x in range(100,Wd):
        d2,s,d=near(x+.5,y+.5)
        if s<0 or s>LEN+TUFT: continue
        if s<=TIE_S:   # gomos
            w=6.6-1.6*max(0,s-LEN*0.7)/(LEN*0.3)
            if abs(d)>w or d2>w*w+0.6: continue
            u=d/w; ph=s/PER+0.45*abs(u)+(0.5 if u>0 else 0); fr=ph-math.floor(ph)
            lv=math.sin(math.pi*fr)*math.cos(u*math.pi/2); lit=-u*0.5+(0.5-fr)*0.6
            if fr<0.14 or abs(u)<0.12 and fr>0.8: c=LINE
            elif lv>0.72 and lit>0.1 and fr>0.3 and fr<0.62: c=HL                     # um reflexo por gomo
            else: c=tone(0.06+0.62*lv+0.18*lit)
        elif s<=TIE_S+3.5:   # amarrador
            if abs(d)>4.2: continue
            c=TIE[2] if d<-1 else TIE[1] if d<1.2 else TIE[0]
        else:                 # tufo: 3 pontas que se abrem e afinam
            k=(s-TIE_S-3.5)/(TUFT-3.5); w=3.6+3.2*math.sin(min(1,k)*math.pi*0.8)
            if abs(d)>w: continue
            u=d/w; i=min(2,int((u+1)/2*3)); fr=(u+1)/2*3-i; end=(0.85,1.0,0.75)[i]
            if k>end or abs(fr-0.5)>0.5*min(1,(end-k)/end*1.6): continue
            c=LINE if abs(fr-0.5)>0.42 and k<0.7 else tone(0.2+0.35*math.cos(u*2.0)-0.12*k)
        if (x,y) in ORIG or (px[x,y][3] and y<100 and px[x,y][:3]!=(13,17,23)): continue   # por tras do cabelo e da cabeca
        braid[(x,y)]=c
for p,c in braid.items(): ed[p]=c
op=lambda p:(ed[p]!='#00000000') if p in ed else (0<=p[0]<Wd and 0<=p[1]<Ht and px[p][3]>0)
for y in range(0,47):                      # contorno do cranio novo
    for x in range(79,124):
        if op((x,y)) and (x,y) not in braid and any(not op(q) for q in ((x+1,y),(x-1,y),(x,y-1),(x,y+1))): ed[(x,y)]=OUTL
for (x,y) in list(braid):                  # contorno da tranca: fundo -> contorno; capa -> linha preta
    for q in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
        if q in braid or not (0<=q[0]<Wd and 0<=q[1]<Ht): continue
        if not op(q): ed[q]=OUTL
        elif q not in ed and q not in ORIG: ed[q]=LINE
json.dump([v for (x,y),c in sorted(ed.items(),key=lambda e:(e[0][1],e[0][0])) for v in (x,y,c)],open(sys.argv[1],'w'))
N=B.copy(); q=N.load()
for (x,y),c in ed.items(): q[x,y]=tuple(int(c[i:i+2],16) for i in (1,3,5))+((0,) if len(c)==9 else (255,))
N.save(sys.argv[2]); print('edicoes',len(ed),'tranca',len(braid))
