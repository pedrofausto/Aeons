# Manto masculino com Meio-Preso: parte do Longo Solto (sem coque, cabelo solto atras) e acrescenta um amarrador
# atras do alto da cabeca com uma mecha curta caindo dele, por cima do cabelo solto. Busto e poses.
# Uso: python3 -I robe_meio_preso.py <dir_saida_json> <dir_preview>
import sys, json, math
from PIL import Image
BASE='core/ui/art/protagonist_v2/masculino/robe_longo_solto/base'
TIE=['#533133','#a87268','#d0c6c4']
def catmull(P,n=50):
    P=[P[0]]+P+[P[-1]]; out=[]
    for i in range(1,len(P)-2):
        p0,p1,p2,p3=P[i-1],P[i],P[i+1],P[i+2]
        for k in range(n):
            s=k/n; out.append(tuple(0.5*((2*p1[j])+(-p0[j]+p2[j])*s+(2*p0[j]-5*p1[j]+4*p2[j]-p3[j])*s*s+(-p0[j]+3*p1[j]-3*p2[j]+p3[j])*s**3) for j in (0,1)))
    out.append(P[-2]); return out
def curve(P):
    C=catmull(P); L=[0]
    for a,b in zip(C,C[1:]): L.append(L[-1]+math.dist(a,b))
    def near(x,y):
        best=None
        for i in range(len(C)-1):
            (ax,ay),(bx,by)=C[i],C[i+1]; dx,dy=bx-ax,by-ay; ll=dx*dx+dy*dy or 1
            t=max(0,min(1,((x-ax)*dx+(y-ay)*dy)/ll)); qx,qy=ax+t*dx,ay+t*dy; d2=(x-qx)**2+(y-qy)**2
            if best is None or d2<best[0]: n=math.hypot(dx,dy) or 1; best=(d2,(L[i]+t*(L[i+1]-L[i]))/L[-1],((x-qx)*-dy+(y-qy)*dx)/n)
        return best
    return near
def dump(ed,path):
    json.dump([v for (x,y),c in sorted(ed.items(),key=lambda e:(e[0][1],e[0][0])) for v in (x,y,c)],open(path,'w'))
def preview(img,ed,path):
    N=img.copy(); q=N.load()
    for (x,y),c in ed.items(): q[x,y]=tuple(int(c[k:k+2],16) for k in (1,3,5))+((0,) if len(c)==9 else (255,))
    N.save(path)
out,pv=sys.argv[1],sys.argv[2]
# ---------- busto ----------
RAMP=['#0b0d19','#18181f','#1f2032','#29293c','#30314f','#393a58','#48485c','#515163']; HL='#8b7974'
B=Image.open(BASE+'_bust.png').convert('RGBA'); px=B.load(); W,H=B.size; ed={}
near=curve([(106,41),(112,47),(117,58),(120,72),(121,86),(119,98)])
KN=(105,34,6.0,5.0)   # no pequeno atras do alto da cabeca (cx,cy,rx,ry)
tail={}
for y in range(24,110):
    for x in range(95,140):
        d2,t,d=near(x+.5,y+.5); w=(8.5*(1-t)+2*t)/2*(1+0.25*math.sin(t*3.2))
        if abs(d)>w or d2>w*w+0.5: continue
        u=d/w
        if t>0.75:   # 2 pontas
            i=0 if u<0 else 1; f=abs(u); end=(0.93,1.0)[i]
            if t>end or abs(f-0.5)>0.5*min(1,(end-t)/(end-0.75)*1.5): continue
        lit=-u*0.6; clump=math.sin(d*1.3+math.sin(t*6)*1.5)
        v=0.42+0.22*lit+0.15*clump-0.12*(abs(u)>0.78)
        c='#000000' if clump<-0.85 else HL if (clump>0.6 and math.sin(t*30+d)>0.3 and lit>-0.1) else RAMP[max(0,min(7,int(v*8)))]
        tail[(x,y)]=c
