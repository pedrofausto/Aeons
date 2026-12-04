# Completa um conjunto-semente de cabelo (ex.: o da correcao B) com pixels escuros vizinhos:
# expansao 4-conexa ate MAXD passos, so por pixels l<LMAX (ou cinza-azulados de brilho l<=0.55 com s<0.2 colados
# a semente), sem tocar fundo transparente nem pele (contorno e linhas do rosto ficam).
import colorsys
from hairsel import is_skin
def _l(c): return colorsys.rgb_to_hls(c[0]/255,c[1]/255,c[2]/255)
def grow(im, seed, maxd=12, lmax=0.32):
    px=im.load(); W,H=im.size
    def okpix(x,y,near_seed):
        c=px[x,y]
        if c[3]!=255 or is_skin(c) or c[:3]==(13,17,23): return False
        h,l,s=_l(c)
        if not (l<lmax or (near_seed and l<=0.55 and (s<0.2 or 200/360<=h<=280/360))): return False
        for nx,ny in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
            if not(0<=nx<W and 0<=ny<H): return False
            n=px[nx,ny]
            if n[3]==0 or is_skin(n): return False
        return True
    out=set(); front=set(seed); seen=set(seed)
    for d in range(maxd):
        nxt=set()
        for x,y in front:
            for nx,ny in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
                if (nx,ny) in seen or not(0<=nx<W and 0<=ny<H): continue
                seen.add((nx,ny))
                if okpix(nx,ny,d==0): nxt.add((nx,ny))
        out|=nxt; front=nxt
        if not front: break
    return out
