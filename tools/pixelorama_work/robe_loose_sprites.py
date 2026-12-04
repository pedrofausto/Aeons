# Manto masculino com Longo Solto (7 poses). Os sprites ja tem o cabelo comprido caindo atras (coque longo);
# aqui so sai o coque: dentro da caixa do coque, apaga o que fica fora do circulo do cranio (blocos 2x2 na grade
# do quadro) e a borda exposta vira contorno. Uso: python3 -I robe_loose_sprites.py <saida_json> <preview_png>
import sys, json, colorsys
from PIL import Image
SRC='core/ui/art/protagonist_v2/masculino/robe/base_poses.png'
OUT='#000002'
def grid(fr):
    best=None
    for ox in (0,1):
        for oy in (0,1):
            n=sum(1 for y in range(oy,255,2) for x in range(ox,255,2) if len({fr.getpixel((x+a,y+b)) for a in (0,1) for b in (0,1)})>1)
            if best is None or n<best[0]: best=(n,(ox,oy))
    return best[1]
# por quadro: caixa do coque (x0,y0,x1,y1) e circulo do cranio (cx,cy,r), em coordenadas do quadro
F={0:((130,32,152,50),(148,61,14)),1:((98,48,124,66),(116,79,14)),2:((104,56,130,74),(122,87,14)),
   3:((158,2,192,22),(178,35,14)),4:((166,18,194,34),(180,47,14)),5:((144,92,170,112),(160,125,14)),
   6:((122,144,152,162),(138,175,14))}
P=Image.open(SRC).convert('RGBA'); px=P.load(); ed={}
for f,((x0,y0,x1,y1),(cx,cy,r)) in F.items():
    gx,gy=grid(P.crop((f*256,0,f*256+256,256))); blocks=set()
    for j in range((y0-gy)//2,(y1-gy)//2+1):
        for i in range((x0-gx)//2,(x1-gx)//2+1):
            X,Y=gx+2*i,gy+2*j
            if (X+1-cx)**2+(Y+1-cy)**2>r*r and px[f*256+X,Y][3]: blocks.add((i,j))
    for _ in range(3):   # fiapos soltos perto do corte (bloco com no maximo 1 vizinho opaco) tambem saem
        for j in range((y0-gy)//2-4,(y1-gy)//2+3):
            for i in range((x0-gx)//2-4,(x1-gx)//2+5):
                X,Y=gx+2*i,gy+2*j
                if (i,j) in blocks or not (0<=X<255 and 0<=Y<255) or not px[f*256+X,Y][3]: continue
                n=sum(1 for q in ((i+1,j),(i-1,j),(i,j+1),(i,j-1)) if q not in blocks and 0<=gx+2*q[0]<255 and 0<=gy+2*q[1]<255 and px[f*256+gx+2*q[0],gy+2*q[1]][3])
                if n<=1: blocks.add((i,j))
    for i,j in blocks:
        for a in (0,1):
            for b in (0,1): ed[(f*256+gx+2*i+a,gy+2*j+b)]='#00000000'
    op=lambda i,j:(i,j) not in blocks and px[f*256+gx+2*i,gy+2*j][3]>0
    for j in range((y0-gy)//2-1,(y1-gy)//2+3):        # borda exposta pelo corte vira contorno
        for i in range((x0-gx)//2-1,(x1-gx)//2+2):
            if op(i,j) and any((q in blocks) for q in ((i,j-1),(i-1,j),(i+1,j))):
                c=px[f*256+gx+2*i,gy+2*j]
                if colorsys.rgb_to_hls(*[v/255 for v in c[:3]])[1]>0.08:
                    for a in (0,1):
                        for b in (0,1): ed[(f*256+gx+2*i+a,gy+2*j+b)]=OUT
    print(f,'grade',(gx,gy),'blocos apagados',len(blocks))
json.dump([v for (x,y),c in sorted(ed.items(),key=lambda e:(e[0][1],e[0][0])) for v in (x,y,c)],open(sys.argv[1],'w'))
N=P.copy(); q=N.load()
for (x,y),c in ed.items(): q[x,y]=tuple(int(c[k:k+2],16) for k in (1,3,5))+((0,) if len(c)==9 else (255,))
N.save(sys.argv[2]); print('edicoes',len(ed))
