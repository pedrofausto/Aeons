# Secao 4 generico: 2 cabelos x 3 olhos para um modelo. Uso: python3 -I gen_s4.py <config.py>
# config define: SRC (prefixo sem _bust/_poses), WORK (pasta dos JSON), BPOLY, BHAIR_KW, BEXTRA(fn opcional),
#                BR, BP (iris do busto), POLY{f:[...]}, ER{f:rect}
import sys, json, colorsys, os, runpy
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from PIL import Image
from hairsel import select, select_sprite, poly_mask
import hairsel
from iris import iris_edits, iris_block_sprite, EYES
from eyefind import find_eye
HAIR={'preto':['#0d0c10','#1c1a1f','#2b2a33','#3d3f4d','#5a6070'],'marrom':['#1e120b','#3a2414','#5c3821','#7a4e2e','#9c6b43']}
TH=[0.06,0.14,0.24,0.36]
def tone(c): return sum(colorsys.rgb_to_hls(c[0]/255,c[1]/255,c[2]/255)[1]>=t for t in TH)
def grid(fr):
    best=None
    for ox in (0,1):
        for oy in (0,1):
            n=sum(1 for y in range(oy,255,2) for x in range(ox,255,2) if len({fr.getpixel((x+a,y+b)) for a in (0,1) for b in (0,1)})>1)
            if best is None or n<best[0]: best=(n,(ox,oy))
    return best[1] if best[0]<50 else None
C=runpy.run_path(sys.argv[1])
def bustsel(B):
    bsel=set(select(B,C['BPOLY'],**C.get('BHAIR_KW',{})))
    if 'BEXTRA' in C: bsel|=set(C['BEXTRA'](B,poly_mask(B.size,C['BPOLY']).load()))
    if 'BEXCL' in C:   # areas recortadas do busto (rosto, orelha, pescoco)
        xm=poly_mask(B.size,C['BEXCL']).load(); bsel={p for p in bsel if not xm[p]}
    if 'BFILTER' in C: bsel={p for p in bsel if C['BFILTER'](B,p)}
    return bsel
B=Image.open(C['SRC']+'_bust.png').convert('RGBA'); bsel=bustsel(B)
if 'DIFF_REF' in C:   # penteado redesenhado: selecao do original nos pixels intactos + repintados com cor de cabelo
    BR_=Image.open(C['DIFF_REF']+'_bust.png').convert('RGBA'); a,b=B.load(),BR_.load(); keep=set(C.get('BDIFF_KEEP',C.get('DIFF_KEEP',())))
    bsel={p for p in bustsel(BR_) if a[p]==b[p]}|{(x,y) for y in range(B.height) for x in range(B.width) if a[x,y]!=b[x,y] and a[x,y][3] and a[x,y][:3] not in keep}
PL=lambda f:[C['POLY'][f]]+C.get('POLY_EXTRA',{}).get(f,[])   # poligono principal + extras (ex.: rabo novo)
P=Image.open(C['SRC']+'_poses.png').convert('RGBA'); frames=[]
def selframe(fr,f,g):
    if f in C.get('LIGHT_HAIR_FRAMES',()):
        orig=hairsel.is_hair_sprite
        def light(c):
            if c[3]!=255 or c[:3]==hairsel.OUTL or hairsel.is_skin(c): return False
            h,l,s=hairsel._hls(c); return l<0.1 or (l<=0.45 and (s<0.2 or 200/360<=h<=280/360)) or ((190/360<=h<=250/360 or s<0.15) and l<=0.97)
        hairsel.is_hair_sprite=light; sel=select_sprite(fr,PL(f),g); hairsel.is_hair_sprite=orig
        # cabelo claro colado na pele tambem entra (nao e linha do rosto); so fica de fora o que toca o fundo
        pm=poly_mask(fr.size,PL(f)).load(); px=fr.load(); extra=set(sel)
        for y in range(1,255):
            for x in range(1,255):
                c=px[x,y]
                if not pm[x,y] or c[3]!=255: continue
                h,l,s_=hairsel._hls(c)
                if (190/360<=h<=250/360 or s_<0.15) and 0.55<=l<=0.97 and all(px[a,b][3] for a,b in ((x+1,y),(x-1,y),(x,y+1),(x,y-1))): extra.add((x,y))
        if g:
            ok=set(); gx,gy=g
            for x,y in extra:
                bx,by=x-((x-gx)%2), y-((y-gy)%2)
                if all((bx+a,by+b) in extra for a in (0,1) for b in (0,1)): ok.add((x,y))
            extra=ok
        sel=sorted(extra,key=lambda p:(p[1],p[0]))
    elif C.get('HAIR_SHEEN'):
        orig=hairsel.is_hair_sprite
        def sheen(c):
            if orig(c): return True
            if c[3]!=255 or hairsel.is_skin(c): return False
            h,l,s=hairsel._hls(c); return 205/360<=h<=245/360 and l<=0.62 and s>=0.08
        hairsel.is_hair_sprite=sheen; sel=select_sprite(fr,PL(f),g); hairsel.is_hair_sprite=orig
    else: sel=select_sprite(fr,PL(f),g)
    return sel
