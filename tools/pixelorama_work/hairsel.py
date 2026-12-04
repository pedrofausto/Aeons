# Secao 4: selecao de pixels de cabelo = (dentro do poligono desenhado a mao) E (cor de cabelo).
import colorsys
from PIL import Image, ImageDraw
OUTL=(13,17,23)
def is_hair(c, hue=(215,265), lmin=0.05, lmax=0.45, smin=0.06):
    if c[3]!=255 or c[:3]==OUTL: return False
    h,l,s=colorsys.rgb_to_hls(c[0]/255,c[1]/255,c[2]/255)
    return hue[0]/360<=h<=hue[1]/360 and lmin<=l<=lmax and s>=smin
def poly_mask(size, polys):
    m=Image.new('L',size,0); d=ImageDraw.Draw(m)
    for p in polys: d.polygon(p,fill=255)
    return m
def select(im, polys, **kw):
    m=poly_mask(im.size,polys).load(); px=im.load()
    return [(x,y) for y in range(im.height) for x in range(im.width) if m[x,y] and is_hair(px[x,y],**kw)]
def overlay(im, sel, polys, k, out):
    ov=Image.new('RGBA',im.size,(60,60,70,255)); ov.alpha_composite(im); px=ov.load()
    for x,y in sel: px[x,y]=(255,40,40,255)
    big=ov.resize((im.width*k,im.height*k),Image.NEAREST); d=ImageDraw.Draw(big)
    for p in polys: d.line([(x*k,y*k) for x,y in p]+[(p[0][0]*k,p[0][1]*k)],fill=(0,255,0),width=1)
    big.save(out)

# --- sprites (poses): cabelo quase preto; contorno = vizinho de transparente; linhas do rosto = vizinho de pele
def _hls(c): return colorsys.rgb_to_hls(c[0]/255,c[1]/255,c[2]/255)
def is_skin(c):
    if c[3]!=255: return False
    h,l,s=_hls(c); return (h<50/360 or h>340/360) and l>0.3 and s>0.2
def is_hair_sprite(c):
    if c[3]!=255 or c[:3]==OUTL or is_skin(c): return False
    h,l,s=_hls(c)
    return l<0.1 or (l<=0.45 and (s<0.2 or 200/360<=h<=280/360))
def select_sprite(im, polys, grid=None):
    m=poly_mask(im.size,polys).load(); px=im.load(); W,H=im.size; ok=set()
    for y in range(H):
        for x in range(W):
            if not m[x,y] or not is_hair_sprite(px[x,y]): continue
            nb=[px[nx,ny] for nx,ny in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)) if 0<=nx<W and 0<=ny<H]
            if len(nb)<4 or any(n[3]==0 or is_skin(n) for n in nb): continue
            ok.add((x,y))
    if grid:  # decide por bloco 2x2: o bloco entra so se os 4 pixels entraram
        gx,gy=grid; keep=set()
        for x,y in ok:
            bx,by=x-((x-gx)%2), y-((y-gy)%2)
            if all((bx+a,by+b) in ok for a in (0,1) for b in (0,1)): keep.add((x,y))
        ok=keep
    return sorted(ok,key=lambda p:(p[1],p[0]))