for y in range(26,42):   # no: elipse sombreada, luz de cima-esquerda, linha escura no meio
    for x in range(96,114):
        a,b=(x+.5-KN[0])/KN[2],(y+.5-KN[1])/KN[3]
        if a*a+b*b<=1: tail[(x,y)]=HL if (a<-0.1 and b<-0.3 and a*a+b*b>0.35) else '#000000' if abs(a+b*0.3)<0.12 else RAMP[max(0,min(7,int((0.45-0.3*(a+b))*8)))]
for p,c in tail.items(): ed[p]=c
for (x,y) in list(tail):   # contorno: fundo -> contorno; sobre cabelo/manto -> linha escura
    for q in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
        if q in tail or not (0<=q[0]<W and 0<=q[1]<H): continue
        ed[q]='#0d1117' if not px[q][3] else '#000000'
for y in range(34,48):   # amarrador: faixa curta perpendicular a mecha, logo abaixo do no
    for x in range(98,114):
        d2,t,d=near(x+.5,y+.5)
        if t<0.05 and abs(d)<4.6 and d2<22: ed[(x,y)]=TIE[2] if d<-2 else TIE[1] if d<2 else TIE[0]
dump(ed,out+'/base_bust.json'); preview(B,ed,pv+'/meio_bust.png'); print('busto',len(ed))
# ---------- poses ----------
SR=['#0b0911','#121321','#1b1d32','#2e3650','#4a5b7f']; OUT='#000002'; STIE='#a87268'
SK={0:(148,61,14),1:(116,79,14),2:(122,87,14),3:(178,35,14),4:(180,47,14),5:(160,125,14),6:(138,175,14)}  # cranio
FLY={3,4,5}
P=Image.open(BASE+'_poses.png').convert('RGBA'); pp=P.load(); ed={}
def grid(fr):
    best=None
    for ox in (0,1):
        for oy in (0,1):
            n=sum(1 for y in range(oy,255,2) for x in range(ox,255,2) if len({fr.getpixel((x+a,y+b)) for a in (0,1) for b in (0,1)})>1)
            if best is None or n<best[0]: best=(n,(ox,oy))
    return best[1]
for f,(cx,cy,r) in SK.items():
    gx,gy=grid(P.crop((f*256,0,f*256+256,256)))
    tx,ty=cx-r*0.85,cy-r*0.45   # amarrador na nuca, dentro da cabeca
    steps=[(-6,2),(-12,4),(-18,6)] if f in FLY else [(-2,5),(-3,11),(-3,17)]
    pts=[((tx-gx)/2,(ty-gy)/2)]+[((tx+a-gx)/2,(ty+b-gy)/2) for a,b in steps]
    nr=curve(pts); blk={}
    for j in range(int(min(p[1] for p in pts))-3,int(max(p[1] for p in pts))+4):
        for i in range(int(min(p[0] for p in pts))-3,int(max(p[0] for p in pts))+4):
            d2,t,d=nr(i+.5,j+.5); w=1.25*(1-t)+0.55*t
            if d2>w*w+0.1: continue
            blk[(i,j)]=STIE if t<0.12 else SR[3] if (d<-0.2 and 0.2<t<0.6) else SR[2] if d<0.4 else SR[1]
    def op(i,j):
        X,Y=gx+2*i,gy+2*j
        return 0<=X<255 and 0<=Y<255 and pp[f*256+X,Y][3]>0
    for (i,j),c in blk.items():
        for a in (0,1):
            for b in (0,1): ed[(f*256+gx+2*i+a,gy+2*j+b)]=c
    for (i,j) in list(blk):
        for q in ((i+1,j),(i-1,j),(i,j+1),(i,j-1)):
            if q not in blk and not op(*q) and 0<=gx+2*q[0]<255 and 0<=gy+2*q[1]<255:
                for a in (0,1):
                    for b in (0,1): ed[(f*256+gx+2*q[0]+a,gy+2*q[1]+b)]=OUT
dump(ed,out+'/base_poses.json'); preview(P,ed,pv+'/meio_poses.png'); print('poses',len(ed))
