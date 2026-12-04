# Acha o bloco 2x2 do olho num sprite: bloco nao-pele, com >=2 blocos-pele vizinhos (4-viz), na metade de cima
# do rosto (maior componente de pele perto da cabeca), o mais a frente (maior x; rostos olham para a direita).
import colorsys
def _skin(c):
    if c[3]!=255: return False
    h,l,s=colorsys.rgb_to_hls(c[0]/255,c[1]/255,c[2]/255)
    return (h<50/360 or h>340/360) and l>0.55 and s>0.25
def find_eye(fr, poly_box, grid):
    gx,gy=grid; x0,y0,x1,y1=poly_box
    bl=lambda x,y:(x-((x-gx)%2), y-((y-gy)%2))
    skin={bl(x,y) for y in range(y0,y1) for x in range(x0,x1) if _skin(fr.getpixel((x,y)))}
    # maior componente 4-conexa de blocos de pele
    best=[];seen=set()
    for b in skin:
        if b in seen: continue
        comp=[];st=[b];seen.add(b)
        while st:
            q=st.pop();comp.append(q)
            for d in ((2,0),(-2,0),(0,2),(0,-2)):
                n=(q[0]+d[0],q[1]+d[1])
                if n in skin and n not in seen: seen.add(n);st.append(n)
        if len(comp)>len(best): best=comp
    if not best: return None
    fs=set(best); ys=[b[1] for b in best]; xs=[b[0] for b in best]
    top,bot=min(ys),max(ys); mid=top+(bot-top)*0.55
    cand=[]
    for by in range(top,int(mid)+1,2):
        for bx in range(min(xs),max(xs)+1,2):
            if (bx,by) in fs: continue
            c=fr.getpixel((bx,by))
            if c[3]!=255: continue
            l=colorsys.rgb_to_hls(c[0]/255,c[1]/255,c[2]/255)[1]
            if l>0.6: continue
            nb=sum(((bx+dx,by+dy) in fs) for dx,dy in ((2,0),(-2,0),(0,2),(0,-2)))
            if nb>=2: cand.append((bx,by,nb))
    if not cand: return None
    return max(cand,key=lambda t:(t[2]>=3, t[0], -t[1]))[:2]