R=Image.open(C['DIFF_REF']+'_poses.png').convert('RGBA') if 'DIFF_REF' in C else None
for f in range(7):
    fr=P.crop((f*256,0,f*256+256,256)); g=grid(fr); sel=selframe(fr,f,g)
    if R:   # penteado redesenhado: selecao do modelo original + pixels repintados com cor de cabelo
        rf=R.crop((f*256,0,f*256+256,256)); a,b=fr.load(),rf.load(); keep=set(C.get('DIFF_KEEP',()))
        s=({p for p in selframe(rf,f,g) if a[p]==b[p]} if a else set())|{(x,y) for y in range(256) for x in range(256) if a[x,y]!=b[x,y] and a[x,y][3] and a[x,y][:3] not in keep}
        sel=sorted(s,key=lambda p:(p[1],p[0]))
    frames.append((f,fr,g,sel))
EYEB={}
for f,fr,g,sel in frames:
    pl=C['POLY'][f]; box=C.get('EYEBOX',{}).get(f) or (min(p[0] for p in pl),min(p[1] for p in pl),max(p[0] for p in pl),max(p[1] for p in pl))
    EYEB[f]=find_eye(fr,box,g or (0,0)) if C.get('SPRITE_EYES',True) else None
os.makedirs(C['WORK'],exist_ok=True); stats={}
for hair,ramp in HAIR.items():
    bh=[(x,y,ramp[tone(B.getpixel((x,y)))]) for x,y in sorted(bsel)]
    ph=[]
    LF=C.get('LIGHT_HAIR_FRAMES',())
    ref=[tone(fr.getpixel(p)) for f,fr,g,sel in frames if f not in LF for p in sel]
    frac=[sum(t<=k for t in ref)/max(1,len(ref)) for k in range(5)]   # fracao acumulada por tom nos quadros normais
    for f,fr,g,sel in frames:
        if f in LF:   # quadro de cabelo claro: tons pela ordem de luminosidade, na proporcao dos outros quadros
            cnt={}
            for p in sel: c=fr.getpixel(p)[:3]; cnt[c]=cnt.get(c,0)+1
            acc=0; cmap={}
            for c in sorted(cnt,key=lambda c:colorsys.rgb_to_hls(c[0]/255,c[1]/255,c[2]/255)[1]):
                mid=(acc+cnt[c]/2)/len(sel); acc+=cnt[c]; cmap[c]=next(k for k in range(5) if mid<=frac[k] or k==4)
            ph+=[(x+f*256,y,ramp[cmap[fr.getpixel((x,y))[:3]]]) for x,y in sel]
        else: ph+=[(x+f*256,y,ramp[tone(fr.getpixel((x,y)))]) for x,y in sel]
    for eye in EYES:
        if 'BIRIS' in C:   # iris marcada pixel a pixel: escuro->sombra, medio->base, claro->brilho
            L=lambda p:colorsys.rgb_to_hls(*[v/255 for v in B.getpixel(p)[:3]])[1]
            be=bh+[(x,y,EYES[eye][0 if L((x,y))<0.25 else 1 if L((x,y))<0.5 else 2]) for x,y in C['BIRIS']]
        else: be=bh+iris_edits(B,C['BR'],C['BP'],eye)
        pe=list(ph)
        for f,fr,g,sel in frames:
            if 'ER' in C: pe+=[(x+f*256,y,c) for x,y,c in iris_block_sprite(fr,C['ER'][f],eye,g or (0,0))]
            elif EYEB[f]: pe+=[(EYEB[f][0]+a+f*256,EYEB[f][1]+b,EYES[eye][1]) for a in (0,1) for b in (0,1)]
        for name,ed in (('bust',be),('poses',pe)):
            json.dump([v for e in ed for v in e],open(f"{C['WORK']}/{hair}_{eye}_{name}.json",'w'))
        stats[f'{hair}_{eye}']=(len(be),len(pe))
print('olhos',EYEB); print('grades',[g for _,_,g,_ in frames]); print('cabelo busto',len(bsel),'poses',[len(s) for *_,s in frames]); print(stats)
